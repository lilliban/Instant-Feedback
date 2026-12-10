package ch.instantfeedback.account;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.inOrder;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.web.server.ResponseStatusException;

class AccountServiceTest {

    private final UserRepository users = mock(UserRepository.class);
    private final SessionRepository sessions = mock(SessionRepository.class);
    private final RefreshTokenRepository refreshTokens = mock(RefreshTokenRepository.class);
    private final ApplicationEventPublisher events = mock(ApplicationEventPublisher.class);
    private final AccountService service = new AccountService(users, sessions, refreshTokens, events);

    @Test
    void passwordsAreStoredWithBcrypt() {
        String stored = Secrets.hashPassword("local-test-1");

        assertThat(stored).startsWith("$2");
        assertThat(Secrets.matches("local-test-1", stored)).isTrue();
        assertThat(Secrets.matches("local-test-2", stored)).isFalse();
    }

    @Test
    void refreshTokenGivesANewPairOnlyOnce() {
        String hash = Secrets.hashToken("old");
        when(refreshTokens.findById(hash)).thenReturn(Optional.of(
                new RefreshToken(hash, UUID.randomUUID(), Instant.now().plusSeconds(60))));
        when(refreshTokens.consume(hash)).thenReturn(1, 0);

        assertThat(service.refresh("old").refreshToken()).isNotEqualTo("old");
        verify(refreshTokens).save(any(RefreshToken.class));
        assertThatThrownBy(() -> service.refresh("old")).isInstanceOf(ResponseStatusException.class);
    }

    @Test
    void deletingAnAccountTellsTheOtherModulesFirst() {
        UUID id = UUID.randomUUID();

        service.delete(id);

        var order = inOrder(events, users);
        order.verify(events).publishEvent(new AccountDeleted(id));
        order.verify(users).deleteById(id);
    }

    @Test
    void expiredRefreshTokenIsRejected() {
        String hash = Secrets.hashToken("late");
        when(refreshTokens.findById(hash)).thenReturn(Optional.of(
                new RefreshToken(hash, UUID.randomUUID(), Instant.now().minusSeconds(1))));

        assertThatThrownBy(() -> service.refresh("late")).isInstanceOf(ResponseStatusException.class);
    }
}
