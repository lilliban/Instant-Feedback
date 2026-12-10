package ch.instantfeedback.feedback;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class ReportServiceTest {

    @Mock
    private FeedbackRepository feedbacks;

    @Mock
    private FeedbackReportRepository reports;

    private ReportService service;
    private Feedback feedback;

    @BeforeEach
    void setUp() {
        service = new ReportService(feedbacks, reports);
        feedback = new Feedback(UUID.randomUUID(), UUID.randomUUID(), (short) 1, "Rude staff",
                "key", Instant.now(), List.of());
        feedback.review(ReviewStatus.APPROVED);
    }

    @Test
    void thirdDifferentReporterPutsFeedbackUnderReview() {
        when(feedbacks.findById(feedback.getId())).thenReturn(Optional.of(feedback));
        when(reports.existsByFeedbackIdAndReporterKey(any(), any())).thenReturn(false);
        when(reports.countByFeedbackId(feedback.getId())).thenReturn(2L, 3L);

        service.report(feedback.getId(), UUID.randomUUID(), null, ReportReason.SPAM);
        assertThat(feedback.getReviewStatus()).isEqualTo(ReviewStatus.APPROVED);

        service.report(feedback.getId(), UUID.randomUUID(), null, ReportReason.SPAM);
        assertThat(feedback.getReviewStatus()).isEqualTo(ReviewStatus.UNDER_REVIEW);
    }

    @Test
    void sameReporterTwiceIsCountedOnce() {
        when(feedbacks.findById(feedback.getId())).thenReturn(Optional.of(feedback));
        when(reports.existsByFeedbackIdAndReporterKey(any(), any())).thenReturn(true);

        service.report(feedback.getId(), null, "device-1", ReportReason.OTHER);

        verify(reports, never()).save(any());
    }

    @Test
    void guestWithoutDeviceIdIsRejected() {
        when(feedbacks.findById(feedback.getId())).thenReturn(Optional.of(feedback));

        assertThatThrownBy(() -> service.report(feedback.getId(), null, " ", ReportReason.OTHER))
                .isInstanceOf(ResponseStatusException.class)
                .extracting(e -> ((ResponseStatusException) e).getStatusCode())
                .isEqualTo(HttpStatus.BAD_REQUEST);
    }

    @Test
    void ownFeedbackCannotBeReported() {
        UUID author = UUID.randomUUID();
        feedback.assignTo(author, null);
        when(feedbacks.findById(feedback.getId())).thenReturn(Optional.of(feedback));

        assertThatThrownBy(() -> service.report(feedback.getId(), author, null, ReportReason.SPAM))
                .isInstanceOf(ResponseStatusException.class)
                .extracting(e -> ((ResponseStatusException) e).getStatusCode())
                .isEqualTo(HttpStatus.UNPROCESSABLE_ENTITY);
    }

    @Test
    void feedbackThatIsNotPublicLooksMissing() {
        feedback.review(ReviewStatus.REJECTED);
        when(feedbacks.findById(feedback.getId())).thenReturn(Optional.of(feedback));

        assertThatThrownBy(() -> service.report(feedback.getId(), UUID.randomUUID(), null, ReportReason.SPAM))
                .isInstanceOf(ResponseStatusException.class)
                .extracting(e -> ((ResponseStatusException) e).getStatusCode())
                .isEqualTo(HttpStatus.NOT_FOUND);
    }
}
