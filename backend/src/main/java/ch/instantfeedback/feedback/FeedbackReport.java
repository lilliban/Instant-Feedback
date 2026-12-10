package ch.instantfeedback.feedback;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "feedback_reports")
public class FeedbackReport {

    @Id
    private UUID id;

    @Column(name = "feedback_id", nullable = false)
    private UUID feedbackId;

    @Column(name = "reporter_key", nullable = false, length = 80)
    private String reporterKey;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private ReportReason reason;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    protected FeedbackReport() {
        // required by JPA
    }

    public FeedbackReport(UUID feedbackId, String reporterKey, ReportReason reason) {
        this.id = UUID.randomUUID();
        this.feedbackId = feedbackId;
        this.reporterKey = reporterKey;
        this.reason = reason;
        this.createdAt = Instant.now();
    }
}
