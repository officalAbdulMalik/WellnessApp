import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data.dart';
import '../theme.dart';

/// A library card: artwork, name, length and a save button.
class SessionCard extends StatelessWidget {
  const SessionCard({super.key, required this.session, required this.onOpen});

  final Session session;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = session;
    final locked = !app.canPlay(s);
    final saved = app.isSaved(s);
    return Semantics(
      button: true,
      label:
          '${s.name}, ${s.minutes} minutes, ${s.guide}${locked ? ', locked' : ''}',
      child: Material(
        color: s.family.card,
        borderRadius: BorderRadius.circular(26),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpen,
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [s.family.high, s.family.card],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 6,
                bottom: 58,
                child: ExcludeSemantics(
                  child: Image.asset(s.art, fit: BoxFit.contain),
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: IconButton(
                  tooltip: saved ? 'Remove from Saved' : 'Save',
                  onPressed: () => app.toggleSaved(s),
                  icon: Icon(
                    saved ? Icons.favorite : Icons.favorite_border,
                    color: saved ? s.family.deep : TarnColors.text,
                    size: 22,
                  ),
                ),
              ),
              if (locked)
                Positioned(
                  top: 14,
                  left: 14,
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: const Icon(
                      Icons.lock_outline,
                      size: 15,
                      color: TarnColors.text,
                    ),
                  ),
                ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: heading(19),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${s.minutes} min · ${s.guide}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: body(13, color: TarnColors.secondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
