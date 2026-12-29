import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../services/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home.dart';

/// Sign in or create an account. With [onboarding] it ends at the library and
/// offers "Not now"; otherwise it closes back to where it was opened.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.onboarding = false, this.create = true});

  final bool onboarding;
  final bool create;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  late bool _create = widget.create;
  bool _busy = false;
  bool _hide = true;
  String? _error;
  String? _notice;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _emailOk => RegExp(r'^\S+@\S+\.\S+$').hasMatch(_email.text.trim());

  void _leave() {
    final app = AppScope.of(context);
    if (widget.onboarding) {
      app.finishOnboarding();
      Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false);
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _run(Future<void> Function(AppState app) action, {String? notice, bool leave = false}) async {
    final app = AppScope.of(context);
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      await action(app);
      if (!mounted) return;
      if (leave) {
        _leave();
      } else {
        setState(() => _notice = notice);
      }
    } on Failure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on Object {
      if (mounted) setState(() => _error = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _submit() {
    if (!_emailOk) {
      setState(() => _error = 'Enter your email address.');
      return;
    }
    if (_password.text.length < 8) {
      setState(() => _error = _create ? 'Choose a password with at least 8 characters.' : 'Enter your password.');
      return;
    }
    _run(
      (app) => _create ? app.signUp(_email.text, _password.text) : app.signIn(_email.text, _password.text),
      leave: true,
    );
  }

  void _reset() {
    if (!_emailOk) {
      setState(() => _error = 'Enter your email address first, then tap "Forgot password?" again.');
      return;
    }
    _run(
      (app) => app.sendPasswordReset(_email.text),
      notice: 'If an account exists for that email, a reset link is on its way.',
    );
  }

  InputDecoration _field(String label, {Widget? suffix}) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: TarnColors.line),
    );
    return InputDecoration(
      labelText: label,
      labelStyle: body(16, color: TarnColors.secondary),
      filled: true,
      fillColor: TarnColors.surface,
      border: border,
      enabledBorder: border,
      suffixIcon: suffix,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              Row(
                children: [
                  if (!widget.onboarding)
                    IconButton(
                      tooltip: 'Back',
                      onPressed: _busy ? null : () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back),
                    ),
                  const Spacer(),
                  if (widget.onboarding)
                    TextButton(
                      onPressed: _busy ? null : _leave,
                      child: Text('Not now', style: body(16, weight: 500, color: TarnColors.secondary)),
                    ),
                ],
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),
                        Text(_create ? 'Keep your sessions safe' : 'Welcome back', style: heading(32)),
                        const SizedBox(height: 8),
                        Text(
                          _create
                              ? 'Create an account so your saved sessions follow you to any phone.'
                              : 'Sign in to pick up your saved sessions.',
                          style: body(16, color: TarnColors.secondary),
                        ),
                        const SizedBox(height: 24),
                        TextField(
                          controller: _email,
                          enabled: !_busy,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          autocorrect: false,
                          textInputAction: TextInputAction.next,
                          style: body(16),
                          decoration: _field('Email'),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _password,
                          enabled: !_busy,
                          obscureText: _hide,
                          autofillHints: [_create ? AutofillHints.newPassword : AutofillHints.password],
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submit(),
                          style: body(16),
                          decoration: _field(
                            _create ? 'Password (8 or more characters)' : 'Password',
                            suffix: IconButton(
                              tooltip: _hide ? 'Show password' : 'Hide password',
                              onPressed: () => setState(() => _hide = !_hide),
                              icon: Icon(_hide ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                            ),
                          ),
                        ),
                        if (!_create)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(onPressed: _busy ? null : _reset, child: const Text('Forgot password?')),
                          ),
                        if (_error != null) _Banner(text: _error!, error: true),
                        if (_notice != null) _Banner(text: _notice!, error: false),
                        const SizedBox(height: 16),
                        PrimaryButton(
                          label: _busy ? 'One moment' : (_create ? 'Create account' : 'Sign in'),
                          onPressed: _busy ? null : _submit,
                        ),
                        const SizedBox(height: 8),
                        Center(
                          child: TextButton(
                            onPressed: _busy
                                ? null
                                : () => setState(() {
                                    _create = !_create;
                                    _error = null;
                                    _notice = null;
                                  }),
                            child: Text(_create ? 'I already have an account' : 'Create a new account'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text, required this.error});

  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final color = error ? const Color(0xFF9B2C1F) : TarnColors.primary;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(error ? Icons.error_outline : Icons.check_circle_outline, size: 20, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text, style: body(14, color: color, weight: 500)),
            ),
          ],
        ),
      ),
    );
  }
}
