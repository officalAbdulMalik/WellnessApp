import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'backend.dart';
import 'models.dart';

/// Turns Firebase error codes into sentences a person can act on.
Failure authFailure(FirebaseAuthException e) {
  final message = switch (e.code) {
    'invalid-email' => 'That email address does not look right.',
    'email-already-in-use' => 'An account with this email already exists. Try signing in.',
    'weak-password' => 'Choose a password with at least 8 characters.',
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' ||
    'invalid-login-credentials' => 'The email or password is not correct.',
    'user-disabled' => 'This account has been turned off.',
    'too-many-requests' => 'Too many tries. Wait a few minutes, then try again.',
    'network-request-failed' => 'No connection. Check your internet and try again.',
    'requires-recent-login' => 'Sign in again, then repeat this step.',
    'operation-not-allowed' => 'Email sign-in is not turned on for this app yet.',
    _ => 'Something went wrong. Please try again.',
  };
  return Failure(message);
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService(this._auth);

  final FirebaseAuth _auth;

  Account? _account(User? u) => u == null ? null : Account(uid: u.uid, email: u.email ?? '');

  @override
  bool get available => true;

  @override
  Account? get current => _account(_auth.currentUser);

  @override
  Stream<Account?> get changes => _auth.authStateChanges().map(_account);

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on FirebaseAuthException catch (e) {
      throw authFailure(e);
    }
  }

  @override
  Future<void> signUp(String email, String password) =>
      _guard(() => _auth.createUserWithEmailAndPassword(email: email, password: password));

  @override
  Future<void> signIn(String email, String password) =>
      _guard(() => _auth.signInWithEmailAndPassword(email: email, password: password));

  @override
  Future<void> sendPasswordReset(String email) => _guard(() => _auth.sendPasswordResetEmail(email: email));

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> deleteAccount(String password) => _guard(() async {
    final user = _auth.currentUser;
    if (user == null) return;
    final email = user.email;
    if (email != null) {
      await user.reauthenticateWithCredential(EmailAuthProvider.credential(email: email, password: password));
    }
    await user.delete();
  });
}

/// Profiles live at `users/{uid}` and check-ins at
/// `users/{uid}/checkins/{id}`. See `firestore.rules`.
class FirestoreStore implements ProfileStore {
  FirestoreStore(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) => _db.collection('users').doc(uid);

  @override
  Future<Profile?> load(String? uid) async {
    if (uid == null) return null;
    final snap = await _doc(uid).get();
    final data = snap.data();
    return data == null ? null : Profile.fromMap(data);
  }

  @override
  Future<void> save(String? uid, Profile profile) async {
    if (uid == null) return;
    await _doc(uid).set({...profile.toMap(), 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
  }

  @override
  Future<void> addCheckIn(String? uid, CheckIn checkIn) async {
    if (uid == null) return;
    await _doc(uid).collection('checkins').add({...checkIn.toMap(), 'createdAt': FieldValue.serverTimestamp()});
  }

  @override
  Future<void> delete(String? uid) async {
    if (uid == null) return;
    final checkIns = await _doc(uid).collection('checkins').get();
    final batch = _db.batch();
    for (final d in checkIns.docs) {
      batch.delete(d.reference);
    }
    batch.delete(_doc(uid));
    await batch.commit();
  }
}
