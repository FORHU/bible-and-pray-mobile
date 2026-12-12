import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/sheet.dart';

Future<void> showEditProfileSheet(BuildContext context) =>
    showAppSheet<void>(context, (_) => const EditProfileSheet());

/// Name, city, country and church, pre-filled from the signed-in account. Closes once saved.
class EditProfileSheet extends StatefulWidget {
  const EditProfileSheet({super.key});

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  static const maxNameLength = 100;
  static const maxPlaceLength = 100;
  static const maxChurchLength = 150;

  late final _name = TextEditingController(text: services.session.user.name);
  late final _city = TextEditingController(text: services.session.user.city);
  late final _country = TextEditingController(text: services.session.user.country);
  late final _church = TextEditingController(text: services.session.user.church);
  String? _nameError;
  String? _cityError;
  String? _countryError;
  String? _churchError;
  String? _formError;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _country.dispose();
    _church.dispose();
    super.dispose();
  }

  bool _validate(AppLocalizations l10n) {
    final name = _name.text.trim();
    final city = _city.text.trim();
    final country = _country.text.trim();
    final church = _church.text.trim();
    setState(() {
      _nameError = name.length > maxNameLength ? l10n.editProfileNameTooLongError : null;
      _cityError = city.length > maxPlaceLength ? l10n.editProfileCityTooLongError : null;
      _countryError = country.length > maxPlaceLength ? l10n.editProfileCountryTooLongError : null;
      _churchError = church.length > maxChurchLength ? l10n.editProfileChurchTooLongError : null;
      _formError = (name.isEmpty && city.isEmpty && country.isEmpty && church.isEmpty)
          ? l10n.editProfileFillOneFieldError
          : null;
    });
    return _nameError == null && _cityError == null && _countryError == null && _churchError == null && _formError == null;
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_busy || !_validate(l10n)) return;
    setState(() => _busy = true);
    final name = _name.text.trim();
    final city = _city.text.trim();
    final country = _country.text.trim();
    final church = _church.text.trim();
    try {
      await services.session.updateProfile(
        displayName: name.isEmpty ? null : name,
        city: city.isEmpty ? null : city,
        country: country.isEmpty ? null : country,
        church: church.isEmpty ? null : church,
      );
      services.toasts.show(l10n.editProfileUpdatedToast);
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _formError = switch (error) {
          BadRequest() => l10n.editProfileBadRequestError,
          Unauthorized() => l10n.editProfileUnauthorizedError,
          NetworkError() => l10n.authNetworkError(l10n.appName),
          _ => l10n.genericSomethingWentWrongError,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SheetBody(
      children: [
        SheetHeader(kicker: l10n.accountKicker, title: l10n.editProfileTitle),
        _ProfileField(
          key: const Key('profile-name'),
          controller: _name,
          hint: l10n.editProfileNameHint,
          error: _nameError,
          busy: _busy,
          words: true,
        ),
        _ProfileField(key: const Key('profile-city'), controller: _city, hint: l10n.editProfileCityHint, error: _cityError, busy: _busy, words: true),
        _ProfileField(
          key: const Key('profile-country'),
          controller: _country,
          hint: l10n.editProfileCountryHint,
          error: _countryError,
          busy: _busy,
          words: true,
        ),
        _ProfileField(
          key: const Key('profile-church'),
          controller: _church,
          hint: l10n.editProfileChurchHint,
          error: _churchError,
          busy: _busy,
          words: true,
          onSubmitted: (_) => _submit(),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppButton(
              key: const Key('profile-save'),
              label: _busy ? l10n.circleSavingEllipsis : l10n.genericSave,
              expand: true,
              onPressed: _busy ? null : _submit,
            ),
            if (_formError != null) ...[
              const SizedBox(height: 10),
              Text(
                _formError!,
                key: const Key('profile-error'),
                textAlign: TextAlign.center,
                style: AppText.small.copyWith(color: AppColors.flag, fontSize: 13),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// A rounded white field with its own error line, styled like the sign-in sheet's fields.
class _ProfileField extends StatelessWidget {
  const _ProfileField({
    super.key,
    required this.controller,
    required this.hint,
    required this.busy,
    this.error,
    this.words = false,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hint;
  final bool busy;
  final String? error;
  final bool words;
  final ValueChanged<String>? onSubmitted;

  static OutlineInputBorder _border(Color color) =>
      OutlineInputBorder(borderRadius: const BorderRadius.all(Radius.circular(16)), borderSide: BorderSide(color: color));

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      readOnly: busy,
      textCapitalization: words ? TextCapitalization.words : TextCapitalization.none,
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
