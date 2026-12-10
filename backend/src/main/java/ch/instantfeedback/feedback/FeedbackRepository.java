package ch.instantfeedback.feedback;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface FeedbackRepository extends JpaRepository<Feedback, UUID> {

    @Query("""
            select new ch.instantfeedback.feedback.RatingSummary(f.companyId, avg(f.stars), count(f))
            from Feedback f
            where f.reviewStatus = ch.instantfeedback.feedback.ReviewStatus.APPROVED
            group by f.companyId
            """)
    List<RatingSummary> summarize();

    /** Holds until the transaction ends, so two requests cannot pass the check together. */
    @Query(value = "select 1 from pg_advisory_xact_lock(hashtext(:key))", nativeQuery = true)
    Integer lock(String key);

    /** True if this account or this phone has a feedback that counts since then. */
    @Query("""
            select count(f) > 0 from Feedback f
            where f.companyId = :companyId and f.createdAt > :since
              and f.reviewStatus <> ch.instantfeedback.feedback.ReviewStatus.REJECTED
              and (f.userId = :userId or f.deviceHash = :deviceHash)
            """)
    boolean sentSince(UUID companyId, UUID userId, String deviceHash, Instant since);

    Optional<Feedback> findByIdempotencyKey(String idempotencyKey);

    List<Feedback> findByCompanyIdAndReviewStatusOrderByCreatedAtDesc(UUID companyId, ReviewStatus status);

    boolean existsByCompanyIdAndCommentIgnoreCaseAndReviewStatus(UUID companyId, String comment,
                                                                 ReviewStatus status);

    Optional<Feedback> findByClaimTokenHash(String claimTokenHash);

    int countByUserId(UUID userId);

    /** Takes the account and the name off all reviews of a user. */
    @Modifying
    @Query("update Feedback f set f.userId = null, f.authorName = null where f.userId = :userId")
    void anonymize(UUID userId);

    List<Feedback> findByUserIdOrderByCreatedAtDesc(UUID userId);
}
