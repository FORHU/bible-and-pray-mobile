// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navBible => 'Bible';

  @override
  String get navPrayers => 'Prayers';

  @override
  String get navCircles => 'Circles';

  @override
  String get navPoints => 'Points';

  @override
  String get regionSheetKicker => 'Used across the whole app';

  @override
  String get regionSheetTitle => 'Country and language';

  @override
  String get countryGroupLabel => 'Country or region';

  @override
  String get bibleLanguageGroupLabel => 'Bible language';

  @override
  String bibleSublabel(String translation) {
    return 'Bible: $translation';
  }

  @override
  String get interfaceLanguageGroupLabel => 'Interface language';

  @override
  String get regionNote =>
      'Your country never changes your language. Someone in the Philippines can read in Korean. The language also picks the Bible translation.';

  @override
  String get interfaceLanguageNote =>
      'This only changes the words the app shows you. It never changes your Bible language or your country.';

  @override
  String get doneButton => 'Done';

  @override
  String get countrySearchHint => 'Search countries';

  @override
  String get countrySearchEmpty => 'No countries match your search.';

  @override
  String get welcomeTitle => 'Read the Word together';

  @override
  String get welcomeSubtitle => 'One verse, one voice. Prayer you can hear.';

  @override
  String get welcomeCreateAccount => 'Create new account';

  @override
  String get welcomeHaveAccount => 'I already have an account';

  @override
  String get welcomeSignUpWith => 'Sign up with';

  @override
  String get welcomeContinueWithApple => 'Continue with Apple';

  @override
  String get welcomeContinueWithGoogle => 'Continue with Google';

  @override
  String get welcomeContinueWithFacebook => 'Continue with Facebook';

  @override
  String get welcomeSocialUnavailable =>
      'Social sign-in is not available yet. Use your email and password.';

  @override
  String get giftAmountEmpty => 'Enter an amount.';

  @override
  String get giftAmountNotWhole => 'Enter a whole number of points.';

  @override
  String get giftAmountNotPositive => 'Enter an amount greater than zero.';

  @override
  String get giftAmountOverBalance =>
      'That is more than your balance. Choose a smaller amount.';

  @override
  String get youChip => 'You';

  @override
  String get loadFailedTitle => 'Could not load this screen';

  @override
  String get loadFailedBody => 'Check your connection and try again.';

  @override
  String get loadFailedRetry => 'Try again';

  @override
  String get appName => 'BibleNPrayer';

  @override
  String get homeAdminReportQueue => 'Admin: report queue';

  @override
  String get homeExampleDataNote =>
      'Prototype with example data. In the real app the admin queue is a separate dashboard. Points and payments are not real.';

  @override
  String get homeFeedTabAll => 'All';

  @override
  String get homeFeedTabForYou => 'For you';

  @override
  String get homeFeedTabPrayerRequests => 'Prayer requests';

  @override
  String get homeFeedTabVoices => 'Voices';

  @override
  String get homeFeedCaughtUp => 'You’re all caught up';

  @override
  String get timeAgoNow => 'Just now';

  @override
  String timeAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String timeAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String timeAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get feedPrayerRequestLabel => 'Prayer request';

  @override
  String feedAskedForPrayer(String name) {
    return '$name asked for prayer';
  }

  @override
  String feedReadAVerse(String name) {
    return '$name read a verse';
  }

  @override
  String feedPrayedCount(int count) {
    return '$count of 100 prayed today';
  }

  @override
  String get feedTapToHear => 'Tap ▶ to hear it';

  @override
  String feedNewVoicesForRequest(int count, String title) {
    return '$count new voice prayers for “$title”';
  }

  @override
  String get feedThankYouHeader => 'A thank-you for you';

  @override
  String feedLoveGiftPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'Love gift +$points points',
      one: 'Love gift +1 point',
    );
    return '$_temp0';
  }

  @override
  String get feedLevelUpHeader => 'You reached a new level';

  @override
  String get feedOpenCircle => 'Open circle';

  @override
  String feedCircleYourCircle(String name) {
    return '$name your circle';
  }

  @override
  String get homeOpenVerseOfTheDay => 'Open the verse of the day';

  @override
  String get homePlayVerseOfTheDay => 'Play the verse of the day';

  @override
  String get votdPill => 'Verse of the day';

  @override
  String get votdOpenForVoice => 'Open for a voice';

  @override
  String get votdListen => 'Listen';

  @override
  String votdReferenceWaiting(String reference) {
    return '$reference · Waiting for a voice';
  }

  @override
  String votdReferenceReadBy(String reference, String name) {
    return '$reference · Read by $name';
  }

  @override
  String get journeyTitle => 'Today’s journey';

  @override
  String get journeyStepsCount => '3 steps';

  @override
  String get journeyVoiceTitle => 'Read a verse';

  @override
  String get journeyVoiceAllDone => 'You have voiced a verse in all 66 books.';

  @override
  String journeyVoiceStart(String book) {
    return 'Start with $book: pick any open verse.';
  }

  @override
  String journeyVoiceProgress(String book, int voiced) {
    return '$book is next for you: $voiced of 66 books voiced.';
  }

  @override
  String get journeyPrayTitle => 'Pray for someone';

  @override
  String get journeyPrayBody => 'Send a 20-second voice prayer to a stranger.';

  @override
  String journeyPrayOpenCount(int count) {
    return '$count open';
  }

  @override
  String get journeyForYouTitle => 'Prayers for you';

  @override
  String journeyNewCount(int count) {
    return '$count new';
  }

  @override
  String journeyNewVoices(int count, int myCount) {
    return '$count new voices across your $myCount requests.';
  }

  @override
  String journeyListenToRequests(int count) {
    return 'Listen to everyone praying for your $count requests.';
  }

  @override
  String levelNumber(int number) {
    return 'Level $number';
  }

  @override
  String get levelName1 => 'Listener';

  @override
  String get levelName2 => 'Reader';

  @override
  String get levelName3 => 'Faithful Reader';

  @override
  String get levelName4 => 'Voice of the Word';

  @override
  String get levelName5 => 'Psalmist';

  @override
  String get levelBooksVoiced => 'Books you voiced';

  @override
  String get levelToNext => 'To next level';

  @override
  String get levelTopLevel => 'Top level';

  @override
  String levelBooksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books',
      one: '1 book',
    );
    return '$_temp0';
  }

  @override
  String levelBooksOfTotal(int voiced, int total) {
    return '$voiced of $total';
  }

  @override
  String get languageRaceTitle => 'Language race';

  @override
  String get languageRaceBiblesFinished => 'Bibles finished';

  @override
  String languageRaceRound(String round, int percent) {
    return 'Round $round is $percent% voiced';
  }

  @override
  String get languageRaceNote =>
      'When every verse has a voice, that Bible is finished and a new round starts from Genesis 1:1.';

  @override
  String get churchRaceTitle => 'Church race';

  @override
  String get churchRaceThisMonth => 'This month';

  @override
  String get bibleScreenKicker => 'One verse, one voice';

  @override
  String get bibleScreenTitle => 'The Bible, read by all of us';

  @override
  String bibleBooksLoadFailed(String language) {
    return 'The $language books could not load';
  }

  @override
  String get bibleOldTestament => 'Old Testament';

  @override
  String get bibleNewTestament => 'New Testament';

  @override
  String booksCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books',
      one: '1 book',
    );
    return '$_temp0';
  }

  @override
  String get tagRead => 'Read';

  @override
  String get tagDownloaded => 'Downloaded';

  @override
  String get tagOwned => 'Owned';

  @override
  String bibleChaptersReadDetail(int read, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'chapters',
      one: 'chapter',
    );
    return '$read / $total $_temp0 read';
  }

  @override
  String bibleYouVoiced(String ref) {
    return 'You voiced $ref';
  }

  @override
  String bibleVerseInBookFallback(String book) {
    return 'a verse in $book';
  }

  @override
  String get bibleOfflineKicker => 'You are offline';

  @override
  String get bibleOfflineTitle => 'Your downloaded books';

  @override
  String get bibleOfflineKeepNote =>
      'These read without internet. Voices, recording and the other books come back when you are connected.';

  @override
  String bibleOfflineSubtitle(String translation, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters',
      one: '1 chapter',
    );
    return '$translation · $_temp0';
  }

  @override
  String get bibleTryToConnect => 'Try to connect again';

  @override
  String get bibleLoadFailedTitle => 'The Bible could not load';

  @override
  String get bibleBackToBooks => 'Back to books';

  @override
  String get bibleOneVersePerBook => 'One verse per book';

  @override
  String get bibleEveryBookVoiced => 'You have voiced a verse in every book.';

  @override
  String bibleNextBookIs(String name) {
    return '$name is your next book.';
  }

  @override
  String bibleOneVerseYoursToVoice(String book) {
    return 'One verse in $book is yours to voice';
  }

  @override
  String get bibleChooseChapter => 'Choose a chapter, then an open verse';

  @override
  String bibleChapterHeroLine(
    int chapters,
    int percentRead,
    int percentVoiced,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters chapters',
      one: '1 chapter',
    );
    return '$_temp0 · $percentRead% read · $percentVoiced% voiced';
  }

  @override
  String bibleOfflineHeroLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters',
      one: '1 chapter',
    );
    return '$_temp0 · reads offline';
  }

  @override
  String get bibleOfflineReadingNote =>
      'You are reading the copy on this device. Voices and recording need a connection.';

  @override
  String get bibleChaptersHeader => 'Chapters';

  @override
  String bibleChapterLabelReadVoiced(int n) {
    return 'Chapter $n, read and voiced';
  }

  @override
  String bibleChapterLabelRead(int n) {
    return 'Chapter $n, read';
  }

  @override
  String bibleChapterLabelVoiced(int n) {
    return 'Chapter $n, voiced';
  }

  @override
  String bibleChapterLabelPlain(int n) {
    return 'Chapter $n';
  }

  @override
  String get bibleBookNotAvailable => 'This book is not available';

  @override
  String get bibleConnectToRead =>
      'Connect to the internet to read this chapter.';

  @override
  String get biblePlayChapter => 'Play chapter';

  @override
  String get bibleDownloadedChapterNote =>
      'Downloaded: this chapter reads without internet.';

  @override
  String get bibleOfflineVoicesNote =>
      'You are offline. Voices and recording come back when you are connected.';

  @override
  String get bibleVoiceServiceUnavailable =>
      'Voice recordings are temporarily unavailable.';

  @override
  String get bibleNoVoiceYet => 'No verse in this chapter has a voice yet';

  @override
  String bibleBackToBook(String book) {
    return 'Back to $book';
  }

  @override
  String bibleChapterOf(int n, int of) {
    return 'Chapter $n of $of';
  }

  @override
  String get bibleVoicesUnavailableOffline => 'Voices are unavailable offline';

  @override
  String get bibleNextInLine => 'Next in line. Tap to voice it.';

  @override
  String get bibleOpenWaitingForVoice => 'Open, waiting for a voice';

  @override
  String get bibleUnderReviewSuffix => ' · under review';

  @override
  String get bibleMarkedAsRead => 'Marked as read';

  @override
  String get bibleMarkAsRead => 'Mark as read';

  @override
  String get bibleTapToUnmark => 'Tap again to unmark it.';

  @override
  String get bibleSavedOnDevice =>
      'Saved on this device. It reaches your account when you are back online.';

  @override
  String get bibleSignInToTrackReading =>
      'Sign in with your email account to track your reading.';

  @override
  String get offlineConnectRetry => 'You are offline. Connect and try again.';

  @override
  String get bibleSignInToRecord =>
      'Sign in with your email account to record a verse.';

  @override
  String get bibleSignInToReport =>
      'Sign in with your email account to report a voice-over.';

  @override
  String get bibleUploadedTitle => 'Uploaded';

  @override
  String bibleVoiceOfVerse(String ref) {
    return 'You are the voice of $ref.';
  }

  @override
  String bibleOtherBooksLeft(int count) {
    return 'You can voice one verse in each of the other $count books.';
  }

  @override
  String get bibleReportSentTitle => 'Report sent';

  @override
  String bibleReportThankYou(String ref, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n reports',
      one: '1 report',
    );
    return 'Thank you. $ref now has $_temp0.';
  }

  @override
  String get bibleReportAwaitingReview =>
      'A moderator will listen and decide; it stays up until then.';

  @override
  String get bibleReportThreshold =>
      'When six listeners report a voice-over, a moderator listens and decides.';

  @override
  String get bibleOfflineNoticeTitle => 'You are offline.';

  @override
  String get bibleBookTakenTitle =>
      'You have already contributed a voice-over for this book.';

  @override
  String get bibleForSomeoneElse =>
      'One verse per book, so this one is for someone else.';

  @override
  String get bibleThisVerseYoursToVoice => 'This verse is yours to voice.';

  @override
  String get bibleRecordListenUpload =>
      'Record it, listen back, then upload. You can voice one verse in each book, and nobody can replace it.';

  @override
  String get bibleReadVerseAloud => 'Read the verse aloud';

  @override
  String get bibleUploading => 'Uploading…';

  @override
  String get bibleUploadMyVerse => 'Upload my verse';

  @override
  String get bibleCouldNotPlayRetry => 'Could not play. Tap to retry.';

  @override
  String get bibleLoadingRecording => 'Loading recording…';

  @override
  String get biblePlayingNow => 'Playing';

  @override
  String get bibleUnderReviewTag => 'Under review';

  @override
  String get bibleActionPlay => 'Play';

  @override
  String get bibleActionStop => 'Stop';

  @override
  String get bibleActionRetry => 'Retry';

  @override
  String biblePlayVerseLabel(String action, String ref, String name) {
    return '$action $ref read by $name';
  }

  @override
  String get bibleOneVoicePerVerseNote =>
      'One voice per verse, first come, first served. Every accent and every age is welcome, so there is no voting on voices.';

  @override
  String get bibleAwaitingReviewNote =>
      'Listeners reported this voice-over and a moderator is reviewing it. It stays up until a decision.';

  @override
  String get bibleAlreadyReportedNote =>
      'You have already reported this voice-over. A moderator will review it.';

  @override
  String get bibleThisIsYourVerse => 'This is your verse';

  @override
  String get bibleReportVoiceOver => 'Report Voice-Over';

  @override
  String get bibleWhatIsWrong => 'What is wrong with this voice-over?';

  @override
  String get bibleReportNoteHint =>
      'Tell the moderators what is wrong (optional)';

  @override
  String get bibleReportReasonNote =>
      'Accents, age and pronunciation are never a reason to report. A moderator listens and decides.';

  @override
  String get bibleSendingReport => 'Sending…';

  @override
  String get bibleSendReport => 'Send report';

  @override
  String get genericBack => 'Back';

  @override
  String get reportReasonProfanity => 'Profanity or offensive language';

  @override
  String get reportReasonUnclear => 'Unintelligible or unclear recording';

  @override
  String get reportReasonWrongVerse => 'Incorrect verse reading';

  @override
  String get reportReasonInappropriate => 'Inappropriate or abusive content';

  @override
  String get reportReasonOther => 'Other';

  @override
  String editionSummary(String language, String translation, String round) {
    return '$language · $translation · Round $round';
  }

  @override
  String editionPercentVoiced(int percent) {
    return '$percent% voiced';
  }

  @override
  String editionOfVerses(String total) {
    return 'of $total verses';
  }

  @override
  String editionIntro(int voiced) {
    return 'First come, first served: each verse has one voice. You can voice one verse in each of the 66 books, and anyone is welcome: kids, grandparents, every accent. You have voiced $voiced of 66.';
  }

  @override
  String get bibleThisChapterKicker => 'This chapter';

  @override
  String get bibleEveryVerseVoiced => 'Every verse has a voice';

  @override
  String get bibleNextOpenVerseKicker => 'Next open verse';

  @override
  String bibleVoiceVerseLabel(String book, int chapter, int verse) {
    return 'Voice $book $chapter:$verse';
  }

  @override
  String get textSizeSmall => 'Small';

  @override
  String get textSizeMedium => 'Medium';

  @override
  String get textSizeLarge => 'Large';

  @override
  String textSizeSemantics(String label) {
    return '$label text';
  }

  @override
  String get offlineReadOffline => 'Read offline';

  @override
  String get offlineLibraryLoadFailed => 'Your library could not load.';

  @override
  String get offlineSignInToBuy =>
      'Sign in with your email account to buy books and read them offline.';

  @override
  String offlineDownloading(String book, String translation, int percent) {
    return 'Downloading $book ($translation)… $percent%';
  }

  @override
  String offlineOnDeviceNote(String book, String translation) {
    return '$book ($translation) is on this device and reads without internet.';
  }

  @override
  String get offlineRemoveFromDevice => 'Remove from this device';

  @override
  String get offlineKeepForeverNote =>
      'You keep the book: download it again any time, free.';

  @override
  String get offlineOwnNote =>
      'You own this book. Download it in any translation, as often as you like, without paying again.';

  @override
  String offlineDownloadTranslation(String translation) {
    return 'Download $translation';
  }

  @override
  String get offlineNotAvailable =>
      'This book is not available for download yet.';

  @override
  String offlineBuyOnceNote(String book) {
    return 'Buy $book once to read it offline in every translation. Downloading again is always free.';
  }

  @override
  String offlineBuyFor(String price) {
    return 'Buy for $price';
  }

  @override
  String offlineFinishBuying(String price) {
    return 'Finish buying · $price';
  }

  @override
  String offlineSavedToast(String book) {
    return '$book saved for offline reading';
  }

  @override
  String get offlineDownloadOfflineRetry =>
      'You are offline. Try the download again when you are connected.';

  @override
  String offlineRemovedToast(String book) {
    return '$book removed from this device. You still own it.';
  }

  @override
  String get bibleVoicesFromDownloadNote => 'You are offline. These voices play from your download. Recording comes back when you are connected.';

  @override
  String get offlineStorageFull => 'There is not enough space on this device. Free some space and try again.';

  @override
  String get offlineVoicesTitle => 'Voices offline';

  @override
  String offlineVoicesNote(String book) {
    return 'Download the readers\' voices of $book to listen without internet. They take more space than the text.';
  }

  @override
  String get offlineVoicesDownload => 'Download voices';

  @override
  String get offlineVoicesPreparing => 'Getting the list of voices…';

  @override
  String offlineVoicesDownloading(int done, int total) {
    return 'Downloading voices… $done of $total';
  }

  @override
  String get offlineVoicesCancel => 'Stop download';

  @override
  String offlineVoicesOnDevice(String book) {
    return 'The voices of $book are on this device and play without internet.';
  }

  @override
  String get offlineVoicesRemove => 'Remove voices only';

  @override
  String offlineVoicesSavedToast(String book) {
    return 'Voices of $book saved for offline listening';
  }

  @override
  String offlineVoicesRemovedToast(String book) {
    return 'Voices of $book removed from this device';
  }

  @override
  String get offlineVoicesStoppedToast => 'Download stopped. The voices already saved stay, and the next download picks up from there.';

  @override
  String get offlineVoicesNoneYet => 'No voices are ready to download for this book yet.';

  @override
  String purchaseSandboxSaveNote(String book, String translation) {
    return 'Save $book ($translation) on this device using the local sandbox.';
  }

  @override
  String get purchaseSavingBook => 'Saving book…';

  @override
  String get purchaseTestDownload => 'Test download (no charge)';

  @override
  String get purchasePriceLabel => 'Price';

  @override
  String get purchaseTranslationsLabel => 'Translations';

  @override
  String get purchaseTranslationsValue => 'All, now and later';

  @override
  String get purchaseDownloadsLabel => 'Downloads';

  @override
  String get purchaseDownloadsValue => 'Free, any time';

  @override
  String get purchasePayOnceNote =>
      'You pay once. Reinstalling the app or signing in on another phone keeps the book yours.';

  @override
  String get purchaseStarting => 'Starting…';

  @override
  String get purchaseContinueToPayment => 'Continue to payment';

  @override
  String get purchaseSandboxNote =>
      'Test payment (sandbox): no money moves. Real payments will use the App Store or Google Play.';

  @override
  String purchasePayFor(String price, String book) {
    return 'Pay $price for $book?';
  }

  @override
  String purchasePay(String price) {
    return 'Pay $price';
  }

  @override
  String get purchaseCardDeclined => 'Card declined';

  @override
  String get purchaseCancel => 'Cancel';

  @override
  String get purchaseConfirming => 'Confirming the payment with the provider…';

  @override
  String get purchaseAlreadyOwnTitle => 'You already own it';

  @override
  String get purchaseDownloadFromBookPage => 'Download it from the book page.';

  @override
  String purchaseCompleteTitle(String book) {
    return '$book is yours';
  }

  @override
  String purchaseCompleteBody(String price) {
    return 'Paid $price. Download it now to read without internet; downloading again is always free.';
  }

  @override
  String get purchasePendingNote =>
      'The payment is still being processed. Your book appears here as soon as the provider confirms it.';

  @override
  String get purchaseCheckAgain => 'Check again';

  @override
  String get purchaseDeclinedNote =>
      'The payment was declined, so nothing was charged and the book is not yours yet.';

  @override
  String get purchaseCancelledNote =>
      'You cancelled the payment. Nothing was charged.';

  @override
  String get purchaseRefundNote =>
      'This payment will be refunded: you already own this book.';

  @override
  String get purchasePaymentsUnavailable =>
      'Payments are not available on this device yet.';

  @override
  String get purchaseSignInToBuy =>
      'Sign in with your email account to buy books.';

  @override
  String get purchaseCouldNotSave => 'Could not save this book. Try again.';

  @override
  String get loadingEllipsis => 'Loading…';

  @override
  String get genericOpen => 'Open';

  @override
  String get genericOk => 'OK';

  @override
  String get genericClear => 'Clear';

  @override
  String get prayerWallKicker => 'Prayer Wall';

  @override
  String get askForPrayerKicker => 'Ask for prayer';

  @override
  String wallOpenRequestsKicker(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open requests',
      one: '1 open request',
    );
    return '$_temp0';
  }

  @override
  String get wallNeedsVoiceTitle => 'Someone needs your voice';

  @override
  String mineOpenRequestsKicker(int count, int max) {
    return '$count of $max open requests';
  }

  @override
  String get minePrayerRequestsTitle => 'Your prayer requests';

  @override
  String get historyPastRequestsKicker => 'Your past requests';

  @override
  String get historyTitle => 'Prayer history';

  @override
  String get wallLoadMoreRequests => 'Load more requests';

  @override
  String get askForPrayerButton => 'Ask for prayer';

  @override
  String get prayerSearchHint => 'Search requests';

  @override
  String get wallSortNewest => 'Newest';

  @override
  String get wallSortEndingSoon => 'Ending soon';

  @override
  String get wallFilterSaved => 'Saved';

  @override
  String get wallFilterNotPrayedToday => 'Not prayed today';

  @override
  String filtersButtonActive(int count) {
    return 'Filters $count';
  }

  @override
  String get filtersButtonLabel => 'Filters';

  @override
  String get filtersTitle => 'Filters';

  @override
  String get genericCategory => 'Category';

  @override
  String get categoryAllOption => 'All';

  @override
  String get filterPrayerCountLabel => 'Prayer count';

  @override
  String get filterLanguageLabel => 'Language';

  @override
  String get languageNameEnglish => 'English';

  @override
  String get filterShowRequests => 'Show requests';

  @override
  String get wallEmptyFilteredTitle => 'No requests match these filters';

  @override
  String get wallEmptyTitle => 'No open prayer requests yet';

  @override
  String get wallEmptyFilteredBody => 'Try another search or clear a filter.';

  @override
  String get wallEmptyBody => 'Tap Ask for prayer to share a request.';

  @override
  String get prayerTabWall => 'Wall';

  @override
  String get prayerTabForMe => 'For me';

  @override
  String get prayerTabHistory => 'History';

  @override
  String get prayerCategoryHealth => 'Health';

  @override
  String get prayerCategoryFamily => 'Family';

  @override
  String get prayerCategoryWork => 'Work';

  @override
  String get prayerCategoryExams => 'Exams';

  @override
  String get prayerCategoryFaith => 'Faith';

  @override
  String get prayerCategoryOther => 'Other';

  @override
  String get prayerCategoryDefault => 'Prayer';

  @override
  String get requestRemoveFromSaved => 'Remove from saved';

  @override
  String get requestSaveRequest => 'Save request';

  @override
  String get requestSavedUpdateFailed =>
      'Could not update saved requests. Try again.';

  @override
  String requestDayPill(int day) {
    return 'Day $day';
  }

  @override
  String get requestWhoPrayedToday => 'Who prayed today';

  @override
  String get requestNoOnePrayedYet =>
      'No one has prayed yet. Be the first voice.';

  @override
  String morePrayersLinkLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count more prayers',
      one: '+ 1 more prayer',
    );
    return '$_temp0';
  }

  @override
  String get requestFullListen => 'Full · listen';

  @override
  String get requestPrayButton => 'Pray';

  @override
  String get requestYouPrayedTag => 'You prayed';

  @override
  String requestVoiceDuration(String duration) {
    return 'Voice · $duration';
  }

  @override
  String get requestPlayYourRequest => 'Play your request';

  @override
  String get requestPlayTheirRequest => 'Play their request';

  @override
  String get requestRetryYourRequestRecording => 'Retry your request recording';

  @override
  String get requestRetryTheirRequestRecording =>
      'Retry their request recording';

  @override
  String get requestStopYourRequest => 'Stop your request';

  @override
  String get requestStopTheirRequest => 'Stop their request';

  @override
  String get writtenRequestLabel => 'Written request';

  @override
  String get yourRequestLabel => 'Your request';

  @override
  String get theirRequestLabel => 'Their request';

  @override
  String get requestRecordingUnavailable =>
      'Request recording unavailable or expired';

  @override
  String get voicesLoadAllFailed =>
      'Could not load every prayer. Check your connection and retry.';

  @override
  String get voicesNoneForRequest =>
      'No prayer recordings are available for this request.';

  @override
  String playPrayerFromName(String name) {
    return 'Play prayer from $name';
  }

  @override
  String retryPrayerFromName(String name) {
    return 'Retry prayer from $name';
  }

  @override
  String stopPrayerFromName(String name) {
    return 'Stop prayer from $name';
  }

  @override
  String get prayerRecordingUnavailable =>
      'Prayer recording unavailable or expired';

  @override
  String get locationNotShared => 'Location not shared';

  @override
  String requestLocationDuration(String location, String duration) {
    return '$location · $duration';
  }

  @override
  String get myRequestsAcrossKicker => 'Across your requests';

  @override
  String myRequestsPlayNewTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Play $count new prayers',
      one: 'Play 1 new prayer',
    );
    return '$_temp0';
  }

  @override
  String myRequestsLimitNote(int max) {
    return 'You can have up to $max requests open at once';
  }

  @override
  String get myRequestsAtLimitSuffix =>
      '. You are at the limit, so a new request can be posted when one ends';

  @override
  String get myRequestsHistoryDeletedNote =>
      'When a request’s 24 hours end, its voices are deleted and it moves to History with the names of everyone who prayed.';

  @override
  String get myRequestsHistoryRetainedNote =>
      'When a request’s 24 hours end, its recordings are deleted and its status and prayer names are retained.';

  @override
  String myRequestOpenSemantics(String title) {
    return 'Open $title';
  }

  @override
  String get requestKindText => 'Text';

  @override
  String get requestKindVoice => 'Voice';

  @override
  String get requestAnonymousLabel => 'Anonymous';

  @override
  String get requestYourNameLabel => 'Your name';

  @override
  String myRequestsPrayedCountChip(int count, int max) {
    return '$count / $max prayed';
  }

  @override
  String myRequestsNewBadge(int count) {
    return '$count new';
  }

  @override
  String get myRequestsPlayNew => 'Play new';

  @override
  String get myRequestsPlayAll => 'Play all';

  @override
  String get myRequestCancelButton => 'Cancel request';

  @override
  String get myRequestCancellingEllipsis => 'Cancelling…';

  @override
  String get myRequestCancelConfirmTitle => 'Cancel request?';

  @override
  String get myRequestCancelConfirmBody =>
      'This removes it from your active prayer requests. It cannot be reopened; you can post a new request afterward.';

  @override
  String get myRequestCancelledToast => 'Request cancelled.';

  @override
  String get myRequestBackSemantics => 'Back to your requests';

  @override
  String hoursLeftChip(int hours) {
    return '${hours}h left';
  }

  @override
  String get postedAnonymously => 'Posted anonymously';

  @override
  String get postedWithName => 'Posted with your name';

  @override
  String get godAnsweredLabel => 'God answered';

  @override
  String prayersCountChip(int count, int max) {
    return '$count / $max prayers';
  }

  @override
  String get peoplePrayedForYou => 'people prayed for you';

  @override
  String get yourWrittenRequestLabel => 'Your written request';

  @override
  String get giftSentLabel => 'Gift sent';

  @override
  String get loveGiftLabel => 'Love gift';

  @override
  String get markingLabel => 'Marking';

  @override
  String historyDeletedKeepNote(int hours) {
    return 'The voices are kept for $hours more hours, then deleted to save storage. Your request text and the names of everyone who prayed stay in History, so you can pray again or thank them later.';
  }

  @override
  String historyRetainedKeepNote(int hours) {
    return 'The voices are kept for $hours more hours, then deleted. The request status and names of people who prayed are retained.';
  }

  @override
  String get noPrayersYetFinePrint =>
      'No prayers yet. Your request is on the wall now.';

  @override
  String get voiceNewBadge => 'new';

  @override
  String get myRequestMarkedAnsweredToast =>
      'Request marked answered. Your replies are in History.';

  @override
  String get requestUpdateFailedToast =>
      'Could not update this request. Try again.';

  @override
  String get historyApiUnavailableNote =>
      'The Prayer API currently provides active requests only. Previous requests and expired rounds are not available here yet.';

  @override
  String get historyUnavailableTitle => 'History is not available yet';

  @override
  String get historyUnavailableBody =>
      'Your previous requests and their prayer rounds will appear here when the API supports History.';

  @override
  String get historyActiveKeepNote =>
      'Voice prayers are deleted after 24 hours. What stays here is the text, its status, and the names of everyone who prayed, across every round.';

  @override
  String get historyLoadMoreButton => 'Load more history';

  @override
  String get historyEmptyTitle => 'No past requests yet';

  @override
  String get historyEmptyBody =>
      'Requests you create will appear here after their first round ends.';

  @override
  String get historyMarkedAnsweredToast =>
      'Praise God! You can now send a love gift.';

  @override
  String get historyRoundEndedStatus => 'Round ended';

  @override
  String get historyStillPrayingStatus => 'Still praying';

  @override
  String get voiceRequestLabel => 'Voice request';

  @override
  String get historyPeoplePrayedSuffix => ' people prayed';

  @override
  String historyRoundLabel(int round) {
    return 'Round $round';
  }

  @override
  String historySinceLabel(String since) {
    return 'Since $since';
  }

  @override
  String get historyOnWallNow => 'On the wall now';

  @override
  String historyLastPosted(String date) {
    return 'Last posted $date';
  }

  @override
  String get prayAgainButton => 'Pray again';

  @override
  String get historyPostedTodayButton => 'Posted today';

  @override
  String get historyRoundOpenStatus => 'Open';

  @override
  String get historyRoundExpiredStatus => 'Expired';

  @override
  String get historyRoundCancelledStatus => 'Cancelled';

  @override
  String get historyRequestCancelledStatus => 'Cancelled';

  @override
  String historyRoundSubtitle(String status, int count) {
    return '$status · $count prayers';
  }

  @override
  String get noRecordingsForRound =>
      'No prayer recordings are available for this round.';

  @override
  String get recordingExpiredLabel => 'Recording expired';

  @override
  String get recordingUnavailableLabel => 'Recording unavailable';

  @override
  String historyPrayerLocationStatus(String location, String status) {
    return '$location · $status';
  }

  @override
  String get whatCanWePrayForTitle => 'What can we pray for?';

  @override
  String get titleFieldHint => 'Short title, e.g. Healing for my mother';

  @override
  String get howToShareLabel => 'How do you want to share it?';

  @override
  String get tellUsInYourVoiceLabel => 'Tell us in your own voice';

  @override
  String get writeRequestBodyHint =>
      'Write what you would like people to pray for. Strangers will answer with their voice.';

  @override
  String get writeRequestLabel => 'Write your request';

  @override
  String get addVoiceLabel => 'Add your voice';

  @override
  String get writeOrVoiceRequiredError =>
      'Write a request or record your voice.';

  @override
  String charCountLabel(int count, int max) {
    return '$count / $max';
  }

  @override
  String get postAnonymouslyLabel => 'Post anonymously';

  @override
  String get onlyCityShownSubtitle => 'Only your city is shown';

  @override
  String get newRequestRetentionNote =>
      'Your request stays open for 24 hours and takes up to 100 voice prayers. When the day ends, both request and prayer recordings are deleted; request details and prayer names are retained.';

  @override
  String get openRequestLimitError => 'You already have three requests open.';

  @override
  String get postRequestFailedError =>
      'Could not post your request. Check your connection and try again.';

  @override
  String get postingEllipsis => 'Posting…';

  @override
  String get postRequestButton => 'Post request';

  @override
  String get requestPostedTitle => 'Request posted';

  @override
  String get requestPostedBody =>
      'People can pray for you for the next 24 hours. Today’s prayer recordings appear under “For me”.';

  @override
  String requestLimitTitle(int max) {
    return 'You have $max open requests';
  }

  @override
  String requestLimitBody(int max) {
    return 'To keep the wall fair, each person can have up to $max requests open at once. A new one can be posted as soon as one of yours ends.';
  }

  @override
  String get prayAgainPostFailedError =>
      'Could not post this round. Check your connection and try again.';

  @override
  String prayAgainPostedTitle(int round) {
    return 'Round $round is on the wall';
  }

  @override
  String prayAgainPostedBody(String title, String count) {
    return '“$title” is open for another 24 hours. The $count people who prayed before stay on your list.';
  }

  @override
  String prayAgainKicker(int round) {
    return 'Pray again · round $round';
  }

  @override
  String get prayAgainPostItTitle => 'Post it for another 24 hours';

  @override
  String get prayAgainVoiceExpiredNote =>
      'Your recording has expired. This round shares your request title as text.';

  @override
  String get prayAgainTextSharedNote =>
      'Your original request will be shared again. Previous rounds and the people who prayed stay in History.';

  @override
  String get prayedSoFarLabel => 'Prayed so far';

  @override
  String peopleCountValue(String count) {
    return '$count people';
  }

  @override
  String get thisRoundLabel => 'This round';

  @override
  String thisRoundValue(int max) {
    return '24 hours · up to $max prayers';
  }

  @override
  String get limitLabel => 'Limit';

  @override
  String get oneActiveRoundValue => 'One active round at a time';

  @override
  String get postAgainButton => 'Post again';

  @override
  String get waitThenSendAgainError =>
      'Please wait a moment, then tap Send again.';

  @override
  String get recordingStillHereError =>
      'Your recording is still here. You can send the same take again.';

  @override
  String get alreadyPrayedTodayError =>
      'You have already prayed for this request today.';

  @override
  String get requestReachedMaxPrayersError =>
      'This request reached 100 prayers. You can still listen.';

  @override
  String get requestExpiredError => 'This request has ended.';

  @override
  String get sendPrayerFailedError =>
      'Could not send your prayer. Check your connection and try again.';

  @override
  String get prayerSentTitle => 'Prayer sent';

  @override
  String get prayerSentBody =>
      'Your voice is available to them until this request day ends, then the recording is deleted.';

  @override
  String get requestEndedTitle => 'This request has ended';

  @override
  String get requestEndedBody =>
      'The 24-hour prayer day is over. Its recordings are no longer available.';

  @override
  String requestSheetKicker(int hours, String author, String place) {
    return '$hours hours left · $author, $place';
  }

  @override
  String get voicePrayersHeader => 'Voice prayers';

  @override
  String get youPrayedBody =>
      'Your 20-second prayer was delivered. They will hear your voice.';

  @override
  String get prayForThemTitle => 'Pray for them';

  @override
  String get cannotPrayOwnRequestNote =>
      'You can\'t pray for your own request. Share it and others will.';

  @override
  String get speakShortPrayerLabel => 'Speak a short prayer';

  @override
  String get prayerPlaybackSampleText =>
      'Lord, please be with them today. Amen.';

  @override
  String get sendingEllipsis => 'Sending…';

  @override
  String sendInCountdown(String clock) {
    return 'Send in $clock';
  }

  @override
  String get sendMyPrayerButton => 'Send my prayer';

  @override
  String get requestFullBold => 'This request is full.';

  @override
  String requestFullRest(int max) {
    return ' $max people have prayed, so recording is closed. You can still listen to every prayer.';
  }

  @override
  String get thankYouSentTitle => 'Thank you sent';

  @override
  String thankYouSentBody(String people, String share, String title) {
    return '$people people just received $share points each, with a note that their prayer for “$title” was answered.';
  }

  @override
  String loveGiftKicker(String title) {
    return 'Love gift · $title';
  }

  @override
  String thankPeopleWhoPrayedTitle(String people) {
    return 'Thank the $people people who prayed';
  }

  @override
  String get customAmountHint => 'Custom amount';

  @override
  String get pointsSuffix => 'points';

  @override
  String sharePerPersonValue(String amount) {
    return '$amount points';
  }

  @override
  String get youGiveLabel => 'You give';

  @override
  String get splitEvenlyLabel => 'Split evenly, each gets';

  @override
  String get balanceAfterLabel => 'Your balance after';

  @override
  String get loveGiftKeepNotePrefix => 'Everyone who prayed';

  @override
  String loveGiftKeepNoteRoundsClause(int rounds) {
    return ', in all $rounds rounds,';
  }

  @override
  String get loveGiftKeepNoteSuffix =>
      ' gets the same share. Their voices were deleted after 24 hours, but their names were kept so they can be thanked, with a note that this prayer was answered.';

  @override
  String sendAmountPointsButton(String amount) {
    return 'Send $amount points';
  }

  @override
  String get sendPointsButton => 'Send points';

  @override
  String get genericClose => 'Close';

  @override
  String get genericCancel => 'Cancel';

  @override
  String get genericSave => 'Save';

  @override
  String get genericLoadMore => 'Load more';

  @override
  String get circlesKicker => 'Churches, fellowships, friends';

  @override
  String get circlesTitle => 'Your circles';

  @override
  String get circlesIntro =>
      'Any group can make a circle: a church, a Bible study or a group of friends. Each reads its own Bible and prays together, with no limits inside.';

  @override
  String get circlesCreateButton => 'Create';

  @override
  String get circlesFindPublicButton => 'Find public';

  @override
  String get circlesCodeButton => 'Code';

  @override
  String get circlesLoadFailed => 'Could not load your circles.';

  @override
  String get circlesEmptyNote =>
      'You have not joined a circle yet. Create one, find a public circle, or join with a code.';

  @override
  String get circlesMemberCountNote =>
      'Member counts are never shown, so a big church and a small group are equal. Circles are compared by how many times they have finished the Bible.';

  @override
  String get circlesDemoNote =>
      'These circles are example data for the demo. Nothing here is saved or shared.';

  @override
  String get circleProgressNotTrackedShort => 'Progress not tracked yet';

  @override
  String get circleProgressNotTrackedNote =>
      'Circle Bible progress is not tracked yet.';

  @override
  String get circleVisibilityPublic => 'Public';

  @override
  String get circleVisibilityPrivate => 'Private';

  @override
  String get circleRoleOwnerSuffix => 'owner';

  @override
  String get circleRoleAdminSuffix => 'admin';

  @override
  String get circleCreateFailedError =>
      'Could not create your circle. Check your connection and try again.';

  @override
  String get circleCreatedTitle => 'Circle created';

  @override
  String circleCreatedPublicBody(String name) {
    return '$name is public: anyone can find and join it.';
  }

  @override
  String circleCreatedPrivateBody(String name) {
    return '$name is private: share an invitation code so others can join.';
  }

  @override
  String get circlesCreateHeaderTitle => 'Create a circle';

  @override
  String get circleNameHint => 'Circle name';

  @override
  String get circleDescriptionHintOptional =>
      'What is this circle for? (optional)';

  @override
  String get circleWhoCanFindLabel => 'Who can find this circle?';

  @override
  String get circlePublicNote => 'Anyone can find and join a public circle.';

  @override
  String get circlePrivateNote =>
      'A private circle is joined only with an invitation code.';

  @override
  String get circleLanguageHintOptional => 'Language (optional)';

  @override
  String get circleCountryHintOptional => 'Country (optional)';

  @override
  String get circleCreatingEllipsis => 'Creating…';

  @override
  String get circleCreateSubmitButton => 'Create circle';

  @override
  String get circlesFindHeaderTitle => 'Find a public circle';

  @override
  String get circleSearchByNameHint => 'Search by name';

  @override
  String get circleJoinFailedError =>
      'Could not join. Check your connection and try again.';

  @override
  String get circleNoPublicCirclesYet => 'No public circles yet.';

  @override
  String circleNoPublicCirclesMatch(String query) {
    return 'No public circles match “$query”.';
  }

  @override
  String get circleJoinedButton => 'Joined';

  @override
  String get circleJoiningEllipsis => 'Joining…';

  @override
  String get circleJoinButton => 'Join';

  @override
  String get circleCodeInvalidError =>
      'This code is invalid or no longer available.';

  @override
  String get circleJoinedTitle => 'Joined';

  @override
  String circleJoinedBody(String name) {
    return 'You are now part of $name.';
  }

  @override
  String get circleJoinWithCodeTitle => 'Join with a code';

  @override
  String get circleJoinCodeInstructions =>
      'Ask the circle for its invitation code, then enter it below.';

  @override
  String get circleInvitationCodeHint => 'Invitation code';

  @override
  String get circleJoinCircleButton => 'Join circle';

  @override
  String get circleSettingsUpdatedToast => 'Circle settings updated.';

  @override
  String get circleSaveFailedError =>
      'Could not save. Check your connection and try again.';

  @override
  String get circleCreateInviteFailedError =>
      'Could not create an invitation. Try again.';

  @override
  String get circleInviteRevokedToast => 'Invitation revoked.';

  @override
  String get circleRevokeInviteFailedError =>
      'Could not revoke the invitation.';

  @override
  String get circleInviteCodeCopiedToast => 'Invitation code copied.';

  @override
  String get circleCopyCodeFailedError => 'Could not copy the code.';

  @override
  String circleLeftToast(String name) {
    return 'Left $name.';
  }

  @override
  String get circleTransferOwnershipError =>
      'Transfer ownership before leaving this circle.';

  @override
  String get circleLeaveFailedError =>
      'Could not leave. Check your connection and try again.';

  @override
  String get circleUpdatesLoadFailedError =>
      'Could not load this circle’s activity.';

  @override
  String get circleProgressLoadFailedError =>
      'Could not load this circle’s Bible progress.';

  @override
  String get circlePrayersLoadFailedError =>
      'Could not load this circle’s prayer requests.';

  @override
  String get circleMembersLoadFailedError =>
      'Could not load this circle’s members.';

  @override
  String get circleRemoveOwnerError => 'The circle’s owner cannot be removed.';

  @override
  String get circleRemoveForbiddenError =>
      'You are not allowed to remove members of this circle.';

  @override
  String circleRemoveAlreadyGoneError(String name) {
    return '$name is no longer a member of this circle.';
  }

  @override
  String get circleRemoveFailedError =>
      'Could not remove this member. Check your connection and try again.';

  @override
  String get circlePrayerSignInError =>
      'Sign in again to update this prayer request.';

  @override
  String get circlePrayerMarkAnswered => 'Mark answered';

  @override
  String get circlePrayerNotAuthorError =>
      'Only the author can mark this request answered.';

  @override
  String get circlePrayerAccessError =>
      'You can no longer access this prayer request.';

  @override
  String get circlePrayerPostFailedError =>
      'Could not post your request. Check your connection and try again.';

  @override
  String get circlePrayerPostForbiddenError =>
      'You are no longer a member of this circle.';

  @override
  String get circleUnavailableError =>
      'This circle is archived, so its prayer board is read-only.';

  @override
  String get circleDetailTitle => 'Circle';

  @override
  String get circleLoadFailedError => 'Could not load this circle.';

  @override
  String get circleSettingsHeader => 'Circle settings';

  @override
  String get circleEditSettingsButton => 'Edit settings';

  @override
  String get circleLeavingEllipsis => 'Leaving…';

  @override
  String get circleLeaveCircleButton => 'Leave circle';

  @override
  String get circleEditCircleTitle => 'Edit circle';

  @override
  String get circleDescriptionHintPlainOptional => 'Description (optional)';

  @override
  String get circleLanguageHintPlain => 'Language';

  @override
  String get circleCountryHintPlain => 'Country';

  @override
  String get circleSavingEllipsis => 'Saving…';

  @override
  String get circleMembersHeader => 'Members';

  @override
  String circleJoinedOnLabel(String date) {
    return 'Joined $date';
  }

  @override
  String get circleRoleOwnerBadge => 'Owner';

  @override
  String get circleRoleAdminBadge => 'Admin';

  @override
  String get circleRoleMemberBadge => 'Member';

  @override
  String get circleInvitationsHeader => 'Invitations';

  @override
  String get circleCopyInviteCodeSemantics => 'Copy invitation code';

  @override
  String get circleRevokeInviteSemantics => 'Revoke invitation';

  @override
  String get circleCreateInviteCodeButton => 'Create invitation code';

  @override
  String get circleTabUpdates => 'Updates';

  @override
  String get circleTabBible => 'Bible';

  @override
  String get circleTabPrayers => 'Prayers';

  @override
  String get circleTabMembers => 'Members';

  @override
  String get circleInviteButton => 'Invite';

  @override
  String get circleListenButton => 'Listen';

  @override
  String get circleBackToCirclesSemantics => 'Back to circles';

  @override
  String get circleYouAreOwnerSuffix => 'you are owner';

  @override
  String get circleYouAreAdminSuffix => 'you are admin';

  @override
  String get circleStatBibleFinished => 'Bible finished';

  @override
  String circleStatRoundLabel(int round) {
    return 'round $round';
  }

  @override
  String get circleStatPrayersThisWeek => 'prayers this week';

  @override
  String get circleReadingTitle => 'Shared Bible reading';

  @override
  String get circleReadingRefresh => 'Refresh shared reading';

  @override
  String get circleReadingEmpty => 'No chapter has been selected yet.';

  @override
  String get circleReadingChoose => 'Choose a chapter';

  @override
  String get circleReadingOpen => 'Read chapter';

  @override
  String circleReadingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members have read this chapter',
      one: '1 member has read this chapter',
    );
    return '$_temp0';
  }

  @override
  String circleReadingSetBy(String name, String time) {
    return 'Selected by $name · $time';
  }

  @override
  String get circleReadingReadOnly =>
      'You cannot change this circle’s reading selection.';

  @override
  String get circleReadingInvalid =>
      'Choose a valid translation, book, and chapter.';

  @override
  String get circleUpdatesRefresh => 'Refresh updates';

  @override
  String get circleUpdatesHeader => 'Latest';

  @override
  String get circleUpdatesDashboardLabel => 'Dashboard';

  @override
  String get circleUpdatesEmptyNote => 'No activity yet in this circle.';

  @override
  String circleUpdateAskedLabel(String name, String title) {
    return '$name asked for prayer: “$title”';
  }

  @override
  String circleUpdatePrayedLabel(String name, String message) {
    return '$name prayed for $message';
  }

  @override
  String circleUpdateRequestAnsweredLabel(String name, String message) {
    return '$name marked “$message” answered';
  }

  @override
  String circleUpdateReadingChangedLabel(String name, String message) {
    return '$name set the circle’s reading to $message';
  }

  @override
  String circleBibleOverlineLabel(String language, int round) {
    return 'Our Bible · $language · Round $round';
  }

  @override
  String circleBibleFinishedBadge(int times) {
    return 'Finished $times×';
  }

  @override
  String circleBibleVersesCounter(String read, String total) {
    return '$read of $total verses';
  }

  @override
  String get circleBibleRoundNote =>
      'Only members hear these voices. Read as many verses as you like, in any book. When every verse is read, the circle starts the next round.';

  @override
  String get circleBooksHeader => 'Books';

  @override
  String get circleBooksAllLabel => 'All 66';

  @override
  String circleBookVersesLabel(String read, String total) {
    return '$read / $total verses';
  }

  @override
  String circlePrayersNote(String circleName) {
    return 'Only members of $circleName see these. Same wall, For me and History as the Prayers tab. Circle requests have no daily limit.';
  }

  @override
  String get circlePrayerTabWall => 'Wall';

  @override
  String get circlePrayerTabForMe => 'For me';

  @override
  String get circlePrayerTabHistory => 'History';

  @override
  String get circlePrayerSearchHint => 'Search requests';

  @override
  String get circlePrayerSortNewest => 'Newest';

  @override
  String get circlePrayerSortEndingSoon => 'Ending soon';

  @override
  String get circlePrayerFilterSaved => 'Saved';

  @override
  String get circlePrayerFilterNotPrayedToday => 'Not prayed today';

  @override
  String get circlePrayerAskButton => 'Ask for prayer';

  @override
  String get circlePrayerEmptyNote => 'No prayer requests yet.';

  @override
  String get circlePrayerForMeEmptyNote =>
      'No new voice prayers for your requests yet.';

  @override
  String get circlePrayerHistoryEmptyNote => 'No past requests yet.';

  @override
  String get circlePrayerComposeTitle => 'Ask for prayer';

  @override
  String get circleAskForPrayerHint => 'What\'s on your heart?';

  @override
  String get circlePrayerPostButton => 'Post';

  @override
  String get circlePrayerPostingEllipsis => 'Posting…';

  @override
  String circleMembersVersesReadLabel(int count) {
    return '$count verses read';
  }

  @override
  String get circleRemoveMemberButton => 'Remove';

  @override
  String circleMemberRemovedToast(String name) {
    return '$name removed.';
  }

  @override
  String get circleInvitePeopleButton => 'Invite people';

  @override
  String get pointsBalancePill => 'Your balance';

  @override
  String pointsPerDollarPill(int count) {
    return '$count pts = \$1';
  }

  @override
  String get pointsStayInsideAppNote => 'Points stay inside the app';

  @override
  String get pointsAddPointsTitle => 'Add points';

  @override
  String get pointsDemoPackNote =>
      'Demo only: tapping a pack adds points without charging anything. The real app would use App Store / Google Play in-app purchase.';

  @override
  String get pointsActivityTitle => 'Activity';

  @override
  String pointsPackPurchaseToast(String points) {
    return '+$points points (demo)';
  }

  @override
  String pointsActivityBoughtTitle(String points) {
    return 'Bought $points points';
  }

  @override
  String get pointsActivityDemoPurchaseSubtitle => 'Demo purchase, no charge';

  @override
  String get pointsActivityLoveGiftSentTitle => 'Love gift sent';

  @override
  String pointsActivitySplitEvenlySubtitle(int recipients) {
    return 'Split evenly among $recipients people who prayed';
  }

  @override
  String get pointsOfflineBooksHeader => 'Your offline books';

  @override
  String pointsOwnedCountSuffix(int count) {
    return '$count owned';
  }

  @override
  String get pointsSignInForOfflineNote =>
      'Sign in with your email account to buy books and read them offline.';

  @override
  String get pointsBuyBookNote =>
      'Buy a book from its page in the Bible tab to read it without internet.';

  @override
  String pointsBookDetailLabel(int chapters, String translation) {
    String _temp0 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters chapters',
      one: '1 chapter',
    );
    return '$_temp0 · $translation';
  }

  @override
  String get pointsBoughtOnceNote =>
      'Bought once, yours on every device. Downloading again is always free.';

  @override
  String get adminBackToHomeSemantics => 'Back to Home';

  @override
  String get adminModeratorsOnlyTitle => 'Moderators only';

  @override
  String get adminModeratorsOnlyBody =>
      'The report queue is for moderators and admins.';

  @override
  String get adminReportQueueTitle => 'Report queue';

  @override
  String get adminTagLabel => 'ADMIN';

  @override
  String get adminStatToReview => 'to review';

  @override
  String get adminStatTotalReports => 'reports in total';

  @override
  String get adminStatRemovedThisWeek => 'removed this week';

  @override
  String get adminQueueExplainer =>
      'A voice-over comes here when six listeners report it. Nothing is hidden until a moderator decides: keep it, or remove it and reopen the verse for the next reader.';

  @override
  String get adminQueueEmptyNote => 'Nothing to review. Thank you!';

  @override
  String adminReportCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'REPORTS',
      one: 'REPORT',
    );
    return '$_temp0';
  }

  @override
  String adminReadByDetailLabel(String name, String detail) {
    return 'Read by $name · $detail';
  }

  @override
  String get reportStatusReported => 'Reported';

  @override
  String get reportStatusFlagged => 'Flagged for review';

  @override
  String get reportStatusKept => 'Kept';

  @override
  String get reportStatusRemoved => 'Removed · verse reopened';

  @override
  String adminReasonCountLabel(String reason, int count) {
    return '$reason ×$count';
  }

  @override
  String get adminPlayReportedRecordingSemantics => 'Play reported recording';

  @override
  String get adminStartReviewButton => 'Start review';

  @override
  String get adminRemoveReopenButton => 'Remove, reopen verse';

  @override
  String get adminKeepButton => 'Keep';

  @override
  String adminRemovedToast(String reference) {
    return '$reference removed. The verse is open again.';
  }

  @override
  String adminKeptToast(String reference) {
    return '$reference kept';
  }

  @override
  String adminUnderReviewToast(String reference) {
    return '$reference is under review';
  }

  @override
  String get adminOfflineRetryError =>
      'You are offline. Try again when you are connected.';

  @override
  String get accountKicker => 'Your account';

  @override
  String get accountExampleAccountLabel => 'Example account';

  @override
  String get accountEditProfileButton => 'Edit profile';

  @override
  String get accountSignOutButton => 'Sign out';

  @override
  String get accountSigningOutEllipsis => 'Signing out…';

  @override
  String get editProfileTitle => 'Edit profile';

  @override
  String get editProfileNameHint => 'Name';

  @override
  String get editProfileCityHint => 'City';

  @override
  String get editProfileCountryHint => 'Country';

  @override
  String get editProfileChurchHint => 'Church';

  @override
  String get editProfileNameTooLongError =>
      'Keep your name under 100 characters.';

  @override
  String get editProfileCityTooLongError =>
      'Keep your city under 100 characters.';

  @override
  String get editProfileCountryTooLongError =>
      'Keep your country under 100 characters.';

  @override
  String get editProfileChurchTooLongError =>
      'Keep your church under 150 characters.';

  @override
  String get editProfileFillOneFieldError => 'Fill in at least one field.';

  @override
  String get editProfileUpdatedToast => 'Profile updated.';

  @override
  String get editProfileBadRequestError => 'Check your details and try again.';

  @override
  String get editProfileUnauthorizedError =>
      'Sign in again to update your profile.';

  @override
  String authNetworkError(String appName) {
    return 'Can’t reach $appName. Check your connection.';
  }

  @override
  String get genericSomethingWentWrongError =>
      'Something went wrong. Try again.';

  @override
  String get authCreateAccountTitle => 'Create your account';

  @override
  String get authWelcomeBackTitle => 'Welcome back';

  @override
  String get authNameOptionalHint => 'Name (optional)';

  @override
  String get authEmailHint => 'Email';

  @override
  String get authPasswordWithMinHint => 'Password (at least 8 characters)';

  @override
  String get authPasswordHint => 'Password';

  @override
  String get authNameTooLongError => 'Keep your name under 100 characters.';

  @override
  String get authEnterEmailError => 'Enter your email.';

  @override
  String get authInvalidEmailError => 'That doesn’t look like an email.';

  @override
  String get authEnterPasswordError => 'Enter your password.';

  @override
  String get authPasswordTooShortError => 'Use at least 8 characters.';

  @override
  String get authBadRequestError => 'Check your email and password.';

  @override
  String get authUnauthorizedError => 'Wrong email or password.';

  @override
  String get authConflictError => 'That email already has an account.';

  @override
  String get authPleaseWaitEllipsis => 'Please wait…';

  @override
  String get authCreateAccountButton => 'Create account';

  @override
  String get authSignInButton => 'Sign in';

  @override
  String get authSignInInsteadButton => 'Sign in instead';

  @override
  String get authSwitchToSignInLink => 'Have an account? Sign in';

  @override
  String get authSwitchToCreateLink => 'New here? Create an account';

  @override
  String get accountDiagnosticsButton => 'Diagnostics';

  @override
  String get recorderYourRecordingLabel => 'Your recording';

  @override
  String get recorderListenBeforeUploadSubtitle => 'Listen before you upload';

  @override
  String get recorderSimulatedTakeNothingToPlayToast =>
      'Simulated take: nothing to play back';

  @override
  String get recorderSimulatedPlaybackSubtitle => 'Simulated playback';

  @override
  String recorderIdleNote(String label, int maxSeconds) {
    return '$label · up to $maxSeconds seconds';
  }

  @override
  String get recorderRecordingNote => 'Recording… tap to stop';

  @override
  String get recorderSimulatedDoneNote =>
      'Simulated take (no microphone yet). Listen back, then upload.';

  @override
  String get recorderDoneNote => 'Listen back, then upload.';

  @override
  String get recorderPauseButton => 'Pause';

  @override
  String get recorderResumeButton => 'Resume';

  @override
  String get recorderListenBackButton => 'Listen back';

  @override
  String get recorderStopButton => 'Stop';

  @override
  String get recorderRecordAgainButton => 'Record again';

  @override
  String get recorderStopRecordingSemantics => 'Stop recording';

  @override
  String countdownHoursLeftSemantics(int hours) {
    return '$hours hours left';
  }

  @override
  String get voiceRowStopPlaybackSemantics => 'Stop playback';

  @override
  String get microphoneDeniedError =>
      'Allow the microphone to record. You can change it in your device settings.';

  @override
  String get microphoneStartFailedError =>
      'The microphone could not start. Please try again.';

  @override
  String get topBarAccountSemantics => 'Your account';

  @override
  String topBarRegionSemanticsWithCode(String country, String code) {
    return 'Country and language: $country, $code';
  }

  @override
  String topBarRegionSemanticsNoCode(String country) {
    return 'Country and language: $country';
  }

  @override
  String nowPlayingPositionSuffix(int index, int count) {
    return ' · $index of $count';
  }

  @override
  String get nowPlayingErrorSubtitle =>
      'Could not play. Tap the recording to retry.';

  @override
  String get nowPlayingLoadingSubtitle => 'Loading recording...';

  @override
  String get nowPlayingStopSemantics => 'Stop';
}
