import 'models.dart';

/// Sign-in. Implemented with Firebase Auth; a stand-in is used when Firebase
/// is not configured and in tests.
abstract class AuthService {
  /// False when accounts are not connected (guest mode only).
  bool get available;

  Account? get current;

  /// Emits whenever the person signs in or out.
  Stream<Account?> get changes;

  Future<void> signUp(String email, String password);

  Future<void> signIn(String email, String password);

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();

  /// Deletes the account. [password] re-confirms who is asking.
  Future<void> deleteAccount(String password);
}

/// Where a profile is kept: on the device for guests, in Firestore for
/// signed-in people.
abstract class ProfileStore {
  Future<Profile?> load(String? uid);

  Future<void> save(String? uid, Profile profile);

  Future<void> addCheckIn(String? uid, CheckIn checkIn);

  Future<void> delete(String? uid);
}

/// Used when Firebase is not configured: nobody can sign in.
class NoAuth implements AuthService {
  @override
  bool get available => false;

  @override
  Account? get current => null;

  @override
  Stream<Account?> get changes => const Stream.empty();

  static const _off = Failure('Accounts are not connected yet.');

  @override
  Future<void> signUp(String email, String password) async => throw _off;

  @override
  Future<void> signIn(String email, String password) async => throw _off;

  @override
  Future<void> sendPasswordReset(String email) async => throw _off;

  @override
  Future<void> signOut() async {}

  @override
  Future<void> deleteAccount(String password) async => throw _off;
}
