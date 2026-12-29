import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'player.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = session;
    final locked = !app.canPlay(s);
    final saved = app.isSaved(s);
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Container(
                  height: 380,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [s.family.high, s.family.card],
                    ),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(36),
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          top: 40,
                          child: Hero(
                            tag: 'art-${s.id}',
                            child: ExcludeSemantics(
                              child: Image.asset(s.art, fit: BoxFit.contain),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          left: 16,
                          child: RoundIcon(
                            icon: Icons.arrow_back,
                            label: 'Back',
                            onTap: () => Navigator.of(context).pop(),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 16,
                          child: RoundIcon(
                            icon: saved
                                ? Icons.favorite
                                : Icons.favorite_border,
                            label: saved ? 'Remove from Saved' : 'Save',
                            onTap: () => app.toggleSaved(s),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.category.toUpperCase(),
                        style: body(
                          12,
                          weight: 600,
                          color: s.family.deep,
                        ).copyWith(letterSpacing: 1.2),
                      ),
                      const SizedBox(height: 6),
                      Text(s.name, style: heading(34)),
                      const SizedBox(height: 8),
                      Text(
                        '${s.minutes} min · ${s.guide} · ${s.moments.join(', ')}',
                        style: body(15, color: TarnColors.secondary),
                      ),
                      if (s.pattern != null) ...[
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final p in s.pattern!)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: s.family.high,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  '${p.word} ${p.seconds}',
                                  style: body(14, weight: 600),
                                ),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 24),
                      Text('What you will do', style: heading(20)),
                      const SizedBox(height: 10),
                      for (final (i, step) in s.steps.indexed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 26,
                                height: 26,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: s.family.card,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '${i + 1}',
                                  style: body(13, weight: 600),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(step, style: body(16)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: TarnColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: TarnColors.line),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.info_outline,
                              size: 20,
                              color: TarnColors.secondary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                s.tip,
                                style: body(14, color: TarnColors.secondary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: PrimaryButton(
              label: locked ? 'Unlock to start' : 'Start',
              icon: locked ? Icons.lock_outline : Icons.play_arrow_rounded,
              onPressed: () {
                if (locked) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text(
                          'This session is locked. The paywall screen is not built yet.',
                        ),
                      ),
                    );
                } else {
                  Navigator.of(context).push(playerRoute(s));
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
