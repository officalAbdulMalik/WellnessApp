import 'package:material_ui/material_ui.dart';

/// One of the four colour families the artwork and cards use.
class Family {
  const Family(this.card, this.high, this.mid, this.deep);
  final Color card;
  final Color high;
  final Color mid;
  final Color deep;

  static const mist = Family(
    Color(0xFFC5DAE6),
    Color(0xFFE8F2F7),
    Color(0xFF8FB5CB),
    Color(0xFF3E6C87),
  );
  static const clay = Family(
    Color(0xFFEBC7B0),
    Color(0xFFFCE8DA),
    Color(0xFFDBA07C),
    Color(0xFFA65A38),
  );
  static const moss = Family(
    Color(0xFFC3D3B0),
    Color(0xFFEBF1DF),
    Color(0xFF9DB583),
    Color(0xFF4C6A39),
  );
  static const lilac = Family(
    Color(0xFFD3CBE6),
    Color(0xFFF0EBF8),
    Color(0xFFAEA1D4),
    Color(0xFF66579B),
  );
}

/// A step in a breathing pattern, for example In for 4 seconds.
class BreathStep {
  const BreathStep(this.word, this.seconds);
  final String word;
  final int seconds;
}

class Session {
  const Session({
    required this.id,
    required this.name,
    required this.category,
    required this.moments,
    required this.minutes,
    required this.guide,
    required this.free,
    required this.family,
    required this.steps,
    required this.tip,
    this.pattern,
  });

  final int id;
  final String name;
  final String category;
  final List<String> moments;
  final int minutes;
  final String guide;
  final bool free;
  final Family family;
  final List<String> steps;
  final String tip;
  final List<BreathStep>? pattern;

  String get art => 'assets/art/a${(id + 1).toString().padLeft(2, '0')}.webp';

  String get patternLabel => pattern == null
      ? ''
      : pattern!.map((p) => '${p.word} ${p.seconds}').join(' · ');

  /// Seconds in one full breath cycle, or 0 when there is no pattern.
  int get cycle =>
      pattern == null ? 0 : pattern!.fold(0, (a, p) => a + p.seconds);

  /// Total length in seconds, rounded to whole breath cycles.
  int get duration {
    final c = cycle;
    if (c == 0) return minutes * 60;
    final n = (minutes * 60 / c).round();
    return (n < 1 ? 1 : n) * c;
  }
}

const categories = ['All', 'Breathe', 'Calm', 'Sleep', 'Focus', 'Body'];
const goals = ['Calm', 'Sleep', 'Focus', 'Breathe'];

const sessions = <Session>[
  Session(
    id: 0,
    name: 'Box breath',
    category: 'Breathe',
    moments: ['Work break'],
    minutes: 4,
    guide: 'Sound only',
    free: true,
    family: Family.mist,
    pattern: [
      BreathStep('In', 4),
      BreathStep('Hold', 4),
      BreathStep('Out', 4),
      BreathStep('Hold', 4),
    ],
    steps: [
      'Breathe in as the shape grows.',
      'Hold while it is still.',
      'Breathe out as it shrinks.',
    ],
    tip: 'Skip the holds if they feel uncomfortable.',
  ),
  Session(
    id: 1,
    name: 'Long exhale',
    category: 'Breathe',
    moments: ['Evening', 'Commute'],
    minutes: 3,
    guide: 'Sound only',
    free: true,
    family: Family.clay,
    pattern: [BreathStep('In', 4), BreathStep('Out', 6)],
    steps: [
      'Breathe in through your nose.',
      'Let the out-breath be longer.',
      'Drop your shoulders.',
    ],
    tip: 'Never use this while driving.',
  ),
  Session(
    id: 2,
    name: 'Slow wave',
    category: 'Breathe',
    moments: ['Evening', 'In bed'],
    minutes: 5,
    guide: 'Sound only',
    free: false,
    family: Family.moss,
    pattern: [BreathStep('In', 4), BreathStep('Hold', 2), BreathStep('Out', 6)],
    steps: [
      'Rest a hand on your belly.',
      'Feel it rise and pause.',
      'Let it fall slowly.',
    ],
    tip: 'Breathe normally if you feel dizzy.',
  ),
  Session(
    id: 3,
    name: 'Arrive',
    category: 'Calm',
    moments: ['Morning', 'Work break'],
    minutes: 5,
    guide: 'Voice',
    free: true,
    family: Family.lilac,
    steps: [
      'Sit and feel your feet on the floor.',
      'Notice three sounds.',
      'Rest with your breath.',
    ],
    tip: 'Keep your eyes open if you prefer.',
  ),
  Session(
    id: 4,
    name: 'Name the feeling',
    category: 'Calm',
    moments: ['Evening'],
    minutes: 10,
    guide: 'Voice',
    free: false,
    family: Family.mist,
    steps: [
      'Notice what you feel.',
      'Give it a simple name.',
      'Let it be there without fixing it.',
    ],
    tip: 'Stop at any time if it feels like too much.',
  ),
  Session(
    id: 5,
    name: 'Let it pass',
    category: 'Calm',
    moments: ['Commute', 'Work break'],
    minutes: 8,
    guide: 'Voice',
    free: true,
    family: Family.clay,
    steps: [
      'Notice a thought.',
      'Picture it moving by.',
      'Come back to your breath.',
    ],
    tip: 'Use this as a passenger, never as the driver.',
  ),
  Session(
    id: 6,
    name: 'Lights low',
    category: 'Sleep',
    moments: ['In bed'],
    minutes: 5,
    guide: 'Voice',
    free: true,
    family: Family.moss,
    steps: [
      'Lie down and unclench your jaw.',
      'Let your hands go heavy.',
      'Follow a slow breath.',
    ],
    tip: 'Dim the screen and place the phone face down.',
  ),
  Session(
    id: 7,
    name: 'Rain on leaves',
    category: 'Sleep',
    moments: ['In bed'],
    minutes: 30,
    guide: 'Sound only',
    free: true,
    family: Family.lilac,
    steps: [
      'Get comfortable.',
      'Set the volume low.',
      'Let the sound fade behind you.',
    ],
    tip: 'Put the phone on a table, not under your pillow.',
  ),
  Session(
    id: 8,
    name: 'Drift down',
    category: 'Sleep',
    moments: ['In bed'],
    minutes: 10,
    guide: 'Voice',
    free: false,
    family: Family.mist,
    steps: [
      'Picture a quiet staircase.',
      'Take one step with each breath.',
      'Rest at the bottom.',
    ],
    tip: 'It is fine to fall asleep before the end.',
  ),
  Session(
    id: 9,
    name: 'One thing',
    category: 'Focus',
    moments: ['Morning', 'Work break'],
    minutes: 5,
    guide: 'Voice',
    free: true,
    family: Family.clay,
    steps: [
      'Choose one task.',
      'Take three slow breaths.',
      'Picture the first small step.',
    ],
    tip: 'Close other apps before you begin.',
  ),
  Session(
    id: 10,
    name: 'Quiet desk',
    category: 'Focus',
    moments: ['Work break'],
    minutes: 10,
    guide: 'Sound only',
    free: false,
    family: Family.moss,
    steps: [
      'Clear a small space.',
      'Start the sound.',
      'Work on one thing until it ends.',
    ],
    tip: 'Headphones help in a noisy room.',
  ),
  Session(
    id: 11,
    name: 'Head to toe',
    category: 'Body',
    moments: ['Evening', 'In bed'],
    minutes: 15,
    guide: 'Voice',
    free: false,
    family: Family.lilac,
    steps: [
      'Start at your forehead.',
      'Move slowly down your body.',
      'Soften each place you notice.',
    ],
    tip: 'Lie on your back or sit, whichever is easier.',
  ),
];
