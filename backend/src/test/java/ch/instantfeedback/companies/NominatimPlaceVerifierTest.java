package ch.instantfeedback.companies;

import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.test.web.client.MockRestServiceServer;
import org.springframework.web.client.RestClient;
import org.springframework.web.server.ResponseStatusException;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.header;
import static org.springframework.test.web.client.response.MockRestResponseCreators.withServerError;
import static org.springframework.test.web.client.response.MockRestResponseCreators.withSuccess;

class NominatimPlaceVerifierTest {

    private final RestClient.Builder builder = RestClient.builder();
    private final MockRestServiceServer server = MockRestServiceServer.bindTo(builder).build();
    private final NominatimPlaceVerifier verifier =
            new NominatimPlaceVerifier(builder, "https://maps.test");

    @Test
    void mapsTheFirstResult() {
        server.expect(header("User-Agent", "InstantFeedbackPrototype/0.1"))
                .andRespond(withSuccess(
                        "[{\"osm_type\":\"way\",\"osm_id\":42,\"lat\":\"46.9\",\"lon\":\"7.4\",\"extra\":1}]",
                        MediaType.APPLICATION_JSON));

        assertThat(verifier.verify("Street 1", "3011", "Bern"))
                .contains(new VerifiedPlace("way/42", 46.9, 7.4));
    }

    @Test
    void providerErrorBecomesServiceUnavailable() {
        server.expect(header("User-Agent", "InstantFeedbackPrototype/0.1")).andRespond(withServerError());

        assertThatThrownBy(() -> verifier.verify("Street 1", "3011", "Bern"))
                .isInstanceOf(ResponseStatusException.class);
    }
}
