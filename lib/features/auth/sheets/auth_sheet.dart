import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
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

  bool _validate(AppLocalizations l10n) {
    final email = _email.text.trim();
    final password = _password.text;
    setState(() {
      _nameError = _creating && _name.text.trim().length > maxNameLength ? l10n.authNameTooLongError : null;
      _emailError = email.isEmpty
          ? l10n.authEnterEmailError
          : !_emailPattern.hasMatch(email)
          ? l10n.authInvalidEmailError
          : null;
      _passwordError = password.isEmpty
          ? l10n.authEnterPasswordError
          : _creating && password.length < 8
          ? l10n.authPasswordTooShortError
          : null;
      _formError = null;
      _emailTaken = false;
    });
    return _nameError == null && _emailError == null && _passwordError == null;
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_busy || !_validate(l10n)) return;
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
          BadRequest() => l10n.authBadRequestError,
          Unauthorized() => l10n.authUnauthorizedError,
          Conflict() => l10n.authConflictError,
          NetworkError() => l10n.authNetworkError(l10n.appName),
          _ => l10n.genericSomethingWentWrongError,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AutofillGroup(
      child: SheetBody(
        children: [
          SheetHeader(kicker: l10n.appName, title: _creating ? l10n.authCreateAccountTitle : l10n.authWelcomeBackTitle),
          if (_creating)
            _AuthField(
              key: const Key('auth-name'),
              controller: _name,
              hint: l10n.authNameOptionalHint,
              error: _nameError,
              busy: _busy,
              autofill: AutofillHints.name,
              words: true,
            ),
          _AuthField(
            key: const Key('auth-email'),
            controller: _email,
            hint: l10n.authEmailHint,
            error: _emailError,
            busy: _busy,
            keyboard: TextInputType.emailAddress,
            autofill: AutofillHints.email,
          ),
          _AuthField(
            key: const Key('auth-password'),
            controller: _password,
            hint: _creating ? l10n.authPasswordWithMinHint : l10n.authPasswordHint,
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
                label: _busy ? l10n.authPleaseWaitEllipsis : (_creating ? l10n.authCreateAccountButton : l10n.authSignInButton),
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
                AppButton(label: l10n.authSignInInsteadButton, variant: AppButtonVariant.plain, expand: true, onPressed: _switchMode),
            ],
          ),
          AppButton(
            label: _creating ? l10n.authSwitchToSignInLink : l10n.authSwitchToCreateLink,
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
