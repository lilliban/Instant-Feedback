package ch.instantfeedback.rewards;

import ch.instantfeedback.account.AccountService;
import ch.instantfeedback.feedback.FeedbackService;
import java.time.Instant;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** What a signed-in user sees about their account. */
@Service
public class RewardService {

    public record Overview(String displayName, String email, int points, int feedbacks,
                           Instant memberSince, boolean showName) {
    }

    private final AccountService accounts;
    private final FeedbackService feedback;
    private final RewardLedger ledger;

    public RewardService(AccountService accounts, FeedbackService feedback, RewardLedger ledger) {
        this.accounts = accounts;
        this.feedback = feedback;
        this.ledger = ledger;
    }

    @Transactional(readOnly = true)
    public Overview overview(UUID userId) {
        var user = accounts.get(userId);
        return new Overview(user.getDisplayName(), user.getEmail(), ledger.balance(userId),
                feedback.countByUser(userId), user.getCreatedAt(), user.isShowName());
    }
}
