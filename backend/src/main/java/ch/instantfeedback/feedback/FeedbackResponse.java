package ch.instantfeedback.feedback;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

/**
 * Public view of a feedback entry. It never exposes the idempotency key.
 * Points and claim token are filled only in the answer to the sender.
 */
public record FeedbackResponse(UUID id, UUID companyId, short stars, String comment, Instant createdAt,
                               List<Answer> answers, String authorName, ReviewStatus status,
                               int points, String claimToken, boolean viaVoice) {

    static FeedbackResponse from(Feedback feedback) {
        return from(feedback, 0, null);
    }

    static FeedbackResponse from(Feedback feedback, int points, String claimToken) {
        return new FeedbackResponse(
                feedback.getId(),
                feedback.getCompanyId(),
                feedback.getStars(),
                feedback.getComment(),
                feedback.getCreatedAt(),
                List.copyOf(feedback.getAnswers()), feedback.getAuthorName(),
                feedback.getReviewStatus(), points, claimToken, feedback.isViaVoice());
    }
}
