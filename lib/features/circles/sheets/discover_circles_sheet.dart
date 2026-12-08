import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/sheet.dart';
import '../models/circle.dart';

Future<void> showDiscoverCirclesSheet(BuildContext context) =>
    showAppSheet<void>(context, (_) => const DiscoverCirclesSheet());

/// Searches active public circles by name and joins one with a tap. There is no circles endpoint
/// in this screen's prototype, so it follows the search-and-list shape of the rest of the app.
class DiscoverCirclesSheet extends StatefulWidget {
  const DiscoverCirclesSheet({super.key});

  @override
  State<DiscoverCirclesSheet> createState() => _DiscoverCirclesSheetState();
}

class _DiscoverCirclesSheetState extends State<DiscoverCirclesSheet> {
  final _search = TextEditingController();
  final _joining = <String>{};
  final _joined = <String>{};
  String? _error;

  @override
  void initState() {
    super.initState();
    // Not called directly: searchDiscover's first notifyListeners would otherwise land while this
    // sheet's own parent is still building it.
    scheduleMicrotask(() => services.circles.searchDiscover(''));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _join(Circle circle) async {
    setState(() {
      _joining.add(circle.id);
      _error = null;
    });
    try {
      await services.circles.joinPublic(circle.id);
      if (mounted) setState(() => _joined.add(circle.id));
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not join. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _joining.remove(circle.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: services.circles,
      builder: (context, _) {
        final store = services.circles;
        return SheetBody(
          children: [
            const SheetHeader(kicker: 'Churches, fellowships, friends', title: 'Find a public circle'),
            TextField(
              key: const Key('discover-search'),
              controller: _search,
              textInputAction: TextInputAction.search,
              onSubmitted: (q) => store.searchDiscover(q),
              style: const TextStyle(fontSize: 15, color: AppColors.ink),
              decoration: InputDecoration(
                hintText: 'Search by name',
                hintStyle: const TextStyle(color: AppColors.faint),
                prefixIcon: const Icon(LucideIcons.search, size: 18, color: AppColors.faint),
                filled: true,
                fillColor: AppColors.card,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                  borderSide: BorderSide(color: AppColors.line),
                ),
              ),
            ),
            if (store.discoverLoading && store.discoverItems.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (store.discoverItems.isEmpty)
              Text(
                _search.text.trim().isEmpty
                    ? 'No public circles yet.'
                    : 'No public circles match “${_search.text.trim()}”.',
                style: AppText.muted,
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: gapped([
                  for (final circle in store.discoverItems)
                    _DiscoverRow(
                      circle: circle,
                      joining: _joining.contains(circle.id),
                      joined: _joined.contains(circle.id) || circle.joined,
                      onJoin: () => _join(circle),
                    ),
                  if (store.discoverHasMore)
                    AppButton(
                      label: store.discoverLoading ? 'Loading…' : 'Load more',
                      variant: AppButtonVariant.white,
                      expand: true,
                      onPressed: store.discoverLoading ? null : store.loadMoreDiscover,
                    ),
                ], 10),
              ),
            if (_error != null) Text(_error!, style: const TextStyle(color: AppColors.flag, fontSize: 13)),
          ],
        );
      },
    );
  }
}

class _DiscoverRow extends StatelessWidget {
  const _DiscoverRow({required this.circle, required this.joining, required this.joined, required this.onJoin});

  final Circle circle;
  final bool joining;
  final bool joined;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(circle.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(circle.kind, style: AppText.small),
              ],
            ),
          ),
          const SizedBox(width: 10),
          AppButton(
            label: joined ? 'Joined' : (joining ? 'Joining…' : 'Join'),
            variant: joined ? AppButtonVariant.white : AppButtonVariant.dark,
            small: true,
            onPressed: joined || joining ? null : onJoin,
          ),
        ],
      ),
    );
  }
}
