import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/l10n/strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/brand.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/surfaces.dart';
import '../data/app_state.dart';
import 'home_shell.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _signUp = false;
  bool _obscure = true;
  bool _loading = false;
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _clearErrors() {
    setState(() {
      _nameError = null;
      _emailError = null;
      _passwordError = null;
      _confirmError = null;
    });
    context.read<AppState>().clearAuthError();
  }

  bool _validate(Strings strings) {
    _clearErrors();
    var valid = true;
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (_signUp && _nameController.text.trim().isEmpty) {
      _nameError = strings.t('auth.error.name');
      valid = false;
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      _emailError = strings.t('auth.error.email');
      valid = false;
    }
    if (password.length < 8) {
      _passwordError = strings.t('auth.error.password');
      valid = false;
    }
    if (_signUp && password != _confirmController.text) {
      _confirmError = strings.t('auth.error.match');
      valid = false;
    }
    setState(() {});
    return valid;
  }

  Future<void> _submit() async {
    final strings = Strings.of(context);
    if (!_validate(strings)) return;
    final state = context.read<AppState>();
    setState(() => _loading = true);
    final success = _signUp
        ? await state.signUp(
            name: _nameController.text,
            email: _emailController.text,
            password: _passwordController.text,
          )
        : await state.signIn(
            email: _emailController.text,
            password: _passwordController.text,
          );
    if (!mounted) return;
    setState(() => _loading = false);
    if (success) _goHome();
  }

  Future<void> _demo() async {
    final state = context.read<AppState>();
    setState(() => _loading = true);
    await state.exploreDemoFarm();
    if (!mounted) return;
    setState(() => _loading = false);
    _goHome();
  }

  Future<void> _guest() async {
    final state = context.read<AppState>();
    setState(() => _loading = true);
    await state.continueAsGuest();
    if (!mounted) return;
    setState(() => _loading = false);
    _goHome();
  }

  void _goHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeShell()),
      (route) => false,
    );
  }

  Future<void> _openRecovery() async {
    final strings = Strings.of(context);
    final emailController = TextEditingController(text: _emailController.text);
    final result = await showModalBottomSheet<PasswordResetResult>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: AppSpace.xl,
            right: AppSpace.xl,
            top: AppSpace.xl,
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom + AppSpace.xl,
          ),
          child: StatefulBuilder(
            builder: (context, setSheetState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(strings.t('auth.recover.title'), style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: AppSpace.sm),
                  Text(strings.t('auth.recover.body'), style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: AppSpace.lg),
                  TextField(
                    controller: emailController,
                    style: AppInputs.text,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: strings.t('auth.email'),
                      prefixIcon: const Icon(Icons.mail_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  PrimaryButton(
                    label: strings.t('auth.recover.action'),
                    onPressed: () async {
                      Navigator.of(sheetContext).pop(
                        await context.read<AppState>().requestPasswordReset(
                              emailController.text,
                            ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpace.md),
                ],
              );
            },
          ),
        );
      },
    );
    if (!mounted || result == null) return;
    final state = context.read<AppState>();
    final message = switch (result) {
      PasswordResetResult.sent => strings.t('auth.recover.sent'),
      PasswordResetResult.localAccountFound => strings.t('auth.recover.found'),
      PasswordResetResult.failed => state.authError ?? strings.t('auth.recover.failed'),
      PasswordResetResult.notFound => strings.t('auth.recover.missing'),
    };
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.t('auth.recover.title')),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(strings.t('common.close')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final state = context.watch<AppState>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl, vertical: AppSpace.xl),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(child: BrandLogo(size: 52, showBackground: false)),
                    const SizedBox(height: AppSpace.xxl),
                    Center(
                      child: Text(
                        strings.t(_signUp ? 'auth.signUp.title' : 'auth.signIn.title'),
                        style: theme.textTheme.headlineMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: AppSpace.sm),
                    Center(
                      child: Text(
                        strings.t(_signUp ? 'auth.signUp.subtitle' : 'auth.signIn.subtitle'),
                        style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.secondary),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: AppSpace.xl),
                    if (_signUp) ...[
                      LabeledField(
                        label: strings.t('auth.name'),
                        requiredField: true,
                        error: _nameError,
                        child: TextFormField(
                          controller: _nameController,
                          style: AppInputs.text,
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            hintText: strings.t('auth.name.hint'),
                            prefixIcon: const Icon(Icons.person_outline_rounded),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpace.lg),
                    ],
                    LabeledField(
                      label: strings.t('auth.email'),
                      requiredField: true,
                      error: _emailError,
                      child: TextFormField(
                        controller: _emailController,
                        style: AppInputs.text,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        decoration: InputDecoration(
                          hintText: strings.t('auth.email.hint'),
                          prefixIcon: const Icon(Icons.mail_outline_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    LabeledField(
                      label: strings.t('auth.password'),
                      requiredField: true,
                      error: _passwordError,
                      hint: _signUp ? strings.t('auth.password.hint') : null,
                      child: TextFormField(
                        controller: _passwordController,
                        style: AppInputs.text,
                        obscureText: _obscure,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                              size: 20,
                            ),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                      ),
                    ),
                    if (_signUp) ...[
                      const SizedBox(height: AppSpace.lg),
                      LabeledField(
                        label: strings.t('auth.confirmPassword'),
                        requiredField: true,
                        error: _confirmError,
                        child: TextFormField(
                          controller: _confirmController,
                          style: AppInputs.text,
                          obscureText: _obscure,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.lock_outline_rounded),
                          ),
                        ),
                      ),
                    ],
                    if (state.authError != null) ...[
                      const SizedBox(height: AppSpace.lg),
                      Callout(message: state.authError!, tone: CalloutTone.danger),
                    ],
                    const SizedBox(height: AppSpace.xl),
                    PrimaryButton(
                      label: strings.t(_signUp ? 'auth.signUp.action' : 'auth.signIn.action'),
                      loading: _loading,
                      onPressed: _submit,
                    ),
                    if (!_signUp) ...[
                      const SizedBox(height: AppSpace.sm),
                      Center(
                        child: QuietButton(
                          label: strings.t('auth.forgot'),
                          onPressed: _openRecovery,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpace.md),
                    Center(
                      child: TextButton(
                        onPressed: _loading
                            ? null
                            : () {
                                _clearErrors();
                                setState(() => _signUp = !_signUp);
                              },
                        child: Text(
                          strings.t(_signUp ? 'auth.toSignIn' : 'auth.toSignUp'),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.xl),
                    Row(
                      children: [
                        const Expanded(child: Divider(color: AppColors.border)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
                          child: Text(
                            'HARVESTIQ',
                            style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 2),
                          ),
                        ),
                        const Expanded(child: Divider(color: AppColors.border)),
                      ],
                    ),
                    const SizedBox(height: AppSpace.xl),
                    SecondaryButton(
                      label: strings.t('auth.demo.action'),
                      icon: Icons.agriculture_rounded,
                      onPressed: _loading ? null : _demo,
                    ),
                    const SizedBox(height: AppSpace.md),
                    Text(
                      strings.t('auth.demo.subtitle'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: _loading ? null : _guest,
                        child: Text(strings.t('auth.guest.action')),
                      ),
                    ),
                    Text(
                      strings.t('auth.guest.subtitle'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    Callout(message: strings.t('auth.localNotice')),
                    const SizedBox(height: AppSpace.lg),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
