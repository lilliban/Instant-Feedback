package ch.instantfeedback.voice;

import org.junit.jupiter.api.Test;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.test.web.client.MockRestServiceServer;
import org.springframework.web.client.RestClient;
import org.springframework.web.server.ResponseStatusException;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.method;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.requestTo;
import static org.springframework.test.web.client.response.MockRestResponseCreators.withServerError;
import static org.springframework.test.web.client.response.MockRestResponseCreators.withSuccess;

class WhisperTranscriberTest {

    private static final String URL =
            "http://whisper/asr?task=transcribe&output=txt&vad_filter=true&language=de";

    private final RestClient.Builder builder = RestClient.builder().baseUrl("http://whisper");
    private final MockRestServiceServer server = MockRestServiceServer.bindTo(builder).build();
    private final WhisperTranscriber transcriber = new WhisperTranscriber(builder.build());

    @Test
    void returnsTheWordsOnOneLine() {
        server.expect(requestTo(URL)).andExpect(method(HttpMethod.POST))
                .andRespond(withSuccess("Sehr freundlich.\nGerne wieder.\n", MediaType.TEXT_PLAIN));

        assertEquals("Sehr freundlich. Gerne wieder.", transcriber.transcribe(new byte[]{1}, "de"));
    }

    @Test
    void reportsThatTheServiceIsNotAvailable() {
        server.expect(requestTo(URL)).andRespond(withServerError());

        assertThrows(ResponseStatusException.class, () -> transcriber.transcribe(new byte[]{1}, "de"));
    }
}
