import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/pebble.dart';
import 'info.dart';

const _feelings = ['Calmer', 'About the same', 'Not great'];

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key, required this.session});

  final Session session;

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  String? _feel;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = widget.session;
    final saved = app.isSaved(s);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            children: [
              const Spacer(),
              ExcludeSemantics(child: Pebble(family: s.family, size: 150)),
              const SizedBox(height: 20),
              Text('How do you feel now?', textAlign: TextAlign.center, style: heading(30)),
              const SizedBox(height: 6),
              Text('${s.name} · ${s.minutes} min', style: body(15, color: TarnColors.secondary)),
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final f in _feelings)
                    ChoiceChipPill(label: f, selected: _feel == f, onTap: () => setState(() => _feel = f)),
                ],
              ),
              if (_feel == 'Not great') ...[
                const SizedBox(height: 16),
                Text(
                  'Thank you for saying so. Tarn is not medical care. If you need more support, reach out to someone you trust.',
                  textAlign: TextAlign.center,
                  style: body(14, color: TarnColors.secondary),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const InfoScreen(page: 'support'))),
                  child: const Text('Support resources'),
                ),
              ],
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () => app.toggleSaved(s),
                  icon: Icon(saved ? Icons.favorite : Icons.favorite_border),
                  label: Text(saved ? 'Saved' : 'Save this session'),
                  style: OutlinedButton.styleFrom(
                    shape: const StadiumBorder(),
                    foregroundColor: TarnColors.text,
                    textStyle: body(16, weight: 600),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              PrimaryButton(
                label: 'Done',
                onPressed: () {
                  if (_feel != null) app.recordCheckIn(s, _feel!);
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
