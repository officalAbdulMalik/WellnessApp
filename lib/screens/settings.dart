import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data.dart';
import '../services/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'auth.dart';
import 'info.dart';
import 'paywall.dart';
import 'welcome.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  Future<void> _signOut(BuildContext context) async {
    final app = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await app.signOut();
    messenger.showSnackBar(const SnackBar(content: Text('You are signed out.')));
  }

  Future<void> _delete(BuildContext context) async {
    final app = AppScope.of(context);
    final nav = Navigator.of(context);
    final done = await showDialog<bool>(context: context, builder: (_) => const _DeleteDialog());
    if (done == true) {
      // Start again from the welcome screen as a new guest.
      await app.resetGuest();
      nav.pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const WelcomeScreen()), (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final account = app.account;
    return Scaffold(
      appBar: AppBar(backgroundColor: TarnColors.background, surfaceTintColor: Colors.transparent),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text('Settings', style: heading(34)),
          ),
          const _Label('Account'),
          _Group(
            children: [
              if (account != null) ...[
                _Row(
                  icon: Icons.person_outline,
                  title: account.email,
                  subtitle: app.syncProblem ? 'Not saved yet. Check your connection.' : 'Signed in',
                ),
                _Row(icon: Icons.logout, title: 'Sign out', onTap: () => _signOut(context)),
                _Row(icon: Icons.delete_outline, title: 'Delete account', danger: true, onTap: () => _delete(context)),
              ] else if (app.auth.available) ...[
                _Row(
                  icon: Icons.person_add_alt,
                  title: 'Create an account',
                  subtitle: 'Keep your saved sessions on any phone',
                  onTap: () => _push(context, const AuthScreen()),
                ),
                _Row(icon: Icons.login, title: 'Sign in', onTap: () => _push(context, const AuthScreen(create: false))),
              ] else
                const _Row(
                  icon: Icons.person_outline,
                  title: 'Guest',
                  subtitle: 'Accounts are not connected yet. Everything is kept on this phone.',
                ),
            ],
          ),
          const _Label('What would you like more of?'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final g in goals)
                ChoiceChipPill(label: g, selected: app.goal == g, onTap: () => app.setGoal(app.goal == g ? null : g)),
            ],
          ),
          const _Label('Sound'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final n in soundNames)
                ChoiceChipPill(label: n, selected: app.profile.sound == n, onTap: () => app.setSound(n)),
            ],
          ),
          const SizedBox(height: 12),
          _Group(
            children: [
              _Switch(title: 'Vibrate with each breath', value: app.profile.vibrate, onChanged: app.setVibrate),
              _Switch(
                title: 'Show captions in voice sessions',
                value: app.profile.captions,
                onChanged: app.setCaptions,
              ),
            ],
          ),
          const _Label('Subscription'),
          _Group(
            children: [
              if (app.unlocked)
                _Row(
                  icon: Icons.lock_open,
                  title: 'Every session is unlocked',
                  subtitle: 'Manage subscription',
                  onTap: () => _push(context, const InfoScreen(page: 'sub')),
                )
              else
                _Row(
                  icon: Icons.lock_outline,
                  title: 'Unlock every session',
                  onTap: () => _push(context, const PaywallScreen()),
                ),
            ],
          ),
          const _Label('Help'),
          _Group(
            children: [
              _Row(
                icon: Icons.favorite_border,
                title: 'Support resources',
                onTap: () => _push(context, const InfoScreen(page: 'support')),
              ),
              _Row(
                icon: Icons.mail_outline,
                title: 'Contact support',
                onTap: () => _push(context, const InfoScreen(page: 'contact')),
              ),
              _Row(
                icon: Icons.shield_outlined,
                title: 'Privacy',
                onTap: () => _push(context, const InfoScreen(page: 'privacy')),
              ),
              _Row(
                icon: Icons.description_outlined,
                title: 'Terms',
                onTap: () => _push(context, const InfoScreen(page: 'terms')),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Tarn is not medical care.',
            textAlign: TextAlign.center,
            style: body(13, color: TarnColors.secondary),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
      child: Semantics(
        header: true,
        child: Text(text, style: body(14, weight: 600, color: TarnColors.secondary)),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TarnColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: TarnColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, c) in children.indexed) ...[
            if (i > 0) const Divider(height: 1, indent: 52, color: TarnColors.line),
            c,
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.title, this.subtitle, this.onTap, this.danger = false});

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? const Color(0xFF9B2C1F) : TarnColors.text;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: body(16, weight: 500, color: color)),
      subtitle: subtitle == null ? null : Text(subtitle!, style: body(13, color: TarnColors.secondary)),
      trailing: onTap == null || danger ? null : const Icon(Icons.chevron_right, color: TarnColors.secondary),
      onTap: onTap,
      minTileHeight: 56,
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch({required this.title, required this.value, required this.onChanged});

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(title, style: body(16, weight: 500)),
      value: value,
      onChanged: onChanged,
      activeTrackColor: TarnColors.primary,
    );
  }
}

/// Asks for the password, then deletes the account and its data.
class _DeleteDialog extends StatefulWidget {
  const _DeleteDialog();

  @override
  State<_DeleteDialog> createState() => _DeleteDialogState();
}

class _DeleteDialogState extends State<_DeleteDialog> {
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final app = AppScope.of(context);
    final nav = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await app.deleteAccount(_password.text);
      nav.pop(true);
    } on Failure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on Object {
      if (mounted) setState(() => _error = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Delete your account?', style: heading(24)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('This removes your account, saved sessions and check-ins. It cannot be undone.', style: body(15)),
          const SizedBox(height: 14),
          TextField(
            controller: _password,
            enabled: !_busy,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder()),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(_error!, style: body(14, color: const Color(0xFF9B2C1F))),
            ),
        ],
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.of(context).pop(false), child: const Text('Keep account')),
        TextButton(
          onPressed: _busy ? null : _confirm,
          style: TextButton.styleFrom(foregroundColor: const Color(0xFF9B2C1F)),
          child: Text(_busy ? 'Deleting' : 'Delete'),
        ),
      ],
    );
  }
}
