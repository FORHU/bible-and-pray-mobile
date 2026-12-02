import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/sheet.dart';

enum AuthMode { create, signIn }

Future<void> showAuthSheet(BuildContext context, AuthMode mode) =>
    showAppSheet<void>(context, (_) => AuthSheet(mode: mode));

/// Email and password, to create an account or sign in. Closes once signed in; the router then
/// moves to Home.
class AuthSheet extends StatefulWidget {
  const AuthSheet({super.key, required this.mode});

  final AuthMode mode;

  @override
  State<AuthSheet> createState() => _AuthSheetState();
}

class _AuthSheetState extends State<AuthSheet> {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static const maxNameLength = 100;

  late AuthMode _mode = widget.mode;
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _formError;
  bool _emailTaken = false;
  bool _busy = false;

  bool get _creating => _mode == AuthMode.create;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _switchMode() => setState(() {
    _mode = _creating ? AuthMode.signIn : AuthMode.create;
    _nameError = _emailError = _passwordError = _formError = null;
    _emailTaken = false;
  });

  bool _validate() {
    final email = _email.text.trim();
    final password = _password.text;
    setState(() {
      _nameError = _creating && _name.text.trim().length > maxNameLength ? 'Keep your name under 100 characters.' : null;
      _emailError = email.isEmpty
          ? 'Enter your email.'
          : !_emailPattern.hasMatch(email)
          ? 'That doesn’t look like an email.'
          : null;
      _passwordError = password.isEmpty
          ? 'Enter your password.'
          : _creating && password.length < 8
          ? 'Use at least 8 characters.'
          : null;
      _formError = null;
      _emailTaken = false;
    });
    return _nameError == null && _emailError == null && _passwordError == null;
  }

  Future<void> _submit() async {
    if (_busy || !_validate()) return;
    setState(() => _busy = true);
    try {
      if (_creating) {
        await services.session.signUp(email: _email.text, password: _password.text, name: _name.text);
      } else {
        await services.session.signIn(email: _email.text, password: _password.text);
      }
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _emailTaken = _creating && error is Conflict;
        _formError = switch (error) {
          BadRequest() => 'Check your email and password.',
          Unauthorized() => 'Wrong email or password.',
          Conflict() => 'That email already has an account.',
          NetworkError() => 'Can’t reach BibleNPrayer. Check your connection.',
          _ => 'Something went wrong. Try again.',
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AutofillGroup(
      child: SheetBody(
        children: [
          SheetHeader(kicker: 'BibleNPrayer', title: _creating ? 'Create your account' : 'Welcome back'),
          if (_creating)
            _AuthField(
              key: const Key('auth-name'),
              controller: _name,
              hint: 'Name (optional)',
              error: _nameError,
              busy: _busy,
              autofill: AutofillHints.name,
              words: true,
            ),
          _AuthField(
            key: const Key('auth-email'),
            controller: _email,
            hint: 'Email',
            error: _emailError,
            busy: _busy,
            keyboard: TextInputType.emailAddress,
            autofill: AutofillHints.email,
          ),
          _AuthField(
            key: const Key('auth-password'),
            controller: _password,
            hint: _creating ? 'Password (at least 8 characters)' : 'Password',
            error: _passwordError,
            busy: _busy,
            obscure: true,
            autofill: _creating ? AutofillHints.newPassword : AutofillHints.password,
            onSubmitted: (_) => _submit(),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppButton(
                key: const Key('auth-submit'),
                label: _busy ? 'Please wait…' : (_creating ? 'Create account' : 'Sign in'),
                expand: true,
                onPressed: _busy ? null : _submit,
              ),
              if (_formError != null) ...[
                const SizedBox(height: 10),
                Text(
                  _formError!,
                  key: const Key('auth-error'),
                  textAlign: TextAlign.center,
                  style: AppText.small.copyWith(color: AppColors.flag, fontSize: 13),
                ),
              ],
              if (_emailTaken)
                AppButton(label: 'Sign in instead', variant: AppButtonVariant.plain, expand: true, onPressed: _switchMode),
            ],
          ),
          AppButton(
            label: _creating ? 'Have an account? Sign in' : 'New here? Create an account',
            variant: AppButtonVariant.plain,
            small: true,
            expand: true,
            onPressed: _busy ? null : _switchMode,
          ),
        ],
      ),
    );
  }
}

/// A rounded white field with its own error line, styled like the prayer sheet's fields.
class _AuthField extends StatelessWidget {
  const _AuthField({
    super.key,
    required this.controller,
    required this.hint,
    required this.busy,
    this.error,
    this.keyboard,
    this.autofill,
    this.obscure = false,
    this.words = false,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hint;
  final bool busy;
  final String? error;
  final TextInputType? keyboard;
  final String? autofill;
  final bool obscure;

  /// Capitalise each word (names).
  final bool words;
  final ValueChanged<String>? onSubmitted;

  static OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: const BorderRadius.all(Radius.circular(16)),
    borderSide: BorderSide(color: color),
  );

  @override
  Widget build(BuildContext context) {
    final plain = !obscure && keyboard != TextInputType.emailAddress;
    return TextField(
      controller: controller,
      readOnly: busy,
      keyboardType: keyboard,
      obscureText: obscure,
      autocorrect: plain,
      enableSuggestions: plain,
      textCapitalization: words ? TextCapitalization.words : TextCapitalization.none,
      autofillHints: autofill == null ? null : [autofill!],
      textInputAction: onSubmitted == null ? TextInputAction.next : TextInputAction.done,
      onSubmitted: onSubmitted,
      style: const TextStyle(fontSize: 15, height: 1.45, color: AppColors.ink),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.faint),
        errorText: error,
        errorStyle: const TextStyle(color: AppColors.flag),
        filled: true,
        fillColor: AppColors.card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: _border(AppColors.line),
        enabledBorder: _border(AppColors.line),
        focusedBorder: _border(AppColors.espresso),
        errorBorder: _border(AppColors.flag),
        focusedErrorBorder: _border(AppColors.flag),
      ),
    );
  }
}
