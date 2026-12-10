package ch.instantfeedback.voice;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import java.util.Locale;

/** Turns a recording into text. The audio is only held in memory and never saved. */
@Service
public class VoiceService {

    private final Transcriber transcriber;

    public VoiceService(Transcriber transcriber) {
        this.transcriber = transcriber;
    }

    public String transcribe(byte[] audio, String contentType, String acceptLanguage) {
        if (audio.length == 0) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "The recording is empty");
        }
        if (contentType == null || !contentType.startsWith("audio/")) {
            throw new ResponseStatusException(HttpStatus.UNSUPPORTED_MEDIA_TYPE, "Only audio is accepted");
        }
        return transcriber.transcribe(audio, languageOf(acceptLanguage));
    }

    static String languageOf(String acceptLanguage) {
        boolean german = acceptLanguage != null
                && acceptLanguage.toLowerCase(Locale.ROOT).startsWith("de");
        return german ? "de" : "en";
    }
}
