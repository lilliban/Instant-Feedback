package ch.instantfeedback.feedback;

import java.time.Instant;
import java.util.UUID;

/** A feedback as its own author sees it, whatever its status. */
public record MyFeedback(UUID id, UUID companyId, String companyName, short stars, String comment,
                         Instant createdAt, ReviewStatus status, boolean showName, int points) {

    static MyFeedback from(Feedback feedback, String companyName, int points) {
        return new MyFeedback(feedback.getId(), feedback.getCompanyId(), companyName, feedback.getStars(),
                feedback.getComment(), feedback.getCreatedAt(), feedback.getReviewStatus(),
                feedback.getAuthorName() != null, points);
    }
}
