import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../breath.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/pebble.dart';
import 'checkin.dart';

/// Fades into the dark player so starting a session feels like the lights
/// going down.
Route<void> playerRoute(Session s) {
  return PageRouteBuilder(
    transitionDuration: const Duration(milliseconds: 600),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, _, _) => PlayerScreen(session: s),
    transitionsBuilder: (_, a, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
      child: child,
    ),
  );
}

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key, required this.session});

  final Session session;

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const _leadIn = 3.0;

  late final Ticker _ticker = createTicker(_onTick);
  Duration _last = Duration.zero;
  double _lead = _leadIn;
  double _t = 0;
  double _clock = 0;
  double _ring1 = 0.62;
  double _ring2 = 0.62;
  bool _playing = true;
  bool _controls = true;
  bool _interrupted = false;
  double _sinceTouch = 0;
  String _lastWord = '';

  Session get s => widget.session;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker.start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // A call or leaving the app pauses the session; it never resumes by itself.
    if (state != AppLifecycleState.resumed && _playing) {
      setState(() {
        _playing = false;
        _interrupted = true;
        _controls = true;
      });
    }
  }

  void _onTick(Duration now) {
    final dt = ((now - _last).inMicroseconds / 1e6).clamp(0.0, 0.1);
    _last = now;
    setState(() {
      _clock += dt;
      if (!_playing) return;
      if (_lead > 0) {
        _lead -= dt;
        return;
      }
      _t += dt;
      _sinceTouch += dt;
      if (_controls && _sinceTouch > 6) _controls = false;
      final frame = breathAt(s, _t);
      final a = (dt * 3.2).clamp(0.0, 1.0);
      _ring1 += (frame.scale - _ring1) * a;
      _ring2 += (frame.scale - _ring2) * a * 0.55;
      if (frame.word != _lastWord) {
        _lastWord = frame.word;
        if (frame.word.isNotEmpty) HapticFeedback.selectionClick();
      }
      if (_t >= s.duration) _finish();
    });
  }

  void _finish() {
    _ticker.stop();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => CheckInScreen(session: s)),
      );
    });
  }

  void _toggle() {
    setState(() {
      _playing = !_playing;
      _interrupted = false;
      _controls = true;
      _sinceTouch = 0;
    });
  }

  void _touch() {
    setState(() {
      _controls = !_controls || !_playing;
      _sinceTouch = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final leading = _lead > 0;
    final frame = leading ? const BreathFrame(0.62) : breathAt(s, _t);
    final remaining = clock(s.duration - _t);
    final word = leading
        ? 'Get comfortable'
        : !_playing
        ? (_interrupted ? 'Paused while you were away' : 'Paused')
        : frame.word.isNotEmpty
        ? frame.word
        : s.guide == 'Voice'
        ? s.steps[(_t / (s.duration / 3)).floor().clamp(0, 2)]
        : 'Listen';
    final count = leading
        ? '${_lead.ceil().clamp(1, 3)}'
        : (_playing ? frame.count : '');

    return Scaffold(
      backgroundColor: TarnColors.dark,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _touch,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.2),
              radius: 0.95,
              colors: [TarnColors.darkRaised, TarnColors.dark],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                children: [
                  AnimatedOpacity(
                    opacity: _controls ? 1 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: IgnorePointer(
                      ignoring: !_controls,
                      child: Row(
                        children: [
                          RoundIcon(
                            icon: Icons.close,
                            label: 'End session',
                            dark: true,
                            onTap: () => Navigator.of(context).pop(),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  s.name,
                                  style: body(
                                    16,
                                    weight: 600,
                                    color: TarnColors.offWhite,
                                  ),
                                ),
                                Text(
                                  s.pattern != null ? s.patternLabel : s.guide,
                                  style: body(
                                    13,
                                    color: TarnColors.offWhite.withValues(
                                      alpha: 0.6,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 44),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: ExcludeSemantics(
                        child: still
                            ? Opacity(
                                opacity:
                                    (0.4 + 0.6 * (frame.scale - 0.62) / 0.38)
                                        .clamp(0.4, 1.0),
                                child: Pebble(family: s.family, size: 250),
                              )
                            : Transform.scale(
                                scale: frame.scale,
                                child: Pebble(
                                  family: s.family,
                                  size: 280,
                                  turn: _clock * 0.09,
                                  rings: true,
                                  ring1: (_ring1 / frame.scale).clamp(
                                    0.9,
                                    1.15,
                                  ),
                                  ring2: (_ring2 / frame.scale).clamp(
                                    0.85,
                                    1.2,
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      word,
                      textAlign: TextAlign.center,
                      style: heading(
                        word.length > 12 ? 24 : 40,
                        color: TarnColors.offWhite,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 34,
                    child: ExcludeSemantics(
                      child: Text(
                        count,
                        style: body(
                          22,
                          weight: 500,
                          color: TarnColors.offWhite.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  AnimatedOpacity(
                    opacity: _controls ? 1 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: IgnorePointer(
                      ignoring: !_controls,
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: LinearProgressIndicator(
                              value: (_t / s.duration).clamp(0.0, 1.0),
                              minHeight: 3,
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.12,
                              ),
                              color: s.family.card,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$remaining left',
                            style: body(
                              13,
                              color: TarnColors.offWhite.withValues(alpha: 0.6),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Semantics(
                            button: true,
                            label: _playing ? 'Pause' : 'Resume',
                            child: Material(
                              color: TarnColors.offWhite,
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: _toggle,
                                child: SizedBox.square(
                                  dimension: 72,
                                  child: Icon(
                                    _playing
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    size: 36,
                                    color: TarnColors.dark,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
