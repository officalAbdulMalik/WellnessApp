import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'screens/welcome.dart';
import 'theme.dart';

void main() {
  runApp(TarnApp(state: AppState()));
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
        home: const WelcomeScreen(),
      ),
    );
  }
}
