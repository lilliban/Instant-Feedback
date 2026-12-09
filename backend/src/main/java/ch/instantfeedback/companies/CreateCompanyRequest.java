package ch.instantfeedback.companies;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** Data a user sends to add a company that is not in the database yet. */
public record CreateCompanyRequest(
        @NotBlank @Size(max = 200) String name,
        @NotBlank @Size(max = 50) String category,
        @NotBlank @Size(max = 200) String street,
        @NotBlank @Size(max = 20) String postalCode,
        @NotBlank @Size(max = 100) String city) {
}
