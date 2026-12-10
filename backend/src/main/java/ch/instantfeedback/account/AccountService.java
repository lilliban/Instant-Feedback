package ch.instantfeedback.account;

import org.springframework.context.ApplicationEventPublisher;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.Duration;
import java.time.Instant;
import java.util.Locale;
import java.util.UUID;

/** Optional consumer account. Needed only to collect and claim rewards. */
@Service
public class AccountService {

    private final UserRepository users;
    private final SessionRepository sessions;

    static final Duration ACCESS_LIFETIME = Duration.ofMinutes(15);
    static final Duration REFRESH_LIFETIME = Duration.ofDays(30);

    private final RefreshTokenRepository refreshTokens;

    private final ApplicationEventPublisher events;

    public record Tokens(String token, String refreshToken) {
    }

    public AccountService(UserRepository users, SessionRepository sessions, RefreshTokenRepository refreshTokens,
                          ApplicationEventPublisher events) {
        this.events = events;
        this.refreshTokens = refreshTokens;
        this.users = users;
        this.sessions = sessions;
    }

    @Transactional
    public Tokens register(String email, String displayName, String password) {
        // BCrypt reads at most 72 bytes.
        if (password.getBytes(java.nio.charset.StandardCharsets.UTF_8).length > 72) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Password too long");
        }
        String normalized = normalize(email);
        if (users.findByEmail(normalized).isPresent()) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Email already registered");
        }
        var user = users.save(new UserAccount(normalized, displayName.trim(), Secrets.hashPassword(password)));
        return openSession(user.getId());
    }

    @Transactional
    public Tokens login(String email, String password) {
        var user = users.findByEmail(normalize(email))
                .filter(u -> Secrets.matches(password, u.getPasswordHash()))
                .orElseThrow(AccountService::unauthorized);
        if (Secrets.isLegacy(user.getPasswordHash())) {
            user.setPasswordHash(Secrets.hashPassword(password));
        }
        return openSession(user.getId());
    }

    /** Replaces a refresh token with a new pair. The old one stops working. */
    @Transactional
    public Tokens refresh(String refreshToken) {
        String hash = Secrets.hashToken(refreshToken);
        var stored = refreshTokens.findById(hash)
                .filter(t -> t.getExpiresAt().isAfter(Instant.now()))
                .orElseThrow(AccountService::unauthorized);
        if (refreshTokens.consume(hash) == 0) {
            throw unauthorized();
        }
        return openSession(stored.getUserId());
    }

    @Transactional
    public void logout(String authorization, String refreshToken) {
        if (refreshToken != null) {
            refreshTokens.consume(Secrets.hashToken(refreshToken));
        }
        if (authorization != null) {
            sessions.deleteById(Secrets.hashToken(token(authorization)));
        }
    }

    /**
     * Removes the account for good. The database deletes its sessions and points
     * with it, the reviews stay without an author.
     */
    @Transactional
    public void delete(UUID id) {
        events.publishEvent(new AccountDeleted(id));
        users.deleteById(id);
    }

    /** The user of the request. Answers 401 without a valid token. */
    public UUID requireUser(String authorization) {
        if (authorization == null) {
            throw unauthorized();
        }
        return sessions.findById(Secrets.hashToken(token(authorization)))
                .filter(s -> s.getExpiresAt().isAfter(Instant.now()))
                .map(Session::getUserId)
                .orElseThrow(AccountService::unauthorized);
    }

    public UserAccount get(UUID id) {
        return users.findById(id).orElseThrow(AccountService::unauthorized);
    }

    @Transactional
    public void setShowName(UUID id, boolean showName) {
        get(id).setShowName(showName);
    }

    public void lock(UUID id) {
        users.lock(id).orElseThrow(AccountService::unauthorized);
    }

    private Tokens openSession(UUID userId) {
        String access = Secrets.newToken();
        String refresh = Secrets.newToken();
        sessions.save(new Session(Secrets.hashToken(access), userId, Instant.now().plus(ACCESS_LIFETIME)));
        refreshTokens.save(new RefreshToken(
                Secrets.hashToken(refresh), userId, Instant.now().plus(REFRESH_LIFETIME)));
        return new Tokens(access, refresh);
    }

    private static String token(String authorization) {
        return authorization.startsWith("Bearer ") ? authorization.substring(7) : authorization;
    }

    private static String normalize(String email) {
        return email.trim().toLowerCase(Locale.ROOT);
    }

    private static ResponseStatusException unauthorized() {
        return new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Not signed in");
    }
}
