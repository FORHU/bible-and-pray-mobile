import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../../l10n/gen/app_localizations_en.dart';
import '../../../l10n/gen/app_localizations_es.dart';
import '../../../l10n/gen/app_localizations_ja.dart';
import '../../../l10n/gen/app_localizations_ko.dart';
import '../../../l10n/gen/app_localizations_tl.dart';
import '../../../shared/loadable_store.dart';
import '../api/points_repository.dart';
import '../models/points.dart';

/// The Activity list is built here, not in a widget, so its two entries need their own
/// locale lookup rather than `AppLocalizations.of(context)`.
AppLocalizations _l10nFor(String localeCode) => switch (localeCode) {
  'ko' => AppLocalizationsKo(),
  'es' => AppLocalizationsEs(),
  'tl' => AppLocalizationsTl(),
  'ja' => AppLocalizationsJa(),
  _ => AppLocalizationsEn(),
};

/// Your points: the balance and what you bought and spent.
class PointsStore extends LoadableStore {
  PointsStore(this._repository, {String Function()? localeCode}) : _localeCode = localeCode ?? (() => 'en');

  static const pointsPerDollar = 100;

  final PointsRepository _repository;
  final String Function() _localeCode;

  int _balance = 0;
  List<Activity> _activity = const [];
  List<PointPack> _packs = const [];

  @override
  Future<void> fetch() async {
    final wallet = await _repository.fetchWallet();
    _balance = wallet.balance;
    _activity = wallet.activity;
    _packs = wallet.packs;
  }

  int get balance => _balance;
  List<Activity> get activity => _activity;
  List<PointPack> get packs => _packs;

  void _record(int change, Activity entry) {
    _balance += change;
    _activity = [entry, ..._activity];
    notifyListeners();
  }

  /// Demo purchase: adds the points, charges nothing.
  Future<void> buy(PointPack pack) async {
    await _repository.buyPack(pack);
    final l10n = _l10nFor(_localeCode());
    _record(
      pack.points,
      Activity(
        title: l10n.pointsActivityBoughtTitle(NumberFormat.decimalPattern(_localeCode()).format(pack.points)),
        subtitle: l10n.pointsActivityDemoPurchaseSubtitle,
        amount: pack.points,
      ),
    );
  }

  /// What each person receives when [amount] is split among [recipients].
  static int sharePerPerson({required int amount, required int recipients}) =>
      recipients == 0 ? 0 : amount ~/ recipients;

  /// Splits [amount] among everyone who prayed for you. Returns each person's share, or null if
  /// you cannot afford it.
  Future<int?> sendLoveGift({required int amount, required int recipients}) async {
    if (amount <= 0 || amount > _balance) return null;
    await _repository.sendLoveGift(amount: amount, recipients: recipients);
    final l10n = _l10nFor(_localeCode());
    _record(
      -amount,
      Activity(
        title: l10n.pointsActivityLoveGiftSentTitle,
        subtitle: l10n.pointsActivitySplitEvenlySubtitle(recipients),
        amount: -amount,
      ),
    );
    return sharePerPerson(amount: amount, recipients: recipients);
  }
}
