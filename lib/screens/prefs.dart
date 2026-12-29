import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home.dart';

const lengthChoices = {
  'any': 'Any length',
  's': '5 min or less',
  'm': '6 to 15 min',
  'l': 'Over 15 min',
};

class PrefsScreen extends StatelessWidget {
  const PrefsScreen({super.key});

  void _done(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('Tarn', style: heading(22)),
                          const Spacer(),
                          TextButton(
                            onPressed: () => _done(context),
                            child: Text(
                              'Skip',
                              style: body(
                                16,
                                weight: 500,
                                color: TarnColors.secondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text('What would you like more of?', style: heading(30)),
                      const SizedBox(height: 16),
                      for (final g in goals)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _GoalRow(
                            label: g,
                            selected: app.goal == g,
                            onTap: () => app.setGoal(app.goal == g ? null : g),
                          ),
                        ),
                      const SizedBox(height: 14),
                      Text('How much time do you have?', style: heading(22)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final e in lengthChoices.entries)
                            ChoiceChipPill(
                              label: e.value,
                              selected: app.length == e.key,
                              onTap: () => app.setLength(e.key),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'You can change this any time with the filters.',
                        style: body(14, color: TarnColors.secondary),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              PrimaryButton(
                label: 'Show my sessions',
                onPressed: () => _done(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalRow extends StatelessWidget {
  const _GoalRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: TarnColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: selected ? TarnColors.primary : TarnColors.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                Expanded(child: Text(label, style: body(17, weight: 500))),
                AnimatedOpacity(
                  opacity: selected ? 1 : 0,
                  duration: const Duration(milliseconds: 150),
                  child: const Icon(
                    Icons.check_circle,
                    color: TarnColors.primary,
                    size: 24,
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
