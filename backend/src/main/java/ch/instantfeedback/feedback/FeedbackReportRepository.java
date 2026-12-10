package ch.instantfeedback.feedback;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface FeedbackReportRepository extends JpaRepository<FeedbackReport, UUID> {

    boolean existsByFeedbackIdAndReporterKey(UUID feedbackId, String reporterKey);

    long countByFeedbackId(UUID feedbackId);
}
