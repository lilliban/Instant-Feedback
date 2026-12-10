package ch.instantfeedback.feedback;

import jakarta.persistence.CollectionTable;
import jakarta.persistence.Column;
import jakarta.persistence.ElementCollection;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.Table;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Entity
@Table(name = "feedback")
public class Feedback {

    @Id
    private UUID id;

    @Column(name = "company_id", nullable = false)
    private UUID companyId;

    @Column(nullable = false)
    private short stars;

    @Column(length = 500)
    private String comment;

    @Column(name = "idempotency_key", nullable = false, unique = true, length = 100)
    private String idempotencyKey;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    @Column(name = "user_id")
    private UUID userId;

    @Column(name = "author_name", length = 100)
    private String authorName;

    @Enumerated(EnumType.STRING)
    @Column(name = "review_status", nullable = false, length = 20)
    private ReviewStatus reviewStatus = ReviewStatus.PENDING;

    @Column(name = "claim_token_hash", length = 64)
    private String claimTokenHash;

    @Column(name = "device_hash", length = 64)
    private String deviceHash;

    @Column(name = "via_voice", nullable = false)
    private boolean viaVoice;

    @ElementCollection
    @CollectionTable(name = "feedback_answers", joinColumns = @JoinColumn(name = "feedback_id"))
    private List<Answer> answers = new ArrayList<>();

    protected Feedback() {
        // required by JPA
    }

    public Feedback(UUID id, UUID companyId, short stars, String comment,
                    String idempotencyKey, Instant createdAt, List<Answer> answers) {
        this.answers.addAll(answers);
        this.id = id;
        this.companyId = companyId;
        this.stars = stars;
        this.comment = comment;
        this.idempotencyKey = idempotencyKey;
        this.createdAt = createdAt;
    }

    /** Links the feedback to an account, only to count reward points. */
    void assignTo(UUID userId, String authorName) {
        this.userId = userId;
        this.authorName = authorName;
    }

    /** Shows the name of the author, or hides it with null. */
    void showAuthor(String name) {
        this.authorName = name;
    }

    void sentFrom(String deviceHash) {
        this.deviceHash = deviceHash;
    }

    String getDeviceHash() {
        return deviceHash;
    }

    /** Only a spoken comment counts, a feedback without text has no voice. */
    void spoken(boolean spoken) {
        this.viaVoice = spoken && comment != null;
    }

    public boolean isViaVoice() {
        return viaVoice;
    }

    void review(ReviewStatus status) {
        this.reviewStatus = status;
    }

    void offerClaim(String tokenHash) {
        this.claimTokenHash = tokenHash;
    }

    /** A claimed feedback belongs to the account and stays anonymous. */
    void claim(UUID userId) {
        this.userId = userId;
        this.claimTokenHash = null;
    }

    public ReviewStatus getReviewStatus() {
        return reviewStatus;
    }

    public String getClaimTokenHash() {
        return claimTokenHash;
    }

    public UUID getUserId() {
        return userId;
    }

    public String getAuthorName() {
        return authorName;
    }

    public List<Answer> getAnswers() {
        return answers;
    }

    public UUID getId() {
        return id;
    }

    public UUID getCompanyId() {
        return companyId;
    }

    public short getStars() {
        return stars;
    }

    public String getComment() {
        return comment;
    }

    public String getIdempotencyKey() {
        return idempotencyKey;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }
}
