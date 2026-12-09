package ch.instantfeedback.companies;

/** A place as returned by the map service, reduced to what the backend stores. */
public record VerifiedPlace(String placeId, Double latitude, Double longitude) {
}
