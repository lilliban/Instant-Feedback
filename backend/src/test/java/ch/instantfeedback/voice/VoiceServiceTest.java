package ch.instantfeedback.voice;

import org.junit.jupiter.api.Test;
import org.springframework.web.server.ResponseStatusException;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

class VoiceServiceTest {

    private final VoiceService service = new VoiceService((audio, language) -> "heard in " + language);

    @Test
    void passesTheLanguageOfTheAppToTheTranscriber() {
        assertEquals("heard in de", service.transcribe(new byte[]{1}, "audio/mp4", "de"));
        assertEquals("heard in en", service.transcribe(new byte[]{1}, "audio/mp4", null));
    }

    @Test
    void rejectsAnEmptyRecordingAndOtherFileTypes() {
        assertThrows(ResponseStatusException.class,
                () -> service.transcribe(new byte[0], "audio/mp4", "en"));
        assertThrows(ResponseStatusException.class,
                () -> service.transcribe(new byte[]{1}, "image/png", "en"));
    }
}
