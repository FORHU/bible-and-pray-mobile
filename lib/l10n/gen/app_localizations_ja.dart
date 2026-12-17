// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get navHome => 'ホーム';

  @override
  String get navBible => '聖書';

  @override
  String get navPrayers => '祈り';

  @override
  String get navCircles => 'サークル';

  @override
  String get navPoints => 'ポイント';

  @override
  String get regionSheetKicker => 'アプリ全体で使用されます';

  @override
  String get regionSheetTitle => '国と言語';

  @override
  String get countryGroupLabel => '国または地域';

  @override
  String get bibleLanguageGroupLabel => '聖書の言語';

  @override
  String bibleSublabel(String translation) {
    return '聖書: $translation';
  }

  @override
  String get interfaceLanguageGroupLabel => 'アプリの言語';

  @override
  String get regionNote =>
      '国を変えても言語は変わりません。フィリピンにいても韓国語で読むことができます。言語によって聖書の翻訳も決まります。';

  @override
  String get interfaceLanguageNote => 'この設定はアプリに表示される文字だけを変えます。聖書の言語や国は変わりません。';

  @override
  String get doneButton => '完了';

  @override
  String get countrySearchHint => '国を検索';

  @override
  String get countrySearchEmpty => '検索に一致する国がありません。';

  @override
  String get welcomeTitle => 'みことばを共に読もう';

  @override
  String get welcomeSubtitle => '一つの聖句、一つの声。聞こえる祈り。';

  @override
  String get welcomeCreateAccount => '新しいアカウントを作成';

  @override
  String get welcomeHaveAccount => 'すでにアカウントがあります';

  @override
  String get welcomeSignUpWith => '次で登録';

  @override
  String get welcomeContinueWithApple => 'Appleで続ける';

  @override
  String get welcomeContinueWithGoogle => 'Googleで続ける';

  @override
  String get welcomeContinueWithFacebook => 'Facebookで続ける';

  @override
  String get welcomeSocialUnavailable =>
      'ソーシャルログインはまだ利用できません。メールアドレスとパスワードをお使いください。';

  @override
  String get giftAmountEmpty => '金額を入力してください。';

  @override
  String get giftAmountNotWhole => 'ポイントは整数で入力してください。';

  @override
  String get giftAmountNotPositive => '0より大きい金額を入力してください。';

  @override
  String get giftAmountOverBalance => '残高を超えています。もっと小さい金額を選んでください。';

  @override
  String get youChip => 'あなた';

  @override
  String get loadFailedTitle => 'この画面を読み込めませんでした';

  @override
  String get loadFailedBody => '接続を確認して、もう一度お試しください。';

  @override
  String get loadFailedRetry => '再試行';

  @override
  String get appName => 'BibleNPrayer';

  @override
  String get homeAdminReportQueue => '管理者: 報告キュー';

  @override
  String get homeExampleDataNote =>
      'サンプルデータによるプロトタイプです。実際のアプリでは管理者キューは別のダッシュボードになります。ポイントと支払いは実在のものではありません。';

  @override
  String get homeFeedTabAll => 'すべて';

  @override
  String get homeFeedTabForYou => 'あなたへ';

  @override
  String get homeFeedTabPrayerRequests => '祈りの要請';

  @override
  String get homeFeedTabVoices => '音声';

  @override
  String get homeFeedCaughtUp => 'すべて確認済みです';

  @override
  String get timeAgoNow => 'たった今';

  @override
  String timeAgoMinutes(int count) {
    return '$count分前';
  }

  @override
  String timeAgoHours(int count) {
    return '$count時間前';
  }

  @override
  String timeAgoDays(int count) {
    return '$count日前';
  }

  @override
  String get feedPrayerRequestLabel => '祈りの要請';

  @override
  String feedAskedForPrayer(String name) {
    return '$nameさんが祈りを求めました';
  }

  @override
  String feedReadAVerse(String name) {
    return '$nameさんが聖句を読みました';
  }

  @override
  String feedPrayedCount(int count) {
    return '本日100人中$count人が祈りました';
  }

  @override
  String get feedTapToHear => '▶をタップして聞く';

  @override
  String feedNewVoicesForRequest(int count, String title) {
    return '「$title」に新しい音声の祈り$count件';
  }

  @override
  String get feedThankYouHeader => 'あなたへの感謝の言葉';

  @override
  String feedLoveGiftPoints(int points) {
    return '愛のギフト +$pointsポイント';
  }

  @override
  String get feedLevelUpHeader => '新しいレベルに到達しました';

  @override
  String get feedOpenCircle => 'サークルを開く';

  @override
  String feedCircleYourCircle(String name) {
    return '$name・あなたのサークル';
  }

  @override
  String get homeOpenVerseOfTheDay => '今日の聖句を開く';

  @override
  String get homePlayVerseOfTheDay => '今日の聖句を再生';

  @override
  String get votdPill => '今日の聖句';

  @override
  String get votdOpenForVoice => '声を募集中';

  @override
  String get votdListen => '聞く';

  @override
  String votdReferenceWaiting(String reference) {
    return '$reference · 声を待っています';
  }

  @override
  String votdReferenceReadBy(String reference, String name) {
    return '$reference · $nameさんが朗読';
  }

  @override
  String get journeyTitle => '今日のジャーニー';

  @override
  String get journeyStepsCount => '3つのステップ';

  @override
  String get journeyVoiceTitle => '聖句を読む';

  @override
  String get journeyVoiceAllDone => '66書すべてに声を加えました。';

  @override
  String journeyVoiceStart(String book) {
    return '$bookから始めましょう: 空いている聖句を選んでください。';
  }

  @override
  String journeyVoiceProgress(String book, int voiced) {
    return '次は$bookです: 66書中$voiced書に声を加えました。';
  }

  @override
  String get journeyPrayTitle => '誰かのために祈る';

  @override
  String get journeyPrayBody => '知らない誰かに20秒の声の祈りを送りましょう。';

  @override
  String journeyPrayOpenCount(int count) {
    return '$count件 募集中';
  }

  @override
  String get journeyForYouTitle => 'あなたへの祈り';

  @override
  String journeyNewCount(int count) {
    return '新着$count件';
  }

  @override
  String journeyNewVoices(int count, int myCount) {
    return 'あなたの$myCount件のリクエストに新しい声が$count件。';
  }

  @override
  String journeyListenToRequests(int count) {
    return 'あなたの$count件のリクエストのために祈るすべての人の声を聞きましょう。';
  }

  @override
  String levelNumber(int number) {
    return 'レベル $number';
  }

  @override
  String get levelName1 => 'リスナー';

  @override
  String get levelName2 => 'リーダー';

  @override
  String get levelName3 => '忠実なリーダー';

  @override
  String get levelName4 => 'みことばの声';

  @override
  String get levelName5 => '詩篇の人';

  @override
  String get levelBooksVoiced => '声を加えた書';

  @override
  String get levelToNext => '次のレベルまで';

  @override
  String get levelTopLevel => '最高レベル';

  @override
  String levelBooksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count書',
      one: '1書',
    );
    return '$_temp0';
  }

  @override
  String levelBooksOfTotal(int voiced, int total) {
    return '$total書中$voiced書';
  }

  @override
  String get languageRaceTitle => '言語レース';

  @override
  String get languageRaceBiblesFinished => '完成した聖書';

  @override
  String languageRaceRound(String round, int percent) {
    return 'ラウンド$roundは$percent%声が加わっています';
  }

  @override
  String get languageRaceNote =>
      'すべての聖句に声が加わると、その聖書は完成し、創世記1章1節から新しいラウンドが始まります。';

  @override
  String get churchRaceTitle => '教会レース';

  @override
  String get churchRaceThisMonth => '今月';

  @override
  String get bibleScreenKicker => '一つの聖句、一つの声';

  @override
  String get bibleScreenTitle => 'みんなで読む聖書';

  @override
  String bibleBooksLoadFailed(String language) {
    return '$languageの書籍を読み込めませんでした';
  }

  @override
  String get bibleOldTestament => '旧約聖書';

  @override
  String get bibleNewTestament => '新約聖書';

  @override
  String booksCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count書',
      one: '1書',
    );
    return '$_temp0';
  }

  @override
  String get tagRead => '既読';

  @override
  String get tagDownloaded => 'ダウンロード済み';

  @override
  String get tagOwned => '購入済み';

  @override
  String bibleChaptersReadDetail(int read, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '章',
      one: '章',
    );
    return '$total$_temp0中$read章 既読';
  }

  @override
  String bibleYouVoiced(String ref) {
    return '$refに声を加えました';
  }

  @override
  String bibleVerseInBookFallback(String book) {
    return '$bookの聖句';
  }

  @override
  String get bibleOfflineKicker => 'オフラインです';

  @override
  String get bibleOfflineTitle => 'ダウンロード済みの書籍';

  @override
  String get bibleOfflineKeepNote =>
      'これらはインターネットなしで読めます。声、録音、他の書籍は接続すると使えるようになります。';

  @override
  String bibleOfflineSubtitle(String translation, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count章',
      one: '1章',
    );
    return '$translation · $_temp0';
  }

  @override
  String get bibleTryToConnect => '再接続を試す';

  @override
  String get bibleLoadFailedTitle => '聖書を読み込めませんでした';

  @override
  String get bibleBackToBooks => '書籍一覧に戻る';

  @override
  String get bibleOneVersePerBook => '書ごとに1つの聖句';

  @override
  String get bibleEveryBookVoiced => 'すべての書に声を加えました。';

  @override
  String bibleNextBookIs(String name) {
    return '次の書は$nameです。';
  }

  @override
  String bibleOneVerseYoursToVoice(String book) {
    return '$bookの1つの聖句があなたのものです';
  }

  @override
  String get bibleChooseChapter => '章を選んで、空いている聖句を選んでください';

  @override
  String bibleChapterHeroLine(
    int chapters,
    int percentRead,
    int percentVoiced,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters章',
      one: '1章',
    );
    return '$_temp0 · 既読$percentRead% · 声$percentVoiced%';
  }

  @override
  String bibleOfflineHeroLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count章',
      one: '1章',
    );
    return '$_temp0 · オフラインで読めます';
  }

  @override
  String get bibleOfflineReadingNote => 'この端末に保存されたコピーを読んでいます。声と録音には接続が必要です。';

  @override
  String get bibleChaptersHeader => '章';

  @override
  String bibleChapterLabelReadVoiced(int n) {
    return '$n章、既読、声あり';
  }

  @override
  String bibleChapterLabelRead(int n) {
    return '$n章、既読';
  }

  @override
  String bibleChapterLabelVoiced(int n) {
    return '$n章、声あり';
  }

  @override
  String bibleChapterLabelPlain(int n) {
    return '$n章';
  }

  @override
  String get bibleBookNotAvailable => 'この書は利用できません';

  @override
  String get bibleConnectToRead => 'この章を読むにはインターネットに接続してください。';

  @override
  String get biblePlayChapter => '章を再生';

  @override
  String get bibleDownloadedChapterNote => 'ダウンロード済み: この章はインターネットなしで読めます。';

  @override
  String get bibleOfflineVoicesNote => 'オフラインです。声と録音は接続すると使えるようになります。';

  @override
  String get bibleVoiceServiceUnavailable => '音声録音は一時的に利用できません。';

  @override
  String get bibleNoVoiceYet => 'この章にはまだ声が加わった聖句がありません';

  @override
  String bibleBackToBook(String book) {
    return '$bookに戻る';
  }

  @override
  String bibleChapterOf(int n, int of) {
    return '$of章中$n章';
  }

  @override
  String get bibleVoicesUnavailableOffline => 'オフラインでは声を聞けません';

  @override
  String get bibleNextInLine => '次の順番です。タップして声を加えましょう。';

  @override
  String get bibleOpenWaitingForVoice => '空いています、声を待っています';

  @override
  String get bibleUnderReviewSuffix => ' · 審査中';

  @override
  String get bibleMarkedAsRead => '既読にしました';

  @override
  String get bibleMarkAsRead => '既読にする';

  @override
  String get bibleTapToUnmark => 'もう一度タップすると既読を解除します。';

  @override
  String get bibleSavedOnDevice => 'この端末に保存されました。オンラインに戻るとアカウントに反映されます。';

  @override
  String get bibleSignInToTrackReading => '読書を記録するにはメールアカウントでサインインしてください。';

  @override
  String get offlineConnectRetry => 'オフラインです。接続してから、もう一度お試しください。';

  @override
  String get bibleSignInToRecord => '聖句を録音するにはメールアカウントでサインインしてください。';

  @override
  String get bibleSignInToReport => '声を報告するにはメールアカウントでサインインしてください。';

  @override
  String get bibleUploadedTitle => 'アップロード済み';

  @override
  String bibleVoiceOfVerse(String ref) {
    return 'あなたが$refの声です。';
  }

  @override
  String bibleOtherBooksLeft(int count) {
    return '残りの$count書それぞれで1つの聖句に声を加えられます。';
  }

  @override
  String get bibleReportSentTitle => '報告を送信しました';

  @override
  String bibleReportThankYou(String ref, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n件',
      one: '1件',
    );
    return 'ありがとうございます。$refにはこれで$_temp0の報告があります。';
  }

  @override
  String get bibleReportAwaitingReview => 'モデレーターが聞いて判断します。それまで公開され続けます。';

  @override
  String get bibleReportThreshold => '6人のリスナーが声を報告すると、モデレーターが聞いて判断します。';

  @override
  String get bibleOfflineNoticeTitle => 'オフラインです。';

  @override
  String get bibleBookTakenTitle => 'この書にはすでに声を提供しています。';

  @override
  String get bibleForSomeoneElse => '書ごとに聖句は1つなので、この聖句は他の人のためのものです。';

  @override
  String get bibleThisVerseYoursToVoice => 'この聖句はあなたが声を加える聖句です。';

  @override
  String get bibleRecordListenUpload =>
      '録音して聞き直し、それからアップロードしてください。各書で1つの聖句に声を加えられ、誰もそれを置き換えることはできません。';

  @override
  String get bibleReadVerseAloud => '聖句を声に出して読む';

  @override
  String get bibleUploading => 'アップロード中…';

  @override
  String get bibleUploadMyVerse => '自分の聖句をアップロード';

  @override
  String get bibleCouldNotPlayRetry => '再生できませんでした。タップして再試行してください。';

  @override
  String get bibleLoadingRecording => '録音を読み込み中…';

  @override
  String get biblePlayingNow => '再生中';

  @override
  String get bibleUnderReviewTag => '審査中';

  @override
  String get bibleActionPlay => '再生';

  @override
  String get bibleActionStop => '停止';

  @override
  String get bibleActionRetry => '再試行';

  @override
  String biblePlayVerseLabel(String action, String ref, String name) {
    return '$nameさんが朗読した$refを$action';
  }

  @override
  String get bibleOneVoicePerVerseNote =>
      '聖句ごとに声は1つ、早い者順です。どんなアクセントも年齢も歓迎されるので、声の投票はありません。';

  @override
  String get bibleAwaitingReviewNote =>
      'リスナーがこの声を報告し、モデレーターが審査中です。判断が出るまで公開され続けます。';

  @override
  String get bibleAlreadyReportedNote => 'この声はすでに報告済みです。モデレーターが審査します。';

  @override
  String get bibleThisIsYourVerse => 'これはあなたの聖句です';

  @override
  String get bibleReportVoiceOver => '声を報告';

  @override
  String get bibleWhatIsWrong => 'この声のどこが問題ですか?';

  @override
  String get bibleReportNoteHint => '問題点をモデレーターに伝えてください (任意)';

  @override
  String get bibleReportReasonNote =>
      'アクセント、年齢、発音は報告の理由になりません。モデレーターが聞いて判断します。';

  @override
  String get bibleSendingReport => '送信中…';

  @override
  String get bibleSendReport => '報告を送信';

  @override
  String get genericBack => '戻る';

  @override
  String get reportReasonProfanity => '不適切・攻撃的な言葉';

  @override
  String get reportReasonUnclear => '聞き取れない、または不明瞭な録音';

  @override
  String get reportReasonWrongVerse => '聖句の誤った朗読';

  @override
  String get reportReasonInappropriate => '不適切または虐待的な内容';

  @override
  String get reportReasonOther => 'その他';

  @override
  String editionSummary(String language, String translation, String round) {
    return '$language · $translation · ラウンド$round';
  }

  @override
  String editionPercentVoiced(int percent) {
    return '$percent% 声あり';
  }

  @override
  String editionOfVerses(String total) {
    return '全$total節中';
  }

  @override
  String editionIntro(int voiced) {
    return '早い者順: 各聖句には1つの声があります。66書それぞれで1つの聖句に声を加えられ、子どもも祖父母も、どんなアクセントの人も歓迎です。これまで66書中$voiced書に声を加えました。';
  }

  @override
  String get bibleThisChapterKicker => 'この章';

  @override
  String get bibleEveryVerseVoiced => 'すべての聖句に声があります';

  @override
  String get bibleNextOpenVerseKicker => '次の空いている聖句';

  @override
  String bibleVoiceVerseLabel(String book, int chapter, int verse) {
    return '$book $chapter:$verseに声を加える';
  }

  @override
  String get textSizeSmall => '小';

  @override
  String get textSizeMedium => '中';

  @override
  String get textSizeLarge => '大';

  @override
  String textSizeSemantics(String label) {
    return '$labelの文字サイズ';
  }

  @override
  String get offlineReadOffline => 'オフラインで読む';

  @override
  String get offlineLibraryLoadFailed => 'ライブラリを読み込めませんでした。';

  @override
  String get offlineSignInToBuy => '書籍を購入してオフラインで読むにはメールアカウントでサインインしてください。';

  @override
  String offlineDownloading(String book, String translation, int percent) {
    return '$book ($translation) をダウンロード中… $percent%';
  }

  @override
  String offlineOnDeviceNote(String book, String translation) {
    return '$book ($translation) はこの端末にあり、インターネットなしで読めます。';
  }

  @override
  String get offlineRemoveFromDevice => 'この端末から削除';

  @override
  String get offlineKeepForeverNote => '書籍の所有権は維持されます: いつでも無料で再ダウンロードできます。';

  @override
  String get offlineOwnNote =>
      'あなたはこの書籍を所有しています。どの翻訳でも、何度でも、再度支払うことなくダウンロードできます。';

  @override
  String offlineDownloadTranslation(String translation) {
    return '$translationをダウンロード';
  }

  @override
  String get offlineNotAvailable => 'この書籍はまだダウンロードできません。';

  @override
  String offlineBuyOnceNote(String book) {
    return '$bookを一度購入すれば、どの翻訳でもオフラインで読めます。再ダウンロードは常に無料です。';
  }

  @override
  String offlineBuyFor(String price) {
    return '$priceで購入';
  }

  @override
  String offlineFinishBuying(String price) {
    return '購入を完了 · $price';
  }

  @override
  String offlineSavedToast(String book) {
    return '$bookをオフライン閲覧用に保存しました';
  }

  @override
  String get offlineDownloadOfflineRetry => 'オフラインです。接続したらダウンロードをもう一度お試しください。';

  @override
  String offlineRemovedToast(String book) {
    return '$bookをこの端末から削除しました。所有権は引き続き保持されます。';
  }

  @override
  String get bibleVoicesFromDownloadNote => 'オフラインです。これらの音声はダウンロードから再生されます。録音は接続すると再び使えます。';

  @override
  String get offlineStorageFull => 'この端末の空き容量が足りません。空き容量を増やしてからもう一度お試しください。';

  @override
  String get offlineVoicesTitle => 'オフライン音声';

  @override
  String offlineVoicesNote(String book) {
    return '$bookの朗読音声をダウンロードすると、インターネットなしで聴けます。テキストより容量が大きくなります。';
  }

  @override
  String get offlineVoicesDownload => '音声をダウンロード';

  @override
  String get offlineVoicesPreparing => '音声の一覧を取得しています…';

  @override
  String offlineVoicesDownloading(int done, int total) {
    return '音声をダウンロード中… $done/$total';
  }

  @override
  String get offlineVoicesCancel => 'ダウンロードを停止';

  @override
  String offlineVoicesOnDevice(String book) {
    return '$bookの音声はこの端末にあり、インターネットなしで再生できます。';
  }

  @override
  String get offlineVoicesRemove => '音声のみ削除';

  @override
  String offlineVoicesSavedToast(String book) {
    return '$bookの音声をオフライン再生用に保存しました';
  }

  @override
  String offlineVoicesRemovedToast(String book) {
    return '$bookの音声をこの端末から削除しました';
  }

  @override
  String get offlineVoicesStoppedToast => 'ダウンロードを停止しました。保存済みの音声は残り、次回のダウンロードはその続きから始まります。';

  @override
  String get offlineVoicesNoneYet => 'この書にはまだダウンロードできる音声がありません。';

  @override
  String purchaseSandboxSaveNote(String book, String translation) {
    return 'ローカルサンドボックスを使ってこの端末に$book ($translation)を保存します。';
  }

  @override
  String get purchaseSavingBook => '書籍を保存中…';

  @override
  String get purchaseTestDownload => 'テストダウンロード (無料)';

  @override
  String get purchasePriceLabel => '価格';

  @override
  String get purchaseTranslationsLabel => '翻訳';

  @override
  String get purchaseTranslationsValue => '今後もすべての翻訳';

  @override
  String get purchaseDownloadsLabel => 'ダウンロード';

  @override
  String get purchaseDownloadsValue => 'いつでも無料';

  @override
  String get purchasePayOnceNote =>
      '支払いは一度だけです。アプリの再インストールや別の端末でのサインインでも書籍はあなたのものです。';

  @override
  String get purchaseStarting => '開始中…';

  @override
  String get purchaseContinueToPayment => '支払いに進む';

  @override
  String get purchaseSandboxNote =>
      'テスト決済 (サンドボックス): 実際のお金は動きません。実際の決済はApp StoreまたはGoogle Playを使用します。';

  @override
  String purchasePayFor(String price, String book) {
    return '$bookに$priceを支払いますか?';
  }

  @override
  String purchasePay(String price) {
    return '$priceを支払う';
  }

  @override
  String get purchaseCardDeclined => 'カードが拒否されました';

  @override
  String get purchaseCancel => 'キャンセル';

  @override
  String get purchaseConfirming => '決済プロバイダーに確認中…';

  @override
  String get purchaseAlreadyOwnTitle => 'すでに所有しています';

  @override
  String get purchaseDownloadFromBookPage => '書籍ページからダウンロードしてください。';

  @override
  String purchaseCompleteTitle(String book) {
    return '$bookはあなたのものです';
  }

  @override
  String purchaseCompleteBody(String price) {
    return '$priceを支払いました。今すぐダウンロードすればインターネットなしで読めます。再ダウンロードは常に無料です。';
  }

  @override
  String get purchasePendingNote => '決済はまだ処理中です。プロバイダーが確認するとすぐに書籍がここに表示されます。';

  @override
  String get purchaseCheckAgain => 'もう一度確認';

  @override
  String get purchaseDeclinedNote => '決済が拒否されたため、何も請求されず、書籍はまだあなたのものではありません。';

  @override
  String get purchaseCancelledNote => '決済をキャンセルしました。何も請求されていません。';

  @override
  String get purchaseRefundNote => 'この決済は返金されます: すでにこの書籍を所有しています。';

  @override
  String get purchasePaymentsUnavailable => 'この端末では決済がまだ利用できません。';

  @override
  String get purchaseSignInToBuy => '書籍を購入するにはメールアカウントでサインインしてください。';

  @override
  String get purchaseCouldNotSave => 'この書籍を保存できませんでした。もう一度お試しください。';

  @override
  String get loadingEllipsis => '読み込み中…';

  @override
  String get genericOpen => '開く';

  @override
  String get genericOk => 'OK';

  @override
  String get genericClear => 'クリア';

  @override
  String get prayerWallKicker => '祈りの壁';

  @override
  String get askForPrayerKicker => '祈りを求める';

  @override
  String wallOpenRequestsKicker(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '募集中のリクエスト$count件',
      one: '募集中のリクエスト1件',
    );
    return '$_temp0';
  }

  @override
  String get wallNeedsVoiceTitle => 'あなたの声が必要です';

  @override
  String mineOpenRequestsKicker(int count, int max) {
    return '募集中のリクエスト $max件中$count件';
  }

  @override
  String get minePrayerRequestsTitle => 'あなたの祈りのリクエスト';

  @override
  String get historyPastRequestsKicker => 'あなたの過去のリクエスト';

  @override
  String get historyTitle => '祈りの履歴';

  @override
  String get wallLoadMoreRequests => 'さらにリクエストを読み込む';

  @override
  String get askForPrayerButton => '祈りを求める';

  @override
  String get prayerSearchHint => 'リクエストを検索';

  @override
  String get wallSortNewest => '新着順';

  @override
  String get wallSortEndingSoon => '終了間近';

  @override
  String get wallFilterSaved => '保存済み';

  @override
  String get wallFilterNotPrayedToday => '今日まだ祈っていない';

  @override
  String filtersButtonActive(int count) {
    return 'フィルター $count';
  }

  @override
  String get filtersButtonLabel => 'フィルター';

  @override
  String get filtersTitle => 'フィルター';

  @override
  String get genericCategory => 'カテゴリー';

  @override
  String get categoryAllOption => 'すべて';

  @override
  String get filterPrayerCountLabel => '祈りの数';

  @override
  String get filterLanguageLabel => '言語';

  @override
  String get languageNameEnglish => '英語';

  @override
  String get filterShowRequests => 'リクエストを表示';

  @override
  String get wallEmptyFilteredTitle => 'これらのフィルターに一致するリクエストはありません';

  @override
  String get wallEmptyTitle => 'まだ募集中の祈りのリクエストはありません';

  @override
  String get wallEmptyFilteredBody => '別の検索語を試すか、フィルターを解除してください。';

  @override
  String get wallEmptyBody => '祈りを求めるをタップしてリクエストを共有しましょう。';

  @override
  String get prayerTabWall => '壁';

  @override
  String get prayerTabForMe => '自分へ';

  @override
  String get prayerTabHistory => '履歴';

  @override
  String get prayerCategoryHealth => '健康';

  @override
  String get prayerCategoryFamily => '家族';

  @override
  String get prayerCategoryWork => '仕事';

  @override
  String get prayerCategoryExams => '試験';

  @override
  String get prayerCategoryFaith => '信仰';

  @override
  String get prayerCategoryOther => 'その他';

  @override
  String get prayerCategoryDefault => '祈り';

  @override
  String get requestRemoveFromSaved => '保存から削除';

  @override
  String get requestSaveRequest => 'リクエストを保存';

  @override
  String get requestSavedUpdateFailed => '保存したリクエストを更新できませんでした。もう一度お試しください。';

  @override
  String requestDayPill(int day) {
    return '$day日目';
  }

  @override
  String get requestWhoPrayedToday => '今日祈った人';

  @override
  String get requestNoOnePrayedYet => 'まだ誰も祈っていません。最初の声になりましょう。';

  @override
  String morePrayersLinkLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '他に$count件の祈り',
      one: '他に1件の祈り',
    );
    return '$_temp0';
  }

  @override
  String get requestFullListen => '満員 · 聞く';

  @override
  String get requestPrayButton => '祈る';

  @override
  String get requestYouPrayedTag => '祈りました';

  @override
  String requestVoiceDuration(String duration) {
    return '声 · $duration';
  }

  @override
  String get requestPlayYourRequest => '自分のリクエストを再生';

  @override
  String get requestPlayTheirRequest => '相手のリクエストを再生';

  @override
  String get requestRetryYourRequestRecording => '自分のリクエストの録音を再試行';

  @override
  String get requestRetryTheirRequestRecording => '相手のリクエストの録音を再試行';

  @override
  String get requestStopYourRequest => '自分のリクエストを停止';

  @override
  String get requestStopTheirRequest => '相手のリクエストを停止';

  @override
  String get writtenRequestLabel => '文章のリクエスト';

  @override
  String get yourRequestLabel => 'あなたのリクエスト';

  @override
  String get theirRequestLabel => '相手のリクエスト';

  @override
  String get requestRecordingUnavailable => 'リクエストの録音が利用できないか、期限切れです';

  @override
  String get voicesLoadAllFailed => 'すべての祈りを読み込めませんでした。接続を確認して再試行してください。';

  @override
  String get voicesNoneForRequest => 'このリクエストには利用可能な祈りの録音がありません。';

  @override
  String playPrayerFromName(String name) {
    return '$nameさんからの祈りを再生';
  }

  @override
  String retryPrayerFromName(String name) {
    return '$nameさんからの祈りを再試行';
  }

  @override
  String stopPrayerFromName(String name) {
    return '$nameさんからの祈りを停止';
  }

  @override
  String get prayerRecordingUnavailable => '祈りの録音が利用できないか、期限切れです';

  @override
  String get locationNotShared => '位置情報は共有されていません';

  @override
  String requestLocationDuration(String location, String duration) {
    return '$location · $duration';
  }

  @override
  String get myRequestsAcrossKicker => 'あなたのすべてのリクエストで';

  @override
  String myRequestsPlayNewTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '新しい祈り$count件を再生',
      one: '新しい祈り1件を再生',
    );
    return '$_temp0';
  }

  @override
  String myRequestsLimitNote(int max) {
    return '一度に最大$max件のリクエストを公開できます';
  }

  @override
  String get myRequestsAtLimitSuffix => '。上限に達しているため、1件が終了すると新しいリクエストを投稿できます';

  @override
  String get myRequestsHistoryDeletedNote =>
      'リクエストの24時間が終わると声は削除され、祈ったすべての人の名前と共に履歴に移動します。';

  @override
  String get myRequestsHistoryRetainedNote =>
      'リクエストの24時間が終わると録音は削除され、状態と祈った人の名前は保持されます。';

  @override
  String myRequestOpenSemantics(String title) {
    return '$titleを開く';
  }

  @override
  String get requestKindText => 'テキスト';

  @override
  String get requestKindVoice => '声';

  @override
  String get requestAnonymousLabel => '匿名';

  @override
  String get requestYourNameLabel => 'あなたの名前';

  @override
  String myRequestsPrayedCountChip(int count, int max) {
    return '$max件中$count件祈られました';
  }

  @override
  String myRequestsNewBadge(int count) {
    return '新着$count件';
  }

  @override
  String get myRequestsPlayNew => '新着を再生';

  @override
  String get myRequestsPlayAll => 'すべて再生';

  @override
  String get myRequestCancelButton => 'リクエストを取り消す';

  @override
  String get myRequestCancellingEllipsis => '取り消し中…';

  @override
  String get myRequestCancelConfirmTitle => 'リクエストを取り消しますか?';

  @override
  String get myRequestCancelConfirmBody =>
      '有効な祈りのリクエストから削除されます。再開はできません。その後、新しいリクエストを投稿できます。';

  @override
  String get myRequestCancelledToast => 'リクエストを取り消しました。';

  @override
  String get myRequestBackSemantics => 'あなたのリクエストに戻る';

  @override
  String hoursLeftChip(int hours) {
    return '残り$hours時間';
  }

  @override
  String get postedAnonymously => '匿名で投稿されました';

  @override
  String get postedWithName => '名前付きで投稿されました';

  @override
  String get godAnsweredLabel => '神様が応えてくださいました';

  @override
  String prayersCountChip(int count, int max) {
    return '$max件中$count件の祈り';
  }

  @override
  String get peoplePrayedForYou => '人があなたのために祈りました';

  @override
  String get yourWrittenRequestLabel => 'あなたの文章のリクエスト';

  @override
  String get giftSentLabel => 'ギフトを送信しました';

  @override
  String get loveGiftLabel => '愛のギフト';

  @override
  String get markingLabel => 'マーク中';

  @override
  String historyDeletedKeepNote(int hours) {
    return '声は保存容量のためあと$hours時間保持された後削除されます。あなたのリクエストの文章と祈ったすべての人の名前は履歴に残り、後でまた祈ったり感謝を伝えたりできます。';
  }

  @override
  String historyRetainedKeepNote(int hours) {
    return '声はあと$hours時間保持された後削除されます。リクエストの状態と祈った人の名前は保持されます。';
  }

  @override
  String get noPrayersYetFinePrint => 'まだ祈りはありません。あなたのリクエストは今、壁にあります。';

  @override
  String get voiceNewBadge => '新着';

  @override
  String get myRequestMarkedAnsweredToast => 'リクエストを応答済みにしました。返信は履歴にあります。';

  @override
  String get requestUpdateFailedToast => 'このリクエストを更新できませんでした。もう一度お試しください。';

  @override
  String get historyApiUnavailableNote =>
      '祈りのAPIは現在、アクティブなリクエストのみ提供しています。過去のリクエストと期限切れのラウンドはまだここでは利用できません。';

  @override
  String get historyUnavailableTitle => '履歴はまだ利用できません';

  @override
  String get historyUnavailableBody =>
      'APIが履歴をサポートすると、過去のリクエストと祈りのラウンドがここに表示されます。';

  @override
  String get historyActiveKeepNote =>
      '声の祈りは24時間後に削除されます。ここには各ラウンドの文章、状態、祈ったすべての人の名前が残ります。';

  @override
  String get historyLoadMoreButton => '履歴をさらに読み込む';

  @override
  String get historyEmptyTitle => 'まだ過去のリクエストはありません';

  @override
  String get historyEmptyBody => '作成したリクエストは最初のラウンドが終わるとここに表示されます。';

  @override
  String get historyMarkedAnsweredToast => '神様に感謝します!これで愛のギフトを送れます。';

  @override
  String get historyRoundEndedStatus => 'ラウンド終了';

  @override
  String get historyStillPrayingStatus => 'まだ祈り中';

  @override
  String get voiceRequestLabel => '声のリクエスト';

  @override
  String get historyPeoplePrayedSuffix => '人が祈りました';

  @override
  String historyRoundLabel(int round) {
    return 'ラウンド$round';
  }

  @override
  String historySinceLabel(String since) {
    return '$sinceから';
  }

  @override
  String get historyOnWallNow => '今、壁にあります';

  @override
  String historyLastPosted(String date) {
    return '最終投稿 $date';
  }

  @override
  String get prayAgainButton => 'もう一度祈る';

  @override
  String get historyPostedTodayButton => '今日投稿済み';

  @override
  String get historyRoundOpenStatus => '公開中';

  @override
  String get historyRoundExpiredStatus => '期限切れ';

  @override
  String get historyRoundCancelledStatus => '取り消し済み';

  @override
  String get historyRequestCancelledStatus => '取り消し済み';

  @override
  String historyRoundSubtitle(String status, int count) {
    return '$status · 祈り$count件';
  }

  @override
  String get noRecordingsForRound => 'このラウンドには利用可能な祈りの録音がありません。';

  @override
  String get recordingExpiredLabel => '録音の期限切れ';

  @override
  String get recordingUnavailableLabel => '録音は利用できません';

  @override
  String historyPrayerLocationStatus(String location, String status) {
    return '$location · $status';
  }

  @override
  String get whatCanWePrayForTitle => '何のために祈りましょうか?';

  @override
  String get titleFieldHint => '短いタイトル、例: 母の癒やしのために';

  @override
  String get howToShareLabel => 'どのように共有しますか?';

  @override
  String get tellUsInYourVoiceLabel => 'あなた自身の声で伝えてください';

  @override
  String get writeRequestBodyHint => '皆に祈ってほしい内容を書いてください。知らない人が声で応えます。';

  @override
  String get writeRequestLabel => 'リクエストを書く';

  @override
  String get addVoiceLabel => '音声を追加';

  @override
  String get writeOrVoiceRequiredError => 'リクエストを書くか、音声を録音してください。';

  @override
  String charCountLabel(int count, int max) {
    return '$count / $max';
  }

  @override
  String get postAnonymouslyLabel => '匿名で投稿';

  @override
  String get onlyCityShownSubtitle => '都市のみ表示されます';

  @override
  String get newRequestRetentionNote =>
      'リクエストは24時間公開され、最大100件の声の祈りを受け取れます。1日が終わると、リクエストと祈りの録音は削除されますが、リクエストの詳細と祈った人の名前は保持されます。';

  @override
  String get openRequestLimitError => 'すでに3件のリクエストが公開中です。';

  @override
  String get postRequestFailedError => 'リクエストを投稿できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get postingEllipsis => '投稿中…';

  @override
  String get postRequestButton => 'リクエストを投稿';

  @override
  String get requestPostedTitle => 'リクエストを投稿しました';

  @override
  String get requestPostedBody =>
      '今後24時間、人々があなたのために祈れます。今日の祈りの録音は「自分へ」に表示されます。';

  @override
  String requestLimitTitle(int max) {
    return '$max件のリクエストが公開中です';
  }

  @override
  String requestLimitBody(int max) {
    return '壁の公平性を保つため、1人あたり最大$max件まで同時にリクエストを公開できます。1件が終わるとすぐに新しいリクエストを投稿できます。';
  }

  @override
  String get prayAgainPostFailedError =>
      'このラウンドを投稿できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String prayAgainPostedTitle(int round) {
    return 'ラウンド$roundが壁に投稿されました';
  }

  @override
  String prayAgainPostedBody(String title, String count) {
    return '「$title」はさらに24時間公開されます。以前祈った$count人はあなたのリストに残ります。';
  }

  @override
  String prayAgainKicker(int round) {
    return 'もう一度祈る · ラウンド$round';
  }

  @override
  String get prayAgainPostItTitle => 'さらに24時間投稿する';

  @override
  String get prayAgainVoiceExpiredNote =>
      '録音の期限が切れました。このラウンドではリクエストのタイトルをテキストとして共有します。';

  @override
  String get prayAgainTextSharedNote =>
      '元のリクエストが再度共有されます。以前のラウンドと祈った人は履歴に残ります。';

  @override
  String get prayedSoFarLabel => 'これまで祈られた数';

  @override
  String peopleCountValue(String count) {
    return '$count人';
  }

  @override
  String get thisRoundLabel => '今回のラウンド';

  @override
  String thisRoundValue(int max) {
    return '24時間 · 最大$max件の祈り';
  }

  @override
  String get limitLabel => '上限';

  @override
  String get oneActiveRoundValue => '一度に1つのアクティブなラウンド';

  @override
  String get postAgainButton => '再投稿';

  @override
  String get waitThenSendAgainError => '少し待ってから、もう一度送信をタップしてください。';

  @override
  String get recordingStillHereError => '録音はまだここにあります。同じテイクを再送できます。';

  @override
  String get alreadyPrayedTodayError => '今日このリクエストのためにすでに祈りました。';

  @override
  String get requestReachedMaxPrayersError =>
      'このリクエストは100件の祈りに達しました。引き続き聞くことはできます。';

  @override
  String get requestExpiredError => 'このリクエストは終了しました。';

  @override
  String get sendPrayerFailedError => '祈りを送信できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get prayerSentTitle => '祈りを送信しました';

  @override
  String get prayerSentBody => 'このリクエストの日が終わるまで、あなたの声は相手が利用できます。その後、録音は削除されます。';

  @override
  String get requestEndedTitle => 'このリクエストは終了しました';

  @override
  String get requestEndedBody => '24時間の祈りの日が終わりました。録音はもう利用できません。';

  @override
  String requestSheetKicker(int hours, String author, String place) {
    return '残り$hours時間 · $author、$place';
  }

  @override
  String get voicePrayersHeader => '声の祈り';

  @override
  String get youPrayedBody => '20秒の祈りが届けられました。あなたの声が相手に聞かれます。';

  @override
  String get prayForThemTitle => '彼らのために祈る';

  @override
  String get cannotPrayOwnRequestNote =>
      '自分のリクエストのために祈ることはできません。共有すれば、他の人が祈ってくれます。';

  @override
  String get speakShortPrayerLabel => '短い祈りを話してください';

  @override
  String get prayerPlaybackSampleText => '主よ、今日彼らと共にいてください。アーメン。';

  @override
  String get sendingEllipsis => '送信中…';

  @override
  String sendInCountdown(String clock) {
    return '$clock後に送信';
  }

  @override
  String get sendMyPrayerButton => '自分の祈りを送信';

  @override
  String get requestFullBold => 'このリクエストは満員です。';

  @override
  String requestFullRest(int max) {
    return ' $max人が祈ったため録音は終了しました。すべての祈りを聞くことは引き続きできます。';
  }

  @override
  String get thankYouSentTitle => 'お礼を送信しました';

  @override
  String thankYouSentBody(String people, String share, String title) {
    return '$people人がそれぞれ$shareポイントを受け取り、「$title」への祈りが応えられたというメモが添えられました。';
  }

  @override
  String loveGiftKicker(String title) {
    return '愛のギフト · $title';
  }

  @override
  String thankPeopleWhoPrayedTitle(String people) {
    return '祈ってくれた$people人にお礼を伝える';
  }

  @override
  String get customAmountHint => 'カスタム金額';

  @override
  String get pointsSuffix => 'ポイント';

  @override
  String sharePerPersonValue(String amount) {
    return '$amountポイント';
  }

  @override
  String get youGiveLabel => 'あなたが贈る金額';

  @override
  String get splitEvenlyLabel => '均等に分けると、それぞれ';

  @override
  String get balanceAfterLabel => '送信後の残高';

  @override
  String get loveGiftKeepNotePrefix => '祈ったすべての人は';

  @override
  String loveGiftKeepNoteRoundsClause(int rounds) {
    return '、全$roundsラウンドにおいて、';
  }

  @override
  String get loveGiftKeepNoteSuffix =>
      '同じ分け前を受け取ります。彼らの声は24時間後に削除されましたが、感謝を伝えられるように名前は保持され、この祈りが応えられたというメモも添えられます。';

  @override
  String sendAmountPointsButton(String amount) {
    return '$amountポイントを送信';
  }

  @override
  String get sendPointsButton => 'ポイントを送信';

  @override
  String get genericClose => '閉じる';

  @override
  String get genericCancel => 'キャンセル';

  @override
  String get genericSave => '保存';

  @override
  String get genericLoadMore => 'さらに読み込む';

  @override
  String get circlesKicker => '教会、交わり、友人';

  @override
  String get circlesTitle => 'あなたのサークル';

  @override
  String get circlesIntro =>
      'どんなグループでもサークルを作れます: 教会、聖書勉強会、友人のグループなど。それぞれが独自の聖書を読み、共に祈り、内部に制限はありません。';

  @override
  String get circlesCreateButton => '作成';

  @override
  String get circlesFindPublicButton => '公開サークルを探す';

  @override
  String get circlesCodeButton => 'コード';

  @override
  String get circlesLoadFailed => 'サークルを読み込めませんでした。';

  @override
  String get circlesEmptyNote =>
      'まだサークルに参加していません。サークルを作成するか、公開サークルを探すか、コードで参加してください。';

  @override
  String get circlesMemberCountNote =>
      'メンバー数は表示されないため、大きな教会も小さなグループも同等です。サークルは聖書を読み終えた回数で比較されます。';

  @override
  String get circlesDemoNote => 'これらのサークルはデモ用のサンプルデータです。ここでは何も保存または共有されません。';

  @override
  String get circleProgressNotTrackedShort => '進捗はまだ記録されていません';

  @override
  String get circleProgressNotTrackedNote => 'サークルの聖書の進捗はまだ記録されていません。';

  @override
  String get circleVisibilityPublic => '公開';

  @override
  String get circleVisibilityPrivate => '非公開';

  @override
  String get circleRoleOwnerSuffix => '所有者';

  @override
  String get circleRoleAdminSuffix => '管理者';

  @override
  String get circleCreateFailedError => 'サークルを作成できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get circleCreatedTitle => 'サークルを作成しました';

  @override
  String circleCreatedPublicBody(String name) {
    return '$nameは公開サークルです: 誰でも見つけて参加できます。';
  }

  @override
  String circleCreatedPrivateBody(String name) {
    return '$nameは非公開サークルです: 招待コードを共有して他の人を招待してください。';
  }

  @override
  String get circlesCreateHeaderTitle => 'サークルを作成';

  @override
  String get circleNameHint => 'サークル名';

  @override
  String get circleDescriptionHintOptional => 'このサークルは何のためですか? (任意)';

  @override
  String get circleWhoCanFindLabel => '誰がこのサークルを見つけられますか?';

  @override
  String get circlePublicNote => '公開サークルは誰でも見つけて参加できます。';

  @override
  String get circlePrivateNote => '非公開サークルは招待コードでのみ参加できます。';

  @override
  String get circleLanguageHintOptional => '言語 (任意)';

  @override
  String get circleCountryHintOptional => '国 (任意)';

  @override
  String get circleCreatingEllipsis => '作成中…';

  @override
  String get circleCreateSubmitButton => 'サークルを作成';

  @override
  String get circlesFindHeaderTitle => '公開サークルを探す';

  @override
  String get circleSearchByNameHint => '名前で検索';

  @override
  String get circleJoinFailedError => '参加できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get circleNoPublicCirclesYet => 'まだ公開サークルはありません。';

  @override
  String circleNoPublicCirclesMatch(String query) {
    return '「$query」に一致する公開サークルはありません。';
  }

  @override
  String get circleJoinedButton => '参加済み';

  @override
  String get circleJoiningEllipsis => '参加中…';

  @override
  String get circleJoinButton => '参加';

  @override
  String get circleCodeInvalidError => 'このコードは無効か、利用できなくなっています。';

  @override
  String get circleJoinedTitle => '参加しました';

  @override
  String circleJoinedBody(String name) {
    return 'あなたは$nameの一員になりました。';
  }

  @override
  String get circleJoinWithCodeTitle => 'コードで参加';

  @override
  String get circleJoinCodeInstructions => 'サークルに招待コードを尋ねてから、以下に入力してください。';

  @override
  String get circleInvitationCodeHint => '招待コード';

  @override
  String get circleJoinCircleButton => 'サークルに参加';

  @override
  String get circleSettingsUpdatedToast => 'サークル設定を更新しました。';

  @override
  String get circleSaveFailedError => '保存できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get circleCreateInviteFailedError => '招待を作成できませんでした。もう一度お試しください。';

  @override
  String get circleInviteRevokedToast => '招待を取り消しました。';

  @override
  String get circleRevokeInviteFailedError => '招待を取り消せませんでした。';

  @override
  String get circleInviteCodeCopiedToast => '招待コードをコピーしました。';

  @override
  String get circleCopyCodeFailedError => 'コードをコピーできませんでした。';

  @override
  String circleLeftToast(String name) {
    return '$nameを退会しました。';
  }

  @override
  String get circleTransferOwnershipError => 'このサークルを退会する前に所有権を移してください。';

  @override
  String get circleLeaveFailedError => '退会できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get circleUpdatesLoadFailedError => 'このサークルの活動を読み込めませんでした。';

  @override
  String get circleProgressLoadFailedError => 'このサークルの聖書の進捗を読み込めませんでした。';

  @override
  String get circlePrayersLoadFailedError => 'このサークルの祈りのリクエストを読み込めませんでした。';

  @override
  String get circleMembersLoadFailedError => 'このサークルのメンバーを読み込めませんでした。';

  @override
  String get circleRemoveOwnerError => 'サークルのオーナーは削除できません。';

  @override
  String get circleRemoveForbiddenError => 'このサークルのメンバーを削除する権限がありません。';

  @override
  String circleRemoveAlreadyGoneError(String name) {
    return '$nameさんはこのサークルのメンバーではありません。';
  }

  @override
  String get circleRemoveFailedError =>
      'このメンバーを削除できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get circlePrayerSignInError => 'この祈りのリクエストを更新するには、もう一度ログインしてください。';

  @override
  String get circlePrayerMarkAnswered => '応えられた祈りにする';

  @override
  String get circlePrayerNotAuthorError => 'この祈りを「応えられた祈り」にできるのは投稿者だけです。';

  @override
  String get circlePrayerAccessError => 'この祈りのリクエストにはアクセスできなくなりました。';

  @override
  String get circlePrayerPostFailedError =>
      'リクエストを投稿できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get circlePrayerPostForbiddenError => 'このサークルのメンバーではなくなりました。';

  @override
  String get circleUnavailableError => 'このサークルはアーカイブされているため、祈りのボードは閲覧のみです。';

  @override
  String get circleDetailTitle => 'サークル';

  @override
  String get circleLoadFailedError => 'このサークルを読み込めませんでした。';

  @override
  String get circleSettingsHeader => 'サークル設定';

  @override
  String get circleEditSettingsButton => '設定を編集';

  @override
  String get circleLeavingEllipsis => '退会中…';

  @override
  String get circleLeaveCircleButton => 'サークルを退会';

  @override
  String get circleEditCircleTitle => 'サークルを編集';

  @override
  String get circleDescriptionHintPlainOptional => '説明 (任意)';

  @override
  String get circleLanguageHintPlain => '言語';

  @override
  String get circleCountryHintPlain => '国';

  @override
  String get circleSavingEllipsis => '保存中…';

  @override
  String get circleMembersHeader => 'メンバー';

  @override
  String circleJoinedOnLabel(String date) {
    return '$dateに参加';
  }

  @override
  String get circleRoleOwnerBadge => '所有者';

  @override
  String get circleRoleAdminBadge => '管理者';

  @override
  String get circleRoleMemberBadge => 'メンバー';

  @override
  String get circleInvitationsHeader => '招待';

  @override
  String get circleCopyInviteCodeSemantics => '招待コードをコピー';

  @override
  String get circleRevokeInviteSemantics => '招待を取り消す';

  @override
  String get circleCreateInviteCodeButton => '招待コードを作成';

  @override
  String get circleTabUpdates => '更新情報';

  @override
  String get circleTabBible => '聖書';

  @override
  String get circleTabPrayers => '祈り';

  @override
  String get circleTabMembers => 'メンバー';

  @override
  String get circleInviteButton => '招待';

  @override
  String get circleListenButton => '聞く';

  @override
  String get circleBackToCirclesSemantics => 'サークルに戻る';

  @override
  String get circleYouAreOwnerSuffix => 'あなたはオーナーです';

  @override
  String get circleYouAreAdminSuffix => 'あなたは管理者です';

  @override
  String get circleStatBibleFinished => '聖書を読了';

  @override
  String circleStatRoundLabel(int round) {
    return '第$round周';
  }

  @override
  String get circleStatPrayersThisWeek => '今週の祈り';

  @override
  String get circleReadingTitle => 'みんなで読む聖書';

  @override
  String get circleReadingRefresh => '共同通読を更新';

  @override
  String get circleReadingEmpty => '章はまだ選ばれていません。';

  @override
  String get circleReadingChoose => '章を選ぶ';

  @override
  String get circleReadingOpen => '章を読む';

  @override
  String circleReadingCount(int count) {
    return 'この章を読んだメンバー：$count人';
  }

  @override
  String circleReadingSetBy(String name, String time) {
    return '選択：$name · $time';
  }

  @override
  String get circleReadingReadOnly => 'このサークルの通読箇所は変更できません。';

  @override
  String get circleReadingInvalid => '有効な翻訳、書、章を選んでください。';

  @override
  String get circleUpdatesRefresh => '更新情報を再読み込み';

  @override
  String get circleUpdatesHeader => '最新情報';

  @override
  String get circleUpdatesDashboardLabel => 'ダッシュボード';

  @override
  String get circleUpdatesEmptyNote => 'このサークルにはまだ活動がありません。';

  @override
  String circleUpdateAskedLabel(String name, String title) {
    return '$nameさんが祈りをお願いしました:「$title」';
  }

  @override
  String circleUpdatePrayedLabel(String name, String message) {
    return '$nameさんが$messageのために祈りました';
  }

  @override
  String circleUpdateRequestAnsweredLabel(String name, String message) {
    return '$nameさんが「$message」を祈りが聞かれたとしました';
  }

  @override
  String circleUpdateReadingChangedLabel(String name, String message) {
    return '$nameさんがサークルの通読箇所を$messageにしました';
  }

  @override
  String circleBibleOverlineLabel(String language, int round) {
    return '私たちの聖書 · $language · 第$round周';
  }

  @override
  String circleBibleFinishedBadge(int times) {
    return '$times回読了';
  }

  @override
  String circleBibleVersesCounter(String read, String total) {
    return '$total節中$read節';
  }

  @override
  String get circleBibleRoundNote =>
      'この声はメンバーだけが聞けます。好きな書から好きなだけ読んでください。すべての節が読まれると、サークルは次の周を始めます。';

  @override
  String get circleBooksHeader => '書';

  @override
  String get circleBooksAllLabel => '全66巻';

  @override
  String circleBookVersesLabel(String read, String total) {
    return '$total節中$read節';
  }

  @override
  String circlePrayersNote(String circleName) {
    return '$circleNameのメンバーだけが見られます。祈りタブと同じウォール、For me、履歴を使います。サークルの祈りの依頼に1日の上限はありません。';
  }

  @override
  String get circlePrayerTabWall => 'ウォール';

  @override
  String get circlePrayerTabForMe => 'For me';

  @override
  String get circlePrayerTabHistory => '履歴';

  @override
  String get circlePrayerSearchHint => '依頼を検索';

  @override
  String get circlePrayerSortNewest => '新しい順';

  @override
  String get circlePrayerSortEndingSoon => '終了間近';

  @override
  String get circlePrayerFilterSaved => '保存済み';

  @override
  String get circlePrayerFilterNotPrayedToday => '今日まだ祈っていない';

  @override
  String get circlePrayerAskButton => '祈りをお願いする';

  @override
  String get circlePrayerEmptyNote => 'まだ祈りの依頼はありません。';

  @override
  String get circlePrayerForMeEmptyNote => 'あなたの依頼への新しい音声の祈りはまだありません。';

  @override
  String get circlePrayerHistoryEmptyNote => '過去の依頼はまだありません。';

  @override
  String get circlePrayerComposeTitle => '祈りをお願いする';

  @override
  String get circleAskForPrayerHint => 'どんなことを祈ってほしいですか?';

  @override
  String get circlePrayerPostButton => '投稿';

  @override
  String get circlePrayerPostingEllipsis => '投稿中…';

  @override
  String circleMembersVersesReadLabel(int count) {
    return '$count節を読みました';
  }

  @override
  String get circleRemoveMemberButton => '削除';

  @override
  String circleMemberRemovedToast(String name) {
    return '$nameさんを削除しました。';
  }

  @override
  String get circleInvitePeopleButton => '人を招待';

  @override
  String get pointsBalancePill => 'あなたの残高';

  @override
  String pointsPerDollarPill(int count) {
    return '$countポイント = \$1';
  }

  @override
  String get pointsStayInsideAppNote => 'ポイントはアプリ内でのみ使用されます';

  @override
  String get pointsAddPointsTitle => 'ポイントを追加';

  @override
  String get pointsDemoPackNote =>
      'デモのみ: パックをタップすると課金なしでポイントが追加されます。実際のアプリではApp Store / Google Playのアプリ内購入を使用します。';

  @override
  String get pointsActivityTitle => 'アクティビティ';

  @override
  String pointsPackPurchaseToast(String points) {
    return '+$pointsポイント (デモ)';
  }

  @override
  String pointsActivityBoughtTitle(String points) {
    return '$pointsポイントを購入';
  }

  @override
  String get pointsActivityDemoPurchaseSubtitle => 'デモ購入、課金なし';

  @override
  String get pointsActivityLoveGiftSentTitle => '愛のギフトを送信しました';

  @override
  String pointsActivitySplitEvenlySubtitle(int recipients) {
    return '祈った$recipients人で均等に分配';
  }

  @override
  String get pointsOfflineBooksHeader => 'あなたのオフライン書籍';

  @override
  String pointsOwnedCountSuffix(int count) {
    return '$count冊所有';
  }

  @override
  String get pointsSignInForOfflineNote =>
      '書籍を購入してオフラインで読むにはメールアカウントでサインインしてください。';

  @override
  String get pointsBuyBookNote => '聖書タブの書籍ページから購入すると、インターネットなしで読めます。';

  @override
  String pointsBookDetailLabel(int chapters, String translation) {
    String _temp0 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters章',
      one: '1章',
    );
    return '$_temp0 · $translation';
  }

  @override
  String get pointsBoughtOnceNote => '一度購入すれば、すべての端末で利用できます。再ダウンロードは常に無料です。';

  @override
  String get adminBackToHomeSemantics => 'ホームに戻る';

  @override
  String get adminModeratorsOnlyTitle => 'モデレーター専用';

  @override
  String get adminModeratorsOnlyBody => '報告キューはモデレーターと管理者のためのものです。';

  @override
  String get adminReportQueueTitle => '報告キュー';

  @override
  String get adminTagLabel => 'ADMIN';

  @override
  String get adminStatToReview => '審査待ち';

  @override
  String get adminStatTotalReports => '総報告数';

  @override
  String get adminStatRemovedThisWeek => '今週削除';

  @override
  String get adminQueueExplainer =>
      '6人のリスナーが報告すると声がここに来ます。モデレーターが判断するまで何も隠されません: 維持するか、削除して次の読者のために聖句を再開します。';

  @override
  String get adminQueueEmptyNote => '審査するものはありません。ありがとうございます!';

  @override
  String adminReportCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '報告',
      one: '報告',
    );
    return '$_temp0';
  }

  @override
  String adminReadByDetailLabel(String name, String detail) {
    return '$nameさんが朗読 · $detail';
  }

  @override
  String get reportStatusReported => '報告済み';

  @override
  String get reportStatusFlagged => '審査対象としてフラグ';

  @override
  String get reportStatusKept => '維持';

  @override
  String get reportStatusRemoved => '削除済み · 聖句再開';

  @override
  String adminReasonCountLabel(String reason, int count) {
    return '$reason ×$count';
  }

  @override
  String get adminPlayReportedRecordingSemantics => '報告された録音を再生';

  @override
  String get adminStartReviewButton => '審査を開始';

  @override
  String get adminRemoveReopenButton => '削除して聖句を再開';

  @override
  String get adminKeepButton => '維持';

  @override
  String adminRemovedToast(String reference) {
    return '$referenceを削除しました。聖句は再び開かれました。';
  }

  @override
  String adminKeptToast(String reference) {
    return '$referenceを維持しました';
  }

  @override
  String adminUnderReviewToast(String reference) {
    return '$referenceは審査中です';
  }

  @override
  String get adminOfflineRetryError => 'オフラインです。接続したらもう一度お試しください。';

  @override
  String get accountKicker => 'あなたのアカウント';

  @override
  String get accountExampleAccountLabel => 'サンプルアカウント';

  @override
  String get accountEditProfileButton => 'プロフィールを編集';

  @override
  String get accountSignOutButton => 'サインアウト';

  @override
  String get accountSigningOutEllipsis => 'サインアウト中…';

  @override
  String get editProfileTitle => 'プロフィールを編集';

  @override
  String get editProfileNameHint => '名前';

  @override
  String get editProfileCityHint => '都市';

  @override
  String get editProfileCountryHint => '国';

  @override
  String get editProfileChurchHint => '教会';

  @override
  String get editProfileNameTooLongError => '名前は100文字以内にしてください。';

  @override
  String get editProfileCityTooLongError => '都市は100文字以内にしてください。';

  @override
  String get editProfileCountryTooLongError => '国は100文字以内にしてください。';

  @override
  String get editProfileChurchTooLongError => '教会は150文字以内にしてください。';

  @override
  String get editProfileFillOneFieldError => '少なくとも1つの項目を入力してください。';

  @override
  String get editProfileUpdatedToast => 'プロフィールを更新しました。';

  @override
  String get editProfileBadRequestError => '入力内容を確認してもう一度お試しください。';

  @override
  String get editProfileUnauthorizedError => 'プロフィールを更新するにはもう一度サインインしてください。';

  @override
  String authNetworkError(String appName) {
    return '$appNameに接続できません。接続を確認してください。';
  }

  @override
  String get genericSomethingWentWrongError => '問題が発生しました。もう一度お試しください。';

  @override
  String get authCreateAccountTitle => 'アカウントを作成';

  @override
  String get authWelcomeBackTitle => 'おかえりなさい';

  @override
  String get authNameOptionalHint => '名前 (任意)';

  @override
  String get authEmailHint => 'メールアドレス';

  @override
  String get authPasswordWithMinHint => 'パスワード (8文字以上)';

  @override
  String get authPasswordHint => 'パスワード';

  @override
  String get authNameTooLongError => '名前は100文字以内にしてください。';

  @override
  String get authEnterEmailError => 'メールアドレスを入力してください。';

  @override
  String get authInvalidEmailError => 'メールアドレスの形式が正しくありません。';

  @override
  String get authEnterPasswordError => 'パスワードを入力してください。';

  @override
  String get authPasswordTooShortError => '8文字以上を使用してください。';

  @override
  String get authBadRequestError => 'メールアドレスとパスワードを確認してください。';

  @override
  String get authUnauthorizedError => 'メールアドレスまたはパスワードが間違っています。';

  @override
  String get authConflictError => 'そのメールアドレスはすでに登録されています。';

  @override
  String get authPleaseWaitEllipsis => 'お待ちください…';

  @override
  String get authCreateAccountButton => 'アカウントを作成';

  @override
  String get authSignInButton => 'サインイン';

  @override
  String get authSignInInsteadButton => '代わりにサインインする';

  @override
  String get authSwitchToSignInLink => 'アカウントをお持ちですか? サインイン';

  @override
  String get authSwitchToCreateLink => '初めてですか? アカウントを作成';

  @override
  String get accountDiagnosticsButton => '診断';

  @override
  String get recorderYourRecordingLabel => 'あなたの録音';

  @override
  String get recorderListenBeforeUploadSubtitle => 'アップロード前に聞く';

  @override
  String get recorderSimulatedTakeNothingToPlayToast =>
      'シミュレーション録音: 再生する内容がありません';

  @override
  String get recorderSimulatedPlaybackSubtitle => 'シミュレーション再生';

  @override
  String recorderIdleNote(String label, int maxSeconds) {
    return '$label · 最大$maxSeconds秒';
  }

  @override
  String get recorderRecordingNote => '録音中… タップして停止';

  @override
  String get recorderSimulatedDoneNote =>
      'シミュレーション録音 (マイクはまだありません)。聞き直してからアップロードしてください。';

  @override
  String get recorderDoneNote => '聞き直してからアップロードしてください。';

  @override
  String get recorderPauseButton => '一時停止';

  @override
  String get recorderResumeButton => '再開';

  @override
  String get recorderListenBackButton => '聞き直す';

  @override
  String get recorderStopButton => '停止';

  @override
  String get recorderRecordAgainButton => '再録音';

  @override
  String get recorderStopRecordingSemantics => '録音を停止';

  @override
  String countdownHoursLeftSemantics(int hours) {
    return '残り$hours時間';
  }

  @override
  String get voiceRowStopPlaybackSemantics => '再生を停止';

  @override
  String get microphoneDeniedError => '録音するにはマイクを許可してください。端末の設定で変更できます。';

  @override
  String get microphoneStartFailedError => 'マイクを起動できませんでした。もう一度お試しください。';

  @override
  String get topBarAccountSemantics => 'あなたのアカウント';

  @override
  String topBarRegionSemanticsWithCode(String country, String code) {
    return '国と言語: $country、$code';
  }

  @override
  String topBarRegionSemanticsNoCode(String country) {
    return '国と言語: $country';
  }

  @override
  String nowPlayingPositionSuffix(int index, int count) {
    return ' · $count件中$index件目';
  }

  @override
  String get nowPlayingErrorSubtitle => '再生できませんでした。録音をタップして再試行してください。';

  @override
  String get nowPlayingLoadingSubtitle => '録音を読み込み中...';

  @override
  String get nowPlayingStopSemantics => '停止';
}
