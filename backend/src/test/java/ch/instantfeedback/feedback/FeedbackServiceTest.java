package ch.instantfeedback.feedback;

import ch.instantfeedback.companies.CatalogService;
import ch.instantfeedback.companies.CompanyNotFoundException;
import ch.instantfeedback.companies.CompanyService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class FeedbackServiceTest {

    @Mock
    private FeedbackRepository repository;

    @Mock
    private CompanyService companies;

    @Mock
    private CatalogService catalog;

    @Mock
    private ch.instantfeedback.rewards.RewardLedger ledger;

    private FeedbackService service;

    @org.junit.jupiter.api.BeforeEach
    void setUp() {
        service = new FeedbackService(repository, companies, catalog, ledger);
    }

    @Test
    void storesNewFeedbackAndTrimsBlankComment() {
        UUID companyId = UUID.randomUUID();
        when(repository.findByIdempotencyKey("key-1")).thenReturn(Optional.empty());
        when(repository.save(any(Feedback.class))).thenAnswer(inv -> inv.getArgument(0));

        FeedbackResponse result = service.submit(companyId, "key-1", new FeedbackRequest(4, "   ", null));

        assertThat(result.companyId()).isEqualTo(companyId);
        assertThat(result.stars()).isEqualTo((short) 4);
        assertThat(result.comment()).isNull();
    }

    @Test
    void sameIdempotencyKeyReturnsExistingFeedbackWithoutSavingAgain() {
        UUID companyId = UUID.randomUUID();
        Feedback existing = new Feedback(UUID.randomUUID(), companyId, (short) 5,
                "Great", "key-2", Instant.now(), java.util.List.of());
        when(repository.findByIdempotencyKey("key-2")).thenReturn(Optional.of(existing));

        FeedbackResponse result = service.submit(companyId, "key-2", new FeedbackRequest(5, "Great", null));

        assertThat(result.id()).isEqualTo(existing.getId());
        verify(repository, never()).save(any(Feedback.class));
    }

    @Test
    void reusingIdempotencyKeyForAnotherCompanyIsRejected() {
        UUID otherCompany = UUID.randomUUID();
        Feedback existing = new Feedback(UUID.randomUUID(), otherCompany, (short) 3,
                null, "key-3", Instant.now(), java.util.List.of());
        when(repository.findByIdempotencyKey("key-3")).thenReturn(Optional.of(existing));

        assertThatThrownBy(() -> service.submit(UUID.randomUUID(), "key-3", new FeedbackRequest(3, null, null)))
                .isInstanceOf(ResponseStatusException.class)
                .extracting(e -> ((ResponseStatusException) e).getStatusCode())
                .isEqualTo(HttpStatus.CONFLICT);
    }

    @Test
    void unknownCompanyIsNotFoundAndNothingIsSaved() {
        UUID companyId = UUID.randomUUID();
        when(companies.get(companyId)).thenThrow(new CompanyNotFoundException(companyId));

        assertThatThrownBy(() -> service.submit(companyId, "key-4", new FeedbackRequest(2, null, null)))
                .isInstanceOf(CompanyNotFoundException.class);
        verify(repository, never()).save(any(Feedback.class));
    }

    @Test
    void answerToUnknownQuestionIsRejected() {
        when(repository.findByIdempotencyKey("key-5")).thenReturn(Optional.empty());
        UUID companyId = UUID.randomUUID();
        when(companies.get(companyId)).thenReturn(new ch.instantfeedback.companies.CompanyResponse(
                companyId, "Muster", "SHOP", null, null, null, null, null, null));
        when(catalog.questionsFor("SHOP")).thenReturn(java.util.List.of());
        var request = new FeedbackRequest(4, null,
                java.util.List.of(new FeedbackRequest.AnswerRequest(UUID.randomUUID(), 5)));

        assertThatThrownBy(() -> service.submit(companyId, "key-5", request))
                .isInstanceOf(ResponseStatusException.class);
        verify(repository, never()).save(any(Feedback.class));
    }

    @Test
    void guestFeedbackWithoutCommentIsApprovedAndCanBeClaimed() {
        when(repository.save(any(Feedback.class))).thenAnswer(inv -> inv.getArgument(0));

        FeedbackResponse result = service.submit(UUID.randomUUID(), "key-6", new FeedbackRequest(5, null, null));

        assertThat(result.status()).isEqualTo(ReviewStatus.APPROVED);
        assertThat(result.points()).isEqualTo(5);
        assertThat(result.claimToken()).isNotBlank();
        org.mockito.Mockito.verifyNoInteractions(ledger);
    }

    @Test
    void randomCommentIsRejectedAndEarnsNothing() {
        when(repository.save(any(Feedback.class))).thenAnswer(inv -> inv.getArgument(0));

        for (String comment : new String[] {"sdfghjkl", "aaaaaaaa", "12345"}) {
            FeedbackResponse result = service.submit(UUID.randomUUID(), comment,
                    new FeedbackRequest(5, comment, null), UUID.randomUUID(), null);

            assertThat(result.status()).isEqualTo(ReviewStatus.REJECTED);
        }
        verify(ledger, never()).credit(any(), any(), any(), any(), org.mockito.ArgumentMatchers.anyInt());
    }

    @Test
    void repeatedCommentForTheSameCompanyIsRejected() {
        UUID companyId = UUID.randomUUID();
        when(repository.save(any(Feedback.class))).thenAnswer(inv -> inv.getArgument(0));
        when(repository.existsByCompanyIdAndCommentIgnoreCaseAndReviewStatus(
                companyId, "Very friendly", ReviewStatus.APPROVED)).thenReturn(true);

        FeedbackResponse result = service.submit(companyId, "key-7", new FeedbackRequest(5, "Very friendly", null));

        assertThat(result.status()).isEqualTo(ReviewStatus.REJECTED);
    }

    @Test
    void nameCanBeShownAndHiddenAfterSending() {
        UUID userId = UUID.randomUUID();
        UUID companyId = UUID.randomUUID();
        Feedback own = new Feedback(UUID.randomUUID(), companyId, (short) 4, null, "key-9",
                Instant.now(), java.util.List.of());
        own.assignTo(userId, null);
        when(repository.findById(own.getId())).thenReturn(Optional.of(own));
        when(companies.get(companyId)).thenReturn(new ch.instantfeedback.companies.CompanyResponse(
                companyId, "Muster", "SHOP", null, null, null, null, null, null));

        assertThat(service.setNameVisible(userId, own.getId(), true, "Anna").showName()).isTrue();
        assertThat(own.getAuthorName()).isEqualTo("Anna");
        assertThat(service.setNameVisible(userId, own.getId(), false, "Anna").showName()).isFalse();
        assertThat(own.getAuthorName()).isNull();
    }

    @Test
    void someoneElsesFeedbackCannotBeChanged() {
        Feedback other = new Feedback(UUID.randomUUID(), UUID.randomUUID(), (short) 4, null, "key-10",
                Instant.now(), java.util.List.of());
        other.assignTo(UUID.randomUUID(), null);
        when(repository.findById(other.getId())).thenReturn(Optional.of(other));

        assertThatThrownBy(() -> service.setNameVisible(UUID.randomUUID(), other.getId(), true, "Eve"))
                .isInstanceOf(ResponseStatusException.class)
                .extracting(e -> ((ResponseStatusException) e).getStatusCode())
                .isEqualTo(HttpStatus.NOT_FOUND);
    }

    @Test
    void secondFeedbackWithin24HoursIsRejected() {
        UUID companyId = UUID.randomUUID();
        when(repository.sentSince(org.mockito.ArgumentMatchers.eq(companyId),
                org.mockito.ArgumentMatchers.isNull(), any(), any())).thenReturn(true);

        assertThatThrownBy(() -> service.submit(companyId, "key-11", new FeedbackRequest(4, null, null),
                null, null, "device-1"))
                .isInstanceOf(ResponseStatusException.class)
                .extracting(e -> ((ResponseStatusException) e).getStatusCode())
                .isEqualTo(HttpStatus.CONFLICT);
        verify(repository, never()).save(any(Feedback.class));
    }

    @Test
    void approvedFeedbackOfRegisteredUserIsCredited() {
        UUID companyId = UUID.randomUUID();
        UUID userId = UUID.randomUUID();
        when(repository.save(any(Feedback.class))).thenAnswer(inv -> inv.getArgument(0));

        FeedbackResponse result = service.submit(companyId, "key-8",
                new FeedbackRequest(4, "Quick and friendly", null), userId, null);

        assertThat(result.claimToken()).isNull();
        verify(ledger).credit(org.mockito.ArgumentMatchers.eq(userId), org.mockito.ArgumentMatchers.eq(companyId),
                org.mockito.ArgumentMatchers.eq(result.id()), any(), org.mockito.ArgumentMatchers.eq(10));
    }
}
