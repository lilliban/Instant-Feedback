package ch.instantfeedback.companies;

import java.util.Optional;

/**
 * Port to the map service. The backend uses it to check that the address of a company
 * added by a user really exists. One adapter per provider implements this interface.
 */
public interface PlaceVerifier {

    Optional<VerifiedPlace> verify(String street, String postalCode, String city);
}
