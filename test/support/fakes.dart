import 'dart:async';

import 'package:tarn/app_state.dart';
import 'package:tarn/services/backend.dart';
import 'package:tarn/services/models.dart';
import 'package:tarn/services/purchases.dart';
import 'package:tarn/services/sound.dart';

/// An in-memory account system for tests.
class FakeAuth implements AuthService {
  final _users = <String, String>{};
  final _changes = StreamController<Account?>.broadcast();
  Account? _current;

  @override
  bool available = true;

  @override
  Account? get current => _current;

  @override
  Stream<Account?> get changes => _changes.stream;

  void _set(Account? a) {
    _current = a;
    _changes.add(a);
  }

  @override
  Future<void> signUp(String email, String password) async {
    if (_users.containsKey(email)) throw const Failure('An account with this email already exists. Try signing in.');
    _users[email] = password;
    _set(Account(uid: 'uid-$email', email: email));
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (_users[email] != password) throw const Failure('The email or password is not correct.');
    _set(Account(uid: 'uid-$email', email: email));
  }

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<void> signOut() async => _set(null);

  @override
  Future<void> deleteAccount(String password) async {
    _users.remove(_current?.email);
    _set(null);
  }
}

class MemoryStore implements ProfileStore {
  final profiles = <String?, Map<String, Object?>>{};
  final checkIns = <CheckIn>[];
  bool failing = false;

  @override
  Future<Profile?> load(String? uid) async {
    if (failing) throw StateError('offline');
    final m = profiles[uid];
    return m == null ? null : Profile.fromMap(m);
  }

  @override
  Future<void> save(String? uid, Profile profile) async {
    if (failing) throw StateError('offline');
    profiles[uid] = profile.toMap();
  }

  @override
  Future<void> addCheckIn(String? uid, CheckIn checkIn) async => checkIns.add(checkIn);

  @override
  Future<void> delete(String? uid) async => profiles.remove(uid);
}

class Harness {
  Harness({bool accounts = true}) {
    auth.available = accounts;
    state = AppState(auth: auth, local: local, cloud: cloud, purchases: purchases, sound: sound);
  }

  final auth = FakeAuth();
  final local = MemoryStore();
  final cloud = MemoryStore();
  final purchases = FakePurchases();
  final sound = SilentSound();
  late final AppState state;
}

/// Lets queued stream events and saves finish.
Future<void> settle() => Future<void>.delayed(Duration.zero);
