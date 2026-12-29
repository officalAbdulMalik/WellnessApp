import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'data.dart';
import 'services/backend.dart';
import 'services/models.dart';
import 'services/purchases.dart';
import 'services/sound.dart';

/// App-wide state: who is signed in, their profile, and the services.
///
/// Guests are kept in [local]; signed-in people in [cloud].
class AppState extends ChangeNotifier {
  AppState({required this.auth, required this.local, required this.purchases, required this.sound, ProfileStore? cloud})
    : cloud = cloud ?? local;

  final AuthService auth;
  final ProfileStore local;
  final ProfileStore cloud;
  final PurchaseService purchases;
  final SoundService sound;

  Profile profile = Profile();
  Account? account;

  /// True when the last save did not reach the server.
  bool syncProblem = false;

  StreamSubscription<Account?>? _sub;

  /// Loads the guest profile and starts following sign-in changes.
  Future<void> start() async {
    profile = await local.load(null) ?? Profile();
    account = auth.current;
    if (account != null) await _adopt(account!);
    _sub = auth.changes.listen(_onAccount);
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _onAccount(Account? next) async {
    if (next?.uid == account?.uid) return;
    account = next;
    if (next == null) {
      profile = await local.load(null) ?? Profile();
    } else {
      await _adopt(next);
    }
    notifyListeners();
  }

  /// Signing in keeps what the guest saved and adds it to the account.
  Future<void> _adopt(Account a) async {
    final guest = profile;
    try {
      final stored = await cloud.load(a.uid);
      if (stored == null) {
        profile = guest.copy();
      } else {
        stored.saved.addAll(guest.saved);
        stored.unlocked = stored.unlocked || guest.unlocked;
        stored.goal ??= guest.goal;
        profile = stored;
      }
      profile.onboarded = true;
      await cloud.save(a.uid, profile);
      syncProblem = false;
    } on Object {
      syncProblem = true;
    }
  }

  void _changed() {
    notifyListeners();
    unawaited(_persist());
  }

  Future<void> _persist() async {
    try {
      if (account == null) {
        await local.save(null, profile);
      } else {
        await cloud.save(account!.uid, profile);
      }
      if (syncProblem) {
        syncProblem = false;
        notifyListeners();
      }
    } on Object {
      if (!syncProblem) {
        syncProblem = true;
        notifyListeners();
      }
    }
  }

  bool get onboarded => profile.onboarded;

  void finishOnboarding() {
    profile.onboarded = true;
    _changed();
  }

  // Preferences.

  String? get goal => profile.goal;

  String get length => profile.length;

  void setGoal(String? value) {
    profile.goal = value;
    _changed();
  }

  void setLength(String value) {
    profile.length = value;
    _changed();
  }

  void setSound(String value) {
    profile.sound = value;
    _changed();
  }

  void setVolume(double value) {
    profile.volume = value.clamp(0.0, 1.0);
    _changed();
  }

  void setVibrate(bool value) {
    profile.vibrate = value;
    _changed();
  }

  void setCaptions(bool value) {
    profile.captions = value;
    _changed();
  }

  // Saved sessions.

  bool isSaved(Session s) => profile.saved.contains(s.id);

  void toggleSaved(Session s) {
    if (!profile.saved.remove(s.id)) profile.saved.add(s.id);
    _changed();
  }

  // Locked sessions.

  bool get unlocked => profile.unlocked;

  bool canPlay(Session s) => s.free || profile.unlocked;

  void unlock() {
    profile.unlocked = true;
    _changed();
  }

  /// The session the centre Breathe button starts.
  Session get quickBreath => sessions[1];

  Future<void> recordCheckIn(Session s, String feeling) async {
    final entry = CheckIn(sessionId: s.id, feeling: feeling, at: DateTime.now());
    try {
      await (account == null ? local : cloud).addCheckIn(account?.uid, entry);
    } on Object {
      syncProblem = true;
      notifyListeners();
    }
  }

  // Account.

  Future<void> signUp(String email, String password) => auth.signUp(email.trim(), password);

  Future<void> signIn(String email, String password) => auth.signIn(email.trim(), password);

  Future<void> sendPasswordReset(String email) => auth.sendPasswordReset(email.trim());

  Future<void> signOut() => auth.signOut();

  Future<void> deleteAccount(String password) async {
    final uid = account?.uid;
    if (uid == null) return;
    // Check the password first so data is never removed for a failed delete.
    await auth.signIn(account!.email, password);
    try {
      await cloud.delete(uid);
    } on Object {
      throw const Failure('Your data could not be removed. Check your connection and try again.');
    }
    await auth.deleteAccount(password);
  }

  /// Forgets everything on this device and starts again as a new guest.
  Future<void> resetGuest() async {
    await local.delete(null);
    profile = Profile();
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

bool fitsLength(Session s, String length) => switch (length) {
  's' => s.minutes <= 5,
  'm' => s.minutes > 5 && s.minutes <= 15,
  'l' => s.minutes > 15,
  _ => true,
};
