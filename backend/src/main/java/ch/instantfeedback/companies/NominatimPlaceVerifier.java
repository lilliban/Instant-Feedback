package ch.instantfeedback.companies;

import com.fasterxml.jackson.annotation.JsonProperty;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Profile;
import org.springframework.core.ParameterizedTypeReference;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.server.ResponseStatusException;

import java.time.Duration;
import java.util.List;
import java.util.Optional;

/**
 * OpenStreetMap adapter (Nominatim). Only the company address is sent, never user data.
 * The public server allows at most one request per second and requires a User-Agent.
 */
@Component
@Profile("!dev")
public class NominatimPlaceVerifier implements PlaceVerifier {

    private static final long MIN_INTERVAL_MILLIS = 1_000;

    private final RestClient client;
    private long lastCall;

    @Autowired
    public NominatimPlaceVerifier(@Value("${maps.nominatim.base-url}") String baseUrl) {
        this(defaultBuilder(), baseUrl);
    }

    NominatimPlaceVerifier(RestClient.Builder builder, String baseUrl) {
        this.client = builder
                .baseUrl(baseUrl)
                .defaultHeader(HttpHeaders.USER_AGENT, "InstantFeedbackPrototype/0.1")
                .build();
    }

    private static RestClient.Builder defaultBuilder() {
        var factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(Duration.ofSeconds(3));
        factory.setReadTimeout(Duration.ofSeconds(5));
        return RestClient.builder().requestFactory(factory);
    }

    @Override
    public Optional<VerifiedPlace> verify(String street, String postalCode, String city) {
        throttle();
        try {
            List<Result> results = client.get()
                    .uri("/search?street={street}&postalcode={postalCode}&city={city}&format=jsonv2&limit=1",
                            street, postalCode, city)
                    .retrieve()
                    .body(new ParameterizedTypeReference<>() { });
            if (results == null || results.isEmpty()) {
                return Optional.empty();
            }
            Result first = results.get(0);
            return Optional.of(new VerifiedPlace(first.osmType() + "/" + first.osmId(),
                    Double.valueOf(first.lat()), Double.valueOf(first.lon())));
        } catch (RestClientException e) {
            throw new ResponseStatusException(HttpStatus.SERVICE_UNAVAILABLE,
                    "Map service not reachable", e);
        }
    }

    private synchronized void throttle() {
        long wait = lastCall + MIN_INTERVAL_MILLIS - System.currentTimeMillis();
        if (wait > 0) {
            try {
                Thread.sleep(wait);
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        }
        lastCall = System.currentTimeMillis();
    }

    record Result(@JsonProperty("osm_type") String osmType, @JsonProperty("osm_id") Long osmId,
                  String lat, String lon) {
    }
}
