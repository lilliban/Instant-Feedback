import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import 'common.dart';
import 'auth_screen.dart';
import 'home_screen.dart';
import 'thank_you.dart';
import 'voice_note.dart';

/// Anonymous feedback, one question per step. Also the landing screen of NFC
/// tags and QR codes. Steps: overall rating, standard questions, comment.
class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({
    super.key,
    required this.api,
    required this.companyId,
    this.initialStars = 0,
    this.fromLink = false,
  });

  final ApiClient api;
  final String companyId;

  /// Set when the user already tapped a star on the previous screen.
  final int initialStars;

  /// Opened by a tag or QR link, so there may be no app screen to go back to.
  final bool fromLink;

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen>
    with SingleTickerProviderStateMixin {
  /// Drives the colour change of the rating step: a circle grows from the
  /// tapped star, then the word, bubble and mascot pop in. 1 means finished.
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
    value: 1,
  )..addListener(() => setState(() {}));

  /// Palette before the last tap, and where the circle starts.
  late _Palette _from = _Palette.of(widget.initialStars);
  Offset _origin = Offset.zero;

  final _comment = TextEditingController();
  final _answers = <String, int>{};
  int _step = 0;
  late int _stars = widget.initialStars;
  bool _sending = false;
  SendResult? _result;

  /// Which screen of the last step is open, see [_CommentMode].
  _CommentMode _mode = _CommentMode.choice;

  /// True when the text was reached through a voice message.
  bool _viaVoice = false;

  /// True while the backend turns the recording into text.
  bool _transcribing = false;

  /// Raised when the user leaves the recorder, so a late answer is ignored.
  int _voiceAttempt = 0;

  bool get _sent => _result != null;

  /// All points, loaded once the feedback is sent.
  Future<int>? _total;

  /// Starts with the choice from the profile, changeable for this review.
  late bool _showName = widget.api.showName;

  /// Kept across retries of the same content, so a retry creates no duplicate.
  String? _key;
  String _companyName = '';
  late Future<(Company, List<Option>)> _form = _fetch();

  Future<(Company, List<Option>)> _fetch() async {
    final company = await widget.api.company(widget.companyId);
    final questions = await widget.api.questions(widget.companyId);
    // A star tapped before the form opened answers the first question.
    if (widget.initialStars > 0 && questions.isNotEmpty) {
      _answers[questions.first.id] = widget.initialStars;
    }
    _companyName = company.name;
    return (company, questions);
  }

  @override
  void dispose() {
    _reveal.dispose();
    _comment.dispose();
    super.dispose();
  }

  static String _newKey() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  Future<void> _send() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    try {
      final result = await widget.api.sendFeedback(
        widget.companyId,
        stars: _stars,
        comment: _comment.text,
        answers: _answers,
        idempotencyKey: _key ??= _newKey(),
        showName: _showName,
        viaVoice: _viaVoice,
        companyName: _companyName,
      );
      if (mounted) {
        setState(() {
          _result = result;
          _total = _points();
        });
      }
    } on ApiException catch (e) {
      // 409: the 24 hour rule of the server.
      final message = e.status == 409 ? l.alreadySent : l.loadError;
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _transcribe(Uint8List audio) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final attempt = ++_voiceAttempt;
    setState(() => _transcribing = true);
    try {
      final words = await widget.api.transcribe(audio);
      if (!mounted || attempt != _voiceAttempt) return;
      // Silence: stay on the recorder instead of showing an empty comment.
      if (words.isEmpty) {
        setState(() => _transcribing = false);
        messenger.showSnackBar(SnackBar(content: Text(l.nothingHeard)));
        return;
      }
      setState(() {
        _key = null;
        // The comment holds 500 characters.
        _comment.text = words.length > 500 ? words.substring(0, 500) : words;
        _viaVoice = true;
        _transcribing = false;
        _mode = _CommentMode.edit;
      });
    } on ApiException {
      if (!mounted || attempt != _voiceAttempt) return;
      setState(() => _transcribing = false);
      messenger.showSnackBar(SnackBar(content: Text(l.transcriptionError)));
    }
  }

  void _back() {
    if (_sent) {
      _openApp();
    } else if (_mode != _CommentMode.choice) {
      // Inside the last step the back button first closes the voice screens.
      setState(() {
        _mode = _CommentMode.choice;
        _transcribing = false;
        _voiceAttempt++;
      });
    } else if (_step > 0) {
      _go(_step - 1);
    } else if (widget.fromLink) {
      _openApp();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == 0 && !_sent && !widget.fromLink,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _back();
      },
      // Dark status bar icons on the light steps; the header of the thank-you
      // screen overrides this with light ones.
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: Scaffold(
          body: Loader<(Company, List<Option>)>(
            future: _form,
            onRetry: () => setState(() {
              _form = _fetch();
            }),
            builder: (context, data) =>
                _sent ? _thankYou(data.$1) : _steps(data.$1, data.$2),
          ),
        ),
      ),
    );
  }

  /// Changes the answer of the current step and starts the circle reveal from
  /// the tapped star.
  void _pick(Option? question, int v, Offset origin) {
    final current = question == null ? _stars : _answers[question.id] ?? 0;
    setState(() {
      _key = null;
      _from = _Palette.of(current);
      _origin = origin;
      if (question == null) {
        _stars = v;
      } else {
        _answers[question.id] = v;
        // The first question is the overall rating of the feedback.
        if (_step == 0) _stars = v;
      }
    });
    if (MediaQuery.disableAnimationsOf(context)) {
      _reveal.value = 1;
    } else {
      _reveal.forward(from: 0);
    }
  }

  /// Moves to another step. The new step starts at rest, without a reveal.
  void _go(int step) {
    setState(() {
      _step = step;
      _mode = _CommentMode.choice;
    });
    _reveal.value = 1;
  }

  /// How much of a progress segment is full. The comment step has up to three
  /// screens (choice, recording, text), so its segment fills bit by bit.
  double _filled(int segment, int total) {
    if (segment > _step) return 0;
    if (segment < total - 1) return 1;
    return (_mode.index + 1) / _CommentMode.values.length;
  }

  /// Every step shares this frame: coloured background, close or back button,
  /// progress segments, company chip. [level] picks the colours (0 = neutral).
  Widget _frame({
    required Company company,
    required int total,
    required int level,
    required Widget Function(_Palette p, Widget Function(Widget) pop) body,
    required Widget Function(_Palette p, Widget Function(Widget) pop) footer,
    // Question steps keep their content at the bottom, above the stars.
    bool anchorBottom = false,
    bool showCompany = true,
  }) {
    final l = AppLocalizations.of(context);
    final t = _reveal.value;
    // Colours follow the circle; the content appears once it has grown.
    final p = _Palette.lerp(
      _from,
      _Palette.of(level),
      Curves.easeOut.transform((t / 0.6).clamp(0.0, 1.0)),
    );
    final popIn = ((t - 0.45) / 0.55).clamp(0.0, 1.0);
    Widget pop(Widget child) => Opacity(
      opacity: Curves.easeOut.transform((popIn * 2).clamp(0.0, 1.0)),
      child: Transform.scale(
        scale: 0.7 + 0.3 * Curves.easeOutBack.transform(popIn),
        child: child,
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value:
          (p.darkBackground
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark)
              .copyWith(statusBarColor: Colors.transparent),
      child: CustomPaint(
        painter: _RevealPainter(
          from: _from.background,
          to: _Palette.of(level).background,
          origin: _origin,
          progress: Curves.easeInOutCubic.transform((t / 0.7).clamp(0.0, 1.0)),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 20, 0),
                child: Row(
                  children: [
                    if (_step == 0)
                      IconButton(
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).closeButtonTooltip,
                        color: p.foreground,
                        onPressed: _back,
                        icon: const Icon(Icons.close, size: 22),
                      )
                    else
                      BackIcon(color: p.foreground, onPressed: _back),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Row(
                        children: [
                          for (var i = 0; i < total; i++)
                            Expanded(
                              child: Container(
                                height: 4,
                                margin: EdgeInsets.only(
                                  right: i == total - 1 ? 0 : 4,
                                ),
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                  color: p.foreground.withValues(alpha: 0.3),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                                alignment: Alignment.centerLeft,
                                child: FractionallySizedBox(
                                  widthFactor: _filled(i, total),
                                  heightFactor: 1,
                                  child: ColoredBox(color: p.foreground),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      // The comment is the last step and can be left out.
                      _step == total - 1
                          ? l.optionalStep
                          : l.stepOf(_step + 1, total),
                      style: text(12, FontWeight.w400, p.foreground),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    const padding = EdgeInsets.fromLTRB(20, 20, 20, 0);
                    final top = <Widget>[
                      if (showCompany) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: p.chip,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            company.name,
                            style: text(11, FontWeight.w400, p.foreground),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ];
                    if (anchorBottom) {
                      return SingleChildScrollView(
                        padding: padding,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: box.maxHeight - padding.vertical,
                          ),
                          child: IntrinsicHeight(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ...top,
                                Expanded(child: body(p, pop)),
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                    return SingleChildScrollView(
                      padding: padding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [...top, body(p, pop)],
                      ),
                    );
                  },
                ),
              ),
              footer(p, pop),
            ],
          ),
        ),
      ),
    );
  }

  Widget _steps(Company company, List<Option> questions) {
    final l = AppLocalizations.of(context);
    // The first question gives the mandatory rating. Only a company without
    // questions gets the plain rating step.
    final total = max(questions.length, 1) + 1;
    final isComment = _step == total - 1;
    final question = isComment || questions.isEmpty ? null : questions[_step];
    final mandatory = _step == 0;
    final level = question == null ? _stars : _answers[question.id] ?? 0;
    final shown = level == 0 ? 3 : level;

    final Widget frame;
    if (isComment) {
      frame = _frame(
        company: company,
        total: total,
        level: 0,
        showCompany: false,
        body: (p, pop) => switch (_mode) {
          _CommentMode.choice => _voiceChoice(p),
          _CommentMode.speaking => _voiceSpeaking(p),
          _CommentMode.edit => _commentEdit(p),
        },
        footer: (p, pop) => switch (_mode) {
          _CommentMode.choice => _choiceButtons(p),
          _CommentMode.speaking => Padding(
            padding: const EdgeInsets.only(bottom: 28),
            child: _TextLink(
              label: l.preferType,
              onPressed: () => setState(() {
                _viaVoice = false;
                _mode = _CommentMode.edit;
              }),
            ),
          ),
          _CommentMode.edit => _sendButton(p),
        },
      );
    } else {
      frame = _frame(
        company: company,
        total: total,
        level: level,
        anchorBottom: question != null,
        body: (p, pop) {
          if (question != null) return _questionBody(question, level, p, pop);
          // Rating step: before the first tap the question is the big title.
          final bigSize = level == 0 ? 44.0 : (level == 2 ? 56.0 : 72.0);
          final big = level == 0
              ? l.ratingQuestion
              : [
                  l.ratingWord1,
                  l.ratingWord2,
                  l.ratingWord3,
                  l.ratingWord4,
                  l.ratingWord5,
                ][level - 1];
          final mascot = ['bad', 'poor', 'okay', 'good', 'great'][shown - 1];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (level > 0)
                Text(
                  l.ratingQuestion,
                  style: text(16, FontWeight.w400, p.foreground),
                ),
              level > 0
                  ? pop(
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          big,
                          style: text(bigSize, FontWeight.w800, p.foreground),
                        ),
                      ),
                    )
                  : Text(
                      big,
                      style: text(
                        bigSize,
                        FontWeight.w800,
                        p.foreground,
                      ).copyWith(height: 1.2),
                    ),
              const SizedBox(height: 12),
              Center(
                child: pop(
                  Image.asset(
                    'assets/mascot/$mascot.png',
                    height: 170,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
            ],
          );
        },
        footer: (p, pop) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _StarBar(
                    value: level,
                    palette: p,
                    semanticsLabel: (v) => l.stars(v),
                    onChanged: (v, origin) => _pick(question, v, origin),
                  ),
                ),
                // On question steps the mascot stands on the bar: its feet
                // are drawn over the top edge. It is here, not in the body,
                // so that it is painted above the bar.
                if (question != null)
                  Positioned(
                    right: _mascotRight(level),
                    bottom: 56 - _mascotOverlap(level),
                    child: IgnorePointer(
                      child: pop(
                        Image.asset(
                          'assets/mascot/${_mascotFor(level)}.png',
                          width: _mascotBox,
                          height: _mascotBox,
                          fit: BoxFit.contain,
                          alignment: Alignment.bottomCenter,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 14),
              child: Text(
                level == 0
                    ? l.ratingHint
                    : '${l.ratingHint} · ${l.stars(level)}',
                style: text(11, FontWeight.w400, p.foreground),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                children: [
                  // Only the overall rating is mandatory, so it can be sent alone.
                  if (mandatory) ...[
                    TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: p.chip,
                        foregroundColor: p.foreground,
                        minimumSize: const Size(96, 52),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: _sending || level == 0 ? null : _send,
                      child: Text(
                        l.starsOnly,
                        style: text(13, FontWeight.w600, p.foreground),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: p.primary,
                        foregroundColor: p.primaryText,
                        disabledBackgroundColor: p.chip,
                        minimumSize: const Size.fromHeight(52),
                        shape: const StadiumBorder(),
                      ),
                      // The overall rating is mandatory, the other questions not.
                      onPressed: _sending || (mandatory && level == 0)
                          ? null
                          : () => _go(_step + 1),
                      child: Text(
                        '${!mandatory && level == 0 ? l.skip : l.next} →',
                        style: text(14, FontWeight.w600, p.primaryText),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: SizedBox.expand(key: ValueKey(_step), child: frame),
    );
  }

  /// Question step: heading and question on top, the word of the chosen level
  /// at the left and the mascot at the right, standing on the stars.
  Widget _questionBody(
    Option question,
    int level,
    _Palette p,
    Widget Function(Widget) pop,
  ) {
    final l = AppLocalizations.of(context);
    final (heading, ask) = _splitQuestion(question.label);
    final words = [l.veryBad, l.bad, l.okay, l.good, l.excellent];
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          heading,
          style: text(
            ask == null ? 26 : 30,
            FontWeight.w800,
            p.foreground,
          ).copyWith(height: 1.2),
        ),
        if (ask != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(ask, style: text(15, FontWeight.w400, p.foreground)),
          ),
        const Spacer(),
        // The mascot is drawn in the footer, standing on the stars. The word
        // keeps clear of it.
        Padding(
          padding: const EdgeInsets.only(right: 170, bottom: 28),
          child: level == 0
              ? const SizedBox(height: 56)
              : pop(
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      words[level - 1],
                      style: text(56, FontWeight.w800, p.foreground),
                    ),
                  ),
                ),
        ),
      ],
    );
    // Soft glow behind the mascot, as in the design: a radial gradient that
    // fades out, not a hard circle. The star bar is painted after the body,
    // so the lower part of the glow goes behind it.
    const glow = _mascotBox * 2;
    final glowColor = p.darkBackground ? 0.22 : 0.7;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          right: _mascotBox / 2 - glow / 2 - _mascotRight(level),
          bottom: _mascotBox / 2 - _mascotOverlap(level) - glow / 2,
          child: IgnorePointer(
            child: pop(
              Container(
                width: glow,
                height: glow,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withValues(alpha: glowColor),
                      Colors.white.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(child: content),
      ],
    );
  }

  /// Size of the mascot on question steps.
  static const _mascotBox = 190.0;

  /// How far the feet reach over the star bar. "Very bad" is sitting, so the
  /// legs are in front of the bar; the others stand on top of it.
  static double _mascotOverlap(int level) => level == 1 ? 26 : 4;

  /// Distance of the mascot from the right edge. The sitting one is further
  /// to the right.
  static double _mascotRight(int level) => level == 1 ? 6 : 20;

  /// Mascot picture of a level. Before the first tap it is the thinking one.
  static String _mascotFor(int level) =>
      ['bad', 'poor', 'okay', 'good', 'great'][(level == 0 ? 3 : level) - 1];

  /// First screen of the last step: speak or skip.
  Widget _voiceChoice(_Palette p) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.commentTitle,
          style: text(28, FontWeight.w800, p.foreground).copyWith(height: 1.2),
        ),
        const SizedBox(height: 8),
        Text(l.commentOptional, style: text(12, FontWeight.w400, p.foreground)),
        const SizedBox(height: 20),
        Center(
          child: MicRings(
            onTap: () => setState(() => _mode = _CommentMode.speaking),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            l.voiceBrief,
            style: text(12, FontWeight.w400, p.foreground),
          ),
        ),
        Center(
          child: _TextLink(
            label: l.preferType,
            onPressed: () => setState(() {
              _viaVoice = false;
              _mode = _CommentMode.edit;
            }),
          ),
        ),
      ],
    );
  }

  Widget _choiceButtons(_Palette p) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: p.primary,
              foregroundColor: p.primaryText,
              minimumSize: const Size.fromHeight(52),
              shape: const StadiumBorder(),
            ),
            onPressed: _sending
                ? null
                : () => setState(() => _mode = _CommentMode.speaking),
            child: Text(
              l.giveVoice,
              style: text(14, FontWeight.w600, p.primaryText),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Brand.green,
              side: const BorderSide(color: Color(0xFFE8E9E6)),
              minimumSize: const Size.fromHeight(52),
              shape: const StadiumBorder(),
            ),
            onPressed: _sending ? null : _send,
            child: Text(
              l.skipAndSend,
              style: text(14, FontWeight.w600, Brand.green),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sendButton(_Palette p) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: p.primaryText,
          disabledBackgroundColor: p.chip,
          minimumSize: const Size.fromHeight(52),
          shape: const StadiumBorder(),
        ),
        onPressed: _sending ? null : _send,
        child: Text(l.sendIt, style: text(14, FontWeight.w600, p.primaryText)),
      ),
    );
  }

  /// Second screen of the last step: the voice recorder.
  Widget _voiceSpeaking(_Palette p) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.speakTitle, style: text(24, FontWeight.w800, p.foreground)),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: _transcribing
              ? Padding(
                  padding: const EdgeInsets.only(top: 120),
                  child: Column(
                    children: [
                      const CircularProgressIndicator(color: Brand.green),
                      const SizedBox(height: 16),
                      Text(
                        l.transcribing,
                        style: text(14, FontWeight.w600, p.foreground),
                      ),
                    ],
                  ),
                )
              : VoiceRecorder(onFinished: _transcribe),
        ),
      ],
    );
  }

  /// Third screen of the last step: the words, checked or typed.
  Widget _commentEdit(_Palette p) {
    final l = AppLocalizations.of(context);
    final voice = _viaVoice;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          voice ? l.checkWords : l.writeTitle,
          style: text(24, FontWeight.w800, p.foreground),
        ),
        const SizedBox(height: 6),
        Text(
          voice ? l.checkWordsHint : l.writeHint,
          style: text(12, FontWeight.w400, Brand.secondary),
        ),
        if (voice)
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: _CheckedMascot(),
            ),
          )
        else
          const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          decoration: BoxDecoration(
            color: const Color(0xFFE6F4EE),
            border: Border.all(color: const Color(0xFF7FC8A9), width: 2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Stack(
            children: [
              TextField(
                controller: _comment,
                maxLength: 500,
                minLines: 6,
                maxLines: 9,
                style: text(14, FontWeight.w400, Brand.ink),
                decoration: InputDecoration(
                  isCollapsed: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  counterText: '',
                  contentPadding: const EdgeInsets.only(right: 26),
                  hintText: voice ? l.transcriptHint : l.commentLabel,
                  hintStyle: text(14, FontWeight.w400, Brand.muted),
                ),
                onChanged: (_) => _key = null,
              ),
              if (voice)
                const Positioned(
                  top: 0,
                  right: 0,
                  child: Icon(
                    Icons.edit_outlined,
                    size: 16,
                    color: Brand.secondary,
                  ),
                ),
            ],
          ),
        ),
        if (voice)
          Center(
            child: TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Brand.green),
              onPressed: () => setState(() => _mode = _CommentMode.speaking),
              icon: const Icon(Icons.replay, size: 18),
              label: Text(
                l.recordAgain,
                style: text(12, FontWeight.w600, Brand.green),
              ),
            ),
          ),
        if (widget.api.signedIn)
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE8E9E6)),
              borderRadius: BorderRadius.circular(20),
            ),
            child: NameSwitch(
              value: _showName,
              onChanged: (v) => setState(() {
                _key = null;
                _showName = v;
              }),
            ),
          ),
        if (voice)
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE6F4EE),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              l.companyReadsText,
              style: text(11, FontWeight.w400, Brand.green),
            ),
          ),
      ],
    );
  }

  /// Leaves the flow for the app, never for the welcome screen under a link.
  void _openApp([int tab = 0]) => Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(
      builder: (_) => HomeScreen(api: widget.api, initialTab: tab),
    ),
    (_) => false,
  );

  Future<void> _createAccount() async {
    final done = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AuthScreen(api: widget.api)),
    );
    if (done == true && mounted) setState(() => _total = _points());
  }

  Future<int> _points() async => widget.api.signedIn
      ? (await widget.api.me()).points
      : widget.api.guestPoints;

  Widget _thankYou(Company company) => ThankYouView(
    companyName: company.name,
    result: _result!,
    signedIn: widget.api.signedIn,
    total: _total,
    onHome: _openApp,
    onProfile: () => _openApp(3),
    onCreateAccount: _createAccount,
  );
}

/// Which screen of the last step is shown: the choice between voice and
/// skipping, the voice recorder, or the words to check or type.
enum _CommentMode { choice, speaking, edit }

/// Small underlined link, like "Prefer to type?" in the Figma design.
class _TextLink extends StatelessWidget {
  const _TextLink({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(foregroundColor: Brand.secondary),
    child: Text(
      label,
      style: text(
        12,
        FontWeight.w600,
        Brand.secondary,
      ).copyWith(decoration: TextDecoration.underline),
    ),
  );
}

/// The mascot with a green check: "this is your text".
class _CheckedMascot extends StatelessWidget {
  const _CheckedMascot();

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Image.asset(
        'assets/mascot/great.png',
        height: 84,
        excludeFromSemantics: true,
      ),
      Positioned(
        right: -6,
        bottom: 2,
        child: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: Brand.green,
            shape: BoxShape.circle,
            border: Border.all(color: Brand.background, width: 2),
          ),
          child: const Icon(Icons.check, size: 14, color: Colors.white),
        ),
      ),
    ],
  );
}

/// A question written as "Heading: question" is shown as a big heading with
/// the question small under it. Without ": " the whole text is the heading.
(String, String?) _splitQuestion(String label) {
  final i = label.indexOf(': ');
  if (i < 0) return (label, null);
  return (label.substring(0, i), label.substring(i + 2));
}

/// Colours of the rating step for each level (0 = nothing chosen yet).
class _Palette {
  const _Palette({
    required this.background,
    required this.foreground,
    required this.chip,
    required this.bubble,
    required this.bubbleText,
    required this.primary,
    required this.primaryText,
    required this.knob,
    required this.darkBackground,
  });

  final Color background;
  final Color foreground;
  final Color chip;
  final Color bubble;
  final Color bubbleText;
  final Color primary;
  final Color primaryText;
  final Color knob;
  final bool darkBackground;

  static _Palette lerp(_Palette a, _Palette b, double t) => _Palette(
    background: Color.lerp(a.background, b.background, t)!,
    foreground: Color.lerp(a.foreground, b.foreground, t)!,
    chip: Color.lerp(a.chip, b.chip, t)!,
    bubble: Color.lerp(a.bubble, b.bubble, t)!,
    bubbleText: Color.lerp(a.bubbleText, b.bubbleText, t)!,
    primary: Color.lerp(a.primary, b.primary, t)!,
    primaryText: Color.lerp(a.primaryText, b.primaryText, t)!,
    knob: Color.lerp(a.knob, b.knob, t)!,
    darkBackground: t < 0.5 ? a.darkBackground : b.darkBackground,
  );

  static _Palette of(int level) => switch (level) {
    1 => const _Palette(
      background: Brand.plum,
      foreground: Colors.white,
      chip: Brand.deepPlum,
      bubble: Colors.white,
      bubbleText: Brand.plum,
      primary: Colors.white,
      primaryText: Brand.plum,
      knob: Colors.white,
      darkBackground: true,
    ),
    2 => const _Palette(
      background: Brand.lowTint,
      foreground: Brand.deepPlum,
      chip: Brand.lowTrack,
      bubble: Brand.deepPlum,
      bubbleText: Colors.white,
      primary: Brand.deepPlum,
      primaryText: Colors.white,
      knob: Brand.deepPlum,
      darkBackground: false,
    ),
    // Neutral rating: warm sand, so it differs from the empty start screen and
    // the circle also grows when 3 is the first choice.
    3 => const _Palette(
      background: Color(0xFFFCEFD6),
      foreground: Color(0xFF6B4410),
      chip: Color(0xFFF6DDB0),
      bubble: Color(0xFF6B4410),
      bubbleText: Colors.white,
      primary: Color(0xFF6B4410),
      primaryText: Colors.white,
      knob: Color(0xFF6B4410),
      darkBackground: false,
    ),
    4 => const _Palette(
      background: Brand.lime,
      foreground: Brand.green,
      chip: Brand.limeEdge,
      bubble: Brand.green,
      bubbleText: Colors.white,
      primary: Brand.green,
      primaryText: Colors.white,
      knob: Brand.green,
      darkBackground: false,
    ),
    5 => const _Palette(
      background: Brand.green,
      foreground: Colors.white,
      chip: Brand.deepGreen,
      bubble: Colors.white,
      bubbleText: Brand.green,
      primary: Colors.white,
      primaryText: Brand.green,
      knob: Colors.white,
      darkBackground: true,
    ),
    _ => const _Palette(
      background: Brand.background,
      foreground: Brand.green,
      chip: Brand.track,
      bubble: Brand.green,
      bubbleText: Colors.white,
      primary: Brand.green,
      primaryText: Colors.white,
      knob: Brand.green,
      darkBackground: false,
    ),
  };
}

/// Pill with five stars. Tap or drag; the chosen star sits in a round knob.
class _StarBar extends StatelessWidget {
  const _StarBar({
    required this.value,
    required this.palette,
    required this.semanticsLabel,
    required this.onChanged,
  });

  final int value;
  final _Palette palette;
  final String Function(int) semanticsLabel;

  /// Gets the new value and the centre of its star on screen.
  final void Function(int value, Offset center) onChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final slot = box.maxWidth / 5;
        void at(double dx) {
          final v = (dx / slot).floor().clamp(0, 4) + 1;
          if (v != value) {
            HapticFeedback.selectionClick();
            final bar = context.findRenderObject() as RenderBox;
            onChanged(v, bar.localToGlobal(Offset(slot * (v - 0.5), 28)));
          }
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => at(d.localPosition.dx),
          onHorizontalDragUpdate: (d) => at(d.localPosition.dx),
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              color: palette.chip,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Row(
              children: [
                for (var i = 1; i <= 5; i++)
                  Expanded(
                    child: Semantics(
                      button: true,
                      label: semanticsLabel(i),
                      child: Center(
                        child: i == value
                            ? Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: palette.knob,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.star_rounded,
                                  size: 26,
                                  color: Brand.coral,
                                ),
                              )
                            : Icon(
                                i < value
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                size: 22,
                                color: palette.foreground,
                              ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Paints the old background, then a circle of the new one growing from the
/// tapped star until it covers the whole screen.
class _RevealPainter extends CustomPainter {
  const _RevealPainter({
    required this.from,
    required this.to,
    required this.origin,
    required this.progress,
  });

  final Color from;
  final Color to;
  final Offset origin;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = from);
    if (progress <= 0) return;
    // The circle must reach the farthest corner to cover everything.
    final reach = [
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ].map((corner) => (corner - origin).distance).reduce(max);
    final radius = 22 + (reach - 22) * progress;
    canvas.drawCircle(origin, radius, Paint()..color = to);
  }

  @override
  bool shouldRepaint(_RevealPainter old) =>
      old.from != from ||
      old.to != to ||
      old.origin != origin ||
      old.progress != progress;
}
