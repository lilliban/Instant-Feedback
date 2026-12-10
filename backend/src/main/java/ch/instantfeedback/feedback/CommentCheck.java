package ch.instantfeedback.feedback;

import java.util.Locale;
import java.util.regex.Pattern;

/**
 * Prototype check that a comment is not random text. It only catches obvious
 * cases; a better algorithm is future development.
 */
final class CommentCheck {

    private static final Pattern VOWEL = Pattern.compile("[aeiouyàâäéèêëìîïòôöùûü]");
    private static final Pattern SAME_CHARACTER_RUN = Pattern.compile("(\\p{L})\\1{4,}");

    private CommentCheck() {
    }

    static boolean looksLikeText(String comment) {
        String lower = comment.toLowerCase(Locale.ROOT);
        return VOWEL.matcher(lower).find() && !SAME_CHARACTER_RUN.matcher(lower).find();
    }
}
