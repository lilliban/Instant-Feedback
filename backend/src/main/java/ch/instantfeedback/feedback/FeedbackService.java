package ch.instantfeedback.feedback;

import ch.instantfeedback.account.AccountDeleted;
import ch.instantfeedback.companies.CatalogService;
import ch.instantfeedback.companies.CompanyResponse;
import ch.instantfeedback.companies.CompanyService;
import ch.instantfeedback.companies.QuestionResponse;
import org.springframework.context.event.EventListener;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.Duration;
import java.time.Instant;
import java.util.HashSet;
import java.util.List;
import java.util.UUID;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.HexFormat;
import ch.instantfeedback.rewards.RewardLedger;
import java.util.stream.Collectors;

@Service
public class FeedbackService {

    /** One feedback per person and company within this time. */
    static final Duration WAIT = Duration.ofHours(24);

    private final FeedbackRepository repository;
    private final CompanyService companies;
    private final CatalogService catalog;
    private final RewardLedger ledger;

    public FeedbackService(FeedbackRepository repository, CompanyService companies,
                           CatalogService catalog, RewardLedger ledger) {
        this.ledger = ledger;
        this.catalog = catalog;
        this.repository = repository;
        this.companies = companies;
    }

    /**
     * Stores anonymous feedback. The same Idempotency-Key always returns the same
     * feedback, so a repeated request creates no duplicate.
     */
    @Transactional
    public FeedbackResponse submit(UUID companyId, String idempotencyKey, FeedbackRequest request) {
        return submit(companyId, idempotencyKey, request, null, null);
    }

    /** With a user id the feedback earns points; it stays anonymous to the public. */
    @Transactional
    public FeedbackResponse submit(UUID companyId, String idempotencyKey, FeedbackRequest request,
                                   UUID userId, String authorName) {
        return submit(companyId, idempotencyKey, request, userId, authorName, null);
    }

    /**
     * Rejects a second feedback of the same account or phone for the same company
     * within 24 hours. A rejected comment does not count, so it can be corrected.
     */
    @Transactional
    public FeedbackResponse submit(UUID companyId, String idempotencyKey, FeedbackRequest request,
                                   UUID userId, String authorName, String deviceId) {
        // Throws 404 if the company does not exist.
        var company = companies.get(companyId);

        var existing = repository.findByIdempotencyKey(idempotencyKey);
        if (existing.isPresent()) {
            if (!existing.get().getCompanyId().equals(companyId)) {
                throw new ResponseStatusException(HttpStatus.CONFLICT,
                        "Idempotency-Key already used for another company");
            }
            return answerToSender(existing.get());
        }

        // After the idempotency check: a repeated request is not a second feedback.
        String deviceHash = deviceId == null ? null : hash("device:" + companyId + ":" + deviceId);
        if (userId != null || deviceHash != null) {
            repository.lock(companyId.toString());
            if (repository.sentSince(companyId, userId, deviceHash, Instant.now().minus(WAIT))) {
                throw new ResponseStatusException(HttpStatus.CONFLICT,
                        "Only one feedback per company within 24 hours");
            }
        }

        Feedback feedback = new Feedback(
                UUID.randomUUID(),
                companyId,
                request.stars().shortValue(),
                normalizeComment(request.comment()),
                idempotencyKey,
                Instant.now(),
                toAnswers(company, request.answers()));
        feedback.assignTo(userId, authorName);
        feedback.sentFrom(deviceHash);
        feedback.spoken(Boolean.TRUE.equals(request.viaVoice()));
        feedback.review(check(companyId, feedback.getComment()));
        if (userId == null) {
            feedback.offerClaim(hash(claimToken(feedback)));
        }
        var saved = repository.save(feedback);
        if (userId != null && saved.getReviewStatus() == ReviewStatus.APPROVED) {
            ledger.credit(userId, companyId, saved.getId(), saved.getCreatedAt(), RewardLedger.REGISTERED_POINTS);
        }
        return answerToSender(saved);
    }

    /**
     * Links feedback sent as a guest to the account and gives the guest points
     * afterwards. Unknown or already used tokens are ignored.
     */
    @Transactional
    public void claim(UUID userId, List<String> tokens) {
        for (String token : tokens) {
            repository.findByClaimTokenHash(hash(token)).ifPresent(feedback -> {
                feedback.claim(userId);
                if (feedback.getReviewStatus() == ReviewStatus.APPROVED) {
                    ledger.credit(userId, feedback.getCompanyId(), feedback.getId(), feedback.getCreatedAt(),
                            RewardLedger.GUEST_POINTS);
                }
            });
        }
    }

    /** A feedback without a comment is always approved. */
    private ReviewStatus check(UUID companyId, String comment) {
        boolean approved = comment == null || CommentCheck.looksLikeText(comment)
                && !repository.existsByCompanyIdAndCommentIgnoreCaseAndReviewStatus(
                        companyId, comment, ReviewStatus.APPROVED);
        return approved ? ReviewStatus.APPROVED : ReviewStatus.REJECTED;
    }

    /** The same request gets the same points and token again. */
    private FeedbackResponse answerToSender(Feedback feedback) {
        boolean approved = feedback.getReviewStatus() == ReviewStatus.APPROVED;
        if (feedback.getUserId() != null) {
            return FeedbackResponse.from(feedback, ledger.pointsFor(feedback.getId()), null);
        }
        if (feedback.getClaimTokenHash() == null) {
            return FeedbackResponse.from(feedback);
        }
        return FeedbackResponse.from(feedback, approved ? RewardLedger.GUEST_POINTS : 0, claimToken(feedback));
    }

    /** Derived from the secret request key, so a retry can return it again. */
    private static String claimToken(Feedback feedback) {
        return hash("claim:" + feedback.getId() + ":" + feedback.getIdempotencyKey());
    }

    static String hash(String value) {
        try {
            return HexFormat.of().formatHex(
                    MessageDigest.getInstance("SHA-256").digest(value.getBytes(StandardCharsets.UTF_8)));
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }

    @Transactional(readOnly = true)
    public List<FeedbackResponse> listForCompany(UUID companyId) {
        companies.get(companyId);
        return approved(companyId).stream()
                .map(FeedbackResponse::from)
                .toList();
    }

    private List<Feedback> approved(UUID companyId) {
        return repository.findByCompanyIdAndReviewStatusOrderByCreatedAtDesc(companyId, ReviewStatus.APPROVED);
    }

    /** Average and number of ratings of every company that has at least one. */
    public List<RatingSummary> ratings() {
        return repository.summarize();
    }

    /** All star answers given to one question about one company. */
    public List<Short> answerStars(UUID companyId, UUID questionId) {
        return approved(companyId).stream()
                .flatMap(f -> f.getAnswers().stream())
                .filter(a -> a.questionId().equals(questionId))
                .map(Answer::stars)
                .toList();
    }

    /** All feedback of an account, newest first, whatever its status. */
    @Transactional(readOnly = true)
    public List<MyFeedback> mine(UUID userId) {
        return repository.findByUserIdOrderByCreatedAtDesc(userId).stream()
                .map(f -> MyFeedback.from(f, companies.get(f.getCompanyId()).name(), ledger.pointsFor(f.getId())))
                .toList();
    }

    /**
     * Shows or hides the name on one feedback, also after it was sent.
     * Someone else's feedback looks like a missing one.
     */
    @Transactional
    public MyFeedback setNameVisible(UUID userId, UUID feedbackId, boolean show, String displayName) {
        Feedback feedback = repository.findById(feedbackId)
                .filter(f -> userId.equals(f.getUserId()))
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Feedback not found"));
        feedback.showAuthor(show ? displayName : null);
        return MyFeedback.from(feedback, companies.get(feedback.getCompanyId()).name(),
                ledger.pointsFor(feedback.getId()));
    }

    /** Number of feedback entries of an account. */
    /** Runs inside the transaction that deletes the account. */
    @EventListener
    public void forget(AccountDeleted event) {
        repository.anonymize(event.userId());
    }

    public int countByUser(UUID userId) {
        return repository.countByUserId(userId);
    }

    /** Each answer must point to an active question, at most once. */
    private List<Answer> toAnswers(CompanyResponse company,
                                   List<FeedbackRequest.AnswerRequest> requested) {
        if (requested == null || requested.isEmpty()) {
            return List.of();
        }
        var open = catalog.questionsFor(company.category()).stream()
                .map(QuestionResponse::id)
                .collect(Collectors.toCollection(HashSet::new));
        return requested.stream().map(a -> {
            if (!open.remove(a.questionId())) {
                throw new ResponseStatusException(HttpStatus.UNPROCESSABLE_ENTITY,
                        "Unknown or repeated question: " + a.questionId());
            }
            return new Answer(a.questionId(), a.stars().shortValue());
        }).toList();
    }

    /** Blank comments are stored as null, so "no comment" has one representation. */
    private static String normalizeComment(String comment) {
        if (comment == null || comment.isBlank()) {
            return null;
        }
        return comment.trim();
    }
}
