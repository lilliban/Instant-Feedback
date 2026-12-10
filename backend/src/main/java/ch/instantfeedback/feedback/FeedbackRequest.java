package ch.instantfeedback.feedback;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.util.List;
import java.util.UUID;

/**
 * Overall rating is mandatory (1 to 5). Comment and answers are optional.
 * The comment limit of 500 characters is a provisional value: not defined in the
 * requirements yet, to be confirmed by the team.
 */
public record FeedbackRequest(
        @NotNull @Min(1) @Max(5) Integer stars,
        @Size(max = FeedbackRequest.MAX_COMMENT_LENGTH) String comment,
        List<@NotNull @Valid AnswerRequest> answers,
        Boolean showName,
        Boolean viaVoice) {

    /** Anonymous feedback. */
    public FeedbackRequest(Integer stars, String comment, java.util.List<AnswerRequest> answers) {
        this(stars, comment, answers, null, null);
    }


    public record AnswerRequest(@NotNull UUID questionId, @NotNull @Min(1) @Max(5) Integer stars) {
    }

    public static final int MAX_COMMENT_LENGTH = 500;
}
