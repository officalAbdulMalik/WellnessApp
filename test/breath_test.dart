import 'package:flutter_test/flutter_test.dart';
import 'package:tarn/breath.dart';
import 'package:tarn/data.dart';

void main() {
  final box = sessions[0];
  final longExhale = sessions[1];

  test('durations round to whole breath cycles', () {
    expect(box.duration, 240);
    expect(longExhale.duration, 180);
    expect(sessions[2].duration % sessions[2].cycle, 0);
    expect(sessions[7].duration, 30 * 60);
  });

  test('long exhale grows for 4 seconds then shrinks for 6', () {
    expect(breathAt(longExhale, 0).scale, closeTo(0.62, 0.001));
    expect(breathAt(longExhale, 0).word, 'In');
    expect(breathAt(longExhale, 3.999).scale, closeTo(1, 0.001));
    expect(breathAt(longExhale, 4).word, 'Out');
    expect(breathAt(longExhale, 9.999).scale, closeTo(0.62, 0.001));
    expect(breathAt(longExhale, 10).word, 'In');
  });

  test('box breath holds full after In and empty after Out', () {
    expect(breathAt(box, 6).word, 'Hold');
    expect(breathAt(box, 6).scale, 1);
    expect(breathAt(box, 14).word, 'Hold');
    expect(breathAt(box, 14).scale, 0.62);
  });

  test('countdown shows whole seconds left in the step', () {
    expect(breathAt(longExhale, 0).count, '4');
    expect(breathAt(longExhale, 3.5).count, '1');
    expect(breathAt(longExhale, 4).count, '6');
  });

  test('clock formats minutes and seconds', () {
    expect(clock(180), '3:00');
    expect(clock(61.2), '1:02');
    expect(clock(0), '0:00');
  });
}
