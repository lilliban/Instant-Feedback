package ch.instantfeedback.rewards;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.UUID;

/** One row of the points ledger. */
@Entity
@Table(name = "reward_transactions")
public class RewardTransaction {

    @Id
    private UUID id;
    @Column(name = "user_id")
    private UUID userId;
    @Column(name = "company_id")
    private UUID companyId;
    @Column(name = "feedback_id")
    private UUID feedbackId;
    private String type;
    private int points;
    @Column(name = "feedback_at")
    private Instant feedbackAt;

    protected RewardTransaction() {
    }

    static RewardTransaction credit(UUID userId, UUID companyId, UUID feedbackId, Instant feedbackAt, int points) {
        var row = new RewardTransaction();
        row.id = UUID.randomUUID();
        row.userId = userId;
        row.companyId = companyId;
        row.feedbackId = feedbackId;
        row.type = "CREDIT";
        row.points = points;
        row.feedbackAt = feedbackAt;
        return row;
    }

    public int getPoints() {
        return points;
    }
}
