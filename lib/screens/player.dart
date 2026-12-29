import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../breath.dart';
import '../data.dart';
import '../services/models.dart';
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

/// Sessions that are about one sound always start with it.
const _sessionSound = {7: 'Rain', 10: 'Hum'};

class _PlayerScreenState extends State<PlayerScreen> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const _leadIn = 3.0;

  late final Ticker _ticker = createTicker(_onTick);
  late AppState _app;
  bool _started = false;
  Duration _last = Duration.zero;
  double _lead = _leadIn;
  double _t = 0;
  double _clock = 0;
  double _ring1 = 0.62;
  double _ring2 = 0.62;
  bool _playing = true;
  bool _controls = true;
  bool _interrupted = false;
  bool _dim = false;
  bool _soundProblem = false;
  bool _soundOn = false;
  bool _sheetOpen = false;
  double _sinceTouch = 0;
  String _lastWord = '';
  late String _sound;

  Session get s => widget.session;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker.start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _app = AppScope.of(context);
    if (!_started) {
      _started = true;
      _sound = _sessionSound[s.id] ?? _app.profile.sound;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _app.sound.stop();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // A call or leaving the app pauses the session; it never resumes by itself.
    if (state != AppLifecycleState.resumed && _playing) {
      _app.sound.pause();
      setState(() {
        _playing = false;
        _interrupted = true;
        _controls = true;
        _dim = false;
      });
    }
  }

  Future<void> _startSound() async {
    final ok = await _app.sound.play(_sound, _app.profile.volume);
    if (!mounted) return;
    _soundOn = ok && _sound != 'Off';
    if (!_playing) await _app.sound.pause();
    if (mounted) setState(() => _soundProblem = !ok);
  }

  void _onTick(Duration now) {
    final dt = ((now - _last).inMicroseconds / 1e6).clamp(0.0, 0.1);
    _last = now;
    setState(() {
      _clock += dt;
      if (!_playing) return;
      if (_lead > 0) {
        _lead -= dt;
        if (_lead <= 0) _startSound();
        return;
      }
      _t += dt;
      _sinceTouch += dt;
      if (_controls && !_sheetOpen && _sinceTouch > 6) _controls = false;
      final frame = breathAt(s, _t);
      final a = (dt * 3.2).clamp(0.0, 1.0);
      _ring1 += (frame.scale - _ring1) * a;
      _ring2 += (frame.scale - _ring2) * a * 0.55;
      if (frame.word != _lastWord) {
        _lastWord = frame.word;
        if (frame.word.isNotEmpty && _app.profile.vibrate) HapticFeedback.selectionClick();
      }
      if (_t >= s.duration) _finish();
    });
  }

  void _finish() {
    _ticker.stop();
    _app.sound.stop();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => CheckInScreen(session: s)));
    });
  }

  void _toggle() {
    setState(() {
      _playing = !_playing;
      _interrupted = false;
      _controls = true;
      _sinceTouch = 0;
    });
    if (_lead > 0) return;
    if (_playing) {
      _soundOn ? _app.sound.resume() : _startSound();
    } else {
      _app.sound.pause();
    }
  }

  void _touch() {
    setState(() {
      if (_dim) {
        _dim = false;
        _controls = true;
      } else {
        _controls = !_controls || !_playing;
      }
      _sinceTouch = 0;
    });
  }

  void _pickSound(String name) {
    setState(() => _sound = name);
    _app.setSound(name);
    if (_lead <= 0) _startSound();
  }

  Future<void> _sheet(WidgetBuilder builder) async {
    setState(() {
      _sheetOpen = true;
      _controls = true;
    });
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: TarnColors.darkRaised,
      builder: (context) => Theme(
        data: ThemeData(brightness: Brightness.dark, useMaterial3: true, fontFamily: 'Inter'),
        child: SafeArea(
          child: Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 20), child: builder(context)),
        ),
      ),
    );
    if (mounted) {
      setState(() {
        _sheetOpen = false;
        _sinceTouch = 0;
      });
    }
  }

  void _openSound() {
    _sheet(
      (context) => StatefulBuilder(
        builder: (context, setSheet) {
          final p = _app.profile;
          final dim = TarnColors.offWhite.withValues(alpha: 0.65);
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Sound', style: heading(26, color: TarnColors.offWhite)),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final n in soundNames)
                    _DarkChip(
                      label: n,
                      selected: _sound == n,
                      onTap: () {
                        _pickSound(n);
                        setSheet(() {});
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Volume', style: body(14, weight: 600, color: dim)),
              Slider(
                value: p.volume,
                semanticFormatterCallback: (v) => '${(v * 100).round()} percent',
                activeColor: s.family.card,
                onChanged: (v) {
                  _app.setVolume(v);
                  _app.sound.setVolume(v);
                  setSheet(() {});
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Vibrate with each breath', style: body(16, color: TarnColors.offWhite)),
                value: p.vibrate,
                activeTrackColor: s.family.mid,
                activeThumbColor: TarnColors.offWhite,
                onChanged: (v) {
                  _app.setVibrate(v);
                  setSheet(() {});
                },
              ),
              if (s.guide == 'Voice')
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Show captions', style: body(16, color: TarnColors.offWhite)),
                  value: p.captions,
                  activeTrackColor: s.family.mid,
                  activeThumbColor: TarnColors.offWhite,
                  onChanged: (v) {
                    _app.setCaptions(v);
                    setSheet(() {});
                  },
                ),
            ],
          );
        },
      ),
    );
  }

  void _openSteps() {
    _sheet(
      (context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('What you will do', style: heading(26, color: TarnColors.offWhite)),
          const SizedBox(height: 14),
          for (final (i, step) in s.steps.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text('${i + 1}.  $step', style: body(17, color: TarnColors.offWhite)),
            ),
          const SizedBox(height: 6),
          Text(s.tip, style: body(14, color: TarnColors.offWhite.withValues(alpha: 0.65))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final leading = _lead > 0;
    final frame = leading ? const BreathFrame(0.62) : breathAt(s, _t);
    final remaining = clock(s.duration - _t);
    final String word;
    if (leading) {
      word = 'Get comfortable';
    } else if (!_playing) {
      word = _interrupted ? 'Paused while you were away' : 'Paused';
    } else if (frame.word.isNotEmpty) {
      word = frame.word;
    } else if (s.guide == 'Voice') {
      word = _app.profile.captions ? s.steps[(_t / (s.duration / 3)).floor().clamp(0, 2)] : '';
    } else {
      word = 'Listen';
    }
    final count = leading ? '${_lead.ceil().clamp(1, 3)}' : (_playing ? frame.count : '');
    final faded = TarnColors.offWhite.withValues(alpha: 0.6);

    return Scaffold(
      backgroundColor: TarnColors.dark,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _touch,
        child: Stack(
          children: [
            Positioned.fill(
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
                        _Fade(
                          visible: _controls,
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
                                    Text(s.name, style: body(16, weight: 600, color: TarnColors.offWhite)),
                                    Text(s.pattern != null ? s.patternLabel : s.guide, style: body(13, color: faded)),
                                  ],
                                ),
                              ),
                              RoundIcon(
                                icon: Icons.brightness_2_outlined,
                                label: 'Dim the screen',
                                dark: true,
                                onTap: () => setState(() {
                                  _dim = true;
                                  _controls = false;
                                }),
                              ),
                            ],
                          ),
                        ),
                        if (_soundProblem)
                          Semantics(
                            liveRegion: true,
                            child: Container(
                              margin: const EdgeInsets.only(top: 10),
                              padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Sound is unavailable. The shape still guides you.',
                                      style: body(14, color: TarnColors.offWhite),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _startSound,
                                    child: Text('Try again', style: body(14, weight: 600, color: s.family.card)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        Expanded(
                          child: Center(
                            child: ExcludeSemantics(
                              child: still
                                  ? Opacity(
                                      opacity: (0.4 + 0.6 * (frame.scale - 0.62) / 0.38).clamp(0.4, 1.0),
                                      child: Pebble(family: s.family, size: 250),
                                    )
                                  : Transform.scale(
                                      scale: frame.scale,
                                      child: Pebble(
                                        family: s.family,
                                        size: 280,
                                        turn: _clock * 0.09,
                                        rings: true,
                                        ring1: (_ring1 / frame.scale).clamp(0.9, 1.15),
                                        ring2: (_ring2 / frame.scale).clamp(0.85, 1.2),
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
                            style: heading(word.length > 12 ? 24 : 40, color: TarnColors.offWhite),
                          ),
                        ),
                        SizedBox(
                          height: 34,
                          child: ExcludeSemantics(
                            child: Text(
                              count,
                              style: body(22, weight: 500, color: TarnColors.offWhite.withValues(alpha: 0.7)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        _Fade(
                          visible: _controls,
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(2),
                                child: LinearProgressIndicator(
                                  value: (_t / s.duration).clamp(0.0, 1.0),
                                  minHeight: 3,
                                  backgroundColor: Colors.white.withValues(alpha: 0.12),
                                  color: s.family.card,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text('$remaining left', style: body(13, color: faded)),
                              const SizedBox(height: 14),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  RoundIcon(
                                    icon: Icons.format_list_numbered,
                                    label: 'Steps',
                                    dark: true,
                                    size: 52,
                                    onTap: _openSteps,
                                  ),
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
                                            _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                            size: 36,
                                            color: TarnColors.dark,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  RoundIcon(
                                    icon: _sound == 'Off' ? Icons.volume_off_outlined : Icons.volume_up_outlined,
                                    label: 'Sound',
                                    dark: true,
                                    size: 52,
                                    onTap: _openSound,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Dimming darkens everything; one tap anywhere brings it back.
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: _dim ? 0.72 : 0,
                  duration: const Duration(milliseconds: 400),
                  child: const ColoredBox(color: Colors.black),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Fade extends StatelessWidget {
  const _Fade({required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 300),
      child: IgnorePointer(
        ignoring: !visible,
        child: ExcludeSemantics(excluding: !visible, child: child),
      ),
    );
  }
}

class _DarkChip extends StatelessWidget {
  const _DarkChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? TarnColors.offWhite : Colors.white.withValues(alpha: 0.08),
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: body(15, weight: 500, color: selected ? TarnColors.dark : TarnColors.offWhite),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
