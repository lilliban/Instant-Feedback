package ch.instantfeedback.companies;

import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

public class PlaceNotFoundException extends ResponseStatusException {

    public PlaceNotFoundException(String street, String postalCode, String city) {
        super(HttpStatus.UNPROCESSABLE_ENTITY,
                "No place found on the map for: " + street + ", " + postalCode + " " + city);
    }
}
