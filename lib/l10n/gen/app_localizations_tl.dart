// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tagalog (`tl`).
class AppLocalizationsTl extends AppLocalizations {
  AppLocalizationsTl([String locale = 'tl']) : super(locale);

  @override
  String get navHome => 'Tahanan';

  @override
  String get navBible => 'Bibliya';

  @override
  String get navPrayers => 'Mga Panalangin';

  @override
  String get navCircles => 'Mga Circle';

  @override
  String get navPoints => 'Puntos';

  @override
  String get regionSheetKicker => 'Ginagamit sa buong app';

  @override
  String get regionSheetTitle => 'Bansa at wika';

  @override
  String get countryGroupLabel => 'Bansa o rehiyon';

  @override
  String get bibleLanguageGroupLabel => 'Wika ng Bibliya';

  @override
  String bibleSublabel(String translation) {
    return 'Bibliya: $translation';
  }

  @override
  String get interfaceLanguageGroupLabel => 'Wika ng app';

  @override
  String get regionNote =>
      'Hindi nagbabago ang iyong wika kapag binago mo ang bansa. May taong nasa Pilipinas na nagbabasa sa Koreano. Ang wika ang pumipili rin ng salin ng Bibliya.';

  @override
  String get interfaceLanguageNote =>
      'Ang setting na ito ay nagbabago lang ng mga salitang ipinapakita ng app. Hindi nito binabago ang wika ng iyong Bibliya o ang iyong bansa.';

  @override
  String get doneButton => 'Tapos';

  @override
  String get countrySearchHint => 'Maghanap ng bansa';

  @override
  String get countrySearchEmpty =>
      'Walang bansang tumutugma sa iyong hinahanap.';

  @override
  String get welcomeTitle => 'Basahin natin ang Salita nang sama-sama';

  @override
  String get welcomeSubtitle =>
      'Isang talata, isang tinig. Panalanging maririnig mo.';

  @override
  String get welcomeCreateAccount => 'Gumawa ng bagong account';

  @override
  String get welcomeHaveAccount => 'May account na ako';

  @override
  String get welcomeSignUpWith => 'Mag-sign up gamit ang';

  @override
  String get welcomeContinueWithApple => 'Ituloy gamit ang Apple';

  @override
  String get welcomeContinueWithGoogle => 'Ituloy gamit ang Google';

  @override
  String get welcomeContinueWithFacebook => 'Ituloy gamit ang Facebook';

  @override
  String get welcomeSocialUnavailable =>
      'Hindi pa available ang social sign-in. Gamitin ang iyong email at password.';

  @override
  String get giftAmountEmpty => 'Maglagay ng halaga.';

  @override
  String get giftAmountNotWhole => 'Maglagay ng buong bilang ng puntos.';

  @override
  String get giftAmountNotPositive => 'Maglagay ng halaga na higit sa zero.';

  @override
  String get giftAmountOverBalance =>
      'Mas malaki iyan sa iyong balanse. Pumili ng mas maliit na halaga.';

  @override
  String get youChip => 'Ikaw';

  @override
  String get loadFailedTitle => 'Hindi mai-load ang screen na ito';

  @override
  String get loadFailedBody => 'Tingnan ang iyong koneksyon at subukan ulit.';

  @override
  String get loadFailedRetry => 'Subukan ulit';

  @override
  String get appName => 'BibleNPrayer';

  @override
  String get homeAdminReportQueue => 'Admin: pila ng mga report';

  @override
  String get homeExampleDataNote =>
      'Prototype na may example data. Sa totoong app, hiwalay na dashboard ang admin queue. Hindi totoo ang mga puntos at bayad.';

  @override
  String get homeFeedTabAll => 'Lahat';

  @override
  String get homeFeedTabForYou => 'Para sa iyo';

  @override
  String get homeFeedTabPrayerRequests => 'Mga kahilingan';

  @override
  String get homeFeedTabVoices => 'Mga tinig';

  @override
  String get homeFeedCaughtUp => 'Nabasa mo na lahat';

  @override
  String get timeAgoNow => 'Ngayon lang';

  @override
  String timeAgoMinutes(int count) {
    return '$count minuto ang nakalipas';
  }

  @override
  String timeAgoHours(int count) {
    return '$count oras ang nakalipas';
  }

  @override
  String timeAgoDays(int count) {
    return '$count araw ang nakalipas';
  }

  @override
  String get feedPrayerRequestLabel => 'Kahilingan sa panalangin';

  @override
  String feedAskedForPrayer(String name) {
    return 'Humiling si $name ng panalangin';
  }

  @override
  String feedReadAVerse(String name) {
    return 'Nagbasa si $name ng talata';
  }

  @override
  String feedPrayedCount(int count) {
    return '$count sa 100 ang nagdasal ngayon';
  }

  @override
  String get feedTapToHear => 'I-tap ang ▶ para marinig';

  @override
  String feedNewVoicesForRequest(int count, String title) {
    return '$count bagong panalangin na tinig para sa “$title”';
  }

  @override
  String get feedThankYouHeader => 'Isang pasasalamat para sa iyo';

  @override
  String feedLoveGiftPoints(int points) {
    return 'Love gift +$points puntos';
  }

  @override
  String get feedLevelUpHeader => 'Umakyat ka ng level';

  @override
  String get feedOpenCircle => 'Buksan ang Circle';

  @override
  String feedCircleYourCircle(String name) {
    return '$name · ang Circle mo';
  }

  @override
  String get homeOpenVerseOfTheDay => 'Buksan ang talata ng araw';

  @override
  String get homePlayVerseOfTheDay => 'I-play ang talata ng araw';

  @override
  String get votdPill => 'Talata ng araw';

  @override
  String get votdOpenForVoice => 'Bukas para sa tinig';

  @override
  String get votdListen => 'Pakinggan';

  @override
  String votdReferenceWaiting(String reference) {
    return '$reference · Hinihintay ang tinig';
  }

  @override
  String votdReferenceReadBy(String reference, String name) {
    return '$reference · Binasa ni $name';
  }

  @override
  String get journeyTitle => 'Ang paglalakbay mo ngayon';

  @override
  String get journeyStepsCount => '3 hakbang';

  @override
  String get journeyVoiceTitle => 'Magbasa ng talata';

  @override
  String get journeyVoiceAllDone =>
      'Nailagay mo na ang tinig mo sa lahat ng 66 na aklat.';

  @override
  String journeyVoiceStart(String book) {
    return 'Magsimula sa $book: pumili ng kahit anong bukas na talata.';
  }

  @override
  String journeyVoiceProgress(String book, int voiced) {
    return 'Susunod sa iyo ang $book: $voiced sa 66 na aklat ang may tinig mo.';
  }

  @override
  String get journeyPrayTitle => 'Ipanalangin ang isang tao';

  @override
  String get journeyPrayBody =>
      'Magpadala ng 20-segundong panalangin gamit ang tinig para sa isang stranger.';

  @override
  String journeyPrayOpenCount(int count) {
    return '$count bukas';
  }

  @override
  String get journeyForYouTitle => 'Mga panalangin para sa iyo';

  @override
  String journeyNewCount(int count) {
    return '$count bago';
  }

  @override
  String journeyNewVoices(int count, int myCount) {
    return '$count bagong tinig sa $myCount mong request.';
  }

  @override
  String journeyListenToRequests(int count) {
    return 'Pakinggan ang lahat ng nagdarasal para sa $count mong request.';
  }

  @override
  String levelNumber(int number) {
    return 'Level $number';
  }

  @override
  String get levelName1 => 'Tagapakinig';

  @override
  String get levelName2 => 'Mambabasa';

  @override
  String get levelName3 => 'Tapat na Mambabasa';

  @override
  String get levelName4 => 'Tinig ng Salita';

  @override
  String get levelName5 => 'Salmista';

  @override
  String get levelBooksVoiced => 'Mga aklat na may tinig mo';

  @override
  String get levelToNext => 'Para sa susunod na level';

  @override
  String get levelTopLevel => 'Pinakamataas na level';

  @override
  String levelBooksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aklat',
      one: '1 aklat',
    );
    return '$_temp0';
  }

  @override
  String levelBooksOfTotal(int voiced, int total) {
    return '$voiced sa $total';
  }

  @override
  String get languageRaceTitle => 'Paligsahan ng wika';

  @override
  String get languageRaceBiblesFinished => 'Natapos na Bibliya';

  @override
  String languageRaceRound(String round, int percent) {
    return 'Ang round $round ay $percent% may tinig';
  }

  @override
  String get languageRaceNote =>
      'Kapag may tinig na ang bawat talata, tapos na ang Bibliya na iyon at magsisimula ang bagong round mula sa Genesis 1:1.';

  @override
  String get churchRaceTitle => 'Paligsahan ng simbahan';

  @override
  String get churchRaceThisMonth => 'Ngayong buwan';

  @override
  String get bibleScreenKicker => 'Isang talata, isang tinig';

  @override
  String get bibleScreenTitle => 'Ang Bibliya, binabasa nating lahat';

  @override
  String bibleBooksLoadFailed(String language) {
    return 'Hindi mai-load ang mga aklat sa $language';
  }

  @override
  String get bibleOldTestament => 'Lumang Tipan';

  @override
  String get bibleNewTestament => 'Bagong Tipan';

  @override
  String booksCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aklat',
      one: '1 aklat',
    );
    return '$_temp0';
  }

  @override
  String get tagRead => 'Nabasa';

  @override
  String get tagDownloaded => 'Na-download';

  @override
  String get tagOwned => 'Pag-aari';

  @override
  String bibleChaptersReadDetail(int read, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'kabanata',
      one: 'kabanata',
    );
    return '$read / $total $_temp0 nabasa';
  }

  @override
  String bibleYouVoiced(String ref) {
    return 'Nailagay mo ang tinig mo sa $ref';
  }

  @override
  String bibleVerseInBookFallback(String book) {
    return 'isang talata sa $book';
  }

  @override
  String get bibleOfflineKicker => 'Offline ka';

  @override
  String get bibleOfflineTitle => 'Ang na-download mong mga aklat';

  @override
  String get bibleOfflineKeepNote =>
      'Mababasa ang mga ito kahit walang internet. Babalik ang mga tinig, pag-record, at iba pang aklat kapag kumonekta ka.';

  @override
  String bibleOfflineSubtitle(String translation, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kabanata',
      one: '1 kabanata',
    );
    return '$translation · $_temp0';
  }

  @override
  String get bibleTryToConnect => 'Subukang kumonekta ulit';

  @override
  String get bibleLoadFailedTitle => 'Hindi mai-load ang Bibliya';

  @override
  String get bibleBackToBooks => 'Bumalik sa mga aklat';

  @override
  String get bibleOneVersePerBook => 'Isang talata bawat aklat';

  @override
  String get bibleEveryBookVoiced =>
      'Nailagay mo na ang tinig mo sa lahat ng aklat.';

  @override
  String bibleNextBookIs(String name) {
    return 'Ang $name ang susunod mong aklat.';
  }

  @override
  String bibleOneVerseYoursToVoice(String book) {
    return 'Isang talata sa $book ay para sa iyong tinig';
  }

  @override
  String get bibleChooseChapter =>
      'Piliin ang kabanata, pagkatapos ay isang bukas na talata';

  @override
  String bibleChapterHeroLine(
    int chapters,
    int percentRead,
    int percentVoiced,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters kabanata',
      one: '1 kabanata',
    );
    return '$_temp0 · $percentRead% nabasa · $percentVoiced% may tinig';
  }

  @override
  String bibleOfflineHeroLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kabanata',
      one: '1 kabanata',
    );
    return '$_temp0 · mababasa offline';
  }

  @override
  String get bibleOfflineReadingNote =>
      'Binabasa mo ang kopya sa device na ito. Kailangan ng koneksyon ang mga tinig at pag-record.';

  @override
  String get bibleChaptersHeader => 'Mga Kabanata';

  @override
  String bibleChapterLabelReadVoiced(int n) {
    return 'Kabanata $n, nabasa at may tinig';
  }

  @override
  String bibleChapterLabelRead(int n) {
    return 'Kabanata $n, nabasa';
  }

  @override
  String bibleChapterLabelVoiced(int n) {
    return 'Kabanata $n, may tinig';
  }

  @override
  String bibleChapterLabelPlain(int n) {
    return 'Kabanata $n';
  }

  @override
  String get bibleBookNotAvailable => 'Hindi available ang aklat na ito';

  @override
  String get bibleConnectToRead =>
      'Kumonekta sa internet para basahin ang kabanatang ito.';

  @override
  String get biblePlayChapter => 'I-play ang kabanata';

  @override
  String get bibleDownloadedChapterNote =>
      'Na-download: mababasa ang kabanatang ito kahit walang internet.';

  @override
  String get bibleOfflineVoicesNote =>
      'Offline ka. Babalik ang mga tinig at pag-record kapag kumonekta ka.';

  @override
  String get bibleVoiceServiceUnavailable =>
      'Pansamantalang hindi available ang mga voice recording.';

  @override
  String get bibleNoVoiceYet =>
      'Walang talata sa kabanatang ito na may tinig pa';

  @override
  String bibleBackToBook(String book) {
    return 'Bumalik sa $book';
  }

  @override
  String bibleChapterOf(int n, int of) {
    return 'Kabanata $n ng $of';
  }

  @override
  String get bibleVoicesUnavailableOffline =>
      'Hindi available ang mga tinig offline';

  @override
  String get bibleNextInLine => 'Susunod sa linya. I-tap para lagyan ng tinig.';

  @override
  String get bibleOpenWaitingForVoice => 'Bukas, hinihintay ang tinig';

  @override
  String get bibleUnderReviewSuffix => ' · sinusuri';

  @override
  String get bibleMarkedAsRead => 'Minarkahang nabasa';

  @override
  String get bibleMarkAsRead => 'Markahang nabasa';

  @override
  String get bibleTapToUnmark => 'I-tap ulit para alisin ang marka.';

  @override
  String get bibleSavedOnDevice =>
      'Na-save sa device na ito. Maipapadala sa account mo kapag online ka ulit.';

  @override
  String get bibleSignInToTrackReading =>
      'Mag-sign in gamit ang email account mo para masubaybayan ang pagbabasa mo.';

  @override
  String get offlineConnectRetry => 'Offline ka. Kumonekta at subukan ulit.';

  @override
  String get bibleSignInToRecord =>
      'Mag-sign in gamit ang email account mo para mag-record ng talata.';

  @override
  String get bibleSignInToReport =>
      'Mag-sign in gamit ang email account mo para mag-report ng tinig.';

  @override
  String get bibleUploadedTitle => 'Na-upload';

  @override
  String bibleVoiceOfVerse(String ref) {
    return 'Ikaw ang tinig ng $ref.';
  }

  @override
  String bibleOtherBooksLeft(int count) {
    return 'Puwede kang maglagay ng tinig sa isang talata sa bawat isa sa $count pang aklat.';
  }

  @override
  String get bibleReportSentTitle => 'Naipadala ang report';

  @override
  String bibleReportThankYou(String ref, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n report',
      one: '1 report',
    );
    return 'Salamat. May $_temp0 na ngayon ang $ref.';
  }

  @override
  String get bibleReportAwaitingReview =>
      'Pakikinggan at pagdedesisyunan ito ng moderator; nananatili itong bukas hanggang doon.';

  @override
  String get bibleReportThreshold =>
      'Kapag na-report ng anim na tao ang isang tinig, pakikinggan at pagdedesisyunan ito ng moderator.';

  @override
  String get bibleOfflineNoticeTitle => 'Offline ka.';

  @override
  String get bibleBookTakenTitle =>
      'May tinig ka nang naibigay sa aklat na ito.';

  @override
  String get bibleForSomeoneElse =>
      'Isang talata bawat aklat, kaya para sa iba ang talatang ito.';

  @override
  String get bibleThisVerseYoursToVoice => 'Para sa iyo ang talatang ito.';

  @override
  String get bibleRecordListenUpload =>
      'I-record ito, pakinggan ulit, pagkatapos i-upload. Puwede kang maglagay ng tinig sa isang talata sa bawat aklat, at walang makakapalit nito.';

  @override
  String get bibleReadVerseAloud => 'Basahin nang malakas ang talata';

  @override
  String get bibleUploading => 'Nag-a-upload…';

  @override
  String get bibleUploadMyVerse => 'I-upload ang talata ko';

  @override
  String get bibleCouldNotPlayRetry =>
      'Hindi ma-play. I-tap para subukan ulit.';

  @override
  String get bibleLoadingRecording => 'Nilo-load ang recording…';

  @override
  String get biblePlayingNow => 'Pina-play';

  @override
  String get bibleUnderReviewTag => 'Sinusuri';

  @override
  String get bibleActionPlay => 'I-play';

  @override
  String get bibleActionStop => 'Ihinto';

  @override
  String get bibleActionRetry => 'Subukan ulit';

  @override
  String biblePlayVerseLabel(String action, String ref, String name) {
    return '$action $ref, binasa ni $name';
  }

  @override
  String get bibleOneVoicePerVerseNote =>
      'Isang tinig bawat talata, first come, first served. Tinatanggap ang lahat ng accent at edad, kaya walang voting sa mga tinig.';

  @override
  String get bibleAwaitingReviewNote =>
      'Na-report ito ng mga tagapakinig at sinusuri ito ng moderator. Nananatili itong bukas hanggang may desisyon.';

  @override
  String get bibleAlreadyReportedNote =>
      'Na-report mo na ang tinig na ito. Susuriin ito ng moderator.';

  @override
  String get bibleThisIsYourVerse => 'Ito ang iyong talata';

  @override
  String get bibleReportVoiceOver => 'I-report ang Tinig';

  @override
  String get bibleWhatIsWrong => 'Ano ang problema sa tinig na ito?';

  @override
  String get bibleReportNoteHint =>
      'Sabihin sa mga moderator ang problema (opsyonal)';

  @override
  String get bibleReportReasonNote =>
      'Hindi dahilan ng report ang accent, edad, o pronunciation. Pakikinggan at pagdedesisyunan ito ng moderator.';

  @override
  String get bibleSendingReport => 'Ipinapadala…';

  @override
  String get bibleSendReport => 'Ipadala ang report';

  @override
  String get genericBack => 'Bumalik';

  @override
  String get reportReasonProfanity => 'Mura o mapang-insultong pananalita';

  @override
  String get reportReasonUnclear => 'Hindi maintindihan o malabong recording';

  @override
  String get reportReasonWrongVerse => 'Maling pagbasa ng talata';

  @override
  String get reportReasonInappropriate =>
      'Hindi angkop o mapang-abusong nilalaman';

  @override
  String get reportReasonOther => 'Iba pa';

  @override
  String editionSummary(String language, String translation, String round) {
    return '$language · $translation · Round $round';
  }

  @override
  String editionPercentVoiced(int percent) {
    return '$percent% may tinig';
  }

  @override
  String editionOfVerses(String total) {
    return 'sa $total talata';
  }

  @override
  String editionIntro(int voiced) {
    return 'First come, first served: may isang tinig ang bawat talata. Puwede kang maglagay ng tinig sa isang talata sa bawat isa sa 66 aklat, at malugod na tinatanggap ang lahat: mga bata, lolo at lola, lahat ng accent. May tinig mo na ang $voiced sa 66.';
  }

  @override
  String get bibleThisChapterKicker => 'Ang kabanatang ito';

  @override
  String get bibleEveryVerseVoiced => 'May tinig na ang lahat ng talata';

  @override
  String get bibleNextOpenVerseKicker => 'Susunod na bukas na talata';

  @override
  String bibleVoiceVerseLabel(String book, int chapter, int verse) {
    return 'Lagyan ng tinig ang $book $chapter:$verse';
  }

  @override
  String get textSizeSmall => 'Maliit';

  @override
  String get textSizeMedium => 'Katamtaman';

  @override
  String get textSizeLarge => 'Malaki';

  @override
  String textSizeSemantics(String label) {
    return '$label na teksto';
  }

  @override
  String get offlineReadOffline => 'Basahin offline';

  @override
  String get offlineLibraryLoadFailed => 'Hindi ma-load ang iyong library.';

  @override
  String get offlineSignInToBuy =>
      'Mag-sign in gamit ang email account mo para bumili ng aklat at basahin ito offline.';

  @override
  String offlineDownloading(String book, String translation, int percent) {
    return 'Dina-download ang $book ($translation)… $percent%';
  }

  @override
  String offlineOnDeviceNote(String book, String translation) {
    return 'Nasa device na ito ang $book ($translation) at mababasa kahit walang internet.';
  }

  @override
  String get offlineRemoveFromDevice => 'Alisin sa device na ito';

  @override
  String get offlineKeepForeverNote =>
      'Mananatili sa iyo ang aklat: i-download ulit anumang oras, libre.';

  @override
  String get offlineOwnNote =>
      'Pag-aari mo na ang aklat na ito. I-download ito sa kahit anong salin, kung gaano mo man gusto, nang walang babayaran ulit.';

  @override
  String offlineDownloadTranslation(String translation) {
    return 'I-download ang $translation';
  }

  @override
  String get offlineNotAvailable =>
      'Hindi pa available para sa download ang aklat na ito.';

  @override
  String offlineBuyOnceNote(String book) {
    return 'Bilhin ang $book nang isang beses para basahin ito offline sa lahat ng salin. Palaging libre ang pag-download ulit.';
  }

  @override
  String offlineBuyFor(String price) {
    return 'Bilhin sa $price';
  }

  @override
  String offlineFinishBuying(String price) {
    return 'Tapusin ang pagbili · $price';
  }

  @override
  String offlineSavedToast(String book) {
    return 'Na-save ang $book para sa offline reading';
  }

  @override
  String get offlineDownloadOfflineRetry =>
      'Offline ka. Subukan ulit ang download kapag kumonekta ka.';

  @override
  String offlineRemovedToast(String book) {
    return 'Naalis ang $book sa device na ito. Pag-aari mo pa rin ito.';
  }

  @override
  String get bibleVoicesFromDownloadNote => 'Offline ka. Ang mga boses na ito ay tumutugtog mula sa iyong download. Babalik ang pagre-record kapag nakakonekta ka.';

  @override
  String get offlineStorageFull => 'Kulang ang espasyo sa device na ito. Magbakante ng espasyo at subukan ulit.';

  @override
  String get offlineVoicesTitle => 'Mga boses offline';

  @override
  String offlineVoicesNote(String book) {
    return 'I-download ang mga boses ng mga mambabasa ng $book para makinig nang walang internet. Mas malaki ang kinakain nitong espasyo kaysa sa teksto.';
  }

  @override
  String get offlineVoicesDownload => 'I-download ang mga boses';

  @override
  String get offlineVoicesPreparing => 'Kinukuha ang listahan ng mga boses…';

  @override
  String offlineVoicesDownloading(int done, int total) {
    return 'Dina-download ang mga boses… $done sa $total';
  }

  @override
  String get offlineVoicesCancel => 'Ihinto ang download';

  @override
  String offlineVoicesOnDevice(String book) {
    return 'Nasa device na ito ang mga boses ng $book at tumutugtog nang walang internet.';
  }

  @override
  String get offlineVoicesRemove => 'Alisin ang mga boses lang';

  @override
  String offlineVoicesSavedToast(String book) {
    return 'Na-save ang mga boses ng $book para makinig offline';
  }

  @override
  String offlineVoicesRemovedToast(String book) {
    return 'Naalis ang mga boses ng $book sa device na ito';
  }

  @override
  String get offlineVoicesStoppedToast => 'Huminto ang download. Mananatili ang mga boses na na-save na, at doon magpapatuloy ang susunod na download.';

  @override
  String get offlineVoicesNoneYet => 'Wala pang boses na handang i-download para sa aklat na ito.';

  @override
  String purchaseSandboxSaveNote(String book, String translation) {
    return 'I-save ang $book ($translation) sa device na ito gamit ang local sandbox.';
  }

  @override
  String get purchaseSavingBook => 'Nag-save ng aklat…';

  @override
  String get purchaseTestDownload => 'Test download (walang bayad)';

  @override
  String get purchasePriceLabel => 'Presyo';

  @override
  String get purchaseTranslationsLabel => 'Mga Salin';

  @override
  String get purchaseTranslationsValue => 'Lahat, ngayon at sa hinaharap';

  @override
  String get purchaseDownloadsLabel => 'Mga Download';

  @override
  String get purchaseDownloadsValue => 'Libre, anumang oras';

  @override
  String get purchasePayOnceNote =>
      'Isang bayad lang. Mananatiling iyo ang aklat kahit i-reinstall ang app o mag-sign in sa ibang telepono.';

  @override
  String get purchaseStarting => 'Nagsisimula…';

  @override
  String get purchaseContinueToPayment => 'Magpatuloy sa pagbayad';

  @override
  String get purchaseSandboxNote =>
      'Test payment (sandbox): walang totoong perang gumagalaw. Gagamit ng App Store o Google Play ang totoong bayad.';

  @override
  String purchasePayFor(String price, String book) {
    return 'Bayaran ang $price para sa $book?';
  }

  @override
  String purchasePay(String price) {
    return 'Bayaran ang $price';
  }

  @override
  String get purchaseCardDeclined => 'Tinanggihan ang card';

  @override
  String get purchaseCancel => 'Kanselahin';

  @override
  String get purchaseConfirming => 'Kinukumpirma ang bayad sa provider…';

  @override
  String get purchaseAlreadyOwnTitle => 'Pag-aari mo na ito';

  @override
  String get purchaseDownloadFromBookPage => 'I-download ito sa page ng aklat.';

  @override
  String purchaseCompleteTitle(String book) {
    return 'Pag-aari mo na ang $book';
  }

  @override
  String purchaseCompleteBody(String price) {
    return 'Nabayaran ang $price. I-download na ito para basahin offline; palaging libre ang pag-download ulit.';
  }

  @override
  String get purchasePendingNote =>
      'Pinoproseso pa ang bayad. Lalabas ang aklat mo dito kapag kinumpirma na ito ng provider.';

  @override
  String get purchaseCheckAgain => 'Tingnan ulit';

  @override
  String get purchaseDeclinedNote =>
      'Tinanggihan ang bayad, kaya walang nasingil at hindi mo pa pag-aari ang aklat.';

  @override
  String get purchaseCancelledNote =>
      'Kinansela mo ang bayad. Walang nasingil.';

  @override
  String get purchaseRefundNote =>
      'Ire-refund ang bayad na ito: pag-aari mo na ang aklat na ito.';

  @override
  String get purchasePaymentsUnavailable =>
      'Hindi pa available ang mga bayad sa device na ito.';

  @override
  String get purchaseSignInToBuy =>
      'Mag-sign in gamit ang email account mo para bumili ng aklat.';

  @override
  String get purchaseCouldNotSave =>
      'Hindi ma-save ang aklat na ito. Subukan ulit.';

  @override
  String get loadingEllipsis => 'Nilo-load…';

  @override
  String get genericOpen => 'Buksan';

  @override
  String get genericOk => 'OK';

  @override
  String get genericClear => 'I-clear';

  @override
  String get prayerWallKicker => 'Prayer Wall';

  @override
  String get askForPrayerKicker => 'Humiling ng panalangin';

  @override
  String wallOpenRequestsKicker(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bukas na request',
      one: '1 bukas na request',
    );
    return '$_temp0';
  }

  @override
  String get wallNeedsVoiceTitle => 'May kailangan ng tinig mo';

  @override
  String mineOpenRequestsKicker(int count, int max) {
    return '$count sa $max bukas na request';
  }

  @override
  String get minePrayerRequestsTitle => 'Ang iyong mga prayer request';

  @override
  String get historyPastRequestsKicker => 'Ang iyong mga nakaraang request';

  @override
  String get historyTitle => 'Kasaysayan ng panalangin';

  @override
  String get wallLoadMoreRequests => 'Mag-load ng higit pang request';

  @override
  String get askForPrayerButton => 'Humiling ng panalangin';

  @override
  String get prayerSearchHint => 'Maghanap ng request';

  @override
  String get wallSortNewest => 'Pinakabago';

  @override
  String get wallSortEndingSoon => 'Malapit nang matapos';

  @override
  String get wallFilterSaved => 'Na-save';

  @override
  String get wallFilterNotPrayedToday => 'Hindi pa idinadasal ngayon';

  @override
  String filtersButtonActive(int count) {
    return 'Filters $count';
  }

  @override
  String get filtersButtonLabel => 'Mga Filter';

  @override
  String get filtersTitle => 'Mga Filter';

  @override
  String get genericCategory => 'Kategorya';

  @override
  String get categoryAllOption => 'Lahat';

  @override
  String get filterPrayerCountLabel => 'Bilang ng panalangin';

  @override
  String get filterLanguageLabel => 'Wika';

  @override
  String get languageNameEnglish => 'Ingles';

  @override
  String get filterShowRequests => 'Ipakita ang mga request';

  @override
  String get wallEmptyFilteredTitle =>
      'Walang request na tumugma sa mga filter na ito';

  @override
  String get wallEmptyTitle => 'Walang bukas na prayer request pa';

  @override
  String get wallEmptyFilteredBody =>
      'Subukan ang ibang paghahanap o alisin ang isang filter.';

  @override
  String get wallEmptyBody =>
      'I-tap ang Humiling ng panalangin para magbahagi ng request.';

  @override
  String get prayerTabWall => 'Wall';

  @override
  String get prayerTabForMe => 'Para sa akin';

  @override
  String get prayerTabHistory => 'Kasaysayan';

  @override
  String get prayerCategoryHealth => 'Kalusugan';

  @override
  String get prayerCategoryFamily => 'Pamilya';

  @override
  String get prayerCategoryWork => 'Trabaho';

  @override
  String get prayerCategoryExams => 'Pagsusulit';

  @override
  String get prayerCategoryFaith => 'Pananampalataya';

  @override
  String get prayerCategoryOther => 'Iba pa';

  @override
  String get prayerCategoryDefault => 'Panalangin';

  @override
  String get requestRemoveFromSaved => 'Alisin sa mga naka-save';

  @override
  String get requestSaveRequest => 'I-save ang request';

  @override
  String get requestSavedUpdateFailed =>
      'Hindi ma-update ang mga naka-save na request. Subukan ulit.';

  @override
  String requestDayPill(int day) {
    return 'Araw $day';
  }

  @override
  String get requestWhoPrayedToday => 'Sino ang nagdasal ngayon';

  @override
  String get requestNoOnePrayedYet =>
      'Walang nagdasal pa. Ikaw ang unang tinig.';

  @override
  String morePrayersLinkLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count pang panalangin',
      one: '+ 1 pang panalangin',
    );
    return '$_temp0';
  }

  @override
  String get requestFullListen => 'Puno na · pakinggan';

  @override
  String get requestPrayButton => 'Idasal';

  @override
  String get requestYouPrayedTag => 'Nagdasal ka na';

  @override
  String requestVoiceDuration(String duration) {
    return 'Tinig · $duration';
  }

  @override
  String get requestPlayYourRequest => 'I-play ang request mo';

  @override
  String get requestPlayTheirRequest => 'I-play ang request nila';

  @override
  String get requestRetryYourRequestRecording =>
      'Subukan ulit ang recording ng request mo';

  @override
  String get requestRetryTheirRequestRecording =>
      'Subukan ulit ang recording ng request nila';

  @override
  String get requestStopYourRequest => 'Ihinto ang request mo';

  @override
  String get requestStopTheirRequest => 'Ihinto ang request nila';

  @override
  String get writtenRequestLabel => 'Nakasulat na request';

  @override
  String get yourRequestLabel => 'Ang request mo';

  @override
  String get theirRequestLabel => 'Ang request nila';

  @override
  String get requestRecordingUnavailable =>
      'Hindi available o expired na ang recording ng request';

  @override
  String get voicesLoadAllFailed =>
      'Hindi ma-load lahat ng panalangin. Tingnan ang koneksyon mo at subukan ulit.';

  @override
  String get voicesNoneForRequest =>
      'Walang available na prayer recording para sa request na ito.';

  @override
  String playPrayerFromName(String name) {
    return 'I-play ang panalangin ni $name';
  }

  @override
  String retryPrayerFromName(String name) {
    return 'Subukan ulit ang panalangin ni $name';
  }

  @override
  String stopPrayerFromName(String name) {
    return 'Ihinto ang panalangin ni $name';
  }

  @override
  String get prayerRecordingUnavailable =>
      'Hindi available o expired na ang prayer recording';

  @override
  String get locationNotShared => 'Hindi ibinahagi ang lokasyon';

  @override
  String requestLocationDuration(String location, String duration) {
    return '$location · $duration';
  }

  @override
  String get myRequestsAcrossKicker => 'Sa lahat ng request mo';

  @override
  String myRequestsPlayNewTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I-play ang $count bagong panalangin',
      one: 'I-play ang 1 bagong panalangin',
    );
    return '$_temp0';
  }

  @override
  String myRequestsLimitNote(int max) {
    return 'Puwede kang magkaroon ng hanggang $max bukas na request nang sabay';
  }

  @override
  String get myRequestsAtLimitSuffix =>
      '. Nasa limit ka na, kaya puwedeng magpost ng bago kapag may natapos';

  @override
  String get myRequestsHistoryDeletedNote =>
      'Kapag natapos ang 24 oras ng request, mabubura ang mga tinig nito at lilipat ito sa Kasaysayan kasama ang pangalan ng lahat ng nagdasal.';

  @override
  String get myRequestsHistoryRetainedNote =>
      'Kapag natapos ang 24 oras ng request, mabubura ang mga recording nito at mananatili ang status at mga pangalan ng nagdasal.';

  @override
  String myRequestOpenSemantics(String title) {
    return 'Buksan ang $title';
  }

  @override
  String get requestKindText => 'Teksto';

  @override
  String get requestKindVoice => 'Tinig';

  @override
  String get requestAnonymousLabel => 'Anonymous';

  @override
  String get requestYourNameLabel => 'Pangalan mo';

  @override
  String myRequestsPrayedCountChip(int count, int max) {
    return '$count / $max nadasal';
  }

  @override
  String myRequestsNewBadge(int count) {
    return '$count bago';
  }

  @override
  String get myRequestsPlayNew => 'I-play ang bago';

  @override
  String get myRequestsPlayAll => 'I-play lahat';

  @override
  String get myRequestCancelButton => 'Kanselahin ang request';

  @override
  String get myRequestCancellingEllipsis => 'Kinakansela…';

  @override
  String get myRequestCancelConfirmTitle => 'Kanselahin ang request?';

  @override
  String get myRequestCancelConfirmBody =>
      'Aalisin ito sa iyong mga aktibong kahilingan sa dasal. Hindi na ito mabubuksan ulit; makapaglagay ka ng bagong request pagkatapos.';

  @override
  String get myRequestCancelledToast => 'Nakansela ang request.';

  @override
  String get myRequestBackSemantics => 'Bumalik sa mga request mo';

  @override
  String hoursLeftChip(int hours) {
    return '${hours}h na lang';
  }

  @override
  String get postedAnonymously => 'Pinost nang anonymous';

  @override
  String get postedWithName => 'Pinost gamit ang pangalan mo';

  @override
  String get godAnsweredLabel => 'Sumagot ang Diyos';

  @override
  String prayersCountChip(int count, int max) {
    return '$count / $max panalangin';
  }

  @override
  String get peoplePrayedForYou => 'tao ang nagdasal para sa iyo';

  @override
  String get yourWrittenRequestLabel => 'Ang nakasulat mong request';

  @override
  String get giftSentLabel => 'Naipadala ang regalo';

  @override
  String get loveGiftLabel => 'Love gift';

  @override
  String get markingLabel => 'Minarkahan';

  @override
  String historyDeletedKeepNote(int hours) {
    return 'Itatago ang mga tinig sa loob ng $hours pang oras, pagkatapos ay mabubura para makatipid ng storage. Mananatili sa Kasaysayan ang teksto ng request mo at ang pangalan ng lahat ng nagdasal, para makadasal ka ulit o makapagpasalamat sa kanila mamaya.';
  }

  @override
  String historyRetainedKeepNote(int hours) {
    return 'Itatago ang mga tinig sa loob ng $hours pang oras, pagkatapos ay mabubura. Mananatili ang status ng request at ang mga pangalan ng nagdasal.';
  }

  @override
  String get noPrayersYetFinePrint =>
      'Walang panalangin pa. Nasa wall na ang request mo ngayon.';

  @override
  String get voiceNewBadge => 'bago';

  @override
  String get myRequestMarkedAnsweredToast =>
      'Minarkahan ang request na sinagot. Nasa Kasaysayan ang mga tugon.';

  @override
  String get requestUpdateFailedToast =>
      'Hindi ma-update ang request na ito. Subukan ulit.';

  @override
  String get historyApiUnavailableNote =>
      'Ang Prayer API ay nagbibigay lang ngayon ng mga aktibong request. Hindi pa available dito ang mga nakaraang request at tapos na round.';

  @override
  String get historyUnavailableTitle => 'Hindi pa available ang Kasaysayan';

  @override
  String get historyUnavailableBody =>
      'Lalabas dito ang mga nakaraang request mo at prayer round kapag suportado na ng API ang Kasaysayan.';

  @override
  String get historyActiveKeepNote =>
      'Mabubura ang mga voice prayer pagkalipas ng 24 oras. Mananatili dito ang teksto, status, at pangalan ng lahat ng nagdasal, sa bawat round.';

  @override
  String get historyLoadMoreButton => 'Mag-load ng higit pang kasaysayan';

  @override
  String get historyEmptyTitle => 'Walang nakaraang request pa';

  @override
  String get historyEmptyBody =>
      'Lalabas dito ang mga request na gagawin mo kapag natapos ang unang round nito.';

  @override
  String get historyMarkedAnsweredToast =>
      'Purihin ang Diyos! Puwede ka na ngayong magpadala ng love gift.';

  @override
  String get historyRoundEndedStatus => 'Natapos ang round';

  @override
  String get historyStillPrayingStatus => 'Nagdarasal pa';

  @override
  String get voiceRequestLabel => 'Voice request';

  @override
  String get historyPeoplePrayedSuffix => ' tao ang nagdasal';

  @override
  String historyRoundLabel(int round) {
    return 'Round $round';
  }

  @override
  String historySinceLabel(String since) {
    return 'Mula $since';
  }

  @override
  String get historyOnWallNow => 'Nasa wall ngayon';

  @override
  String historyLastPosted(String date) {
    return 'Huling pinost $date';
  }

  @override
  String get prayAgainButton => 'Idasal ulit';

  @override
  String get historyPostedTodayButton => 'Pinost ngayon';

  @override
  String get historyRoundOpenStatus => 'Bukas';

  @override
  String get historyRoundExpiredStatus => 'Expired';

  @override
  String get historyRoundCancelledStatus => 'Nakansela';

  @override
  String get historyRequestCancelledStatus => 'Nakansela';

  @override
  String historyRoundSubtitle(String status, int count) {
    return '$status · $count panalangin';
  }

  @override
  String get noRecordingsForRound =>
      'Walang available na prayer recording para sa round na ito.';

  @override
  String get recordingExpiredLabel => 'Expired na ang recording';

  @override
  String get recordingUnavailableLabel => 'Hindi available ang recording';

  @override
  String historyPrayerLocationStatus(String location, String status) {
    return '$location · $status';
  }

  @override
  String get whatCanWePrayForTitle => 'Ano ang maipapanalangin natin?';

  @override
  String get titleFieldHint =>
      'Maikling pamagat, hal. Pagpapagaling para sa nanay ko';

  @override
  String get howToShareLabel => 'Paano mo ito ibabahagi?';

  @override
  String get tellUsInYourVoiceLabel => 'Sabihin sa amin gamit ang tinig mo';

  @override
  String get writeRequestBodyHint =>
      'Isulat ang nais mong idalangin ng mga tao. Sasagot ang mga stranger gamit ang tinig nila.';

  @override
  String get writeRequestLabel => 'Isulat ang iyong kahilingan';

  @override
  String get addVoiceLabel => 'Idagdag ang iyong tinig';

  @override
  String get writeOrVoiceRequiredError =>
      'Isulat ang iyong kahilingan o irekord ang iyong tinig.';

  @override
  String charCountLabel(int count, int max) {
    return '$count / $max';
  }

  @override
  String get postAnonymouslyLabel => 'I-post nang anonymous';

  @override
  String get onlyCityShownSubtitle => 'Ang lungsod mo lang ang ipapakita';

  @override
  String get newRequestRetentionNote =>
      'Mananatiling bukas ang request mo sa loob ng 24 oras at tumatanggap ng hanggang 100 voice prayer. Kapag natapos ang araw, mabubura ang request at ang prayer recording; mananatili ang detalye ng request at pangalan ng nagdasal.';

  @override
  String get openRequestLimitError => 'May tatlo ka nang bukas na request.';

  @override
  String get postRequestFailedError =>
      'Hindi ma-post ang request mo. Tingnan ang koneksyon mo at subukan ulit.';

  @override
  String get postingEllipsis => 'Pino-post…';

  @override
  String get postRequestButton => 'I-post ang request';

  @override
  String get requestPostedTitle => 'Napost ang request';

  @override
  String get requestPostedBody =>
      'Puwedeng idasal ka ng mga tao sa susunod na 24 oras. Lalabas ang mga prayer recording ngayon sa ilalim ng \"Para sa akin\".';

  @override
  String requestLimitTitle(int max) {
    return 'May $max ka nang bukas na request';
  }

  @override
  String requestLimitBody(int max) {
    return 'Para patas ang wall, puwedeng magkaroon ang bawat tao ng hanggang $max bukas na request nang sabay. Puwede nang magpost ng bago kapag may natapos sa iyo.';
  }

  @override
  String get prayAgainPostFailedError =>
      'Hindi ma-post ang round na ito. Tingnan ang koneksyon mo at subukan ulit.';

  @override
  String prayAgainPostedTitle(int round) {
    return 'Nasa wall na ang round $round';
  }

  @override
  String prayAgainPostedBody(String title, String count) {
    return 'Bukas ang \"$title\" sa loob ng 24 pang oras. Ang $count taong nagdasal dati ay mananatili sa listahan mo.';
  }

  @override
  String prayAgainKicker(int round) {
    return 'Idasal ulit · round $round';
  }

  @override
  String get prayAgainPostItTitle => 'I-post ulit sa loob ng 24 pang oras';

  @override
  String get prayAgainVoiceExpiredNote =>
      'Expired na ang recording mo. Ibabahagi ng round na ito ang pamagat ng request mo bilang teksto.';

  @override
  String get prayAgainTextSharedNote =>
      'Ibabahagi ulit ang orihinal mong request. Mananatili sa Kasaysayan ang mga naunang round at ang mga nagdasal.';

  @override
  String get prayedSoFarLabel => 'Nadasal sa ngayon';

  @override
  String peopleCountValue(String count) {
    return '$count tao';
  }

  @override
  String get thisRoundLabel => 'Ang round na ito';

  @override
  String thisRoundValue(int max) {
    return '24 oras · hanggang $max panalangin';
  }

  @override
  String get limitLabel => 'Limit';

  @override
  String get oneActiveRoundValue => 'Isang aktibong round sa isang pagkakataon';

  @override
  String get postAgainButton => 'I-post ulit';

  @override
  String get waitThenSendAgainError =>
      'Maghintay sandali, pagkatapos i-tap ulit ang Ipadala.';

  @override
  String get recordingStillHereError =>
      'Nandito pa rin ang recording mo. Puwede mo itong ipadala ulit.';

  @override
  String get alreadyPrayedTodayError =>
      'Nagdasal ka na para sa request na ito ngayon.';

  @override
  String get requestReachedMaxPrayersError =>
      'Umabot na ng 100 panalangin ang request na ito. Puwede mo pa itong pakinggan.';

  @override
  String get requestExpiredError => 'Natapos na ang request na ito.';

  @override
  String get sendPrayerFailedError =>
      'Hindi maipadala ang panalangin mo. Tingnan ang koneksyon mo at subukan ulit.';

  @override
  String get prayerSentTitle => 'Naipadala ang panalangin';

  @override
  String get prayerSentBody =>
      'Mapapakinggan nila ang tinig mo hanggang matapos ang araw ng request na ito, pagkatapos ay mabubura ang recording.';

  @override
  String get requestEndedTitle => 'Natapos na ang request na ito';

  @override
  String get requestEndedBody =>
      'Tapos na ang 24-oras na araw ng panalangin. Hindi na available ang mga recording nito.';

  @override
  String requestSheetKicker(int hours, String author, String place) {
    return '$hours oras na lang · $author, $place';
  }

  @override
  String get voicePrayersHeader => 'Voice prayers';

  @override
  String get youPrayedBody =>
      'Naihatid ang 20-segundong panalangin mo. Maririnig nila ang tinig mo.';

  @override
  String get prayForThemTitle => 'Idasal sila';

  @override
  String get cannotPrayOwnRequestNote =>
      'Hindi mo maidadasal ang iyong sariling kahilingan. Ibahagi ito at may magdadasal nito.';

  @override
  String get speakShortPrayerLabel => 'Magsalita ng maikling panalangin';

  @override
  String get prayerPlaybackSampleText =>
      'Panginoon, sumaanyo sila ngayon. Amen.';

  @override
  String get sendingEllipsis => 'Ipinapadala…';

  @override
  String sendInCountdown(String clock) {
    return 'Ipapadala sa $clock';
  }

  @override
  String get sendMyPrayerButton => 'Ipadala ang panalangin ko';

  @override
  String get requestFullBold => 'Puno na ang request na ito.';

  @override
  String requestFullRest(int max) {
    return ' Nagdasal na ang $max tao, kaya sarado na ang recording. Puwede mo pa ring pakinggan lahat ng panalangin.';
  }

  @override
  String get thankYouSentTitle => 'Naipadala ang pasasalamat';

  @override
  String thankYouSentBody(String people, String share, String title) {
    return 'Natanggap ng $people tao ang $share puntos bawat isa, may tala na sinagot ang panalangin nila para sa \"$title\".';
  }

  @override
  String loveGiftKicker(String title) {
    return 'Love gift · $title';
  }

  @override
  String thankPeopleWhoPrayedTitle(String people) {
    return 'Pasalamatan ang $people taong nagdasal';
  }

  @override
  String get customAmountHint => 'Custom na halaga';

  @override
  String get pointsSuffix => 'puntos';

  @override
  String sharePerPersonValue(String amount) {
    return '$amount puntos';
  }

  @override
  String get youGiveLabel => 'Ibinibigay mo';

  @override
  String get splitEvenlyLabel =>
      'Paghahatian nang pantay, bawat isa ay makakakuha ng';

  @override
  String get balanceAfterLabel => 'Balanse mo pagkatapos';

  @override
  String get loveGiftKeepNotePrefix => 'Ang lahat ng nagdasal';

  @override
  String loveGiftKeepNoteRoundsClause(int rounds) {
    return ', sa lahat ng $rounds round,';
  }

  @override
  String get loveGiftKeepNoteSuffix =>
      ' ay makakakuha ng parehong bahagi. Nabura ang mga tinig nila pagkalipas ng 24 oras, pero itinago ang pangalan nila para mapasalamatan sila, may tala na sinagot ang panalanging ito.';

  @override
  String sendAmountPointsButton(String amount) {
    return 'Ipadala ang $amount puntos';
  }

  @override
  String get sendPointsButton => 'Ipadala ang puntos';

  @override
  String get genericClose => 'Isara';

  @override
  String get genericCancel => 'Kanselahin';

  @override
  String get genericSave => 'I-save';

  @override
  String get genericLoadMore => 'Mag-load pa';

  @override
  String get circlesKicker => 'Mga simbahan, fellowship, kaibigan';

  @override
  String get circlesTitle => 'Ang mga circle mo';

  @override
  String get circlesIntro =>
      'Kaya ng kahit anong grupo na gumawa ng circle: isang simbahan, Bible study, o grupo ng mga kaibigan. Bumabasa ang bawat isa ng sariling Bibliya at nagdarasal nang sama-sama, walang limitasyon sa loob.';

  @override
  String get circlesCreateButton => 'Gumawa';

  @override
  String get circlesFindPublicButton => 'Hanapin ang public';

  @override
  String get circlesCodeButton => 'Code';

  @override
  String get circlesLoadFailed => 'Hindi ma-load ang mga circle mo.';

  @override
  String get circlesEmptyNote =>
      'Hindi ka pa sumasali sa isang circle. Gumawa ng isa, hanapin ang isang public circle, o sumali gamit ang code.';

  @override
  String get circlesMemberCountNote =>
      'Hindi kailanman ipinapakita ang bilang ng miyembro, kaya pantay ang malaking simbahan at maliit na grupo. Ikinukumpara ang mga circle sa bilang ng beses na natapos nila ang Bibliya.';

  @override
  String get circlesDemoNote =>
      'Example data ang mga circle na ito para sa demo. Walang nasesave o nasasshare dito.';

  @override
  String get circleProgressNotTrackedShort => 'Hindi pa trace ang progress';

  @override
  String get circleProgressNotTrackedNote =>
      'Hindi pa trace ang Bible progress ng circle.';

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
      'Hindi magawa ang circle mo. Tingnan ang koneksyon mo at subukan ulit.';

  @override
  String get circleCreatedTitle => 'Nagawa ang circle';

  @override
  String circleCreatedPublicBody(String name) {
    return 'Public ang $name: kaya itong hanapin at sumali ng kahit sino.';
  }

  @override
  String circleCreatedPrivateBody(String name) {
    return 'Private ang $name: ibahagi ang invitation code para makasali ang iba.';
  }

  @override
  String get circlesCreateHeaderTitle => 'Gumawa ng circle';

  @override
  String get circleNameHint => 'Pangalan ng circle';

  @override
  String get circleDescriptionHintOptional =>
      'Para saan ang circle na ito? (opsyonal)';

  @override
  String get circleWhoCanFindLabel => 'Sino ang makakahanap ng circle na ito?';

  @override
  String get circlePublicNote =>
      'Kaya hanapin at sumali ng kahit sino sa isang public circle.';

  @override
  String get circlePrivateNote =>
      'Isang invitation code lang ang paraan para sumali sa private circle.';

  @override
  String get circleLanguageHintOptional => 'Wika (opsyonal)';

  @override
  String get circleCountryHintOptional => 'Bansa (opsyonal)';

  @override
  String get circleCreatingEllipsis => 'Gumagawa…';

  @override
  String get circleCreateSubmitButton => 'Gumawa ng circle';

  @override
  String get circlesFindHeaderTitle => 'Hanapin ang isang public circle';

  @override
  String get circleSearchByNameHint => 'Maghanap gamit ang pangalan';

  @override
  String get circleJoinFailedError =>
      'Hindi sumali. Tingnan ang koneksyon mo at subukan ulit.';

  @override
  String get circleNoPublicCirclesYet => 'Walang public circle pa.';

  @override
  String circleNoPublicCirclesMatch(String query) {
    return 'Walang public circle na tumugma sa \"$query\".';
  }

  @override
  String get circleJoinedButton => 'Sumali na';

  @override
  String get circleJoiningEllipsis => 'Sumasali…';

  @override
  String get circleJoinButton => 'Sumali';

  @override
  String get circleCodeInvalidError =>
      'Invalid na ang code na ito o hindi na available.';

  @override
  String get circleJoinedTitle => 'Sumali na';

  @override
  String circleJoinedBody(String name) {
    return 'Parte ka na ngayon ng $name.';
  }

  @override
  String get circleJoinWithCodeTitle => 'Sumali gamit ang code';

  @override
  String get circleJoinCodeInstructions =>
      'Hingin sa circle ang invitation code nito, pagkatapos ilagay ito sa ibaba.';

  @override
  String get circleInvitationCodeHint => 'Invitation code';

  @override
  String get circleJoinCircleButton => 'Sumali sa circle';

  @override
  String get circleSettingsUpdatedToast => 'Na-update ang settings ng circle.';

  @override
  String get circleSaveFailedError =>
      'Hindi ma-save. Tingnan ang koneksyon mo at subukan ulit.';

  @override
  String get circleCreateInviteFailedError =>
      'Hindi makagawa ng invitation. Subukan ulit.';

  @override
  String get circleInviteRevokedToast => 'Binawi ang invitation.';

  @override
  String get circleRevokeInviteFailedError => 'Hindi mabawi ang invitation.';

  @override
  String get circleInviteCodeCopiedToast => 'Nakopya ang invitation code.';

  @override
  String get circleCopyCodeFailedError => 'Hindi makopya ang code.';

  @override
  String circleLeftToast(String name) {
    return 'Umalis sa $name.';
  }

  @override
  String get circleTransferOwnershipError =>
      'Ilipat ang ownership bago umalis sa circle na ito.';

  @override
  String get circleLeaveFailedError =>
      'Hindi makaalis. Tingnan ang koneksyon mo at subukan ulit.';

  @override
  String get circleUpdatesLoadFailedError =>
      'Hindi ma-load ang aktibidad ng circle na ito.';

  @override
  String get circleProgressLoadFailedError =>
      'Hindi ma-load ang Bible progress ng circle na ito.';

  @override
  String get circlePrayersLoadFailedError =>
      'Hindi ma-load ang mga prayer request ng circle na ito.';

  @override
  String get circleMembersLoadFailedError =>
      'Hindi ma-load ang mga miyembro ng circle na ito.';

  @override
  String get circleRemoveOwnerError =>
      'Hindi matatanggal ang may-ari ng circle.';

  @override
  String get circleRemoveForbiddenError =>
      'Wala kang permiso na magtanggal ng miyembro sa circle na ito.';

  @override
  String circleRemoveAlreadyGoneError(String name) {
    return 'Hindi na miyembro si $name ng circle na ito.';
  }

  @override
  String get circleRemoveFailedError =>
      'Hindi matanggal ang miyembrong ito. Tingnan ang koneksyon mo at subukan ulit.';

  @override
  String get circlePrayerSignInError =>
      'Mag-sign in muli para i-update ang kahilingang ito ng panalangin.';

  @override
  String get circlePrayerMarkAnswered => 'Markahang nasagot';

  @override
  String get circlePrayerNotAuthorError =>
      'Ang may-akda lamang ang maaaring magmarka sa kahilingang ito bilang nasagot.';

  @override
  String get circlePrayerAccessError =>
      'Hindi mo na maa-access ang kahilingang ito ng panalangin.';

  @override
  String get circlePrayerPostFailedError =>
      'Hindi ma-post ang request mo. Tingnan ang koneksyon mo at subukan ulit.';

  @override
  String get circlePrayerPostForbiddenError =>
      'Hindi na kayo miyembro ng circle na ito.';

  @override
  String get circleUnavailableError =>
      'Naka-archive ang circle na ito, kaya read-only ang prayer board nito.';

  @override
  String get circleDetailTitle => 'Circle';

  @override
  String get circleLoadFailedError => 'Hindi ma-load ang circle na ito.';

  @override
  String get circleSettingsHeader => 'Settings ng circle';

  @override
  String get circleEditSettingsButton => 'I-edit ang settings';

  @override
  String get circleLeavingEllipsis => 'Umaalis…';

  @override
  String get circleLeaveCircleButton => 'Umalis sa circle';

  @override
  String get circleEditCircleTitle => 'I-edit ang circle';

  @override
  String get circleDescriptionHintPlainOptional => 'Paglalarawan (opsyonal)';

  @override
  String get circleLanguageHintPlain => 'Wika';

  @override
  String get circleCountryHintPlain => 'Bansa';

  @override
  String get circleSavingEllipsis => 'Nag-save…';

  @override
  String get circleMembersHeader => 'Mga Miyembro';

  @override
  String circleJoinedOnLabel(String date) {
    return 'Sumali noong $date';
  }

  @override
  String get circleRoleOwnerBadge => 'Owner';

  @override
  String get circleRoleAdminBadge => 'Admin';

  @override
  String get circleRoleMemberBadge => 'Miyembro';

  @override
  String get circleInvitationsHeader => 'Mga Invitation';

  @override
  String get circleCopyInviteCodeSemantics => 'Kopyahin ang invitation code';

  @override
  String get circleRevokeInviteSemantics => 'Bawiin ang invitation';

  @override
  String get circleCreateInviteCodeButton => 'Gumawa ng invitation code';

  @override
  String get circleTabUpdates => 'Mga update';

  @override
  String get circleTabBible => 'Bibliya';

  @override
  String get circleTabPrayers => 'Mga panalangin';

  @override
  String get circleTabMembers => 'Mga miyembro';

  @override
  String get circleInviteButton => 'Mag-imbita';

  @override
  String get circleListenButton => 'Makinig';

  @override
  String get circleBackToCirclesSemantics => 'Bumalik sa mga circle';

  @override
  String get circleYouAreOwnerSuffix => 'ikaw ang may-ari';

  @override
  String get circleYouAreAdminSuffix => 'ikaw ang admin';

  @override
  String get circleStatBibleFinished => 'Natapos na Bibliya';

  @override
  String circleStatRoundLabel(int round) {
    return 'round $round';
  }

  @override
  String get circleStatPrayersThisWeek => 'mga panalangin ngayong linggo';

  @override
  String get circleReadingTitle => 'Sabayang pagbabasa ng Bibliya';

  @override
  String get circleReadingRefresh => 'I-refresh ang sabayang pagbabasa';

  @override
  String get circleReadingEmpty => 'Wala pang napiling kabanata.';

  @override
  String get circleReadingChoose => 'Pumili ng kabanata';

  @override
  String get circleReadingOpen => 'Basahin ang kabanata';

  @override
  String circleReadingCount(int count) {
    return 'Bilang ng mga miyembrong nakabasa ng kabanatang ito: $count';
  }

  @override
  String circleReadingSetBy(String name, String time) {
    return 'Pinili ni $name · $time';
  }

  @override
  String get circleReadingReadOnly =>
      'Hindi mo maaaring baguhin ang babasahin ng circle na ito.';

  @override
  String get circleReadingInvalid =>
      'Pumili ng wastong salin, aklat, at kabanata.';

  @override
  String get circleUpdatesRefresh => 'I-refresh ang mga update';

  @override
  String get circleUpdatesHeader => 'Pinakabago';

  @override
  String get circleUpdatesDashboardLabel => 'Dashboard';

  @override
  String get circleUpdatesEmptyNote => 'Wala pang aktibidad sa circle na ito.';

  @override
  String circleUpdateAskedLabel(String name, String title) {
    return 'Humiling si $name ng panalangin: “$title”';
  }

  @override
  String circleUpdatePrayedLabel(String name, String message) {
    return 'Nanalangin si $name para sa $message';
  }

  @override
  String circleUpdateRequestAnsweredLabel(String name, String message) {
    return 'Minarkahan ni $name na nasagot ang “$message”';
  }

  @override
  String circleUpdateReadingChangedLabel(String name, String message) {
    return 'Ginawang $message ni $name ang reading ng circle';
  }

  @override
  String circleBibleOverlineLabel(String language, int round) {
    return 'Ang aming Bibliya · $language · Round $round';
  }

  @override
  String circleBibleFinishedBadge(int times) {
    return 'Natapos ng $times×';
  }

  @override
  String circleBibleVersesCounter(String read, String total) {
    return '$read sa $total na talata';
  }

  @override
  String get circleBibleRoundNote =>
      'Ang mga miyembro lang ang nakakarinig ng mga tinig na ito. Basahin ang gusto mong talata, sa kahit anong aklat. Kapag nabasa na ang bawat talata, magsisimula ang circle ng susunod na round.';

  @override
  String get circleBooksHeader => 'Mga aklat';

  @override
  String get circleBooksAllLabel => 'Lahat ng 66';

  @override
  String circleBookVersesLabel(String read, String total) {
    return '$read / $total na talata';
  }

  @override
  String circlePrayersNote(String circleName) {
    return 'Ang mga miyembro lang ng $circleName ang nakakakita nito. Parehong wall, Para sa akin at History gaya ng tab na Mga panalangin. Walang araw-araw na limitasyon ang mga kahilingan ng circle.';
  }

  @override
  String get circlePrayerTabWall => 'Wall';

  @override
  String get circlePrayerTabForMe => 'Para sa akin';

  @override
  String get circlePrayerTabHistory => 'History';

  @override
  String get circlePrayerSearchHint => 'Maghanap ng mga kahilingan';

  @override
  String get circlePrayerSortNewest => 'Pinakabago';

  @override
  String get circlePrayerSortEndingSoon => 'Malapit nang matapos';

  @override
  String get circlePrayerFilterSaved => 'Na-save';

  @override
  String get circlePrayerFilterNotPrayedToday => 'Hindi pa napagdasalan ngayon';

  @override
  String get circlePrayerAskButton => 'Humiling ng panalangin';

  @override
  String get circlePrayerEmptyNote => 'Wala pang mga kahilingan ng panalangin.';

  @override
  String get circlePrayerForMeEmptyNote =>
      'Wala pang bagong panalangin na tinig para sa mga kahilingan mo.';

  @override
  String get circlePrayerHistoryEmptyNote => 'Wala pang nakaraang kahilingan.';

  @override
  String get circlePrayerComposeTitle => 'Humiling ng panalangin';

  @override
  String get circleAskForPrayerHint => 'Ano ang nasa puso mo?';

  @override
  String get circlePrayerPostButton => 'I-post';

  @override
  String get circlePrayerPostingEllipsis => 'Nagpo-post…';

  @override
  String circleMembersVersesReadLabel(int count) {
    return '$count talata ang nabasa';
  }

  @override
  String get circleRemoveMemberButton => 'Tanggalin';

  @override
  String circleMemberRemovedToast(String name) {
    return 'Tinanggal si $name.';
  }

  @override
  String get circleInvitePeopleButton => 'Mag-imbita ng mga tao';

  @override
  String get pointsBalancePill => 'Balanse mo';

  @override
  String pointsPerDollarPill(int count) {
    return '$count pts = \$1';
  }

  @override
  String get pointsStayInsideAppNote =>
      'Nananatili sa loob ng app ang mga puntos';

  @override
  String get pointsAddPointsTitle => 'Magdagdag ng puntos';

  @override
  String get pointsDemoPackNote =>
      'Demo lang: ang pag-tap ng isang pack ay nagdaragdag ng puntos nang walang bayad. Gagamit ang totoong app ng App Store / Google Play in-app purchase.';

  @override
  String get pointsActivityTitle => 'Aktibidad';

  @override
  String pointsPackPurchaseToast(String points) {
    return '+$points puntos (demo)';
  }

  @override
  String pointsActivityBoughtTitle(String points) {
    return 'Binili ang $points puntos';
  }

  @override
  String get pointsActivityDemoPurchaseSubtitle =>
      'Demo purchase, walang bayad';

  @override
  String get pointsActivityLoveGiftSentTitle => 'Naipadala ang love gift';

  @override
  String pointsActivitySplitEvenlySubtitle(int recipients) {
    return 'Pantay na nahati sa $recipients taong nagdasal';
  }

  @override
  String get pointsOfflineBooksHeader => 'Ang mga offline mong aklat';

  @override
  String pointsOwnedCountSuffix(int count) {
    return '$count pag-aari';
  }

  @override
  String get pointsSignInForOfflineNote =>
      'Mag-sign in gamit ang email account mo para bumili ng aklat at basahin ito offline.';

  @override
  String get pointsBuyBookNote =>
      'Bumili ng aklat mula sa page nito sa Bible tab para basahin ito kahit walang internet.';

  @override
  String pointsBookDetailLabel(int chapters, String translation) {
    String _temp0 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters kabanata',
      one: '1 kabanata',
    );
    return '$_temp0 · $translation';
  }

  @override
  String get pointsBoughtOnceNote =>
      'Isang bili lang, pag-aari mo na sa lahat ng device. Palaging libre ang pag-download ulit.';

  @override
  String get adminBackToHomeSemantics => 'Bumalik sa Tahanan';

  @override
  String get adminModeratorsOnlyTitle => 'Mga moderator lang';

  @override
  String get adminModeratorsOnlyBody =>
      'Para sa mga moderator at admin ang report queue.';

  @override
  String get adminReportQueueTitle => 'Pila ng mga report';

  @override
  String get adminTagLabel => 'ADMIN';

  @override
  String get adminStatToReview => 'susuriin';

  @override
  String get adminStatTotalReports => 'kabuuang report';

  @override
  String get adminStatRemovedThisWeek => 'naalis ngayong linggo';

  @override
  String get adminQueueExplainer =>
      'Dumarating dito ang isang tinig kapag na-report ito ng anim na tagapakinig. Walang itinatago hanggang magdesisyon ang moderator: panatilihin, o alisin at buksan ulit ang talata para sa susunod na mambabasa.';

  @override
  String get adminQueueEmptyNote => 'Walang susuriin. Salamat!';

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
    return 'Binasa ni $name · $detail';
  }

  @override
  String get reportStatusReported => 'Na-report';

  @override
  String get reportStatusFlagged => 'Na-flag para sa review';

  @override
  String get reportStatusKept => 'Pinanatili';

  @override
  String get reportStatusRemoved => 'Naalis · nabuksan ulit ang talata';

  @override
  String adminReasonCountLabel(String reason, int count) {
    return '$reason ×$count';
  }

  @override
  String get adminPlayReportedRecordingSemantics =>
      'I-play ang na-report na recording';

  @override
  String get adminStartReviewButton => 'Simulan ang review';

  @override
  String get adminRemoveReopenButton => 'Alisin, buksan ulit ang talata';

  @override
  String get adminKeepButton => 'Panatilihin';

  @override
  String adminRemovedToast(String reference) {
    return 'Naalis ang $reference. Bukas ulit ang talata.';
  }

  @override
  String adminKeptToast(String reference) {
    return 'Pinanatili ang $reference';
  }

  @override
  String adminUnderReviewToast(String reference) {
    return 'Sinusuri ang $reference';
  }

  @override
  String get adminOfflineRetryError =>
      'Offline ka. Subukan ulit kapag kumonekta ka.';

  @override
  String get accountKicker => 'Ang account mo';

  @override
  String get accountExampleAccountLabel => 'Example account';

  @override
  String get accountEditProfileButton => 'I-edit ang profile';

  @override
  String get accountSignOutButton => 'Mag-sign out';

  @override
  String get accountSigningOutEllipsis => 'Nag-sign out…';

  @override
  String get editProfileTitle => 'I-edit ang profile';

  @override
  String get editProfileNameHint => 'Pangalan';

  @override
  String get editProfileCityHint => 'Lungsod';

  @override
  String get editProfileCountryHint => 'Bansa';

  @override
  String get editProfileChurchHint => 'Simbahan';

  @override
  String get editProfileNameTooLongError =>
      'Dapat mas mababa sa 100 character ang pangalan mo.';

  @override
  String get editProfileCityTooLongError =>
      'Dapat mas mababa sa 100 character ang lungsod mo.';

  @override
  String get editProfileCountryTooLongError =>
      'Dapat mas mababa sa 100 character ang bansa mo.';

  @override
  String get editProfileChurchTooLongError =>
      'Dapat mas mababa sa 150 character ang simbahan mo.';

  @override
  String get editProfileFillOneFieldError => 'Punan ang kahit isang field.';

  @override
  String get editProfileUpdatedToast => 'Na-update ang profile.';

  @override
  String get editProfileBadRequestError =>
      'Tingnan ang detalye mo at subukan ulit.';

  @override
  String get editProfileUnauthorizedError =>
      'Mag-sign in ulit para i-update ang profile mo.';

  @override
  String authNetworkError(String appName) {
    return 'Hindi maabot ang $appName. Tingnan ang koneksyon mo.';
  }

  @override
  String get genericSomethingWentWrongError =>
      'May nangyaring mali. Subukan ulit.';

  @override
  String get authCreateAccountTitle => 'Gumawa ng account mo';

  @override
  String get authWelcomeBackTitle => 'Maligayang pagbabalik';

  @override
  String get authNameOptionalHint => 'Pangalan (opsyonal)';

  @override
  String get authEmailHint => 'Email';

  @override
  String get authPasswordWithMinHint =>
      'Password (hindi bababa sa 8 character)';

  @override
  String get authPasswordHint => 'Password';

  @override
  String get authNameTooLongError =>
      'Dapat mas mababa sa 100 character ang pangalan mo.';

  @override
  String get authEnterEmailError => 'Ilagay ang email mo.';

  @override
  String get authInvalidEmailError => 'Mukhang hindi iyan email.';

  @override
  String get authEnterPasswordError => 'Ilagay ang password mo.';

  @override
  String get authPasswordTooShortError =>
      'Gumamit ng hindi bababa sa 8 character.';

  @override
  String get authBadRequestError => 'Tingnan ang email at password mo.';

  @override
  String get authUnauthorizedError => 'Mali ang email o password.';

  @override
  String get authConflictError => 'May account na ang email na iyan.';

  @override
  String get authPleaseWaitEllipsis => 'Mangyaring maghintay…';

  @override
  String get authCreateAccountButton => 'Gumawa ng account';

  @override
  String get authSignInButton => 'Mag-sign in';

  @override
  String get authSignInInsteadButton => 'Mag-sign in na lang';

  @override
  String get authSwitchToSignInLink => 'May account ka na? Mag-sign in';

  @override
  String get authSwitchToCreateLink => 'Bago ka dito? Gumawa ng account';

  @override
  String get accountDiagnosticsButton => 'Diagnostics';

  @override
  String get recorderYourRecordingLabel => 'Ang recording mo';

  @override
  String get recorderListenBeforeUploadSubtitle => 'Pakinggan bago i-upload';

  @override
  String get recorderSimulatedTakeNothingToPlayToast =>
      'Simulated take: walang ma-play';

  @override
  String get recorderSimulatedPlaybackSubtitle => 'Simulated playback';

  @override
  String recorderIdleNote(String label, int maxSeconds) {
    return '$label · hanggang $maxSeconds segundo';
  }

  @override
  String get recorderRecordingNote => 'Nag-record… i-tap para ihinto';

  @override
  String get recorderSimulatedDoneNote =>
      'Simulated take (walang mikropono pa). Pakinggan ulit, pagkatapos i-upload.';

  @override
  String get recorderDoneNote => 'Pakinggan ulit, pagkatapos i-upload.';

  @override
  String get recorderPauseButton => 'I-pause';

  @override
  String get recorderResumeButton => 'Ituloy';

  @override
  String get recorderListenBackButton => 'Pakinggan ulit';

  @override
  String get recorderStopButton => 'Ihinto';

  @override
  String get recorderRecordAgainButton => 'I-record ulit';

  @override
  String get recorderStopRecordingSemantics => 'Ihinto ang pag-record';

  @override
  String countdownHoursLeftSemantics(int hours) {
    return '$hours oras na lang';
  }

  @override
  String get voiceRowStopPlaybackSemantics => 'Ihinto ang playback';

  @override
  String get microphoneDeniedError =>
      'Payagan ang mikropono para mag-record. Puwede mo itong baguhin sa settings ng device mo.';

  @override
  String get microphoneStartFailedError =>
      'Hindi makapagsimula ang mikropono. Subukan ulit.';

  @override
  String get topBarAccountSemantics => 'Ang account mo';

  @override
  String topBarRegionSemanticsWithCode(String country, String code) {
    return 'Bansa at wika: $country, $code';
  }

  @override
  String topBarRegionSemanticsNoCode(String country) {
    return 'Bansa at wika: $country';
  }

  @override
  String nowPlayingPositionSuffix(int index, int count) {
    return ' · $index sa $count';
  }

  @override
  String get nowPlayingErrorSubtitle =>
      'Hindi ma-play. I-tap ang recording para subukan ulit.';

  @override
  String get nowPlayingLoadingSubtitle => 'Nilo-load ang recording...';

  @override
  String get nowPlayingStopSemantics => 'Ihinto';
}
