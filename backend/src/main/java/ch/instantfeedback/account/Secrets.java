package ch.instantfeedback.account;

import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;
import java.util.HexFormat;

/** Password hashing (BCrypt) and random tokens. */
final class Secrets {

    private static final SecureRandom RANDOM = new SecureRandom();
    private static final int ITERATIONS = 210_000;

    private Secrets() {
    }

    private static final BCryptPasswordEncoder BCRYPT = new BCryptPasswordEncoder();

    static String hashPassword(String password) {
        return BCRYPT.encode(password);
    }

    static boolean matches(String password, String stored) {
        if (!isLegacy(stored)) {
            return BCRYPT.matches(password, stored);
        }
        String[] parts = stored.split(":");
        return MessageDigest.isEqual(Base64.getDecoder().decode(parts[1]),
                pbkdf2(password, Base64.getDecoder().decode(parts[0])));
    }

    /** Hashes made before BCrypt have the form salt:hash (PBKDF2). */
    static boolean isLegacy(String stored) {
        return !stored.startsWith("$2");
    }

    static String newToken() {
        return HexFormat.of().formatHex(random(32));
    }

    static String hashToken(String token) {
        try {
            return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256")
                    .digest(token.getBytes(StandardCharsets.UTF_8)));
        } catch (GeneralSecurityException e) {
            throw new IllegalStateException(e);
        }
    }

    private static byte[] pbkdf2(String password, byte[] salt) {
        try {
            var spec = new PBEKeySpec(password.toCharArray(), salt, ITERATIONS, 256);
            return SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).getEncoded();
        } catch (GeneralSecurityException e) {
            throw new IllegalStateException(e);
        }
    }

    private static byte[] random(int length) {
        byte[] bytes = new byte[length];
        RANDOM.nextBytes(bytes);
        return bytes;
    }
}
