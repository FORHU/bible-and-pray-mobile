import 'dart:async';

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/audio/playback.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/photo_card.dart';
import '../../../shared/components/segmented.dart';
import '../../../shared/components/sheet.dart';
import '../../../shared/components/voice.dart';
import '../../../shared/people.dart';
import '../../../shared/relative_time.dart';
import '../../bible/models/recent_reading.dart';
import '../../bible/views/chapter_view.dart' show circleReadingQuery;
import '../api/circle_repository.dart';
import 'circle_reading_picker.dart';
import 'circles_view.dart' show circleVisibilityLabel;

/// A Circle's own page, in full: its hero, Invite and Listen, and its Updates, Bible, Prayers and
/// Members tabs. Replaces the old `CircleDetailSheet` modal with a pushed route (`/circles/:id`),
/// following the V3 prototype's redesign: the circle's content is too much for a bottom sheet.
class CircleDetailView extends StatefulWidget {
  const CircleDetailView({super.key, required this.circleId, this.openPrayers = false});

  final String circleId;

  /// Opens on Prayers, at For me: where a prayer notification about your own request leads
  /// (`/circles/:id?tab=prayers`).
  final bool openPrayers;

  @override
  State<CircleDetailView> createState() => _CircleDetailViewState();
}

enum CircleDetailTab { updates, bible, prayers, members }

enum CirclePrayerTab { wall, forMe, history }

enum _PrayerAction { pray, save, answer }

enum _PrayerSort { newest, endingSoon }

class _CircleDetailViewState extends State<CircleDetailView> {
  Circle? _circle;
  Object? _loadError;
  CircleDetailTab _tab = CircleDetailTab.updates;

  List<CircleMember> _members = const [];
  bool _membersLoading = false;
  bool _membersFailed = false;
  bool _membersHasMore = false;
  int _membersPage = 1;

  List<CircleBookProgress> _bookProgress = const [];
  bool _bibleLoading = false;
  bool _bibleFailed = false;

  CircleReadingSelection? _selection;
  bool _readingBusy = false;
  Object? _readingError;
  bool _readingWriteDenied = false;

  List<CircleUpdate> _prayerUpdates = const [];
  bool _updatesLoading = false;
  bool _updatesFailed = false;
  int _updatesPage = 1;
  int _updatesPageSize = 20;
  bool _updatesHasMore = false;
  bool _retryMoreUpdates = false;
  int _updatesGeneration = 0;

  List<CirclePrayerRequest> _prayerRequests = const [];
  bool _prayersLoading = false;
  bool _prayersFailed = false;
  bool _posting = false;
  final _pendingPrayerActions = <String>{};
  int _prayersPage = 1;
  int _prayersTotal = 0;

  CirclePrayerTab _prayerTab = CirclePrayerTab.wall;
  final _prayerSearch = TextEditingController();
  _PrayerSort _prayerSort = _PrayerSort.newest;
  bool _onlySaved = false;
  bool _onlyNotPrayedToday = false;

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
    if (widget.openPrayers) {
      _tab = CircleDetailTab.prayers;
      _prayerTab = CirclePrayerTab.forMe;
    }
    _editName.addListener(() => setState(() {}));
    _prayerSearch.addListener(() => setState(() {}));
    _load();
  }

  @override
  void dispose() {
    _editName.dispose();
    _editDescription.dispose();
    _editLanguage.dispose();
    _editCountry.dispose();
    _prayerSearch.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final circle = await services.circles.fetchDetail(widget.circleId);
      if (!mounted) return;
      setState(() => _circle = circle);
      _loadMembers();
      if (services.isMockMode) _loadBookProgress();
      _loadPrayerUpdates();
      _loadPrayerRequests();
    } catch (e) {
      if (mounted) setState(() => _loadError = e);
    }
  }

  Future<void> _loadMembers({bool more = false}) async {
    if (_membersLoading) return;
    setState(() {
      _membersLoading = true;
      _membersFailed = false;
    });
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
      if (mounted) setState(() => _membersFailed = true);
    } finally {
      if (mounted) setState(() => _membersLoading = false);
    }
  }

  Future<void> _loadBookProgress() async {
    if (_bibleLoading) return;
    setState(() {
      _bibleLoading = true;
      _bibleFailed = false;
    });
    try {
      final progress = await services.circles.fetchBookProgress(widget.circleId);
      if (mounted) setState(() => _bookProgress = progress);
    } catch (_) {
      if (mounted) setState(() => _bibleFailed = true);
    } finally {
      if (mounted) setState(() => _bibleLoading = false);
    }
  }

  Future<void> _loadPrayerUpdates({bool more = false}) async {
    if (more && (_updatesLoading || !_updatesHasMore)) return;
    // A fresh first page supersedes any older response, including an in-flight Load more.
    final generation = ++_updatesGeneration;
    setState(() {
      _updatesLoading = true;
      _updatesFailed = false;
    });
    try {
      final page = more ? _updatesPage + 1 : 1;
      final result = await services.circles.fetchPrayerUpdates(widget.circleId, page: page, pageSize: _updatesPageSize);
      if (!mounted || generation != _updatesGeneration) return;
      final previous = more ? _prayerUpdates : const <CircleUpdate>[];
      final ids = previous.map((row) => row.id).toSet();
      setState(() {
        _prayerUpdates = [
          ...previous,
          for (final row in result.items)
            if (row.id.isEmpty || ids.add(row.id)) row,
        ];
        _updatesPage = result.page;
        _updatesPageSize = result.pageSize;
        _updatesHasMore = result.page * result.pageSize < result.total;
      });
    } catch (error) {
      if (!mounted || generation != _updatesGeneration) return;
      setState(() {
        final accessDenied = error is Forbidden || error is NotFound || error is Unauthorized;
        if (accessDenied) {
          _prayerUpdates = const [];
          _updatesHasMore = false;
        }
        _retryMoreUpdates = more && !accessDenied;
        _updatesFailed = true;
      });
    } finally {
      if (mounted && generation == _updatesGeneration) setState(() => _updatesLoading = false);
    }
  }

  Future<void> _loadPrayerRequests({bool more = false}) async {
    if (_prayersLoading) return;
    setState(() {
      _prayersLoading = true;
      _prayersFailed = false;
    });
    try {
      final page = more ? _prayersPage + 1 : 1;
      final result = await services.circles.fetchPrayerRequests(widget.circleId, page: page);
      if (!mounted) return;
      setState(() {
        _prayerRequests = more ? [..._prayerRequests, ...result.items] : result.items;
        _prayersPage = page;
        _prayersTotal = result.total;
      });
    } catch (_) {
      if (mounted) setState(() => _prayersFailed = true);
    } finally {
      if (mounted) setState(() => _prayersLoading = false);
    }
  }

  /// Whether the server has further requests beyond the rows already on the prayer board.
  bool get _prayersHasMore => _prayerRequests.length < _prayersTotal;

  bool get _supportsPrayerActions => services.circles.supportsPrayerActions;

  bool get _hasPrayerRounds => _supportsPrayerActions && _prayerRequests.any((r) => r.day != null);

  /// Whether anything on this board has an expiry to sort by. A Circle request loaded from the
  /// API never does, so "Ending soon" would order a list of ties — it is withheld instead.
  bool get _hasEndingSoon => _prayerRequests.any((r) => r.hoursLeft != null);

  bool get _canManage {
    final role = _circle?.role;
    return role == CircleRole.owner || role == CircleRole.admin;
  }

  /// Whether to offer Remove on [member]'s row. Three conditions, all of them the backend's own:
  /// only an owner or admin may remove anyone (`circle_forbidden`), nobody may remove the owner
  /// (`owner_cannot_be_removed`), and removing yourself is Leave, not Remove. Deliberately not
  /// gated on mock mode -- the live endpoint exists, so the button means the same either way.
  bool _canRemove(CircleMember member) {
    if (!_canManage) return false;
    if (member.role == CircleRole.owner) return false;
    return member.userId != services.session.user.id;
  }

  /// The most recent member voice-reading, for the Listen button: filtered from the app-wide
  /// voice-reading feed to this Circle's own members, since that is not tracked separately per
  /// Circle (see [CircleRepository.fetchPrayerUpdates]'s class note).
  RecentReading? get _latestReading {
    final circle = _circle;
    if (circle == null) return null;
    final memberIds = circle.memberIds.toSet();
    final mine = services.bible.recentReadings
        .where((r) => r.reading.readerId != null && memberIds.contains(r.reading.readerId))
        .toList();
    if (mine.isEmpty) return null;
    mine.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    return mine.first;
  }

  void _listen() {
    final reading = _latestReading;
    if (reading == null) return;
    final person = reading.reading.readerId == null ? null : personById(reading.reading.readerId!);
    services.player.play(
      PlaybackItem(
        key: 'circle-listen-${reading.reading.id}',
        label: reading.verse.reference,
        subtitle: person?.name ?? reading.reading.readerName,
        text: reading.verse.text,
        voice: reading.reading.id.hashCode,
        url: reading.reading.audioUrl,
        requiresAuthentication: reading.reading.requiresAuthentication,
      ),
    );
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
      final invite = await services.circles.createInvite(circleId: circle.id, type: CircleInviteType.reusable);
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

  void _openInvite() {
    // A separate modal route, not rebuilt by this screen's own setState: StatefulBuilder gives the
    // sheet a way to redraw itself once create/revoke finish.
    showAppSheet<void>(
      context,
      (_) => StatefulBuilder(
        builder: (context, setSheetState) => _InviteSheet(
          invites: _invites,
          creating: _creatingInvite,
          error: _inviteError,
          onCreate: () => _createInvite().whenComplete(() => setSheetState(() {})),
          onCopy: _copyInvite,
          onRevoke: (invite) => _revokeInvite(invite).whenComplete(() => setSheetState(() {})),
        ),
      ),
    );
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
        context.pop();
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

  Future<void> _removeMember(CircleMember member) async {
    final circle = _circle;
    if (circle == null) return;
    final l10n = AppLocalizations.of(context);
    try {
      await services.circles.removeMember(circleId: circle.id, userId: member.userId);
      if (!mounted) return;
      setState(() => _members = _members.where((m) => m.userId != member.userId).toList());
      services.toasts.show(l10n.circleMemberRemovedToast(member.displayName));
      // Re-read the page so the list matches the server rather than only this local edit: the
      // roles and the total may both have moved since it was loaded.
      _loadMembers();
    } on Forbidden catch (error) {
      if (!mounted) return;
      services.toasts.show(
        error.code == 'owner_cannot_be_removed'
            ? l10n.circleRemoveOwnerError
            : l10n.circleRemoveForbiddenError,
      );
      // Our idea of who may do what was wrong; reload so the buttons stop lying.
      _loadMembers();
    } on NotFound catch (_) {
      if (!mounted) return;
      // They had already left, or someone else removed them. Nothing went wrong for the reader,
      // so say so plainly and refresh the stale list.
      services.toasts.show(l10n.circleRemoveAlreadyGoneError(member.displayName));
      _loadMembers();
    } catch (_) {
      if (mounted) services.toasts.show(l10n.circleRemoveFailedError);
    }
  }

  Future<void> _askForPrayer() async {
    final circle = _circle;
    if (circle == null || _posting) return;
    final l10n = AppLocalizations.of(context);
    final result = await showAppSheet<String>(context, (_) => const _AskForPrayerSheet());
    final title = result?.trim() ?? '';
    if (title.isEmpty) return;
    if (!mounted) return;
    setState(() => _posting = true);
    try {
      final posted = await services.circles.postPrayerRequest(
        circleId: circle.id,
        title: title,
      );
      if (!mounted) return;
      // Inserted at the head rather than re-read: the board is newest first, so this is where the
      // server would put it too, and the request stays visible even where a re-read of page one
      // would not have reached it yet. The total moves with it so `_prayersHasMore` keeps
      // describing how much of the board is still unseen.
      setState(() {
        _prayerRequests = [posted, ..._prayerRequests];
        _prayersTotal = _prayersTotal + 1;
      });
      if (!services.isMockMode) _loadPrayerUpdates();
      // Prayer notifications are on by default: after your request is the moment to ask Android.
      unawaited(services.notifications.askAfterPrayerRequest());
    } on BadRequest catch (error) {
      // The API validates the title the same way the composer does, so this is the backstop for
      // anything the composer let through; its own text is more specific than ours would be.
      if (mounted) {
        services.toasts.show(
          error.message.isEmpty ? l10n.circlePrayerPostFailedError : error.message,
        );
      }
    } on Conflict catch (_) {
      if (mounted) services.toasts.show(l10n.circleUnavailableError);
    } on NotFound catch (_) {
      if (mounted) services.toasts.show(l10n.circlePrayerPostForbiddenError);
    } catch (_) {
      if (mounted) services.toasts.show(l10n.circlePrayerPostFailedError);
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  bool _isOwnRequest(CirclePrayerRequest request) =>
      request.mine || request.authorId == services.session.user.id;

  bool _canAnswer(CirclePrayerRequest request) =>
      request.mine && request.status == CirclePrayerStatus.open;

  Future<void> _actOnPrayer(CirclePrayerRequest request, _PrayerAction action) async {
    if (!_supportsPrayerActions || _pendingPrayerActions.contains(request.id)) return;
    if (action == _PrayerAction.answer && !_canAnswer(request)) return;
    if (action == _PrayerAction.pray && (request.prayedByMe || _isOwnRequest(request))) return;
    final l10n = AppLocalizations.of(context);
    final store = services.circles;
    setState(() => _pendingPrayerActions.add(request.id));
    try {
      final CirclePrayerRequest updated;
      switch (action) {
        case _PrayerAction.pray:
          final result = await store.prayFor(circleId: request.circleId, requestId: request.id);
          updated = request.copyWith(prayedCount: result.prayedCount, prayedByMe: result.prayedByMe);
        case _PrayerAction.save:
          final saved = await store.toggleSaved(circleId: request.circleId, requestId: request.id);
          updated = request.copyWith(savedByMe: saved);
        case _PrayerAction.answer:
          updated = await store.markAnswered(circleId: request.circleId, requestId: request.id);
      }
      if (!mounted) return;
      setState(() => _prayerRequests = [
        for (final row in _prayerRequests) row.id == request.id ? updated : row,
      ]);
      if (!services.isMockMode && action != _PrayerAction.save) _loadPrayerUpdates();
    } catch (error) {
      if (!mounted) return;
      if (error is Forbidden && error.code == 'circle_prayer_own_request') {
        setState(() => _prayerRequests = [
          for (final row in _prayerRequests) row.id == request.id ? row.copyWith(mine: true) : row,
        ]);
        services.toasts.show(l10n.cannotPrayOwnRequestNote);
      } else if (error is Forbidden && error.code == 'circle_prayer_not_author') {
        setState(() => _prayerRequests = [
          for (final row in _prayerRequests) row.id == request.id ? row.copyWith(mine: false) : row,
        ]);
        services.toasts.show(l10n.circlePrayerNotAuthorError);
      } else {
        services.toasts.show(switch (error) {
          Unauthorized() => l10n.circlePrayerSignInError,
          NotFound(code: 'circle_not_found') => l10n.circlePrayerPostForbiddenError,
          NotFound() || Forbidden() => l10n.circlePrayerAccessError,
          Conflict(code: 'circle_unavailable') => l10n.circleUnavailableError,
          _ => l10n.requestUpdateFailedToast,
        });
      }
    } finally {
      if (mounted) setState(() => _pendingPrayerActions.remove(request.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final circle = _circle;
    if (circle == null) {
      return Material(
        color: AppColors.bg,
        child: Center(
          child: _loadError != null
              ? Text(l10n.circleLoadFailedError, style: AppText.muted)
              : const CircularProgressIndicator(strokeWidth: 2.5),
        ),
      );
    }
    if (_editing) return _buildEditing(context, circle);
    final forMeCount = _prayerRequests.where((r) => r.authorName == 'You').length;
    return Material(
      color: AppColors.bg,
      child: TabScreen(
        children: [
          _Hero(circle: circle, onBack: () => context.pop()),
          Row(
            children: gapped([
              Expanded(
                child: AppButton(
                  key: const Key('circle-detail-invite'),
                  label: l10n.circleInviteButton,
                  icon: LucideIcons.share2,
                  onPressed: _openInvite,
                ),
              ),
              Expanded(
                child: AppButton(
                  key: const Key('circle-detail-listen'),
                  label: l10n.circleListenButton,
                  icon: Icons.play_arrow_rounded,
                  variant: AppButtonVariant.white,
                  onPressed: _latestReading == null ? null : _listen,
                ),
              ),
            ], 10, axis: Axis.horizontal),
          ),
          SegmentedTabs<CircleDetailTab>(
            segments: [
              Segment(value: CircleDetailTab.updates, label: l10n.circleTabUpdates),
              Segment(value: CircleDetailTab.bible, label: l10n.circleTabBible),
              Segment(
                value: CircleDetailTab.prayers,
                label: l10n.circleTabPrayers,
                badge: forMeCount > 0 ? CountBadge('$forMeCount') : null,
              ),
              Segment(value: CircleDetailTab.members, label: l10n.circleTabMembers),
            ],
            selected: _tab,
            onChanged: (tab) {
              setState(() => _tab = tab);
              if (tab == CircleDetailTab.bible && !services.isMockMode) _loadSelection();
            },
          ),
          ..._tabContent(l10n, circle),
        ],
      ),
    );
  }

  List<Widget> _tabContent(AppLocalizations l10n, Circle circle) => switch (_tab) {
    CircleDetailTab.updates => _buildUpdates(l10n, circle),
    CircleDetailTab.bible => _buildBible(l10n, circle),
    CircleDetailTab.prayers => _buildPrayers(l10n, circle),
    CircleDetailTab.members => _buildMembers(l10n, circle),
  };

  List<Widget> _buildUpdates(AppLocalizations l10n, Circle circle) {
    final entries = <(DateTime, Widget)>[
      if (services.isMockMode)
        for (final reading in services.bible.recentReadings)
          if (reading.reading.readerId != null && circle.memberIds.contains(reading.reading.readerId))
            (
              reading.occurredAt,
              _UpdateRow(
                person: personById(reading.reading.readerId!),
                message: l10n.feedReadAVerse(personById(reading.reading.readerId!).name),
                time: relativeTime(l10n, reading.occurredAt),
              ),
            ),
      for (final update in _prayerUpdates)
        (
          update.occurredAt,
          _UpdateRow(
            person: null,
            personName: update.personName,
            message: switch (update.kind) {
              CircleUpdateKind.prayerAsked => l10n.circleUpdateAskedLabel(update.personName, update.message),
              CircleUpdateKind.prayerAnswered => l10n.circleUpdatePrayedLabel(update.personName, update.message),
              CircleUpdateKind.prayerRequestAnswered =>
                l10n.circleUpdateRequestAnsweredLabel(update.personName, update.message),
              CircleUpdateKind.readingChanged =>
                l10n.circleUpdateReadingChangedLabel(update.personName, update.message),
            },
            time: relativeTime(l10n, update.occurredAt),
          ),
        ),
    ];
    if (services.isMockMode) entries.sort((a, b) => b.$1.compareTo(a.$1));
    final prayersThisWeek = _prayerRequests.fold<int>(0, (sum, r) => sum + r.prayedCount);
    return [
      if (circle.percent != null && circle.timesFinished != null && circle.round != null)
        Row(
          children: gapped([
            Expanded(
              child: _StatTile(value: '${circle.timesFinished}×', label: l10n.circleStatBibleFinished),
            ),
            Expanded(
              child: _StatTile(value: '${circle.percent}%', label: l10n.circleStatRoundLabel(circle.round!)),
            ),
            Expanded(
              child: _StatTile(value: '$prayersThisWeek', label: l10n.circleStatPrayersThisWeek),
            ),
          ], 10, axis: Axis.horizontal),
        ),
      Panel(
        children: [
          Row(
            children: [
              Expanded(child: Text(l10n.circleUpdatesHeader, style: AppText.h2)),
              if (!services.isMockMode)
                CircleIconButton(
                  key: const Key('circle-updates-refresh'),
                  semanticLabel: l10n.circleUpdatesRefresh,
                  icon: Icons.refresh,
                  onPressed: _updatesLoading ? null : _loadPrayerUpdates,
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.circleUpdatesDashboardLabel, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                    const Icon(LucideIcons.chevronRight, size: 15, color: AppColors.muted),
                  ],
                ),
            ],
          ),
          for (final entry in entries) entry.$2,
          if (_updatesFailed)
            _TabLoadError(
              key: const Key('circle-updates-error'),
              message: l10n.circleUpdatesLoadFailedError,
              onRetry: () => _loadPrayerUpdates(more: _retryMoreUpdates),
              retryLabel: l10n.loadFailedRetry,
            )
          else if (entries.isEmpty && _updatesLoading)
            const Padding(
              key: Key('circle-updates-loading'),
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (entries.isEmpty && !_updatesHasMore)
            Text(l10n.circleUpdatesEmptyNote, style: AppText.muted),
          if (_updatesHasMore && !_updatesFailed)
            AppButton(
              key: const Key('circle-updates-load-more'),
              label: _updatesLoading ? l10n.loadingEllipsis : l10n.genericLoadMore,
              variant: AppButtonVariant.white,
              expand: true,
              onPressed: _updatesLoading ? null : () => _loadPrayerUpdates(more: true),
            ),
        ],
      ),
    ];
  }

  Future<void> _loadSelection() async {
    if (_readingBusy) return;
    setState(() {
      _readingBusy = true;
      _readingError = null;
    });
    try {
      final selection = await services.circles.fetchReadingSelection(widget.circleId);
      if (mounted) setState(() => _selection = selection);
    } catch (error) {
      if (mounted) setState(() { _readingError = error; _selection = null; });
    } finally {
      if (mounted) setState(() => _readingBusy = false);
    }
  }

  bool get _maySetReading => _canManage && _circle?.joined == true &&
      _circle?.status == CircleStatus.active && !_readingWriteDenied;

  Future<void> _chooseReading() async {
    if (_readingBusy || !_maySetReading || _readingError != null) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _readingBusy = true);
    CircleReadingReference? attempted;
    var reconcile = false;
    try {
      final reference = await showAppSheet<CircleReadingReference>(context,
          (_) => CircleReadingPicker(initial: _selection?.reference));
      if (!mounted || reference == null || reference == _selection?.reference || !_maySetReading) return;
      attempted = reference;
      final result = await services.circles.setReadingSelection(widget.circleId, reference);
      if (!mounted) return;
      setState(() => _selection = result);
      _loadPrayerUpdates();
    } catch (error) {
      if (!mounted) return;
      if (error is Forbidden || error is Conflict) _readingWriteDenied = true;
      services.toasts.show(_readingMessage(l10n, error));
      // POST appends a selection. Read back after an ambiguous failure before allowing another write.
      reconcile = true;
    } finally {
      if (mounted) {
        setState(() => _readingBusy = false);
        if (reconcile) {
          await _loadSelection();
          if (mounted && attempted != null && _selection?.reference == attempted) _loadPrayerUpdates();
        }
      }
    }
  }

  String _readingMessage(AppLocalizations l10n, Object error) => switch (error) {
    Unauthorized() => l10n.bibleSignInToTrackReading,
    NotFound() => l10n.circlePrayerPostForbiddenError,
    Forbidden() || Conflict() => l10n.circleReadingReadOnly,
    BadRequest() => l10n.circleReadingInvalid,
    _ => l10n.genericSomethingWentWrongError,
  };

  Future<void> _openReading(CircleReadingReference reference) async {
    if (_readingBusy) return;
    setState(() => _readingBusy = true);
    try {
      await services.bible.reading.sync(reference.version);
      if (!mounted) return;
      final uri = Uri(pathSegments: ['', 'bible', reference.bookId, '${reference.chapter}'],
          queryParameters: circleReadingQuery(
              version: services.bible.circleEditionFor(reference.version),
              assigned: (version: reference.version, chapter: reference.chapter)));
      await context.push<void>(uri.toString());
      // A member can return while the reader is still sending their chapter mark.
      if (mounted) await services.bible.reading.sync(reference.version);
    } catch (error) {
      if (mounted) services.toasts.show(_readingMessage(AppLocalizations.of(context), error));
    } finally {
      if (mounted) {
        setState(() => _readingBusy = false);
        await _loadSelection();
      }
    }
  }

  Widget _sharedReading(AppLocalizations l10n) {
    final selection = _selection;
    final reference = selection?.reference;
    final bible = services.bible;
    final edition = bible.editions.where((e) => e.id == reference?.version).firstOrNull;
    final book = bible.version == reference?.version ? bible.bookById(reference!.bookId) : null;
    return Panel(children: [
      Row(children: [
        Expanded(child: Text(l10n.circleReadingTitle, style: AppText.h2)),
        CircleIconButton(key: const Key('circle-reading-refresh'), icon: Icons.refresh,
            semanticLabel: l10n.circleReadingRefresh, onPressed: _readingBusy ? null : _loadSelection),
      ]),
      if (_readingError case final error?)
        _TabLoadError(key: const Key('circle-reading-error'), message: _readingMessage(l10n, error),
            onRetry: _loadSelection, retryLabel: l10n.loadFailedRetry)
      else ...[
        if (selection != null && reference != null) ...[
          Text('${book?.name ?? reference.bookId} ${reference.chapter}', style: AppText.h1),
          Text(edition?.fullName(l10n) ?? reference.version, style: AppText.muted),
          Text(l10n.circleReadingSetBy(selection.setterName, relativeTime(l10n, selection.setAt)), style: AppText.muted),
          Text(l10n.circleReadingCount(selection.readCount), style: AppText.h2),
          AppButton(key: const Key('circle-reading-open'), label: l10n.circleReadingOpen,
              onPressed: _readingBusy ? null : () => _openReading(reference)),
        ] else if (!_readingBusy)
          Text(l10n.circleReadingEmpty, style: AppText.muted),
        if (_readingBusy) const Center(child: CircularProgressIndicator()),
        if (_maySetReading)
          AppButton(key: const Key('circle-reading-set'), label: l10n.circleReadingChoose,
              variant: AppButtonVariant.white, onPressed: _readingBusy ? null : _chooseReading),
      ],
    ]);
  }

  List<Widget> _buildBible(AppLocalizations l10n, Circle circle) {
    if (!services.isMockMode) return [_sharedReading(l10n)];
    final percent = circle.percent;
    final round = circle.round;
    final finished = circle.timesFinished;
    if (_bibleFailed) {
      return [
        _TabLoadError(
          key: const Key('circle-bible-error'),
          message: l10n.circleProgressLoadFailedError,
          onRetry: _bibleLoading ? null : _loadBookProgress,
          retryLabel: _bibleLoading ? l10n.loadingEllipsis : l10n.loadFailedRetry,
        ),
      ];
    }
    if (percent == null || round == null || finished == null || _bookProgress.isEmpty) {
      return [KeepNote(l10n.circleProgressNotTrackedNote)];
    }
    return [
      Panel(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.circleBibleOverlineLabel(circle.language, round), style: AppText.kicker),
                  ],
                ),
              ),
              StatusTag(l10n.circleBibleFinishedBadge(finished), positive: true),
            ],
          ),
          Text(
            l10n.circleBibleVersesCounter(formatCount(circle.versesVoiced ?? 0), formatCount(versesInTheBible)),
            style: AppText.h1,
          ),
          ProgressBar(value: percent / 100),
          KeepNote(l10n.circleBibleRoundNote),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: gapped([
          Row(
            children: [
              Expanded(child: Text(l10n.circleBooksHeader, style: AppText.h2)),
              Text(l10n.circleBooksAllLabel, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
            ],
          ),
          for (final book in _bookProgress) _CircleBookRow(l10n: l10n, book: book),
        ], 10),
      ),
    ];
  }

  List<Widget> _buildPrayers(AppLocalizations l10n, Circle circle) {
    final query = _prayerSearch.text.trim().toLowerCase();
    var visible = _prayerRequests.where((r) => query.isEmpty || r.title.toLowerCase().contains(query)).toList();
    visible = switch (_prayerTab) {
      CirclePrayerTab.wall => visible.where((r) => r.status == CirclePrayerStatus.open).toList(),
      CirclePrayerTab.forMe => visible.where(_isOwnRequest).toList(),
      CirclePrayerTab.history => visible.where((r) => r.status == CirclePrayerStatus.answered).toList(),
    };
    if (_onlySaved) visible = visible.where((r) => r.savedByMe).toList();
    // The daily filter only applies to boards with prayer rounds.
    if (_onlyNotPrayedToday && _hasPrayerRounds) {
      visible = visible.where((r) => !r.prayedByMe).toList();
    }
    // Falls back to newest whenever "Ending soon" is not on offer, so a selection made on one
    // board cannot keep ordering another that has no expiries to order by.
    final endingSoon = _prayerSort == _PrayerSort.endingSoon && _hasEndingSoon;
    visible.sort(
      endingSoon
          // A request with no expiry sorts last rather than first, where a missing value would
          // otherwise land.
          ? (a, b) => (a.hoursLeft ?? 1 << 30).compareTo(b.hoursLeft ?? 1 << 30)
          : (a, b) => b.createdAt.compareTo(a.createdAt),
    );
    final emptyNote = switch (_prayerTab) {
      CirclePrayerTab.wall => l10n.circlePrayerEmptyNote,
      CirclePrayerTab.forMe => l10n.circlePrayerForMeEmptyNote,
      CirclePrayerTab.history => l10n.circlePrayerHistoryEmptyNote,
    };
    return [
      KeepNote(l10n.circlePrayersNote(circle.name)),
      SegmentedTabs<CirclePrayerTab>(
        segments: [
          Segment(value: CirclePrayerTab.wall, label: l10n.circlePrayerTabWall),
          Segment(value: CirclePrayerTab.forMe, label: l10n.circlePrayerTabForMe),
          Segment(value: CirclePrayerTab.history, label: l10n.circlePrayerTabHistory),
        ],
        selected: _prayerTab,
        onChanged: (tab) => setState(() => _prayerTab = tab),
      ),
      // Search and the filter chips are hidden while the board is in its failed state: there is
      // no list to narrow, and leaving them would suggest the emptiness is something the reader
      // filtered rather than something that went wrong.
      if (!_prayersFailed)
        Row(
          children: gapped([
            Expanded(
              child: TextField(
                key: const Key('circle-prayer-search'),
                controller: _prayerSearch,
                decoration: InputDecoration(
                  hintText: l10n.circlePrayerSearchHint,
                  prefixIcon: const Icon(LucideIcons.search, size: 18),
                  filled: true,
                  fillColor: AppColors.card,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.line)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.line)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.espresso)),
                ),
              ),
            ),
          ], 10, axis: Axis.horizontal),
        ),
      if (!_prayersFailed)
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _FilterChip(
              key: const Key('circle-prayer-sort-newest'),
              label: l10n.circlePrayerSortNewest,
              selected: !endingSoon,
              onTap: () => setState(() => _prayerSort = _PrayerSort.newest),
            ),
            if (_hasEndingSoon)
              _FilterChip(
                key: const Key('circle-prayer-sort-ending-soon'),
                label: l10n.circlePrayerSortEndingSoon,
                selected: endingSoon,
                onTap: () => setState(() => _prayerSort = _PrayerSort.endingSoon),
              ),
            _FilterChip(
              key: const Key('circle-prayer-filter-saved'),
              label: l10n.circlePrayerFilterSaved,
              selected: _onlySaved,
              onTap: () => setState(() => _onlySaved = !_onlySaved),
            ),
            if (_hasPrayerRounds)
              _FilterChip(
                key: const Key('circle-prayer-filter-not-prayed'),
                label: l10n.circlePrayerFilterNotPrayedToday,
                selected: _onlyNotPrayedToday,
                onTap: () => setState(() => _onlyNotPrayedToday = !_onlyNotPrayedToday),
              ),
          ],
        ),
      if (_prayersFailed)
        _TabLoadError(
          key: const Key('circle-prayers-error'),
          message: l10n.circlePrayersLoadFailedError,
          onRetry: _prayersLoading ? null : _loadPrayerRequests,
          retryLabel: _prayersLoading ? l10n.loadingEllipsis : l10n.loadFailedRetry,
        )
      else if (_prayerRequests.isEmpty && _prayersLoading)
        const Padding(
          key: Key('circle-prayers-loading'),
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(child: CircularProgressIndicator()),
        )
      else ...[
        if (visible.isEmpty) Text(emptyNote, style: AppText.muted),
        for (final request in visible)
          _CirclePrayerCard(
            l10n: l10n,
            request: request,
            busy: _pendingPrayerActions.contains(request.id),
            onPray: _supportsPrayerActions && !_isOwnRequest(request)
                ? () => _actOnPrayer(request, _PrayerAction.pray)
                : null,
            onAnswer: _supportsPrayerActions && _canAnswer(request)
                ? () => _actOnPrayer(request, _PrayerAction.answer)
                : null,
            onToggleSaved: _supportsPrayerActions ? () => _actOnPrayer(request, _PrayerAction.save) : null,
          ),
        if (_prayersHasMore)
          AppButton(
            key: const Key('circle-prayers-load-more'),
            label: _prayersLoading ? l10n.loadingEllipsis : l10n.genericLoadMore,
            variant: AppButtonVariant.white,
            expand: true,
            onPressed: _prayersLoading ? null : () => _loadPrayerRequests(more: true),
          ),
      ],
      // Offered in both modes now that `POST /v1/circles/:id/prayers` is live. Disabled while a
      // post is in flight, so a second tap cannot open the composer again and create a duplicate.
      Align(
        alignment: Alignment.centerRight,
        child: AppButton(
          key: const Key('circle-ask-for-prayer'),
          label: _posting ? l10n.circlePrayerPostingEllipsis : l10n.circlePrayerAskButton,
          icon: LucideIcons.plus,
          shadow: true,
          onPressed: _posting ? null : _askForPrayer,
        ),
      ),
    ];
  }

  List<Widget> _buildMembers(AppLocalizations l10n, Circle circle) {
    return [
      if (_canManage) AppButton(key: const Key('circle-edit'), label: l10n.circleEditSettingsButton, variant: AppButtonVariant.white, onPressed: _startEditing),
      if (circle.joined && circle.role != CircleRole.owner)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: gapped([
            AppButton(
              key: const Key('circle-leave'),
              label: _leaving ? l10n.circleLeavingEllipsis : l10n.circleLeaveCircleButton,
              variant: AppButtonVariant.white,
              onPressed: _leaving ? null : _leave,
            ),
            if (_leaveError != null) Text(_leaveError!, style: const TextStyle(color: AppColors.flag, fontSize: 13)),
          ], 8),
        ),
      if (_members.isEmpty && _membersFailed)
        _TabLoadError(
          key: const Key('circle-members-error'),
          message: l10n.circleMembersLoadFailedError,
          onRetry: _membersLoading ? null : _loadMembers,
          retryLabel: _membersLoading ? l10n.loadingEllipsis : l10n.loadFailedRetry,
        )
      else if (_members.isEmpty && _membersLoading)
        const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Center(child: CircularProgressIndicator()))
      else
        for (final member in _members)
          _MemberRow(
            member: member,
            onRemove: _canRemove(member) ? () => _removeMember(member) : null,
          ),
      if (_membersHasMore)
        AppButton(
          label: _membersLoading ? l10n.loadingEllipsis : l10n.genericLoadMore,
          variant: AppButtonVariant.white,
          expand: true,
          onPressed: _membersLoading ? null : () => _loadMembers(more: true),
        ),
      AppButton(
        key: const Key('circle-invite-people'),
        label: l10n.circleInvitePeopleButton,
        icon: LucideIcons.share2,
        expand: true,
        onPressed: _openInvite,
      ),
    ];
  }

  Widget _buildEditing(BuildContext context, Circle circle) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.bg,
      child: SheetBody(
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
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.circle, required this.onBack});

  final Circle circle;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final subtitleParts = [
      circle.language,
      circle.place != null ? '${circle.place}, ${circle.country}' : circle.country,
    ].join(' · ');
    final roleSuffix = switch (circle.role) {
      CircleRole.owner => ' · ${l10n.circleYouAreOwnerSuffix}',
      CircleRole.admin => ' · ${l10n.circleYouAreAdminSuffix}',
      CircleRole.member || null => '',
    };
    return PhotoCard(
      scene: circle.scene,
      seed: circle.id.hashCode,
      height: 200,
      child: Stack(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CircleIconButton(
                key: const Key('circle-detail-back'),
                icon: LucideIcons.chevronLeft,
                iconSize: 20,
                semanticLabel: l10n.circleBackToCirclesSemantics,
                onPressed: onBack,
              ),
              Pill(circleVisibilityLabel(l10n, circle.visibility)),
            ],
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  circle.name,
                  style: AppText.h1.copyWith(fontSize: 26, color: AppColors.card),
                ),
                Text(
                  '$subtitleParts$roleSuffix',
                  style: TextStyle(fontSize: 13, color: AppColors.card.withValues(alpha: .85)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: 2,
      children: [
        Text(value, style: AppText.h2, textAlign: TextAlign.center),
        Text(label, style: AppText.small, textAlign: TextAlign.center),
      ],
    );
  }
}

class _UpdateRow extends StatelessWidget {
  const _UpdateRow({this.person, this.personName, required this.message, required this.time});

  final Person? person;
  final String? personName;
  final String message;
  final String time;

  @override
  Widget build(BuildContext context) {
    final initials = person?.initials ?? _initialsOf(personName ?? '');
    final color = person?.color ?? AppColors.muted;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Text(initials, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.card)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                Text(time, style: AppText.small),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _initialsOf(String name) =>
    name.split(' ').where((w) => w.isNotEmpty).take(2).map((w) => w[0].toUpperCase()).join();

class _CircleBookRow extends StatelessWidget {
  const _CircleBookRow({required this.l10n, required this.book});

  final AppLocalizations l10n;
  final CircleBookProgress book;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: AppColors.line)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
        child: Row(
          children: [
            PhotoCard(scene: book.scene, seed: book.seed, width: 56, height: 56, radius: 14, shade: false, padding: EdgeInsets.zero),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.name, style: AppText.h3.copyWith(fontSize: 15)),
                  Text(
                    l10n.circleBookVersesLabel(formatCount(book.versesRead), formatCount(book.totalVerses)),
                    style: AppText.small.copyWith(fontFeatures: AppText.tabular),
                  ),
                ],
              ),
            ),
            Text('${book.percent}%', style: AppText.small.copyWith(fontFeatures: AppText.tabular)),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.espresso : AppColors.card,
        shape: StadiumBorder(side: BorderSide(color: selected ? AppColors.espresso : AppColors.line)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Text(
              label,
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: selected ? AppColors.card : AppColors.ink),
            ),
          ),
        ),
      ),
    );
  }
}

class _CirclePrayerCard extends StatelessWidget {
  const _CirclePrayerCard({
    required this.l10n,
    required this.request,
    required this.busy,
    required this.onPray,
    required this.onAnswer,
    required this.onToggleSaved,
  });

  final AppLocalizations l10n;
  final CirclePrayerRequest request;

  final bool busy;
  final VoidCallback? onPray;
  final VoidCallback? onAnswer;
  final VoidCallback? onToggleSaved;

  @override
  Widget build(BuildContext context) {
    // A request loaded from the API has no round, no location and no recording, so each of these
    // is skipped rather than shown as a zero (see [CirclePrayerRequest]'s class note).
    final day = request.day;
    final place = request.place;
    final hoursLeft = request.hoursLeft;
    return Panel(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (day != null)
                    Row(
                      children: [
                        StatusTag(l10n.requestDayPill(day)),
                      ],
                    ),
                  Text(request.title, style: AppText.h3.copyWith(fontSize: 15)),
                  Wrap(
                    spacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(place == null ? request.authorName : '${request.authorName} · $place', style: AppText.small),
                      Text(
                        '🙏 ${request.prayedCount}',
                        semanticsLabel: '${l10n.filterPrayerCountLabel}: ${request.prayedCount}',
                        style: AppText.small,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (hoursLeft != null) ...[
              const SizedBox(width: 10),
              CountdownRing(hoursLeft: hoursLeft),
            ],
          ],
        ),
        if (request.status == CirclePrayerStatus.answered)
          Align(alignment: Alignment.centerLeft, child: StatusTag(l10n.godAnsweredLabel, positive: true)),
        if (request.hasVoice)
          VoiceRow(
            title: l10n.feedPrayerRequestLabel,
            subtitle: formatClock(request.voiceSeconds),
            onPlay: () {},
            playLabel: l10n.feedTapToHear,
            wave: WaveMini(seed: request.id.hashCode, bars: 14),
          ),
        // With no actions on offer the row would be empty, so it is left out entirely — except
        // where the server says you have already prayed, which is worth reporting even when you
        // cannot act on it here.
        if (onPray != null || onAnswer != null || onToggleSaved != null)
          Row(
            children: [
              if (onAnswer != null)
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: AppButton(
                      label: l10n.circlePrayerMarkAnswered,
                      variant: AppButtonVariant.white,
                      small: true,
                      onPressed: busy ? null : onAnswer,
                    ),
                  ),
                )
              else if (request.prayedByMe)
                StatusTag(l10n.requestYouPrayedTag, positive: true)
              else if (onPray != null)
                AppButton(
                  label: l10n.requestPrayButton,
                  small: true,
                  onPressed: busy ? null : onPray,
                ),
              if (onAnswer == null) const Spacer(),
              if (onToggleSaved != null)
                CircleIconButton(
                  icon: request.savedByMe ? Icons.bookmark : Icons.bookmark_border,
                  iconColor: request.savedByMe ? AppColors.star : AppColors.muted,
                  semanticLabel: request.savedByMe ? l10n.requestRemoveFromSaved : l10n.requestSaveRequest,
                  onPressed: busy ? null : onToggleSaved,
                  size: 36,
                  iconSize: 18,
                ),
            ],
          )
        else if (request.prayedByMe)
          Align(
            alignment: Alignment.centerLeft,
            child: StatusTag(l10n.requestYouPrayedTag, positive: true),
          ),
      ],
    );
  }
}

/// What a tab shows when its own network call failed: the reason, and a Retry that reloads only
/// that tab. One failing tab must not blank the whole Circle page, which is why each tab carries
/// its own error rather than sharing [_CircleDetailViewState._loadError].
class _TabLoadError extends StatelessWidget {
  const _TabLoadError({
    super.key,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: gapped([
        Text(message, style: const TextStyle(color: AppColors.flag, fontSize: 13)),
        AppButton(label: retryLabel, variant: AppButtonVariant.white, expand: true, onPressed: onRetry),
      ], 8),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.member, required this.onRemove});

  final CircleMember member;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.line)),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: AppColors.soft, shape: BoxShape.circle),
            child: Text(_initialsOf(member.displayName), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(child: Text(member.displayName, style: const TextStyle(fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
                    if (member.role != CircleRole.member) ...[const SizedBox(width: 6), _RoleBadge(member.role)],
                  ],
                ),
                if (member.versesRead != null) Text(l10n.circleMembersVersesReadLabel(member.versesRead!), style: AppText.small),
              ],
            ),
          ),
          if (onRemove != null)
            AppButton(label: l10n.circleRemoveMemberButton, variant: AppButtonVariant.white, small: true, onPressed: onRemove),
        ],
      ),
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

class _InviteSheet extends StatelessWidget {
  const _InviteSheet({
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
    return SheetBody(
      children: [
        SheetHeader(kicker: l10n.circlesKicker, title: l10n.circleInvitationsHeader),
        for (final invite in invites)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: AppColors.soft, borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                Expanded(child: Text(invite.code, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.small.copyWith(fontFeatures: AppText.tabular))),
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
      ],
    );
  }
}

class _AskForPrayerSheet extends StatefulWidget {
  const _AskForPrayerSheet();

  @override
  State<_AskForPrayerSheet> createState() => _AskForPrayerSheetState();
}

class _AskForPrayerSheetState extends State<_AskForPrayerSheet> {
  final _title = TextEditingController();

  /// Set the moment this sheet pops, so a second tap on Post cannot pop the Circle page out from
  /// under the reader as well.
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    // Without this the Post button keeps whatever enabled state it had when the sheet opened,
    // since a controller only rebuilds its own field.
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _post() {
    if (_submitted) return;
    final title = _title.text.trim();
    if (title.isEmpty) return;
    setState(() => _submitted = true);
    Navigator.of(context).pop(title);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SheetBody(
      children: [
        SheetHeader(kicker: l10n.circlesKicker, title: l10n.circlePrayerComposeTitle),
        TextField(
          key: const Key('circle-ask-for-prayer-title'),
          controller: _title,
          textCapitalization: TextCapitalization.sentences,
          // The API caps the title at the same number; stopping here keeps a request that could
          // only come back a 400 from being sent at all.
          inputFormatters: [
            LengthLimitingTextInputFormatter(circlePrayerTitleMax, maxLengthEnforcement: MaxLengthEnforcement.enforced),
          ],
          decoration: InputDecoration(
            hintText: l10n.circleAskForPrayerHint,
            counterText: '${_title.text.characters.length} / $circlePrayerTitleMax',
            filled: true,
            fillColor: AppColors.card,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.line)),
          ),
        ),
        AppButton(
          key: const Key('circle-ask-for-prayer-post'),
          label: l10n.circlePrayerPostButton,
          expand: true,
          onPressed: _title.text.trim().isEmpty || _submitted ? null : _post,
        ),
      ],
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
