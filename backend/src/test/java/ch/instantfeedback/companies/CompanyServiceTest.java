package ch.instantfeedback.companies;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.web.server.ResponseStatusException;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class CompanyServiceTest {

    @Mock
    private CompanyRepository repository;
    @Mock
    private CategoryRepository categories;
    @Mock
    private PlaceVerifier placeVerifier;

    private CompanyService service;

    private final CreateCompanyRequest request =
            new CreateCompanyRequest("  Muster ", "shop", "Bahnhofstrasse 1", "3011", "Bern");
    private final VerifiedPlace place = new VerifiedPlace("way/1", 46.9, 7.4);

    @BeforeEach
    void setUp() {
        service = new CompanyService(repository, categories, placeVerifier);
    }

    private void noExistingCompany() {
        when(repository.findFirstByNameIgnoreCaseAndStreetIgnoreCaseAndPostalCodeIgnoreCaseAndCityIgnoreCase(
                anyString(), anyString(), anyString(), anyString())).thenReturn(Optional.empty());
    }

    @Test
    void createsUserCreatedCompanyWhenAddressIsConfirmed() {
        when(categories.existsById("SHOP")).thenReturn(true);
        noExistingCompany();
        when(placeVerifier.verify("Bahnhofstrasse 1", "3011", "Bern")).thenReturn(Optional.of(place));
        when(repository.save(any(Company.class))).thenAnswer(inv -> inv.getArgument(0));

        CompanyResponse result = service.create(request);

        assertThat(result.name()).isEqualTo("Muster");
        assertThat(result.verificationStatus()).isEqualTo(VerificationStatus.USER_CREATED);
    }

    @Test
    void sameNameAndAddressReturnsExistingWithoutMapCall() {
        Company existing = new Company(UUID.randomUUID(), "Muster", "SHOP", "Bahnhofstrasse 1",
                "3011", "Bern", place, Instant.now());
        when(categories.existsById("SHOP")).thenReturn(true);
        when(repository.findFirstByNameIgnoreCaseAndStreetIgnoreCaseAndPostalCodeIgnoreCaseAndCityIgnoreCase(
                "Muster", "Bahnhofstrasse 1", "3011", "Bern")).thenReturn(Optional.of(existing));

        assertThat(service.create(request).id()).isEqualTo(existing.getId());
        verifyNoInteractions(placeVerifier);
    }

    @Test
    void unknownAddressIsRejected() {
        when(categories.existsById("SHOP")).thenReturn(true);
        noExistingCompany();
        when(placeVerifier.verify(anyString(), anyString(), anyString())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.create(request)).isInstanceOf(PlaceNotFoundException.class);
        verify(repository, never()).save(any(Company.class));
    }

    @Test
    void unknownCategoryIsRejectedBeforeAnyMapCall() {
        when(categories.existsById("SHOP")).thenReturn(false);

        assertThatThrownBy(() -> service.create(request)).isInstanceOf(ResponseStatusException.class);
        verifyNoInteractions(placeVerifier);
    }
}
