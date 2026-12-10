package ch.instantfeedback.web;

import jakarta.servlet.ServletException;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockFilterChain;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;

import java.io.IOException;
import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;

import static org.junit.jupiter.api.Assertions.assertEquals;

class RateLimitFilterTest {

    private final RateLimitFilter filter = new RateLimitFilter(true, 2, 1,
            Clock.fixed(Instant.parse("2026-01-01T00:00:00Z"), ZoneOffset.UTC));

    private int send(String method, String path, String address, String tunnelHeader)
            throws ServletException, IOException {
        MockHttpServletRequest request = new MockHttpServletRequest(method, path);
        request.setRemoteAddr(address);
        if (tunnelHeader != null) {
            request.addHeader("CF-Connecting-IP", tunnelHeader);
        }
        MockHttpServletResponse response = new MockHttpServletResponse();
        filter.doFilter(request, response, new MockFilterChain());
        return response.getStatus();
    }

    @Test
    void stopsTooManyWritesButNotReading() throws Exception {
        assertEquals(200, send("POST", "/api/v1/companies", "10.0.0.1", null));
        assertEquals(200, send("POST", "/api/v1/companies", "10.0.0.1", null));
        assertEquals(429, send("POST", "/api/v1/companies", "10.0.0.1", null));
        assertEquals(200, send("GET", "/api/v1/companies", "10.0.0.1", null));
        assertEquals(200, send("POST", "/api/v1/companies", "10.0.0.2", null));
    }

    @Test
    void believesTheTunnelHeaderOnlyFromThisComputer() throws Exception {
        assertEquals(200, send("POST", "/api/v1/account/login", "127.0.0.1", "1.1.1.1"));
        assertEquals(200, send("POST", "/api/v1/account/login", "127.0.0.1", "2.2.2.2"));
        assertEquals(200, send("POST", "/api/v1/account/login", "10.0.0.1", "3.3.3.3"));
        assertEquals(429, send("POST", "/api/v1/account/login", "10.0.0.1", "4.4.4.4"));
    }
}
