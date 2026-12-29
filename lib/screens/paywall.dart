import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data.dart';
import '../services/purchases.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/pebble.dart';
import 'info.dart';
import 'player.dart';

/// The one paywall. [session] is the locked session that led here, if any.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key, this.session});

  final Session? session;

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  List<Plan> _plans = placeholderPlans;
  String _plan = yearlyId;
  bool _busy = false;
  bool _loaded = false;
  bool _justUnlocked = false;
  String? _problem;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      AppScope.of(context).purchases.plans().then((p) {
        if (mounted) setState(() => _plans = p);
      });
    }
  }

  Future<void> _go(Future<PurchaseResult> Function(PurchaseService p) action) async {
    final app = AppScope.of(context);
    setState(() {
      _busy = true;
      _problem = null;
    });
    PurchaseResult result;
    try {
      result = await action(app.purchases);
    } on Object {
      result = PurchaseResult.failed;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      switch (result) {
        case PurchaseResult.unlocked:
          app.unlock();
          _justUnlocked = true;
        case PurchaseResult.failed:
          _problem = 'The purchase did not go through. You have not been charged.';
        case PurchaseResult.nothingToRestore:
          _problem = 'No purchases found to restore.';
        case PurchaseResult.cancelled:
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = widget.session;
    final family = s?.family ?? Family.moss;
    if (app.unlocked) return _Unlocked(session: s, fresh: _justUnlocked);

    final locked = sessions.where((x) => !x.free).length;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: 'Close',
                  onPressed: _busy ? null : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: ExcludeSemantics(child: Pebble(family: family, size: 120)),
                      ),
                      const SizedBox(height: 12),
                      Text('Unlock every session', style: heading(32)),
                      const SizedBox(height: 8),
                      Text(
                        s == null
                            ? 'Open all ${sessions.length} sessions, including the $locked locked ones.'
                            : '${s.name} is one of $locked locked sessions. Open them all.',
                        style: body(16, color: TarnColors.secondary),
                      ),
                      const SizedBox(height: 18),
                      for (final p in _plans)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _PlanRow(
                            plan: p,
                            selected: _plan == p.id,
                            onTap: _busy ? null : () => setState(() => _plan = p.id),
                          ),
                        ),
                      if (_problem != null)
                        Semantics(
                          liveRegion: true,
                          child: Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(top: 4),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0x149B2C1F),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(_problem!, style: body(14, weight: 500, color: const Color(0xFF9B2C1F))),
                          ),
                        ),
                      const SizedBox(height: 8),
                      Text(
                        'The plan renews until you cancel. Cancel any time in your store account.',
                        style: body(13, color: TarnColors.secondary),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              PrimaryButton(
                label: _busy ? 'One moment' : 'Continue',
                onPressed: _busy ? null : () => _go((p) => p.buy(_plan)),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  TextButton(
                    onPressed: _busy ? null : () => _go((p) => p.restore()),
                    child: const Text('Restore purchases'),
                  ),
                  TextButton(
                    onPressed: () =>
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const InfoScreen(page: 'terms'))),
                    child: const Text('Terms'),
                  ),
                  TextButton(
                    onPressed: () =>
                        Navigator.of(context)
                            .push(MaterialPageRoute(builder: (_) => const InfoScreen(page: 'privacy'))),
                    child: const Text('Privacy'),
                  ),
                  // Only in debug builds, so testers can reach locked sessions
                  // before the store products exist.
                  if (kDebugMode)
                    TextButton(
                      onPressed: () => setState(() {
                        app.unlock();
                        _justUnlocked = true;
                      }),
                      child: const Text('Unlock for testing'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({required this.plan, required this.selected, required this.onTap});

  final Plan plan;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: TarnColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: selected ? TarnColors.primary : TarnColors.line, width: selected ? 2 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  selected ? Icons.radio_button_checked : Icons.radio_button_off,
                  color: selected ? TarnColors.primary : TarnColors.secondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(plan.title, style: body(17, weight: 600)),
                      if (plan.note != null) Text(plan.note!, style: body(13, color: TarnColors.primary, weight: 500)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(plan.price, style: body(16, weight: 600)),
                    Text(plan.period, style: body(13, color: TarnColors.secondary)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Unlocked extends StatelessWidget {
  const _Unlocked({required this.session, required this.fresh});

  final Session? session;
  final bool fresh;

  @override
  Widget build(BuildContext context) {
    final s = session;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            children: [
              const Spacer(),
              ExcludeSemantics(child: Pebble(family: s?.family ?? Family.moss, size: 170)),
              const SizedBox(height: 20),
              Text('Every session is yours', textAlign: TextAlign.center, style: heading(32)),
              const SizedBox(height: 8),
              Text(
                fresh ? 'Thank you. Nothing is locked any more.' : 'Nothing is locked on this account.',
                textAlign: TextAlign.center,
                style: body(16, color: TarnColors.secondary),
              ),
              const Spacer(),
              if (s != null) ...[
                PrimaryButton(
                  label: 'Start ${s.name}',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () => Navigator.of(context).pushReplacement(playerRoute(s)),
                ),
                const SizedBox(height: 4),
                TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Not now')),
              ] else
                PrimaryButton(label: 'Done', onPressed: () => Navigator.of(context).pop()),
            ],
          ),
        ),
      ),
    );
  }
}
