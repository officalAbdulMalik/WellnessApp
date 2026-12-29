import 'package:material_ui/material_ui.dart';

import 'data.dart';

/// App-wide state. Held in memory for now; persistence comes later.
class AppState extends ChangeNotifier {
  String? goal;
  String length =
      'any'; // 'any', 's' (5 min or less), 'm' (6 to 15), 'l' (over 15)
  bool unlocked = false;
  final Set<int> saved = {};

  void setGoal(String? value) {
    goal = value;
    notifyListeners();
  }

  void setLength(String value) {
    length = value;
    notifyListeners();
  }

  bool isSaved(Session s) => saved.contains(s.id);

  void toggleSaved(Session s) {
    if (!saved.remove(s.id)) saved.add(s.id);
    notifyListeners();
  }

  bool canPlay(Session s) => s.free || unlocked;

  void unlock() {
    unlocked = true;
    notifyListeners();
  }

  /// The session the centre Breathe button starts.
  Session get quickBreath => sessions[1];
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

bool fitsLength(Session s, String length) => switch (length) {
  's' => s.minutes <= 5,
  'm' => s.minutes > 5 && s.minutes <= 15,
  'l' => s.minutes > 15,
  _ => true,
};
