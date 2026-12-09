package ch.instantfeedback.companies;

import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

import java.util.Locale;
import java.util.Optional;

/** Offline adapter for the "dev" profile: accepts every address, without coordinates. */
@Component
@Profile("dev")
public class DevelopmentPlaceVerifier implements PlaceVerifier {

    @Override
    public Optional<VerifiedPlace> verify(String street, String postalCode, String city) {
        String id = "dev:" + (street + "|" + postalCode + "|" + city).toLowerCase(Locale.ROOT);
        return Optional.of(new VerifiedPlace(id.substring(0, Math.min(200, id.length())), null, null));
    }
}
