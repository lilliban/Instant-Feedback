import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../voice_capture.dart';

/// The longest voice message, in seconds. The first voice screen names it.
const maxVoiceSeconds = 30;

const _ringColor = Color(0xFFCFE8DA);
const _glowColor = Color(0xFFFFC83D);

/// Microphone in two soft rings with the mascot at its upper right: the
/// first voice screen of the Figma design.
class MicRings extends StatelessWidget {
  const MicRings({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget ring(double size, Color color) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
    return SizedBox(
      width: 300,
      height: 250,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ring(230, _ringColor.withValues(alpha: 0.7)),
          ring(180, _ringColor.withValues(alpha: 0.7)),
          Semantics(
            button: true,
            label: l.giveVoice,
            child: Material(
              color: Brand.green,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: const SizedBox(
                  width: 110,
                  height: 110,
                  child: Icon(Icons.mic, size: 46, color: Colors.white),
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: Image.asset(
              'assets/mascot/great.png',
              height: 72,
              excludeFromSemantics: true,
            ),
          ),
        ],
      ),
    );
  }
}

/// Second voice screen: the mascot between two sound waves, the timer and the
/// round microphone button. Tap it to start, tap again to stop.
class VoiceRecorder extends StatefulWidget {
  const VoiceRecorder({super.key, required this.onFinished});

  /// Called with the audio when the user stops a recording.
  final ValueChanged<Uint8List> onFinished;

  @override
  State<VoiceRecorder> createState() => _VoiceRecorderState();
}

class _VoiceRecorderState extends State<VoiceRecorder>
    with SingleTickerProviderStateMixin {
  final _capture = newVoiceCapture();
  bool _recording = false;

  /// True while the microphone opens or closes, so a second tap does nothing.
  bool _busy = false;
  int _seconds = 0;
  Timer? _timer;
  late final AnimationController _wave;

  @override
  void initState() {
    super.initState();
    // Created here, not lazily: a lazy controller would be built for the
    // first time in dispose(), when the widget is already removed.
    _wave = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _wave.dispose();
    _capture.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (_busy) return;
    _busy = true;
    final messenger = ScaffoldMessenger.of(context);
    final denied = AppLocalizations.of(context).micDenied;
    var started = false;
    try {
      started = await _capture.start();
    } catch (_) {
      // Reported below, like a refused permission.
    }
    _busy = false;
    if (!mounted) return;
    if (!started) {
      messenger.showSnackBar(SnackBar(content: Text(denied)));
      return;
    }
    setState(() {
      _recording = true;
      _seconds = 0;
    });
    if (!MediaQuery.disableAnimationsOf(context)) _wave.repeat();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _seconds++);
      if (_seconds >= maxVoiceSeconds) _stop();
    });
  }

  Future<void> _stop() async {
    if (_busy) return;
    _busy = true;
    _timer?.cancel();
    _wave
      ..stop()
      ..value = 0;
    final seconds = _seconds;
    setState(() => _recording = false);
    final audio = await _capture.stop();
    _busy = false;
    // A message of zero seconds is the same as none.
    if (mounted && seconds > 0 && audio != null) widget.onFinished(audio);
  }

  static String _time(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        // Full width, so the waves reach the edges of the screen.
        SizedBox(
          width: double.infinity,
          height: 230,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      _glowColor.withValues(alpha: 0.5),
                      _glowColor.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _wave,
                  builder: (_, _) => CustomPaint(
                    painter: _WavesPainter(_wave.value, _recording),
                  ),
                ),
              ),
              Image.asset(
                'assets/mascot/great.png',
                height: 150,
                excludeFromSemantics: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(_time(_seconds), style: text(30, FontWeight.w600, Brand.ink)),
        const SizedBox(height: 22),
        Semantics(
          button: true,
          label: _recording ? l.tapToStop : l.tapToTalk,
          child: GestureDetector(
            onTap: _recording ? _stop : _start,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: _recording ? Brand.ink : Brand.green,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Brand.green.withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(
                _recording ? Icons.stop_rounded : Icons.mic,
                size: 34,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // The button above already announces this text.
        ExcludeSemantics(
          child: Text(
            _recording ? l.tapToStop : l.tapToTalk,
            style: text(14, FontWeight.w800, Brand.ink),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l.voiceBecomesText,
          textAlign: TextAlign.center,
          style: text(12, FontWeight.w400, Brand.secondary),
        ),
      ],
    );
  }
}

/// Two clusters of bars, green at the outside and yellow near the mascot.
/// They stand low at rest and move while recording.
class _WavesPainter extends CustomPainter {
  const _WavesPainter(this.t, this.recording);

  final double t;
  final bool recording;

  static const _colors = [
    Color(0xFF0A6648),
    Color(0xFF267147),
    Color(0xFF417C46),
    Color(0xFF5D8744),
    Color(0xFF789243),
    Color(0xFF949D42),
    Color(0xFFAFA841),
    Color(0xFFCBB33F),
    Color(0xFFE6BE3E),
  ];
  static const _left = [8, 14, 22, 34, 48, 64, 50, 36, 24];
  static const _right = [22, 40, 58, 46, 34, 26, 18, 12, 8];

  @override
  void paint(Canvas canvas, Size size) {
    const barWidth = 4.0;
    const step = 9.0;
    const edge = 16.0;
    final centerY = size.height / 2;

    void bar(double x, int height, int index, Color color, double seed) {
      // At rest the bars are low, while recording each one moves on its own.
      final level = recording
          ? 0.55 + 0.45 * math.sin(t * 2 * math.pi + index * 0.8 + seed)
          : 0.45;
      final h = height * level.clamp(0.2, 1.0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x, centerY),
            width: barWidth,
            height: h,
          ),
          const Radius.circular(2),
        ),
        Paint()..color = color,
      );
    }

    for (var i = 0; i < _left.length; i++) {
      bar(edge + i * step, _left[i], i, _colors[i], 0);
    }
    for (var i = 0; i < _right.length; i++) {
      // Counted from the inner bar, as in the Figma design.
      bar(
        size.width - edge - (_right.length - 1 - i) * step,
        _right[i],
        i,
        _colors[i],
        2,
      );
    }
  }

  @override
  bool shouldRepaint(_WavesPainter old) =>
      old.t != t || old.recording != recording;
}
