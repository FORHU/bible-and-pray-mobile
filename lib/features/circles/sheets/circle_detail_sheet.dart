import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/photo_card.dart';
import '../../../shared/components/segmented.dart';
import '../../../shared/components/sheet.dart';
import '../api/circle_repository.dart';
import '../views/circles_view.dart' show circleKindLabel;

Future<void> showCircleDetailSheet(BuildContext context, String circleId) =>
    showAppSheet<void>(context, (_) => CircleDetailSheet(circleId: circleId));

/// A circle's own page: its name, description and progress, its members (if you belong to it),
/// and, for an owner or admin, its settings and invitations. An ordinary member may leave; the
/// owner may not, since Phase 1 has no ownership-transfer endpoint to require first.
class CircleDetailSheet extends StatefulWidget {
  const CircleDetailSheet({super.key, required this.circleId});

  final String circleId;

  @override
  State<CircleDetailSheet> createState() => _CircleDetailSheetState();
}

class _CircleDetailSheetState extends State<CircleDetailSheet> {
  Circle? _circle;
  Object? _loadError;

  List<CircleMember> _members = const [];
  bool _membersLoading = false;
  bool _membersHasMore = false;
  int _membersPage = 1;

  final List<CircleInvite> _invites = [];
  bool _creatingInvite = false;
  String? _inviteError;

  bool _editing = false;
  bool _saving = false;
  String? _editError;
  late final _editName = TextEditingController();
  late final _editDescription = TextEditingController();
  late final _editLanguage = TextEditingController();
  late final _editCountry = TextEditingController();
  CircleVisibility _editVisibility = CircleVisibility.private;

  bool _leaving = false;
  String? _leaveError;

  @override
  void initState() {
    super.initState();
    _editName.addListener(() => setState(() {}));
    _load();
  }

  @override
  void dispose() {
    _editName.dispose();
    _editDescription.dispose();
    _editLanguage.dispose();
    _editCountry.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final circle = await services.circles.fetchDetail(widget.circleId);
      if (!mounted) return;
      setState(() => _circle = circle);
      if (circle.joined) _loadMembers();
    } catch (e) {
      if (mounted) setState(() => _loadError = e);
    }
  }

  Future<void> _loadMembers({bool more = false}) async {
    if (_membersLoading) return;
    setState(() => _membersLoading = true);
    try {
      final page = more ? _membersPage + 1 : 1;
      final result = await services.circles.fetchMembers(circleId: widget.circleId, page: page);
      if (!mounted) return;
      setState(() {
        _members = more ? [..._members, ...result.items] : result.items;
        _membersPage = page;
        _membersHasMore = result.hasMore;
      });
    } catch (_) {
      // The members section simply stays as it was; the rest of the sheet still works.
    } finally {
      if (mounted) setState(() => _membersLoading = false);
    }
  }

  bool get _canManage {
    final role = _circle?.role;
    return role == CircleRole.owner || role == CircleRole.admin;
  }

  void _startEditing() {
    final circle = _circle;
    if (circle == null) return;
    _editName.text = circle.name;
    _editDescription.text = circle.description ?? '';
    _editLanguage.text = circle.language;
    _editCountry.text = circle.country;
    _editVisibility = circle.visibility;
    setState(() {
      _editing = true;
      _editError = null;
    });
  }

  Future<void> _saveSettings() async {
    final circle = _circle;
    if (circle == null || _editName.text.trim().isEmpty || _saving) return;
    setState(() {
      _saving = true;
      _editError = null;
    });
    try {
      final updated = await services.circles.update(
        circleId: circle.id,
        name: _editName.text.trim(),
        description: _editDescription.text.trim(),
        visibility: _editVisibility,
        language: _editLanguage.text.trim(),
        country: _editCountry.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _circle = updated;
        _editing = false;
      });
      services.toasts.show(AppLocalizations.of(context).circleSettingsUpdatedToast);
    } on NetworkError {
      if (mounted) setState(() => _editError = AppLocalizations.of(context).offlineConnectRetry);
    } on ApiException catch (error) {
      if (mounted) setState(() => _editError = error.message);
    } catch (_) {
      if (mounted) setState(() => _editError = AppLocalizations.of(context).circleSaveFailedError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _createInvite() async {
    final circle = _circle;
    if (circle == null || _creatingInvite) return;
    setState(() {
      _creatingInvite = true;
      _inviteError = null;
    });
    try {
      final invite = await services.circles.createInvite(
        circleId: circle.id,
        type: CircleInviteType.reusable,
      );
      if (mounted) setState(() => _invites.insert(0, invite));
    } on NetworkError {
      if (mounted) setState(() => _inviteError = AppLocalizations.of(context).offlineConnectRetry);
    } on ApiException catch (error) {
      if (mounted) setState(() => _inviteError = error.message);
    } catch (_) {
      if (mounted) setState(() => _inviteError = AppLocalizations.of(context).circleCreateInviteFailedError);
    } finally {
      if (mounted) setState(() => _creatingInvite = false);
    }
  }

  Future<void> _revokeInvite(CircleInvite invite) async {
    final circle = _circle;
    if (circle == null) return;
    final l10n = AppLocalizations.of(context);
    try {
      await services.circles.revokeInvite(circleId: circle.id, inviteId: invite.id);
      if (mounted) setState(() => _invites.removeWhere((i) => i.id == invite.id));
      services.toasts.show(l10n.circleInviteRevokedToast);
    } on NetworkError {
      services.toasts.show(l10n.offlineConnectRetry);
    } on ApiException catch (error) {
      services.toasts.show(error.message);
    } catch (_) {
      services.toasts.show(l10n.circleRevokeInviteFailedError);
    }
  }

  Future<void> _copyInvite(CircleInvite invite) async {
    final l10n = AppLocalizations.of(context);
    try {
      await Clipboard.setData(ClipboardData(text: invite.code));
      services.toasts.show(l10n.circleInviteCodeCopiedToast);
    } catch (_) {
      services.toasts.show(l10n.circleCopyCodeFailedError);
    }
  }

  Future<void> _leave() async {
    final circle = _circle;
    if (circle == null || _leaving) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _leaving = true;
      _leaveError = null;
    });
    try {
      await services.circles.leave(circle.id);
      if (mounted) {
        services.toasts.show(l10n.circleLeftToast(circle.name));
        Navigator.of(context).pop();
      }
    } on NetworkError {
      if (mounted) setState(() => _leaveError = l10n.offlineConnectRetry);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _leaveError = error.code == 'owner_transfer_required'
              ? l10n.circleTransferOwnershipError
              : error.message;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _leaveError = l10n.circleLeaveFailedError);
    } finally {
      if (mounted) setState(() => _leaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final circle = _circle;
    if (circle == null) {
      return SheetBody(
        children: [
          SheetHeader(kicker: l10n.circlesKicker, title: l10n.circleDetailTitle),
          if (_loadError != null)
            Text(l10n.circleLoadFailedError, style: AppText.muted)
          else
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      );
    }
    if (_editing) return _buildEditing(context, circle);
    return SheetBody(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PhotoCard(scene: circle.scene, seed: circle.id.hashCode, width: 56, height: 56, radius: 14, shade: false, padding: EdgeInsets.zero),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(circleKindLabel(l10n, circle).toUpperCase(), style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: .5, color: AppColors.muted)),
                  Text(circle.name, style: AppText.h2),
                ],
              ),
            ),
            const SizedBox(width: 12),
            CircleIconButton(
              icon: LucideIcons.x,
              semanticLabel: l10n.genericClose,
              size: 36,
              iconSize: 16,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        if (circle.description != null && circle.description!.isNotEmpty)
          Text(circle.description!, style: AppText.muted),
        _ProgressSection(circle: circle),
        if (circle.joined) _MembersSection(members: _members, loading: _membersLoading, hasMore: _membersHasMore, onLoadMore: () => _loadMembers(more: true)),
        if (_canManage) ...[
          SectionHeader(l10n.circleSettingsHeader),
          AppButton(key: const Key('circle-edit'), label: l10n.circleEditSettingsButton, variant: AppButtonVariant.white, onPressed: _startEditing),
          if (circle.visibility == CircleVisibility.private) _InvitationsSection(
            invites: _invites,
            creating: _creatingInvite,
            error: _inviteError,
            onCreate: _createInvite,
            onCopy: _copyInvite,
            onRevoke: _revokeInvite,
          ),
        ],
        // Owners cannot leave (Phase 1 has no ownership-transfer endpoint to require first); an
        // admin can both manage the circle above and leave it, same as any other member.
        if (circle.joined && circle.role != CircleRole.owner) ...[
          AppButton(key: const Key('circle-leave'), label: _leaving ? l10n.circleLeavingEllipsis : l10n.circleLeaveCircleButton, variant: AppButtonVariant.white, expand: true, onPressed: _leaving ? null : _leave),
          if (_leaveError != null) Text(_leaveError!, style: const TextStyle(color: AppColors.flag, fontSize: 13)),
        ],
      ],
    );
  }

  Widget _buildEditing(BuildContext context, Circle circle) {
    final l10n = AppLocalizations.of(context);
    return SheetBody(
      children: [
        SheetHeader(kicker: l10n.circleSettingsHeader, title: l10n.circleEditCircleTitle),
        _EditField(fieldKey: const Key('edit-circle-name'), controller: _editName, hint: l10n.circleNameHint),
        _EditField(fieldKey: const Key('edit-circle-description'), controller: _editDescription, hint: l10n.circleDescriptionHintPlainOptional, lines: 3),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: gapped([
            Text(l10n.circleWhoCanFindLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
            SegmentedTabs<CircleVisibility>(
              segments: [
                Segment(value: CircleVisibility.private, label: l10n.circleVisibilityPrivate),
                Segment(value: CircleVisibility.public, label: l10n.circleVisibilityPublic),
              ],
              selected: _editVisibility,
              onChanged: (v) => setState(() => _editVisibility = v),
            ),
          ], 8),
        ),
        Row(
          children: gapped([
            Expanded(child: _EditField(fieldKey: const Key('edit-circle-language'), controller: _editLanguage, hint: l10n.circleLanguageHintPlain)),
            Expanded(child: _EditField(fieldKey: const Key('edit-circle-country'), controller: _editCountry, hint: l10n.circleCountryHintPlain)),
          ], 10, axis: Axis.horizontal),
        ),
        if (_editError != null) Text(_editError!, style: const TextStyle(color: AppColors.flag, fontSize: 13)),
        Row(
          children: gapped([
            Expanded(
              child: AppButton(label: l10n.genericCancel, variant: AppButtonVariant.white, expand: true, onPressed: _saving ? null : () => setState(() => _editing = false)),
            ),
            Expanded(
              child: AppButton(
                key: const Key('edit-circle-save'),
                label: _saving ? l10n.circleSavingEllipsis : l10n.genericSave,
                expand: true,
                onPressed: _saving || _editName.text.trim().isEmpty ? null : _saveSettings,
              ),
            ),
          ], 10, axis: Axis.horizontal),
        ),
      ],
    );
  }
}

class _ProgressSection extends StatelessWidget {
  const _ProgressSection({required this.circle});

  final Circle circle;

  @override
  Widget build(BuildContext context) {
    final percent = circle.percent;
    final label = circle.progressLabel;
    if (percent == null || label == null) {
      return KeepNote(AppLocalizations.of(context).circleProgressNotTrackedNote);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: gapped([
        Text(label, style: AppText.small.copyWith(fontFeatures: AppText.tabular)),
        ProgressBar(value: percent / 100),
      ], 6),
    );
  }
}

class _MembersSection extends StatelessWidget {
  const _MembersSection({required this.members, required this.loading, required this.hasMore, required this.onLoadMore});

  final List<CircleMember> members;
  final bool loading;
  final bool hasMore;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dateFormat = DateFormat('MMM d, yyyy');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: gapped([
        SectionHeader(l10n.circleMembersHeader),
        if (members.isEmpty && loading)
          const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Center(child: CircularProgressIndicator()))
        else
          for (final member in members)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.line)),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(member.displayName, style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text(l10n.circleJoinedOnLabel(dateFormat.format(member.joinedAt.toLocal())), style: AppText.small),
                      ],
                    ),
                  ),
                  _RoleBadge(member.role),
                ],
              ),
            ),
        if (hasMore)
          AppButton(label: loading ? l10n.loadingEllipsis : l10n.genericLoadMore, variant: AppButtonVariant.white, expand: true, onPressed: loading ? null : onLoadMore),
      ], 8),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge(this.role);

  final CircleRole role;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = switch (role) {
      CircleRole.owner => l10n.circleRoleOwnerBadge,
      CircleRole.admin => l10n.circleRoleAdminBadge,
      CircleRole.member => l10n.circleRoleMemberBadge,
    };
    return DecoratedBox(
      decoration: BoxDecoration(color: AppColors.soft, borderRadius: BorderRadius.circular(999)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(label, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.muted)),
      ),
    );
  }
}

class _InvitationsSection extends StatelessWidget {
  const _InvitationsSection({
    required this.invites,
    required this.creating,
    required this.error,
    required this.onCreate,
    required this.onCopy,
    required this.onRevoke,
  });

  final List<CircleInvite> invites;
  final bool creating;
  final String? error;
  final VoidCallback onCreate;
  final void Function(CircleInvite) onCopy;
  final void Function(CircleInvite) onRevoke;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: gapped([
        SectionHeader(l10n.circleInvitationsHeader),
        for (final invite in invites)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: AppColors.soft, borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                Expanded(
                  child: Text(invite.code, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.small.copyWith(fontFeatures: AppText.tabular)),
                ),
                CircleIconButton(icon: LucideIcons.copy, semanticLabel: l10n.circleCopyInviteCodeSemantics, size: 32, iconSize: 15, onPressed: () => onCopy(invite)),
                const SizedBox(width: 4),
                CircleIconButton(icon: LucideIcons.x, semanticLabel: l10n.circleRevokeInviteSemantics, size: 32, iconSize: 15, onPressed: () => onRevoke(invite)),
              ],
            ),
          ),
        AppButton(
          key: const Key('circle-create-invite'),
          label: creating ? l10n.circleCreatingEllipsis : l10n.circleCreateInviteCodeButton,
          variant: AppButtonVariant.white,
          expand: true,
          onPressed: creating ? null : onCreate,
        ),
        if (error != null) Text(error!, style: const TextStyle(color: AppColors.flag, fontSize: 13)),
      ], 8),
    );
  }
}

class _EditField extends StatelessWidget {
  const _EditField({this.fieldKey, required this.controller, required this.hint, this.lines = 1});

  final Key? fieldKey;
  final TextEditingController controller;
  final String hint;
  final int lines;

  @override
  Widget build(BuildContext context) {
    const border = OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16)), borderSide: BorderSide(color: AppColors.line));
    return TextField(
      key: fieldKey,
      controller: controller,
      minLines: lines,
      maxLines: lines,
      textCapitalization: TextCapitalization.sentences,
      style: const TextStyle(fontSize: 15, height: 1.45, color: AppColors.ink),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.faint),
        filled: true,
        fillColor: AppColors.card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: border,
        enabledBorder: border,
        focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16)), borderSide: BorderSide(color: AppColors.espresso)),
      ),
    );
  }
}
