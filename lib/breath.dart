import 'dart:math' as math;

import 'data.dart';

/// Where the guide shape is at a moment in a session.
class BreathFrame {
  const BreathFrame(
    this.scale, {
    this.word = '',
    this.count = '',
    this.progress = 0,
  });

  /// 0.62 at rest, 1.0 at a full breath.
  final double scale;
  final String word;
  final String count;
  final double progress;
}

double _ease(double p) => 0.5 - 0.5 * math.cos(math.pi * p.clamp(0, 1));

/// The shape for [session] at [t] seconds in. Pure, so it can be unit tested.
BreathFrame breathAt(Session session, double t) {
  final pattern = session.pattern;
  if (pattern == null) {
    if (session.guide == 'Voice') {
      return BreathFrame(0.8 + 0.09 * math.sin(t * 2 * math.pi / 11));
    }
    return BreathFrame(0.86 + 0.035 * math.sin(t * 2 * math.pi / 19));
  }
  var left = t % session.cycle;
  var held = 0.62;
  for (final step in pattern) {
    if (left < step.seconds) {
      final p = left / step.seconds;
      final scale = switch (step.word) {
        'In' => 0.62 + 0.38 * _ease(p),
        'Out' => 1 - 0.38 * _ease(p),
        _ => held,
      };
      return BreathFrame(
        scale,
        word: step.word,
        count: '${math.max(1, (step.seconds - left).ceil())}',
        progress: p,
      );
    }
    left -= step.seconds;
    if (step.word == 'In') held = 1;
    if (step.word == 'Out') held = 0.62;
  }
  return const BreathFrame(0.62);
}

String clock(double seconds) {
  final t = math.max(0, (seconds - 0.001).ceil());
  return '${t ~/ 60}:${(t % 60).toString().padLeft(2, '0')}';
}
