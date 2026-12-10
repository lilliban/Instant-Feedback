package ch.instantfeedback.rewards;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;

public interface RewardTransactionRepository extends JpaRepository<RewardTransaction, UUID> {

    List<RewardTransaction> findByUserId(UUID userId);

    Optional<RewardTransaction> findByFeedbackId(UUID feedbackId);

    boolean existsByUserIdAndCompanyIdAndFeedbackAtBetween(UUID userId, UUID companyId, Instant from, Instant to);
}
