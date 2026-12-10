package ch.instantfeedback.voice;

import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;

/** Roles: ANON and CONSUMER, because feedback needs no login. */
@RestController
@RequestMapping("/api/v1/voice")
public class VoiceController {

    public record TranscriptionResponse(String text) {
    }

    private final VoiceService service;

    public VoiceController(VoiceService service) {
        this.service = service;
    }

    @PostMapping(path = "/transcriptions", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public TranscriptionResponse transcribe(
            @RequestPart("audio") MultipartFile audio,
            @RequestHeader(value = "Accept-Language", required = false) String language) throws IOException {
        return new TranscriptionResponse(
                service.transcribe(audio.getBytes(), audio.getContentType(), language));
    }
}
