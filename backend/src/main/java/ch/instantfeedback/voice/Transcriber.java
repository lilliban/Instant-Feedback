package ch.instantfeedback.voice;

/**
 * Port to the speech-to-text service. One adapter per provider implements this
 * interface. An adapter must not store the audio.
 */
public interface Transcriber {

    /**
     * @param audio    the recorded file
     * @param language "de" or "en", the language the app is shown in
     */
    String transcribe(byte[] audio, String language);
}
