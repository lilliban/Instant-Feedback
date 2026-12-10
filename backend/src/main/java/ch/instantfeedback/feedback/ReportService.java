package ch.instantfeedback.feedback;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.UUID;

/** Any user can report a public feedback. Enough reports hide it until the moderation decides. */
@Service
public class ReportService {

    /** Number of different reporters that puts a feedback under review. */
    static final int REPORT_LIMIT = 3;

    private final FeedbackRepository feedbacks;
    private final FeedbackReportRepository reports;

    public ReportService(FeedbackRepository feedbacks, FeedbackReportRepository reports) {
        this.feedbacks = feedbacks;
        this.reports = reports;
    }

    /**
     * The same reporter reporting the same feedback again changes nothing.
     * A guest is told apart by the device id, which is stored only as a hash.
     */
    @Transactional
    public void report(UUID feedbackId, UUID userId, String deviceId, ReportReason reason) {
        Feedback feedback = feedbacks.findById(feedbackId)
                .filter(f -> f.getReviewStatus() == ReviewStatus.APPROVED)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Feedback not found"));
        if (userId != null && userId.equals(feedback.getUserId())) {
            throw new ResponseStatusException(HttpStatus.UNPROCESSABLE_ENTITY, "You cannot report your own feedback");
        }
        String key = reporterKey(userId, deviceId);
        if (reports.existsByFeedbackIdAndReporterKey(feedbackId, key)) {
            return;
        }
        reports.save(new FeedbackReport(feedbackId, key, reason));
        if (reports.countByFeedbackId(feedbackId) >= REPORT_LIMIT) {
            feedback.review(ReviewStatus.UNDER_REVIEW);
        }
    }

    private static String reporterKey(UUID userId, String deviceId) {
        if (userId != null) {
            return "user:" + userId;
        }
        if (deviceId == null || deviceId.isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "X-Device-Id header is required");
        }
        return "device:" + FeedbackService.hash(deviceId).substring(0, 40);
    }
}
