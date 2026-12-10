import 'dart:io';
import 'dart:typed_data';

import 'package:record/record.dart';

/// Records one voice message. Behind an interface so tests need no microphone.
abstract class VoiceCapture {
  /// False when the user did not allow the microphone.
  Future<bool> start();

  /// The recording, or null if there is none. Nothing stays on the phone.
  Future<Uint8List?> stop();

  Future<void> dispose();
}

class MicrophoneCapture implements VoiceCapture {
  final _recorder = AudioRecorder();

  /// The temporary file of the running recording.
  File? _file;

  @override
  Future<bool> start() async {
    if (!await _recorder.hasPermission()) return false;
    final file = File(
      '${Directory.systemTemp.path}/voice_'
      '${DateTime.now().microsecondsSinceEpoch}.m4a',
    );
    await _recorder.start(
      // Mono AAC keeps 30 seconds small, speech needs no more.
      const RecordConfig(numChannels: 1, bitRate: 64000),
      path: file.path,
    );
    _file = file;
    return true;
  }

  @override
  Future<Uint8List?> stop() async {
    await _recorder.stop();
    final file = _file;
    _file = null;
    if (file == null || !await file.exists()) return null;
    try {
      return await file.readAsBytes();
    } finally {
      await file.delete();
    }
  }

  @override
  Future<void> dispose() async {
    // Leaving the screen while recording throws the recording away.
    if (_file != null) await _recorder.cancel();
    await _recorder.dispose();
  }
}

/// Replaced by tests.
VoiceCapture Function() newVoiceCapture = MicrophoneCapture.new;
