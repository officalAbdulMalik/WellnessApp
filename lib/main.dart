import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_state.dart';
import 'firebase_options.dart';
import 'screens/home.dart';
import 'screens/welcome.dart';
import 'services/backend.dart';
import 'services/firebase_backend.dart';
import 'services/local_store.dart';
import 'services/purchases.dart';
import 'services/sound.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final local = LocalStore(await SharedPreferences.getInstance());

  // Firebase is optional: without settings, or if it fails to start, the app
  // runs in guest mode and keeps everything on the device.
  AuthService auth = NoAuth();
  ProfileStore? cloud;
  final options = DefaultFirebaseOptions.currentPlatform;
  if (options != null) {
    try {
      await Firebase.initializeApp(options: options);
      auth = FirebaseAuthService(FirebaseAuth.instance);
      cloud = FirestoreStore(FirebaseFirestore.instance);
    } on Object catch (e) {
      debugPrint('Firebase did not start, using guest mode: $e');
    }
  }

  final mobile =
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);
  final state = AppState(
    auth: auth,
    local: local,
    cloud: cloud,
    purchases: mobile ? StorePurchases() : FakePurchases(),
    sound: LoopSound(),
  );
  await state.start();
  runApp(TarnApp(state: state));
}

class TarnApp extends StatelessWidget {
  const TarnApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'Tarn',
        debugShowCheckedModeBanner: false,
        theme: tarnTheme(),
        home: state.onboarded ? const HomeScreen() : const WelcomeScreen(),
      ),
    );
  }
}
