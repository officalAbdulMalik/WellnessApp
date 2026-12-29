import 'package:flutter_test/flutter_test.dart';
import 'package:tarn/data.dart';
import 'package:tarn/services/models.dart';

import 'support/fakes.dart';

void main() {
  test('a guest profile is kept on the device and reloaded', () async {
    final h = Harness();
    await h.state.start();
    h.state.setGoal('Sleep');
    h.state.toggleSaved(sessions[3]);
    await settle();

    final again = Harness();
    again.local.profiles.addAll(h.local.profiles);
    await again.state.start();
    expect(again.state.goal, 'Sleep');
    expect(again.state.isSaved(sessions[3]), isTrue);
    expect(h.cloud.profiles, isEmpty);
  });

  test('signing up carries the guest profile into the account', () async {
    final h = Harness();
    await h.state.start();
    h.state.toggleSaved(sessions[1]);
    await h.state.signUp(' me@example.com ', 'longpassword');
    await settle();

    expect(h.state.account?.email, 'me@example.com');
    expect(h.cloud.profiles['uid-me@example.com']?['saved'], [1]);
    expect(h.state.onboarded, isTrue);
  });

  test('signing in merges guest saves with the stored account', () async {
    final h = Harness();
    h.cloud.profiles['uid-a@b.co'] = (Profile(goal: 'Focus', saved: {5}, unlocked: true)).toMap();
    await h.state.start();
    await h.auth.signUp('a@b.co', 'longpassword');
    await h.auth.signOut();
    await settle();
    h.state.toggleSaved(sessions[2]);

    await h.state.signIn('a@b.co', 'longpassword');
    await settle();
    expect(h.state.profile.saved, {2, 5});
    expect(h.state.goal, 'Focus');
    expect(h.state.unlocked, isTrue);
  });

  test('a wrong password is reported and nothing changes', () async {
    final h = Harness();
    await h.state.start();
    await h.auth.signUp('a@b.co', 'longpassword');
    await h.auth.signOut();
    await settle();
    await expectLater(h.state.signIn('a@b.co', 'nope'), throwsA(isA<Failure>()));
    expect(h.state.account, isNull);
  });

  test('signing out returns to the guest profile', () async {
    final h = Harness();
    await h.state.start();
    await h.state.signUp('a@b.co', 'longpassword');
    await settle();
    h.state.toggleSaved(sessions[7]);
    await settle();
    await h.state.signOut();
    await settle();
    expect(h.state.account, isNull);
    expect(h.state.isSaved(sessions[7]), isFalse);
    expect(h.cloud.profiles['uid-a@b.co']?['saved'], [7]);
  });

  test('deleting the account removes its data, but not with a wrong password', () async {
    final h = Harness();
    await h.state.start();
    await h.state.signUp('a@b.co', 'longpassword');
    await settle();
    await expectLater(h.state.deleteAccount('wrong'), throwsA(isA<Failure>()));
    expect(h.cloud.profiles.containsKey('uid-a@b.co'), isTrue);

    await h.state.deleteAccount('longpassword');
    await settle();
    expect(h.cloud.profiles.containsKey('uid-a@b.co'), isFalse);
    expect(h.state.account, isNull);
  });

  test('a failed save is flagged and clears after the next good save', () async {
    final h = Harness();
    await h.state.start();
    h.local.failing = true;
    h.state.setGoal('Calm');
    await settle();
    expect(h.state.syncProblem, isTrue);
    h.local.failing = false;
    h.state.setGoal('Sleep');
    await settle();
    expect(h.state.syncProblem, isFalse);
  });

  test('locked sessions open only after unlocking', () async {
    final h = Harness();
    await h.state.start();
    expect(h.state.canPlay(sessions[2]), isFalse);
    expect(h.state.canPlay(sessions[0]), isTrue);
    h.state.unlock();
    expect(h.state.canPlay(sessions[2]), isTrue);
  });

  test('a profile with odd stored values loads with safe defaults', () {
    final p = Profile.fromMap({
      'length': 'huge',
      'sound': 42,
      'volume': 9,
      'saved': [1, 'x', 2.0],
    });
    expect(p.length, 'any');
    expect(p.sound, 'Waves');
    expect(p.volume, 1.0);
    expect(p.saved, {1, 2});
  });
}
