package ch.instantfeedback.voice;

import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;

/**
 * Stand-in until a provider is chosen. It does not listen to the audio, it returns
 * a fixed sentence, so that the whole path from the app can be built and tested.
 */
@Component
@ConditionalOnProperty(name = "voice.provider", havingValue = "fake", matchIfMissing = true)
public class FakeTranscriber implements Transcriber {

    @Override
    public String transcribe(byte[] audio, String language) {
        return "de".equals(language)
                ? "Testtext: die Spracherkennung ist noch nicht angeschlossen."
                : "Test text: speech recognition is not connected yet.";
    }
}
