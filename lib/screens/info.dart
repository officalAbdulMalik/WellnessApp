import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Text for the simple information pages. Bracketed lines are placeholders
/// to replace before launch.
const infoPages = <String, (String, String, String)>{
  'support': (
    'Support resources',
    'Tarn is not medical care. If you are in danger or thinking about harming yourself, contact your local emergency number or a crisis line now.',
    '[LOCAL CRISIS LINE AND EMERGENCY NUMBER]',
  ),
  'contact': ('Contact support', 'Tell us what happened and which session you were using.', '[SUPPORT EMAIL]'),
  'privacy': ('Privacy', 'Your privacy policy goes here.', '[PRIVACY POLICY TEXT]'),
  'terms': ('Terms', 'Your terms of use go here.', '[TERMS OF USE TEXT]'),
  'sub': ('Manage subscription', 'Your plan, renewal date and the way to cancel go here.', '[SUBSCRIPTION DETAILS]'),
};

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key, required this.page});

  final String page;

  @override
  Widget build(BuildContext context) {
    final (title, text, placeholder) = infoPages[page]!;
    return Scaffold(
      appBar: AppBar(backgroundColor: TarnColors.background, surfaceTintColor: Colors.transparent),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Text(title, style: heading(32)),
          const SizedBox(height: 14),
          Text(text, style: body(17, height: 1.5)),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: TarnColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: TarnColors.line),
            ),
            child: Text(placeholder, style: body(15, weight: 600, color: TarnColors.secondary)),
          ),
        ],
      ),
    );
  }
}
