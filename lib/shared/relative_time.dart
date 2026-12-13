import '../l10n/gen/app_localizations.dart';

/// "9m ago", "4h ago", "3d ago": plain recency for feed items. Under a minute reads as "just now".
String relativeTime(AppLocalizations l10n, DateTime at, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(at);
  if (diff.inMinutes < 1) return l10n.timeAgoNow;
  if (diff.inMinutes < 60) return l10n.timeAgoMinutes(diff.inMinutes);
  if (diff.inHours < 24) return l10n.timeAgoHours(diff.inHours);
  return l10n.timeAgoDays(diff.inDays);
}
