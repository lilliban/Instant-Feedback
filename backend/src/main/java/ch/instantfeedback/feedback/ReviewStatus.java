package ch.instantfeedback.feedback;

public enum ReviewStatus {
    PENDING, APPROVED, REJECTED,
    /** Reported by several users. Hidden from the public until the moderation decides. */
    UNDER_REVIEW
}
