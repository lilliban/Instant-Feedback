package ch.instantfeedback.rewards;

import ch.instantfeedback.account.AccountService;
import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Fictional points: no money value, they cannot be redeemed. */
@Service
public class RewardLedger {

    public static final int REGISTERED_POINTS = 10;
    public static final int GUEST_POINTS = 5;

    private final RewardTransactionRepository transactions;
    private final AccountService accounts;
    private final Duration cooldown;

    public RewardLedger(RewardTransactionRepository transactions, AccountService accounts,
                        @Value("${rewards.cooldown-hours:24}") long cooldownHours) {
        this.transactions = transactions;
        this.accounts = accounts;
        this.cooldown = Duration.ofHours(cooldownHours);
    }

    /** At most one credit per company within the configured time. */
    @Transactional
    public void credit(UUID userId, UUID companyId, UUID feedbackId, Instant feedbackAt, int points) {
        // Serialises simultaneous credits of one user.
        accounts.lock(userId);
        // Between is inclusive: the margin keeps exactly one cooldown apart allowed.
        if (transactions.existsByUserIdAndCompanyIdAndFeedbackAtBetween(userId, companyId,
                feedbackAt.minus(cooldown).plusMillis(1), feedbackAt.plus(cooldown).minusMillis(1))) {
            return;
        }
        transactions.save(RewardTransaction.credit(userId, companyId, feedbackId, feedbackAt, points));
    }

    @Transactional(readOnly = true)
    public int pointsFor(UUID feedbackId) {
        return transactions.findByFeedbackId(feedbackId).map(RewardTransaction::getPoints).orElse(0);
    }

    @Transactional(readOnly = true)
    public int balance(UUID userId) {
        return transactions.findByUserId(userId).stream().mapToInt(RewardTransaction::getPoints).sum();
    }
}
