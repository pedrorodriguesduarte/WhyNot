import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:why_not/core/network/api_exception.dart';
import 'package:why_not/core/theme/app_colors.dart';
import 'package:why_not/features/session/session_controller.dart';
import 'package:why_not/core/utils/labels.dart';
import 'package:why_not/shared/widgets/common.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text.rich(
              TextSpan(
                text: 'WHY NOT',
                style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w800, letterSpacing: -1),
                children: const [TextSpan(text: '?', style: TextStyle(color: AppColors.accent))],
              ),
            ),
            const SizedBox(height: 18),
            const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: AppColors.accent)),
          ],
        ),
      ),
    );
  }
}

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      await ref.read(sessionProvider.notifier).login(_email.text.trim(), _password.text);
    } on ApiException catch (error) {
      if (mounted) showAppMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
          children: [
            Text.rich(
              TextSpan(
                text: 'WHY NOT',
                style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800, letterSpacing: -1.2),
                children: const [TextSpan(text: '?', style: TextStyle(color: AppColors.accent))],
              ),
            ),
            const SizedBox(height: 8),
            Text(AppLocalizations.of(context).loginSubtitle, style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 36),
            TextField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: AppLocalizations.of(context).email)),
            const SizedBox(height: 12),
            TextField(controller: _password, obscureText: true, decoration: InputDecoration(labelText: AppLocalizations.of(context).password)),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: () => context.push('/forgot'), child: Text(AppLocalizations.of(context).forgotPassword)),
            ),
            const SizedBox(height: 12),
            WhyNotButton(label: AppLocalizations.of(context).signIn, loading: _loading, onPressed: _submit),
            const SizedBox(height: 18),
            Center(
              child: TextButton(
                onPressed: () => context.push('/register'),
                child: Text.rich(
                  TextSpan(
                    text: AppLocalizations.of(context).noAccount,
                    style: const TextStyle(color: AppColors.muted, fontSize: 13, fontWeight: FontWeight.w500),
                    children: [
                      TextSpan(
                        text: AppLocalizations.of(context).createOneNow,
                        style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700),
                      ),
                    ],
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

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  DateTime? _birthDate;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(now.year - 100),
      lastDate: DateTime(now.year - 13, now.month, now.day),
      helpText: AppLocalizations.of(context).birthDate,
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  Future<void> _submit() async {
    if (_birthDate == null) {
      showAppMessage(context, AppLocalizations.of(context).needBirthDate);
      return;
    }
    setState(() => _loading = true);
    final date = _birthDate!;
    final birth =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    try {
      await ref.read(sessionProvider.notifier).register(
            name: _name.text.trim(),
            username: _username.text.trim().toLowerCase(),
            email: _email.text.trim(),
            password: _password.text,
            birthDate: birth,
          );
    } on ApiException catch (error) {
      if (mounted) showAppMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final birthLabel = _birthDate == null
        ? l10n.birthDate
        : '${_birthDate!.day.toString().padLeft(2, '0')}/${_birthDate!.month.toString().padLeft(2, '0')}/${_birthDate!.year}';
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          Text(l10n.createAccount, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(l10n.registerHint, style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 28),
          TextField(controller: _name, textCapitalization: TextCapitalization.words, decoration: InputDecoration(labelText: l10n.name)),
          const SizedBox(height: 12),
          TextField(controller: _username, decoration: InputDecoration(labelText: l10n.username)),
          const SizedBox(height: 12),
          TextField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: l10n.email)),
          const SizedBox(height: 12),
          TextField(controller: _password, obscureText: true, decoration: InputDecoration(labelText: l10n.password)),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _pickDate,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              foregroundColor: AppColors.white,
              side: const BorderSide(color: AppColors.line),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(birthLabel),
          ),
          const SizedBox(height: 20),
          WhyNotButton(label: l10n.continueAction, loading: _loading, onPressed: _submit),
        ],
      ),
    );
  }
}

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _email = TextEditingController();
  String? _message;
  String? _devToken;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      final result = await ref.read(apiProvider).forgotPassword(_email.text.trim());
      setState(() {
        _message = result['message'] as String?;
        _devToken = result['resetToken'] as String?;
      });
    } on ApiException catch (error) {
      if (mounted) showAppMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(AppLocalizations.of(context).forgotTitle, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(AppLocalizations.of(context).forgotHint, style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 28),
          TextField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: AppLocalizations.of(context).email)),
          const SizedBox(height: 20),
          WhyNotButton(label: AppLocalizations.of(context).send, loading: _loading, onPressed: _submit),
          if (_message != null) ...[
            const SizedBox(height: 20),
            Text(_message!, style: const TextStyle(color: AppColors.muted, height: 1.4)),
          ],
          if (_devToken != null) ...[
            const SizedBox(height: 12),
            Text(AppLocalizations.of(context).forgotDev, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
            const SizedBox(height: 12),
            WhyNotButton(
              label: AppLocalizations.of(context).resetPassword,
              secondary: true,
              onPressed: () => context.push('/reset?token=$_devToken'),
            ),
          ],
        ],
      ),
    );
  }
}

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, this.initialToken});

  final String? initialToken;

  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  late final TextEditingController _token;
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _token = TextEditingController(text: widget.initialToken ?? '');
  }

  @override
  void dispose() {
    _token.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      await ref.read(apiProvider).resetPassword(_token.text.trim(), _password.text);
      if (!mounted) return;
      showAppMessage(context, AppLocalizations.of(context).passwordUpdated);
      context.go('/login');
    } on ApiException catch (error) {
      if (mounted) showAppMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(AppLocalizations.of(context).newPassword, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
          const SizedBox(height: 28),
          TextField(controller: _token, decoration: InputDecoration(labelText: AppLocalizations.of(context).code)),
          const SizedBox(height: 12),
          TextField(controller: _password, obscureText: true, decoration: InputDecoration(labelText: AppLocalizations.of(context).newPassword)),
          const SizedBox(height: 20),
          WhyNotButton(label: AppLocalizations.of(context).savePassword, loading: _loading, onPressed: _submit),
        ],
      ),
    );
  }
}
