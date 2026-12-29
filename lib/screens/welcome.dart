import 'package:material_ui/material_ui.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/pebble.dart';
import '../app_state.dart';
import 'auth.dart';
import 'prefs.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(vsync: this, duration: const Duration(seconds: 10))
    ..repeat();

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  /// In for 4 seconds, out for 6, the same rhythm as Long exhale.
  double _scale(double t) {
    final sec = t * 10;
    double ease(double p) => Curves.easeInOutSine.transform(p.clamp(0, 1));
    return sec < 4 ? 0.62 + 0.38 * ease(sec / 4) : 1 - 0.38 * ease((sec - 4) / 6);
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      backgroundColor: TarnColors.dark,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.28),
            radius: 0.9,
            colors: [TarnColors.darkRaised, TarnColors.dark],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              children: [
                Text('Tarn', style: heading(26, color: TarnColors.offWhite)),
                Expanded(
                  child: Center(
                    child: ExcludeSemantics(
                      child: AnimatedBuilder(
                        animation: _breath,
                        builder: (context, _) {
                          final s = still ? 0.86 : _scale(_breath.value);
                          return Transform.scale(
                            scale: s,
                            child: Pebble(family: Family.moss, size: 250, turn: _breath.value * 0.6, rings: true),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                Text(
                  'A calmer minute starts here',
                  textAlign: TextAlign.center,
                  style: heading(34, color: TarnColors.offWhite),
                ),
                const SizedBox(height: 12),
                Text(
                  'Pick a session, follow the shape, feel your breath slow down.',
                  textAlign: TextAlign.center,
                  style: body(16, color: TarnColors.offWhite.withValues(alpha: 0.72)),
                ),
                const SizedBox(height: 28),
                PrimaryButton(
                  label: 'Get started',
                  light: true,
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PrefsScreen())),
                ),
                if (AppScope.of(context).auth.available)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: TextButton(
                      onPressed: () => Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => const AuthScreen(onboarding: true, create: false))),
                      child: Text(
                        'I already have an account',
                        style: body(15, weight: 500, color: TarnColors.offWhite),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
