package ch.instantfeedback.companies;

import java.util.UUID;

/** Public view of a company. Controllers return DTOs, never entities. */
public record CompanyResponse(UUID id, String name, String category, String street,
                              String postalCode, String city, VerificationStatus verificationStatus,
                              Double latitude, Double longitude) {

    static CompanyResponse from(Company c) {
        return new CompanyResponse(c.getId(), c.getName(), c.getCategory(), c.getStreet(),
                c.getPostalCode(), c.getCity(), c.getVerificationStatus(),
                c.getLatitude(), c.getLongitude());
    }
}
