package ch.instantfeedback.feedback;

import java.util.UUID;

/** Public rating overview of one company, shown on the map and in lists. */
public record RatingSummary(UUID companyId, Double average, Long count) {
}
