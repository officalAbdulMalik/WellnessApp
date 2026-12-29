import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase settings for each platform.
///
/// These are placeholders. Fill them from the Firebase console (Project
/// settings, Your apps), or replace this file by running
/// `flutterfire configure`. Until then the app runs in guest mode.
class DefaultFirebaseOptions {
  static const _projectId = '';
  static const _messagingSenderId = '';
  static const _storageBucket = '';

  static const _androidApiKey = '';
  static const _androidAppId = '';

  static const _iosApiKey = '';
  static const _iosAppId = '';
  static const _iosBundleId = 'com.tarn.tarn';

  static const _webApiKey = '';
  static const _webAppId = '';
  static const _webAuthDomain = '';

  /// The settings for the platform the app is running on, or null when they
  /// have not been filled in.
  static FirebaseOptions? get currentPlatform {
    if (_projectId.isEmpty) return null;
    if (kIsWeb) {
      if (_webAppId.isEmpty) return null;
      return const FirebaseOptions(
        apiKey: _webApiKey,
        appId: _webAppId,
        messagingSenderId: _messagingSenderId,
        projectId: _projectId,
        authDomain: _webAuthDomain,
        storageBucket: _storageBucket,
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        if (_androidAppId.isEmpty) return null;
        return const FirebaseOptions(
          apiKey: _androidApiKey,
          appId: _androidAppId,
          messagingSenderId: _messagingSenderId,
          projectId: _projectId,
          storageBucket: _storageBucket,
        );
      case TargetPlatform.iOS:
        if (_iosAppId.isEmpty) return null;
        return const FirebaseOptions(
          apiKey: _iosApiKey,
          appId: _iosAppId,
          messagingSenderId: _messagingSenderId,
          projectId: _projectId,
          storageBucket: _storageBucket,
          iosBundleId: _iosBundleId,
        );
      default:
        return null;
    }
  }
}
