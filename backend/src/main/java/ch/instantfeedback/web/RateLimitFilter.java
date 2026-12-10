package ch.instantfeedback.web;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.net.InetAddress;
import java.time.Clock;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Limits how many write requests one client can send per minute. Reading is not
 * limited. The counters live in memory, which is enough for one server.
 */
@Component
public class RateLimitFilter extends OncePerRequestFilter {

    private static final long WINDOW_MILLIS = 60_000;
    private static final int MAX_KEYS = 10_000;

    private record Window(long start, int count) {
    }

    private final Map<String, Window> windows = new ConcurrentHashMap<>();
    private final boolean enabled;
    private final int writesPerMinute;
    private final int sensitivePerMinute;
    private final Clock clock;

    @Autowired
    public RateLimitFilter(@Value("${rate-limit.enabled}") boolean enabled,
                           @Value("${rate-limit.writes-per-minute}") int writesPerMinute,
                           @Value("${rate-limit.sensitive-per-minute}") int sensitivePerMinute) {
        this(enabled, writesPerMinute, sensitivePerMinute, Clock.systemUTC());
    }

    RateLimitFilter(boolean enabled, int writesPerMinute, int sensitivePerMinute, Clock clock) {
        this.enabled = enabled;
        this.writesPerMinute = writesPerMinute;
        this.sensitivePerMinute = sensitivePerMinute;
        this.clock = clock;
    }

    @Override
    protected boolean shouldNotFilter(HttpServletRequest request) {
        String method = request.getMethod();
        return !enabled || method.equals("GET") || method.equals("HEAD") || method.equals("OPTIONS");
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response,
                                    FilterChain chain) throws ServletException, IOException {
        String path = request.getRequestURI();
        // Guessing passwords and transcribing audio get a tighter limit.
        String group = path.endsWith("/account/login") || path.endsWith("/account/register") ? "account"
                : path.contains("/voice/") ? "voice"
                : "write";
        int limit = group.equals("write") ? writesPerMinute : sensitivePerMinute;

        long now = clock.millis();
        if (windows.size() > MAX_KEYS) {
            windows.values().removeIf(w -> now - w.start() >= WINDOW_MILLIS);
        }
        Window window = windows.merge(group + " " + clientOf(request), new Window(now, 1),
                (old, first) -> now - old.start() >= WINDOW_MILLIS
                        ? first
                        : new Window(old.start(), old.count() + 1));

        if (window.count() > limit) {
            long seconds = (window.start() + WINDOW_MILLIS - now + 999) / 1000;
            response.setHeader("Retry-After", Long.toString(seconds));
            response.sendError(429, "Too many requests");
            return;
        }
        chain.doFilter(request, response);
    }

    /**
     * The address of the caller. Through a tunnel on this computer every request
     * comes from the loopback address, so only then the header of the tunnel counts.
     * From anywhere else the header could be faked.
     */
    private static String clientOf(HttpServletRequest request) throws IOException {
        String address = request.getRemoteAddr();
        String forwarded = request.getHeader("CF-Connecting-IP");
        boolean local = InetAddress.getByName(address).isLoopbackAddress();
        return local && forwarded != null ? forwarded : address;
    }
}
