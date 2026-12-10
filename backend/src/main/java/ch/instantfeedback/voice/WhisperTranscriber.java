package ch.instantfeedback.voice;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.MultiValueMap;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.server.ResponseStatusException;

import java.nio.charset.StandardCharsets;
import java.time.Duration;

/**
 * Adapter for a self-hosted Whisper web service (openai-whisper-asr-webservice).
 * It runs next to the backend, so the audio does not go to another company.
 */
@Component
@ConditionalOnProperty(name = "voice.provider", havingValue = "whisper")
public class WhisperTranscriber implements Transcriber {

    private final RestClient client;

    @Autowired
    public WhisperTranscriber(@Value("${voice.whisper.base-url}") String baseUrl) {
        SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(Duration.ofSeconds(3));
        // Below the 30 seconds the app waits.
        factory.setReadTimeout(Duration.ofSeconds(25));
        this.client = RestClient.builder().baseUrl(baseUrl).requestFactory(factory).build();
    }

    WhisperTranscriber(RestClient client) {
        this.client = client;
    }

    @Override
    public String transcribe(byte[] audio, String language) {
        MultiValueMap<String, Object> body = new LinkedMultiValueMap<>();
        // The service expects a file, so the bytes need a file name.
        body.add("audio_file", new ByteArrayResource(audio) {
            @Override
            public String getFilename() {
                return "voice.m4a";
            }
        });
        try {
            byte[] text = client.post()
                    // vad_filter skips silence, where Whisper tends to invent words.
                    .uri("/asr?task=transcribe&output=txt&vad_filter=true&language={language}", language)
                    .contentType(MediaType.MULTIPART_FORM_DATA)
                    .body(body)
                    .retrieve()
                    .body(byte[].class);
            return text == null ? "" : new String(text, StandardCharsets.UTF_8).strip().replaceAll("\\s*\\R\\s*", " ");
        } catch (RestClientException e) {
            throw new ResponseStatusException(HttpStatus.SERVICE_UNAVAILABLE,
                    "Speech recognition is not available", e);
        }
    }
}
