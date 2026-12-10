package ch.instantfeedback.feedback;

import jakarta.persistence.Column;
import jakarta.persistence.Embeddable;

import java.util.UUID;

/** Stars given to one standard question. */
@Embeddable
public record Answer(
        @Column(name = "question_id", nullable = false) UUID questionId,
        @Column(nullable = false) short stars) {
}
