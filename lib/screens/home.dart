import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/session_card.dart';
import 'detail.dart';
import 'player.dart';
import 'settings.dart';
import 'prefs.dart' show lengthChoices;

/// The shell with the three-item bar: Sessions, Breathe, Saved.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  void _open(Session s) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailScreen(session: s)));
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _tab,
          children: [
            _SessionsTab(onOpen: _open),
            _SavedTab(onOpen: _open, onBrowse: () => setState(() => _tab = 0)),
          ],
        ),
      ),
      bottomNavigationBar: _TabBar(
        tab: _tab,
        onTab: (i) => setState(() => _tab = i),
        onBreathe: () => Navigator.of(context).push(playerRoute(app.quickBreath)),
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.tab, required this.onTab, required this.onBreathe});

  final int tab;
  final ValueChanged<int> onTab;
  final VoidCallback onBreathe;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: SizedBox(
        height: 84,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              height: 66,
              decoration: BoxDecoration(
                color: TarnColors.surface,
                borderRadius: BorderRadius.circular(33),
                boxShadow: const [BoxShadow(color: Color(0x2617211C), blurRadius: 28, offset: Offset(0, 12))],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _TabItem(
                      icon: Icons.grid_view_rounded,
                      label: 'Sessions',
                      selected: tab == 0,
                      onTap: () => onTab(0),
                    ),
                  ),
                  const SizedBox(width: 92),
                  Expanded(
                    child: _TabItem(
                      icon: Icons.favorite_rounded,
                      label: 'Saved',
                      selected: tab == 1,
                      onTap: () => onTab(1),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              child: Semantics(
                button: true,
                label: 'Breathe. Start a three minute breathing session',
                child: Material(
                  color: TarnColors.primary,
                  shape: const CircleBorder(side: BorderSide(color: TarnColors.background, width: 5)),
                  elevation: 6,
                  shadowColor: TarnColors.primary,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onBreathe,
                    child: SizedBox.square(
                      dimension: 76,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.air_rounded, color: Colors.white, size: 26),
                          Text('Breathe', style: body(11, weight: 600, color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({required this.icon, required this.label, required this.selected, required this.onTap});

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? TarnColors.primary : TarnColors.secondary;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(33),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 2),
            Text(
              label,
              style: body(12, weight: selected ? 600 : 500, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionsTab extends StatefulWidget {
  const _SessionsTab({required this.onOpen});

  final ValueChanged<Session> onOpen;

  @override
  State<_SessionsTab> createState() => _SessionsTabState();
}

class _SessionsTabState extends State<_SessionsTab> {
  String _category = 'All';
  String _query = '';
  bool _picked = false;
  final Set<String> _moments = {};
  String _guide = 'All';
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear(AppState app) {
    _search.clear();
    app.setLength('any');
    setState(() {
      _category = 'All';
      _query = '';
      _picked = true;
      _moments.clear();
      _guide = 'All';
    });
  }

  void _openFilters(AppState app) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: TarnColors.background,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) {
          void change(VoidCallback fn) {
            setState(fn);
            setSheet(() {});
          }

          Widget label(String text) => Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 8),
            child: Text(text, style: body(14, weight: 600, color: TarnColors.secondary)),
          );

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Filters', style: heading(26)),
                  label('Moment'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final m in moments)
                        ChoiceChipPill(
                          label: m,
                          selected: _moments.contains(m),
                          onTap: () => change(() {
                            if (!_moments.remove(m)) _moments.add(m);
                          }),
                        ),
                    ],
                  ),
                  label('Length'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final e in lengthChoices.entries)
                        ChoiceChipPill(
                          label: e.value,
                          selected: app.length == e.key,
                          onTap: () => change(() => app.setLength(e.key)),
                        ),
                    ],
                  ),
                  label('Guide'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final g in const ['All', 'Voice', 'Sound only'])
                        ChoiceChipPill(label: g, selected: _guide == g, onTap: () => change(() => _guide = g)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () => change(() {
                          _moments.clear();
                          _guide = 'All';
                          app.setLength('any');
                        }),
                        child: const Text('Clear all'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PrimaryButton(label: 'Show sessions', onPressed: () => Navigator.of(context).pop()),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    // Start on the goal picked in onboarding until the person chooses a chip.
    final category = !_picked && app.goal != null ? app.goal! : _category;
    final q = _query.trim().toLowerCase();
    final filterCount = _moments.length + (app.length != 'any' ? 1 : 0) + (_guide != 'All' ? 1 : 0);
    final list = sessions.where((s) {
      if (category != 'All' && s.category != category) return false;
      if (!fitsLength(s, app.length)) return false;
      if (_guide != 'All' && s.guide != _guide) return false;
      if (_moments.isNotEmpty && !s.moments.any(_moments.contains)) return false;
      if (q.isEmpty) return true;
      return '${s.name} ${s.category} ${s.guide} ${s.moments.join(' ')}'.toLowerCase().contains(q);
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverList.list(
            children: [
              Row(
                children: [
                  Expanded(child: Text('Sessions', style: heading(34))),
                  IconButton(
                    tooltip: 'Settings',
                    onPressed: () =>
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
                    icon: const Icon(Icons.settings_outlined),
                  ),
                ],
              ),
              if (app.syncProblem)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'Not saved to your account yet. Check your connection.',
                    style: body(13, color: const Color(0xFF9B2C1F)),
                  ),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _search,
                      onChanged: (v) => setState(() => _query = v),
                      textInputAction: TextInputAction.search,
                      style: body(16),
                      decoration: InputDecoration(
                        hintText: 'Search sessions',
                        hintStyle: body(16, color: TarnColors.secondary),
                        prefixIcon: const Icon(Icons.search, color: TarnColors.secondary),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                icon: const Icon(Icons.close),
                                onPressed: () {
                                  _search.clear();
                                  setState(() => _query = '');
                                },
                              ),
                        filled: true,
                        fillColor: TarnColors.surface,
                        contentPadding: const EdgeInsets.symmetric(vertical: 14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(color: TarnColors.line),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(color: TarnColors.line),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Badge(
                    isLabelVisible: filterCount > 0,
                    label: Text('$filterCount'),
                    backgroundColor: TarnColors.primary,
                    child: IconButton.outlined(
                      tooltip: 'Filters',
                      onPressed: () => _openFilters(app),
                      icon: const Icon(Icons.tune),
                      style: IconButton.styleFrom(
                        minimumSize: const Size(52, 52),
                        backgroundColor: TarnColors.surface,
                        side: const BorderSide(color: TarnColors.line),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 68,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ChoiceChipPill(
                label: categories[i],
                selected: category == categories[i],
                onTap: () => setState(() {
                  _category = categories[i];
                  _picked = true;
                }),
              ),
            ),
          ),
        ),
        if (app.length != 'any')
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            sliver: SliverToBoxAdapter(
              child: Align(
                alignment: Alignment.centerLeft,
                child: InputChip(
                  label: Text(lengthChoices[app.length]!, style: body(14, weight: 500)),
                  onDeleted: () => app.setLength('any'),
                  deleteButtonTooltipMessage: 'Remove length filter',
                  backgroundColor: TarnColors.surface,
                  shape: const StadiumBorder(side: BorderSide(color: TarnColors.line)),
                ),
              ),
            ),
          ),
        if (list.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32, 24, 32, 140),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('No sessions match', style: heading(24)),
                  const SizedBox(height: 8),
                  Text(
                    'Try a different word or clear the filters.',
                    textAlign: TextAlign.center,
                    style: body(15, color: TarnColors.secondary),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(onPressed: () => _clear(app), child: const Text('Clear filters')),
                ],
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 130),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.76,
              ),
              itemCount: list.length,
              itemBuilder: (_, i) => SessionCard(session: list[i], onOpen: () => widget.onOpen(list[i])),
            ),
          ),
      ],
    );
  }
}

class _SavedTab extends StatelessWidget {
  const _SavedTab({required this.onOpen, required this.onBrowse});

  final ValueChanged<Session> onOpen;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final list = sessions.where(app.isSaved).toList();
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          sliver: SliverToBoxAdapter(child: Text('Saved', style: heading(34))),
        ),
        if (list.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32, 24, 32, 140),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.favorite_border, size: 40, color: TarnColors.secondary),
                  const SizedBox(height: 12),
                  Text('Nothing saved yet', style: heading(24)),
                  const SizedBox(height: 8),
                  Text(
                    'Tap the heart on a session to keep it here.',
                    textAlign: TextAlign.center,
                    style: body(15, color: TarnColors.secondary),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(onPressed: onBrowse, child: const Text('Browse sessions')),
                ],
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 130),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.76,
              ),
              itemCount: list.length,
              itemBuilder: (_, i) => SessionCard(session: list[i], onOpen: () => onOpen(list[i])),
            ),
          ),
      ],
    );
  }
}
