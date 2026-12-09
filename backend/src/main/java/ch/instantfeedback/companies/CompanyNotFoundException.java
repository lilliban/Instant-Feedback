package ch.instantfeedback.companies;

import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

import java.util.UUID;

public class CompanyNotFoundException extends ResponseStatusException {

    public CompanyNotFoundException(UUID id) {
        super(HttpStatus.NOT_FOUND, "Company not found: " + id);
    }
}
