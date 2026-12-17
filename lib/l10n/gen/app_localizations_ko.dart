// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get navHome => '홈';

  @override
  String get navBible => '성경';

  @override
  String get navPrayers => '기도';

  @override
  String get navCircles => '서클';

  @override
  String get navPoints => '포인트';

  @override
  String get regionSheetKicker => '앱 전체에 적용됩니다';

  @override
  String get regionSheetTitle => '국가 및 언어';

  @override
  String get countryGroupLabel => '국가 또는 지역';

  @override
  String get bibleLanguageGroupLabel => '성경 언어';

  @override
  String bibleSublabel(String translation) {
    return '성경: $translation';
  }

  @override
  String get interfaceLanguageGroupLabel => '앱 언어';

  @override
  String get regionNote =>
      '국가를 바꿔도 언어는 바뀌지 않습니다. 필리핀에 있어도 한국어로 읽을 수 있습니다. 언어를 선택하면 성경 번역본도 함께 정해집니다.';

  @override
  String get interfaceLanguageNote =>
      '이 설정은 앱에 표시되는 글자만 바꿉니다. 성경 언어나 국가는 바뀌지 않습니다.';

  @override
  String get doneButton => '완료';

  @override
  String get countrySearchHint => '국가 검색';

  @override
  String get countrySearchEmpty => '검색 결과와 일치하는 국가가 없습니다.';

  @override
  String get welcomeTitle => '함께 말씀을 읽어요';

  @override
  String get welcomeSubtitle => '한 구절, 한 목소리. 들을 수 있는 기도.';

  @override
  String get welcomeCreateAccount => '새 계정 만들기';

  @override
  String get welcomeHaveAccount => '이미 계정이 있어요';

  @override
  String get welcomeSignUpWith => '다음으로 가입하기';

  @override
  String get welcomeContinueWithApple => 'Apple로 계속하기';

  @override
  String get welcomeContinueWithGoogle => 'Google로 계속하기';

  @override
  String get welcomeContinueWithFacebook => 'Facebook으로 계속하기';

  @override
  String get welcomeSocialUnavailable =>
      '소셜 로그인은 아직 이용할 수 없습니다. 이메일과 비밀번호를 사용하세요.';

  @override
  String get giftAmountEmpty => '금액을 입력하세요.';

  @override
  String get giftAmountNotWhole => '포인트는 정수로 입력하세요.';

  @override
  String get giftAmountNotPositive => '0보다 큰 금액을 입력하세요.';

  @override
  String get giftAmountOverBalance => '보유 포인트보다 많습니다. 더 작은 금액을 선택하세요.';

  @override
  String get youChip => '나';

  @override
  String get loadFailedTitle => '이 화면을 불러올 수 없습니다';

  @override
  String get loadFailedBody => '연결 상태를 확인하고 다시 시도하세요.';

  @override
  String get loadFailedRetry => '다시 시도';

  @override
  String get appName => 'BibleNPrayer';

  @override
  String get homeAdminReportQueue => '관리자: 신고 대기열';

  @override
  String get homeExampleDataNote =>
      '예시 데이터로 만든 프로토타입입니다. 실제 앱에서는 관리자 대기열이 별도 대시보드로 분리되며, 포인트와 결제는 실제가 아닙니다.';

  @override
  String get homeFeedTabAll => '전체';

  @override
  String get homeFeedTabForYou => '나를 위해';

  @override
  String get homeFeedTabPrayerRequests => '기도 요청';

  @override
  String get homeFeedTabVoices => '목소리';

  @override
  String get homeFeedCaughtUp => '모두 확인했어요';

  @override
  String get timeAgoNow => '방금';

  @override
  String timeAgoMinutes(int count) {
    return '$count분 전';
  }

  @override
  String timeAgoHours(int count) {
    return '$count시간 전';
  }

  @override
  String timeAgoDays(int count) {
    return '$count일 전';
  }

  @override
  String get feedPrayerRequestLabel => '기도 요청';

  @override
  String feedAskedForPrayer(String name) {
    return '$name님이 기도를 요청했습니다';
  }

  @override
  String feedReadAVerse(String name) {
    return '$name님이 구절을 읽었습니다';
  }

  @override
  String feedPrayedCount(int count) {
    return '오늘 100명 중 $count명이 기도했습니다';
  }

  @override
  String get feedTapToHear => '▶ 눌러서 듣기';

  @override
  String feedNewVoicesForRequest(int count, String title) {
    return '“$title”에 새 음성 기도 $count개';
  }

  @override
  String get feedThankYouHeader => '당신을 위한 감사 인사';

  @override
  String feedLoveGiftPoints(int points) {
    return '사랑의 선물 +$points포인트';
  }

  @override
  String get feedLevelUpHeader => '새로운 레벨에 도달했습니다';

  @override
  String get feedOpenCircle => '서클 열기';

  @override
  String feedCircleYourCircle(String name) {
    return '$name · 내 서클';
  }

  @override
  String get homeOpenVerseOfTheDay => '오늘의 말씀 열기';

  @override
  String get homePlayVerseOfTheDay => '오늘의 말씀 재생';

  @override
  String get votdPill => '오늘의 말씀';

  @override
  String get votdOpenForVoice => '목소리를 기다리는 구절';

  @override
  String get votdListen => '듣기';

  @override
  String votdReferenceWaiting(String reference) {
    return '$reference · 목소리를 기다리는 중';
  }

  @override
  String votdReferenceReadBy(String reference, String name) {
    return '$reference · $name님이 읽음';
  }

  @override
  String get journeyTitle => '오늘의 여정';

  @override
  String get journeyStepsCount => '3단계';

  @override
  String get journeyVoiceTitle => '구절 읽기';

  @override
  String get journeyVoiceAllDone => '66권 모두에 목소리를 더했습니다.';

  @override
  String journeyVoiceStart(String book) {
    return '$book부터 시작하세요: 아무 열린 구절이나 선택하세요.';
  }

  @override
  String journeyVoiceProgress(String book, int voiced) {
    return '$book이 다음 차례입니다: 66권 중 $voiced권에 목소리를 더했습니다.';
  }

  @override
  String get journeyPrayTitle => '누군가를 위해 기도하기';

  @override
  String get journeyPrayBody => '낯선 이에게 20초짜리 음성 기도를 보내세요.';

  @override
  String journeyPrayOpenCount(int count) {
    return '$count개 진행 중';
  }

  @override
  String get journeyForYouTitle => '당신을 위한 기도';

  @override
  String journeyNewCount(int count) {
    return '새로운 기도 $count개';
  }

  @override
  String journeyNewVoices(int count, int myCount) {
    return '요청 $myCount건에 새로운 목소리 $count개.';
  }

  @override
  String journeyListenToRequests(int count) {
    return '요청 $count건을 위해 기도하는 모든 사람의 목소리를 들어보세요.';
  }

  @override
  String levelNumber(int number) {
    return '레벨 $number';
  }

  @override
  String get levelName1 => '청취자';

  @override
  String get levelName2 => '독자';

  @override
  String get levelName3 => '신실한 독자';

  @override
  String get levelName4 => '말씀의 목소리';

  @override
  String get levelName5 => '시편 기자';

  @override
  String get levelBooksVoiced => '목소리를 더한 책';

  @override
  String get levelToNext => '다음 레벨까지';

  @override
  String get levelTopLevel => '최고 레벨';

  @override
  String levelBooksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count권',
      one: '1권',
    );
    return '$_temp0';
  }

  @override
  String levelBooksOfTotal(int voiced, int total) {
    return '$total권 중 $voiced권';
  }

  @override
  String get languageRaceTitle => '언어 경주';

  @override
  String get languageRaceBiblesFinished => '완성된 성경';

  @override
  String languageRaceRound(String round, int percent) {
    return '$round라운드, $percent% 목소리 완료';
  }

  @override
  String get languageRaceNote =>
      '모든 구절에 목소리가 더해지면 그 성경은 완성되며, 창세기 1장 1절부터 새 라운드가 시작됩니다.';

  @override
  String get churchRaceTitle => '교회 경주';

  @override
  String get churchRaceThisMonth => '이번 달';

  @override
  String get bibleScreenKicker => '한 구절, 한 목소리';

  @override
  String get bibleScreenTitle => '우리 모두가 함께 읽는 성경';

  @override
  String bibleBooksLoadFailed(String language) {
    return '$language 책 목록을 불러올 수 없습니다';
  }

  @override
  String get bibleOldTestament => '구약';

  @override
  String get bibleNewTestament => '신약';

  @override
  String booksCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count권',
      one: '1권',
    );
    return '$_temp0';
  }

  @override
  String get tagRead => '읽음';

  @override
  String get tagDownloaded => '다운로드됨';

  @override
  String get tagOwned => '소유함';

  @override
  String bibleChaptersReadDetail(int read, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '장',
      one: '장',
    );
    return '$total$_temp0 중 $read장 읽음';
  }

  @override
  String bibleYouVoiced(String ref) {
    return '$ref에 목소리를 더했습니다';
  }

  @override
  String bibleVerseInBookFallback(String book) {
    return '$book의 한 구절';
  }

  @override
  String get bibleOfflineKicker => '오프라인 상태입니다';

  @override
  String get bibleOfflineTitle => '다운로드한 책';

  @override
  String get bibleOfflineKeepNote =>
      '이 책들은 인터넷 없이 읽을 수 있습니다. 목소리, 녹음 및 다른 책들은 연결되면 다시 이용할 수 있습니다.';

  @override
  String bibleOfflineSubtitle(String translation, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count장',
      one: '1장',
    );
    return '$translation · $_temp0';
  }

  @override
  String get bibleTryToConnect => '다시 연결 시도';

  @override
  String get bibleLoadFailedTitle => '성경을 불러올 수 없습니다';

  @override
  String get bibleBackToBooks => '책 목록으로';

  @override
  String get bibleOneVersePerBook => '책마다 구절 하나';

  @override
  String get bibleEveryBookVoiced => '모든 책에 목소리를 더했습니다.';

  @override
  String bibleNextBookIs(String name) {
    return '$name이 다음 책입니다.';
  }

  @override
  String bibleOneVerseYoursToVoice(String book) {
    return '$book의 한 구절은 당신의 몫입니다';
  }

  @override
  String get bibleChooseChapter => '장을 선택한 다음, 열린 구절을 선택하세요';

  @override
  String bibleChapterHeroLine(
    int chapters,
    int percentRead,
    int percentVoiced,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters장',
      one: '1장',
    );
    return '$_temp0 · 읽음 $percentRead% · 목소리 $percentVoiced%';
  }

  @override
  String bibleOfflineHeroLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count장',
      one: '1장',
    );
    return '$_temp0 · 오프라인으로 읽기 가능';
  }

  @override
  String get bibleOfflineReadingNote =>
      '이 기기에 저장된 사본을 읽고 있습니다. 목소리와 녹음에는 연결이 필요합니다.';

  @override
  String get bibleChaptersHeader => '장';

  @override
  String bibleChapterLabelReadVoiced(int n) {
    return '$n장, 읽음, 목소리 더함';
  }

  @override
  String bibleChapterLabelRead(int n) {
    return '$n장, 읽음';
  }

  @override
  String bibleChapterLabelVoiced(int n) {
    return '$n장, 목소리 더함';
  }

  @override
  String bibleChapterLabelPlain(int n) {
    return '$n장';
  }

  @override
  String get bibleBookNotAvailable => '이 책은 이용할 수 없습니다';

  @override
  String get bibleConnectToRead => '이 장을 읽으려면 인터넷에 연결하세요.';

  @override
  String get biblePlayChapter => '장 재생';

  @override
  String get bibleDownloadedChapterNote => '다운로드됨: 이 장은 인터넷 없이 읽을 수 있습니다.';

  @override
  String get bibleOfflineVoicesNote =>
      '오프라인 상태입니다. 목소리와 녹음은 연결되면 다시 이용할 수 있습니다.';

  @override
  String get bibleVoiceServiceUnavailable => '음성 녹음 서비스를 일시적으로 사용할 수 없습니다.';

  @override
  String get bibleNoVoiceYet => '이 장에는 아직 목소리가 더해진 구절이 없습니다';

  @override
  String bibleBackToBook(String book) {
    return '$book로 돌아가기';
  }

  @override
  String bibleChapterOf(int n, int of) {
    return '$of장 중 $n장';
  }

  @override
  String get bibleVoicesUnavailableOffline => '오프라인에서는 목소리를 들을 수 없습니다';

  @override
  String get bibleNextInLine => '다음 차례입니다. 탭하여 목소리를 더하세요.';

  @override
  String get bibleOpenWaitingForVoice => '열림, 목소리를 기다리는 중';

  @override
  String get bibleUnderReviewSuffix => ' · 검토 중';

  @override
  String get bibleMarkedAsRead => '읽음으로 표시됨';

  @override
  String get bibleMarkAsRead => '읽음으로 표시';

  @override
  String get bibleTapToUnmark => '다시 탭하면 표시가 해제됩니다.';

  @override
  String get bibleSavedOnDevice => '이 기기에 저장되었습니다. 다시 온라인 상태가 되면 계정에 반영됩니다.';

  @override
  String get bibleSignInToTrackReading => '독서 기록을 추적하려면 이메일 계정으로 로그인하세요.';

  @override
  String get offlineConnectRetry => '오프라인 상태입니다. 연결 후 다시 시도하세요.';

  @override
  String get bibleSignInToRecord => '구절을 녹음하려면 이메일 계정으로 로그인하세요.';

  @override
  String get bibleSignInToReport => '목소리를 신고하려면 이메일 계정으로 로그인하세요.';

  @override
  String get bibleUploadedTitle => '업로드됨';

  @override
  String bibleVoiceOfVerse(String ref) {
    return '당신이 $ref의 목소리입니다.';
  }

  @override
  String bibleOtherBooksLeft(int count) {
    return '나머지 $count권 각각에서 구절 하나씩 목소리를 더할 수 있습니다.';
  }

  @override
  String get bibleReportSentTitle => '신고 완료';

  @override
  String bibleReportThankYou(String ref, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n건',
      one: '1건',
    );
    return '감사합니다. $ref에 신고가 $_temp0 접수되었습니다.';
  }

  @override
  String get bibleReportAwaitingReview => '모더레이터가 듣고 결정할 때까지 그대로 유지됩니다.';

  @override
  String get bibleReportThreshold => '6명이 목소리를 신고하면 모더레이터가 듣고 결정합니다.';

  @override
  String get bibleOfflineNoticeTitle => '오프라인 상태입니다.';

  @override
  String get bibleBookTakenTitle => '이 책에는 이미 목소리를 기여하셨습니다.';

  @override
  String get bibleForSomeoneElse => '책마다 구절이 하나뿐이라, 이 구절은 다른 사람을 위한 것입니다.';

  @override
  String get bibleThisVerseYoursToVoice => '이 구절은 당신이 목소리를 더할 몫입니다.';

  @override
  String get bibleRecordListenUpload =>
      '녹음하고, 다시 들어본 다음 업로드하세요. 각 책에서 구절 하나에 목소리를 더할 수 있으며, 아무도 그것을 대체할 수 없습니다.';

  @override
  String get bibleReadVerseAloud => '구절을 소리 내어 읽기';

  @override
  String get bibleUploading => '업로드 중…';

  @override
  String get bibleUploadMyVerse => '내 구절 업로드';

  @override
  String get bibleCouldNotPlayRetry => '재생할 수 없습니다. 탭하여 다시 시도하세요.';

  @override
  String get bibleLoadingRecording => '녹음 불러오는 중…';

  @override
  String get biblePlayingNow => '재생 중';

  @override
  String get bibleUnderReviewTag => '검토 중';

  @override
  String get bibleActionPlay => '재생';

  @override
  String get bibleActionStop => '정지';

  @override
  String get bibleActionRetry => '다시 시도';

  @override
  String biblePlayVerseLabel(String action, String ref, String name) {
    return '$name님이 읽은 $ref $action';
  }

  @override
  String get bibleOneVoicePerVerseNote =>
      '구절마다 목소리 하나, 선착순입니다. 모든 억양과 모든 나이가 환영받으며, 목소리에 투표는 없습니다.';

  @override
  String get bibleAwaitingReviewNote =>
      '청취자들이 이 목소리를 신고했고 모더레이터가 검토 중입니다. 결정이 날 때까지 그대로 유지됩니다.';

  @override
  String get bibleAlreadyReportedNote => '이미 이 목소리를 신고했습니다. 모더레이터가 검토할 것입니다.';

  @override
  String get bibleThisIsYourVerse => '이것은 당신의 구절입니다';

  @override
  String get bibleReportVoiceOver => '목소리 신고';

  @override
  String get bibleWhatIsWrong => '이 목소리에 무엇이 문제인가요?';

  @override
  String get bibleReportNoteHint => '모더레이터에게 문제를 알려주세요 (선택 사항)';

  @override
  String get bibleReportReasonNote =>
      '억양, 나이, 발음은 신고 이유가 될 수 없습니다. 모더레이터가 듣고 결정합니다.';

  @override
  String get bibleSendingReport => '보내는 중…';

  @override
  String get bibleSendReport => '신고 보내기';

  @override
  String get genericBack => '뒤로';

  @override
  String get reportReasonProfanity => '욕설 또는 모욕적인 언어';

  @override
  String get reportReasonUnclear => '알아들을 수 없거나 불분명한 녹음';

  @override
  String get reportReasonWrongVerse => '잘못된 구절 낭독';

  @override
  String get reportReasonInappropriate => '부적절하거나 불쾌한 내용';

  @override
  String get reportReasonOther => '기타';

  @override
  String editionSummary(String language, String translation, String round) {
    return '$language · $translation · $round라운드';
  }

  @override
  String editionPercentVoiced(int percent) {
    return '목소리 $percent%';
  }

  @override
  String editionOfVerses(String total) {
    return '$total구절 중';
  }

  @override
  String editionIntro(int voiced) {
    return '선착순: 각 구절에는 목소리가 하나입니다. 66권 각 책에서 구절 하나에 목소리를 더할 수 있으며, 아이부터 할머니, 할아버지까지, 어떤 억양이든 누구나 환영합니다. 지금까지 66권 중 $voiced권에 목소리를 더했습니다.';
  }

  @override
  String get bibleThisChapterKicker => '이 장';

  @override
  String get bibleEveryVerseVoiced => '모든 구절에 목소리가 있습니다';

  @override
  String get bibleNextOpenVerseKicker => '다음 열린 구절';

  @override
  String bibleVoiceVerseLabel(String book, int chapter, int verse) {
    return '$book $chapter:$verse 목소리 더하기';
  }

  @override
  String get textSizeSmall => '작게';

  @override
  String get textSizeMedium => '보통';

  @override
  String get textSizeLarge => '크게';

  @override
  String textSizeSemantics(String label) {
    return '$label 글자 크기';
  }

  @override
  String get offlineReadOffline => '오프라인으로 읽기';

  @override
  String get offlineLibraryLoadFailed => '서재를 불러올 수 없습니다.';

  @override
  String get offlineSignInToBuy => '책을 구매하고 오프라인으로 읽으려면 이메일 계정으로 로그인하세요.';

  @override
  String offlineDownloading(String book, String translation, int percent) {
    return '$book ($translation) 다운로드 중… $percent%';
  }

  @override
  String offlineOnDeviceNote(String book, String translation) {
    return '$book ($translation)이 이 기기에 저장되어 인터넷 없이 읽을 수 있습니다.';
  }

  @override
  String get offlineRemoveFromDevice => '이 기기에서 제거';

  @override
  String get offlineKeepForeverNote => '책은 계속 소유합니다: 언제든 무료로 다시 다운로드할 수 있습니다.';

  @override
  String get offlineOwnNote =>
      '이 책을 소유하고 있습니다. 어떤 번역본이든 원하는 만큼 다시 결제 없이 다운로드할 수 있습니다.';

  @override
  String offlineDownloadTranslation(String translation) {
    return '$translation 다운로드';
  }

  @override
  String get offlineNotAvailable => '이 책은 아직 다운로드할 수 없습니다.';

  @override
  String offlineBuyOnceNote(String book) {
    return '$book을 한 번만 구매하면 모든 번역본으로 오프라인에서 읽을 수 있습니다. 다시 다운로드하는 것은 항상 무료입니다.';
  }

  @override
  String offlineBuyFor(String price) {
    return '$price에 구매';
  }

  @override
  String offlineFinishBuying(String price) {
    return '구매 완료 · $price';
  }

  @override
  String offlineSavedToast(String book) {
    return '$book이 오프라인 읽기용으로 저장되었습니다';
  }

  @override
  String get offlineDownloadOfflineRetry => '오프라인 상태입니다. 연결되면 다운로드를 다시 시도하세요.';

  @override
  String offlineRemovedToast(String book) {
    return '$book이 이 기기에서 제거되었습니다. 여전히 소유하고 있습니다.';
  }

  @override
  String get bibleVoicesFromDownloadNote => '오프라인 상태입니다. 이 음성은 다운로드한 파일에서 재생됩니다. 녹음은 연결되면 다시 할 수 있습니다.';

  @override
  String get offlineStorageFull => '이 기기에 공간이 부족합니다. 공간을 확보한 후 다시 시도해 주세요.';

  @override
  String get offlineVoicesTitle => '오프라인 음성';

  @override
  String offlineVoicesNote(String book) {
    return '$book의 낭독 음성을 다운로드하면 인터넷 없이 들을 수 있습니다. 텍스트보다 용량이 큽니다.';
  }

  @override
  String get offlineVoicesDownload => '음성 다운로드';

  @override
  String get offlineVoicesPreparing => '음성 목록을 가져오는 중…';

  @override
  String offlineVoicesDownloading(int done, int total) {
    return '음성 다운로드 중… $done/$total';
  }

  @override
  String get offlineVoicesCancel => '다운로드 중지';

  @override
  String offlineVoicesOnDevice(String book) {
    return '$book의 음성이 이 기기에 있어 인터넷 없이 재생됩니다.';
  }

  @override
  String get offlineVoicesRemove => '음성만 제거';

  @override
  String offlineVoicesSavedToast(String book) {
    return '$book의 음성을 오프라인 듣기용으로 저장했습니다';
  }

  @override
  String offlineVoicesRemovedToast(String book) {
    return '$book의 음성을 이 기기에서 제거했습니다';
  }

  @override
  String get offlineVoicesStoppedToast => '다운로드를 중지했습니다. 이미 저장된 음성은 남아 있고, 다음 다운로드는 거기서부터 이어집니다.';

  @override
  String get offlineVoicesNoneYet => '이 책에는 아직 다운로드할 수 있는 음성이 없습니다.';

  @override
  String purchaseSandboxSaveNote(String book, String translation) {
    return '로컬 샌드박스를 사용하여 이 기기에 $book ($translation)을 저장합니다.';
  }

  @override
  String get purchaseSavingBook => '책 저장 중…';

  @override
  String get purchaseTestDownload => '테스트 다운로드 (결제 없음)';

  @override
  String get purchasePriceLabel => '가격';

  @override
  String get purchaseTranslationsLabel => '번역본';

  @override
  String get purchaseTranslationsValue => '지금과 나중의 모든 번역본';

  @override
  String get purchaseDownloadsLabel => '다운로드';

  @override
  String get purchaseDownloadsValue => '언제든 무료';

  @override
  String get purchasePayOnceNote =>
      '한 번만 결제합니다. 앱을 재설치하거나 다른 휴대폰에서 로그인해도 책은 계속 당신의 소유입니다.';

  @override
  String get purchaseStarting => '시작 중…';

  @override
  String get purchaseContinueToPayment => '결제로 계속';

  @override
  String get purchaseSandboxNote =>
      '테스트 결제 (샌드박스): 실제 돈은 이동하지 않습니다. 실제 결제는 App Store 또는 Google Play를 사용합니다.';

  @override
  String purchasePayFor(String price, String book) {
    return '$book을 위해 $price를 결제하시겠습니까?';
  }

  @override
  String purchasePay(String price) {
    return '$price 결제';
  }

  @override
  String get purchaseCardDeclined => '카드가 거부되었습니다';

  @override
  String get purchaseCancel => '취소';

  @override
  String get purchaseConfirming => '결제 제공업체와 확인 중…';

  @override
  String get purchaseAlreadyOwnTitle => '이미 소유하고 있습니다';

  @override
  String get purchaseDownloadFromBookPage => '책 페이지에서 다운로드하세요.';

  @override
  String purchaseCompleteTitle(String book) {
    return '$book이 당신의 것입니다';
  }

  @override
  String purchaseCompleteBody(String price) {
    return '$price 결제 완료. 인터넷 없이 읽으려면 지금 다운로드하세요. 다시 다운로드하는 것은 항상 무료입니다.';
  }

  @override
  String get purchasePendingNote =>
      '결제가 아직 처리 중입니다. 제공업체가 확인하는 즉시 책이 여기에 나타납니다.';

  @override
  String get purchaseCheckAgain => '다시 확인';

  @override
  String get purchaseDeclinedNote =>
      '결제가 거부되어 아무것도 청구되지 않았고, 책은 아직 당신의 것이 아닙니다.';

  @override
  String get purchaseCancelledNote => '결제를 취소했습니다. 아무것도 청구되지 않았습니다.';

  @override
  String get purchaseRefundNote => '이미 이 책을 소유하고 있으므로 이 결제는 환불됩니다.';

  @override
  String get purchasePaymentsUnavailable => '이 기기에서는 아직 결제를 이용할 수 없습니다.';

  @override
  String get purchaseSignInToBuy => '책을 구매하려면 이메일 계정으로 로그인하세요.';

  @override
  String get purchaseCouldNotSave => '이 책을 저장할 수 없습니다. 다시 시도하세요.';

  @override
  String get loadingEllipsis => '불러오는 중…';

  @override
  String get genericOpen => '열기';

  @override
  String get genericOk => '확인';

  @override
  String get genericClear => '지우기';

  @override
  String get prayerWallKicker => '기도 벽';

  @override
  String get askForPrayerKicker => '기도 요청하기';

  @override
  String wallOpenRequestsKicker(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '진행 중인 요청 $count건',
      one: '진행 중인 요청 1건',
    );
    return '$_temp0';
  }

  @override
  String get wallNeedsVoiceTitle => '당신의 목소리가 필요합니다';

  @override
  String mineOpenRequestsKicker(int count, int max) {
    return '진행 중인 요청 $max건 중 $count건';
  }

  @override
  String get minePrayerRequestsTitle => '내 기도 요청';

  @override
  String get historyPastRequestsKicker => '지난 요청';

  @override
  String get historyTitle => '기도 기록';

  @override
  String get wallLoadMoreRequests => '요청 더 보기';

  @override
  String get askForPrayerButton => '기도 요청하기';

  @override
  String get prayerSearchHint => '요청 검색';

  @override
  String get wallSortNewest => '최신순';

  @override
  String get wallSortEndingSoon => '마감 임박';

  @override
  String get wallFilterSaved => '저장됨';

  @override
  String get wallFilterNotPrayedToday => '오늘 기도하지 않음';

  @override
  String filtersButtonActive(int count) {
    return '필터 $count';
  }

  @override
  String get filtersButtonLabel => '필터';

  @override
  String get filtersTitle => '필터';

  @override
  String get genericCategory => '카테고리';

  @override
  String get categoryAllOption => '전체';

  @override
  String get filterPrayerCountLabel => '기도 수';

  @override
  String get filterLanguageLabel => '언어';

  @override
  String get languageNameEnglish => '영어';

  @override
  String get filterShowRequests => '요청 보기';

  @override
  String get wallEmptyFilteredTitle => '이 필터와 일치하는 요청이 없습니다';

  @override
  String get wallEmptyTitle => '아직 진행 중인 기도 요청이 없습니다';

  @override
  String get wallEmptyFilteredBody => '다른 검색어를 시도하거나 필터를 지워보세요.';

  @override
  String get wallEmptyBody => '기도 요청하기를 탭하여 요청을 공유하세요.';

  @override
  String get prayerTabWall => '기도 벽';

  @override
  String get prayerTabForMe => '나를 위해';

  @override
  String get prayerTabHistory => '기록';

  @override
  String get prayerCategoryHealth => '건강';

  @override
  String get prayerCategoryFamily => '가족';

  @override
  String get prayerCategoryWork => '직장';

  @override
  String get prayerCategoryExams => '시험';

  @override
  String get prayerCategoryFaith => '믿음';

  @override
  String get prayerCategoryOther => '기타';

  @override
  String get prayerCategoryDefault => '기도';

  @override
  String get requestRemoveFromSaved => '저장에서 제거';

  @override
  String get requestSaveRequest => '요청 저장';

  @override
  String get requestSavedUpdateFailed => '저장된 요청을 업데이트할 수 없습니다. 다시 시도하세요.';

  @override
  String requestDayPill(int day) {
    return '$day일차';
  }

  @override
  String get requestWhoPrayedToday => '오늘 기도한 사람';

  @override
  String get requestNoOnePrayedYet => '아직 아무도 기도하지 않았습니다. 첫 목소리가 되어보세요.';

  @override
  String morePrayersLinkLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ 기도 $count개 더',
      one: '+ 기도 1개 더',
    );
    return '$_temp0';
  }

  @override
  String get requestFullListen => '가득 참 · 듣기';

  @override
  String get requestPrayButton => '기도하기';

  @override
  String get requestYouPrayedTag => '기도함';

  @override
  String requestVoiceDuration(String duration) {
    return '음성 · $duration';
  }

  @override
  String get requestPlayYourRequest => '내 요청 재생';

  @override
  String get requestPlayTheirRequest => '그들의 요청 재생';

  @override
  String get requestRetryYourRequestRecording => '내 요청 녹음 다시 시도';

  @override
  String get requestRetryTheirRequestRecording => '그들의 요청 녹음 다시 시도';

  @override
  String get requestStopYourRequest => '내 요청 정지';

  @override
  String get requestStopTheirRequest => '그들의 요청 정지';

  @override
  String get writtenRequestLabel => '글로 쓴 요청';

  @override
  String get yourRequestLabel => '내 요청';

  @override
  String get theirRequestLabel => '그들의 요청';

  @override
  String get requestRecordingUnavailable => '요청 녹음을 이용할 수 없거나 만료되었습니다';

  @override
  String get voicesLoadAllFailed => '모든 기도를 불러올 수 없습니다. 연결 상태를 확인하고 다시 시도하세요.';

  @override
  String get voicesNoneForRequest => '이 요청에는 이용 가능한 기도 녹음이 없습니다.';

  @override
  String playPrayerFromName(String name) {
    return '$name님의 기도 재생';
  }

  @override
  String retryPrayerFromName(String name) {
    return '$name님의 기도 다시 시도';
  }

  @override
  String stopPrayerFromName(String name) {
    return '$name님의 기도 정지';
  }

  @override
  String get prayerRecordingUnavailable => '기도 녹음을 이용할 수 없거나 만료되었습니다';

  @override
  String get locationNotShared => '위치 공유 안 함';

  @override
  String requestLocationDuration(String location, String duration) {
    return '$location · $duration';
  }

  @override
  String get myRequestsAcrossKicker => '내 모든 요청에서';

  @override
  String myRequestsPlayNewTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '새 기도 $count개 재생',
      one: '새 기도 1개 재생',
    );
    return '$_temp0';
  }

  @override
  String myRequestsLimitNote(int max) {
    return '한 번에 최대 $max개의 요청을 열어둘 수 있습니다';
  }

  @override
  String get myRequestsAtLimitSuffix =>
      '. 지금은 한도에 도달했으므로, 하나가 끝나면 새 요청을 올릴 수 있습니다';

  @override
  String get myRequestsHistoryDeletedNote =>
      '요청의 24시간이 끝나면 음성은 삭제되고, 기도한 모든 사람의 이름과 함께 기록으로 이동합니다.';

  @override
  String get myRequestsHistoryRetainedNote =>
      '요청의 24시간이 끝나면 녹음은 삭제되고, 상태와 기도한 사람의 이름은 유지됩니다.';

  @override
  String myRequestOpenSemantics(String title) {
    return '$title 열기';
  }

  @override
  String get requestKindText => '텍스트';

  @override
  String get requestKindVoice => '음성';

  @override
  String get requestAnonymousLabel => '익명';

  @override
  String get requestYourNameLabel => '내 이름';

  @override
  String myRequestsPrayedCountChip(int count, int max) {
    return '$max개 중 $count개 기도함';
  }

  @override
  String myRequestsNewBadge(int count) {
    return '새 기도 $count개';
  }

  @override
  String get myRequestsPlayNew => '새 항목 재생';

  @override
  String get myRequestsPlayAll => '전체 재생';

  @override
  String get myRequestCancelButton => '요청 취소';

  @override
  String get myRequestCancellingEllipsis => '취소하는 중…';

  @override
  String get myRequestCancelConfirmTitle => '요청을 취소하시겠습니까?';

  @override
  String get myRequestCancelConfirmBody =>
      '현재 활성 기도 요청 목록에서 제거됩니다. 다시 열 수 없으며, 이후에 새 요청을 올릴 수 있습니다.';

  @override
  String get myRequestCancelledToast => '요청이 취소되었습니다.';

  @override
  String get myRequestBackSemantics => '내 요청으로 돌아가기';

  @override
  String hoursLeftChip(int hours) {
    return '$hours시간 남음';
  }

  @override
  String get postedAnonymously => '익명으로 게시됨';

  @override
  String get postedWithName => '이름으로 게시됨';

  @override
  String get godAnsweredLabel => '하나님이 응답하셨습니다';

  @override
  String prayersCountChip(int count, int max) {
    return '$max개 중 $count개 기도';
  }

  @override
  String get peoplePrayedForYou => '명이 당신을 위해 기도했습니다';

  @override
  String get yourWrittenRequestLabel => '내가 쓴 요청';

  @override
  String get giftSentLabel => '선물 전송됨';

  @override
  String get loveGiftLabel => '사랑의 선물';

  @override
  String get markingLabel => '표시 중';

  @override
  String historyDeletedKeepNote(int hours) {
    return '음성은 저장 공간을 위해 $hours시간 더 보관된 후 삭제됩니다. 요청 내용과 기도한 모든 사람의 이름은 기록에 남아, 나중에 다시 기도하거나 감사를 전할 수 있습니다.';
  }

  @override
  String historyRetainedKeepNote(int hours) {
    return '음성은 $hours시간 더 보관된 후 삭제됩니다. 요청 상태와 기도한 사람의 이름은 유지됩니다.';
  }

  @override
  String get noPrayersYetFinePrint => '아직 기도가 없습니다. 지금 요청이 벽에 게시되어 있습니다.';

  @override
  String get voiceNewBadge => '새 항목';

  @override
  String get myRequestMarkedAnsweredToast => '요청이 응답됨으로 표시되었습니다. 답장은 기록에 있습니다.';

  @override
  String get requestUpdateFailedToast => '이 요청을 업데이트할 수 없습니다. 다시 시도하세요.';

  @override
  String get historyApiUnavailableNote =>
      '기도 API는 현재 진행 중인 요청만 제공합니다. 지난 요청과 만료된 라운드는 아직 이용할 수 없습니다.';

  @override
  String get historyUnavailableTitle => '기록을 아직 이용할 수 없습니다';

  @override
  String get historyUnavailableBody =>
      'API가 기록을 지원하면 지난 요청과 기도 라운드가 여기에 나타납니다.';

  @override
  String get historyActiveKeepNote =>
      '음성 기도는 24시간 후 삭제됩니다. 여기에는 모든 라운드의 텍스트, 상태, 기도한 모든 사람의 이름이 남습니다.';

  @override
  String get historyLoadMoreButton => '기록 더 보기';

  @override
  String get historyEmptyTitle => '아직 지난 요청이 없습니다';

  @override
  String get historyEmptyBody => '만든 요청은 첫 라운드가 끝난 후 여기에 나타납니다.';

  @override
  String get historyMarkedAnsweredToast => '하나님께 찬양을! 이제 사랑의 선물을 보낼 수 있습니다.';

  @override
  String get historyRoundEndedStatus => '라운드 종료됨';

  @override
  String get historyStillPrayingStatus => '기도 진행 중';

  @override
  String get voiceRequestLabel => '음성 요청';

  @override
  String get historyPeoplePrayedSuffix => '명이 기도함';

  @override
  String historyRoundLabel(int round) {
    return '$round라운드';
  }

  @override
  String historySinceLabel(String since) {
    return '$since부터';
  }

  @override
  String get historyOnWallNow => '지금 벽에 게시됨';

  @override
  String historyLastPosted(String date) {
    return '마지막 게시: $date';
  }

  @override
  String get prayAgainButton => '다시 기도하기';

  @override
  String get historyPostedTodayButton => '오늘 게시됨';

  @override
  String get historyRoundOpenStatus => '열림';

  @override
  String get historyRoundExpiredStatus => '만료됨';

  @override
  String get historyRoundCancelledStatus => '취소됨';

  @override
  String get historyRequestCancelledStatus => '취소됨';

  @override
  String historyRoundSubtitle(String status, int count) {
    return '$status · 기도 $count개';
  }

  @override
  String get noRecordingsForRound => '이 라운드에는 이용 가능한 기도 녹음이 없습니다.';

  @override
  String get recordingExpiredLabel => '녹음 만료됨';

  @override
  String get recordingUnavailableLabel => '녹음을 이용할 수 없음';

  @override
  String historyPrayerLocationStatus(String location, String status) {
    return '$location · $status';
  }

  @override
  String get whatCanWePrayForTitle => '무엇을 위해 기도할까요?';

  @override
  String get titleFieldHint => '짧은 제목, 예: 어머니의 치유를 위해';

  @override
  String get howToShareLabel => '어떻게 공유하고 싶으신가요?';

  @override
  String get tellUsInYourVoiceLabel => '당신의 목소리로 들려주세요';

  @override
  String get writeRequestBodyHint =>
      '사람들이 기도해 주었으면 하는 내용을 적어주세요. 낯선 이들이 목소리로 응답할 것입니다.';

  @override
  String get writeRequestLabel => '요청 내용 작성';

  @override
  String get addVoiceLabel => '목소리 추가';

  @override
  String get writeOrVoiceRequiredError => '요청 내용을 작성하거나 목소리를 녹음해 주세요.';

  @override
  String charCountLabel(int count, int max) {
    return '$count / $max';
  }

  @override
  String get postAnonymouslyLabel => '익명으로 게시';

  @override
  String get onlyCityShownSubtitle => '도시만 표시됩니다';

  @override
  String get newRequestRetentionNote =>
      '요청은 24시간 동안 열려 있으며 최대 100개의 음성 기도를 받을 수 있습니다. 하루가 끝나면 요청과 기도 녹음은 삭제되며, 요청 내용과 기도자 이름은 유지됩니다.';

  @override
  String get openRequestLimitError => '이미 세 개의 요청이 진행 중입니다.';

  @override
  String get postRequestFailedError => '요청을 게시할 수 없습니다. 연결 상태를 확인하고 다시 시도하세요.';

  @override
  String get postingEllipsis => '게시 중…';

  @override
  String get postRequestButton => '요청 게시';

  @override
  String get requestPostedTitle => '요청이 게시되었습니다';

  @override
  String get requestPostedBody =>
      '앞으로 24시간 동안 사람들이 당신을 위해 기도할 수 있습니다. 오늘의 기도 녹음은 \"나를 위해\"에 나타납니다.';

  @override
  String requestLimitTitle(int max) {
    return '$max개의 요청이 진행 중입니다';
  }

  @override
  String requestLimitBody(int max) {
    return '벽을 공정하게 유지하기 위해 한 사람당 최대 $max개의 요청을 동시에 열어둘 수 있습니다. 하나가 끝나는 즉시 새 요청을 게시할 수 있습니다.';
  }

  @override
  String get prayAgainPostFailedError =>
      '이 라운드를 게시할 수 없습니다. 연결 상태를 확인하고 다시 시도하세요.';

  @override
  String prayAgainPostedTitle(int round) {
    return '$round라운드가 벽에 게시되었습니다';
  }

  @override
  String prayAgainPostedBody(String title, String count) {
    return '\"$title\"이 24시간 더 열려 있습니다. 이전에 기도한 $count명은 당신의 목록에 그대로 남습니다.';
  }

  @override
  String prayAgainKicker(int round) {
    return '다시 기도하기 · $round라운드';
  }

  @override
  String get prayAgainPostItTitle => '24시간 더 게시하기';

  @override
  String get prayAgainVoiceExpiredNote =>
      '녹음이 만료되었습니다. 이번 라운드는 요청 제목을 텍스트로 공유합니다.';

  @override
  String get prayAgainTextSharedNote =>
      '원래 요청이 다시 공유됩니다. 이전 라운드와 기도한 사람들은 기록에 남습니다.';

  @override
  String get prayedSoFarLabel => '지금까지 기도함';

  @override
  String peopleCountValue(String count) {
    return '$count명';
  }

  @override
  String get thisRoundLabel => '이번 라운드';

  @override
  String thisRoundValue(int max) {
    return '24시간 · 최대 $max개 기도';
  }

  @override
  String get limitLabel => '한도';

  @override
  String get oneActiveRoundValue => '한 번에 하나의 활성 라운드';

  @override
  String get postAgainButton => '다시 게시';

  @override
  String get waitThenSendAgainError => '잠시 기다렸다가 다시 보내기를 탭하세요.';

  @override
  String get recordingStillHereError => '녹음이 아직 여기 있습니다. 같은 녹음을 다시 보낼 수 있습니다.';

  @override
  String get alreadyPrayedTodayError => '오늘 이미 이 요청을 위해 기도했습니다.';

  @override
  String get requestReachedMaxPrayersError =>
      '이 요청은 100개의 기도에 도달했습니다. 계속 들을 수는 있습니다.';

  @override
  String get requestExpiredError => '이 요청은 종료되었습니다.';

  @override
  String get sendPrayerFailedError => '기도를 보낼 수 없습니다. 연결 상태를 확인하고 다시 시도하세요.';

  @override
  String get prayerSentTitle => '기도가 전송되었습니다';

  @override
  String get prayerSentBody => '요청일이 끝날 때까지 당신의 목소리를 들을 수 있으며, 그 후 녹음은 삭제됩니다.';

  @override
  String get requestEndedTitle => '이 요청은 종료되었습니다';

  @override
  String get requestEndedBody => '24시간의 기도일이 끝났습니다. 녹음은 더 이상 이용할 수 없습니다.';

  @override
  String requestSheetKicker(int hours, String author, String place) {
    return '$hours시간 남음 · $author, $place';
  }

  @override
  String get voicePrayersHeader => '음성 기도';

  @override
  String get youPrayedBody => '20초짜리 기도가 전달되었습니다. 그들이 당신의 목소리를 듣게 됩니다.';

  @override
  String get prayForThemTitle => '그들을 위해 기도하기';

  @override
  String get cannotPrayOwnRequestNote =>
      '자신의 요청을 위해 기도할 수 없습니다. 공유하면 다른 사람들이 기도해 줄 거예요.';

  @override
  String get speakShortPrayerLabel => '짧은 기도를 말해주세요';

  @override
  String get prayerPlaybackSampleText => '주님, 오늘 그들과 함께 해주세요. 아멘.';

  @override
  String get sendingEllipsis => '보내는 중…';

  @override
  String sendInCountdown(String clock) {
    return '$clock 후 전송';
  }

  @override
  String get sendMyPrayerButton => '내 기도 보내기';

  @override
  String get requestFullBold => '이 요청은 가득 찼습니다.';

  @override
  String requestFullRest(int max) {
    return ' $max명이 기도하여 녹음이 마감되었습니다. 모든 기도는 계속 들을 수 있습니다.';
  }

  @override
  String get thankYouSentTitle => '감사가 전송되었습니다';

  @override
  String thankYouSentBody(String people, String share, String title) {
    return '$people명이 각각 $share포인트를 받았으며, \"$title\"을 위한 기도가 응답되었다는 메모가 함께 전달되었습니다.';
  }

  @override
  String loveGiftKicker(String title) {
    return '사랑의 선물 · $title';
  }

  @override
  String thankPeopleWhoPrayedTitle(String people) {
    return '기도해 준 $people명에게 감사하기';
  }

  @override
  String get customAmountHint => '직접 입력';

  @override
  String get pointsSuffix => '포인트';

  @override
  String sharePerPersonValue(String amount) {
    return '$amount포인트';
  }

  @override
  String get youGiveLabel => '당신이 주는 금액';

  @override
  String get splitEvenlyLabel => '균등하게 나누면 각각';

  @override
  String get balanceAfterLabel => '전송 후 잔액';

  @override
  String get loveGiftKeepNotePrefix => '기도해 준 모든 사람은';

  @override
  String loveGiftKeepNoteRoundsClause(int rounds) {
    return ', 전체 $rounds개 라운드에서,';
  }

  @override
  String get loveGiftKeepNoteSuffix =>
      ' 같은 몫을 받습니다. 그들의 목소리는 24시간 후 삭제되었지만, 감사를 전하고 이 기도가 응답되었다는 메모를 전할 수 있도록 이름은 보관되었습니다.';

  @override
  String sendAmountPointsButton(String amount) {
    return '$amount포인트 보내기';
  }

  @override
  String get sendPointsButton => '포인트 보내기';

  @override
  String get genericClose => '닫기';

  @override
  String get genericCancel => '취소';

  @override
  String get genericSave => '저장';

  @override
  String get genericLoadMore => '더 보기';

  @override
  String get circlesKicker => '교회, 모임, 친구';

  @override
  String get circlesTitle => '내 서클';

  @override
  String get circlesIntro =>
      '어떤 그룹이든 서클을 만들 수 있습니다: 교회, 성경 공부, 또는 친구들의 모임. 각 서클은 자체적으로 성경을 읽고 함께 기도하며, 내부에는 제한이 없습니다.';

  @override
  String get circlesCreateButton => '만들기';

  @override
  String get circlesFindPublicButton => '공개 서클 찾기';

  @override
  String get circlesCodeButton => '코드';

  @override
  String get circlesLoadFailed => '서클을 불러올 수 없습니다.';

  @override
  String get circlesEmptyNote =>
      '아직 서클에 가입하지 않았습니다. 서클을 만들거나, 공개 서클을 찾거나, 코드로 가입하세요.';

  @override
  String get circlesMemberCountNote =>
      '구성원 수는 표시되지 않으므로 큰 교회와 작은 모임은 동등합니다. 서클은 성경을 완독한 횟수로 비교됩니다.';

  @override
  String get circlesDemoNote =>
      '이 서클들은 데모를 위한 예시 데이터입니다. 여기서는 아무것도 저장되거나 공유되지 않습니다.';

  @override
  String get circleProgressNotTrackedShort => '진행률 추적 안 됨';

  @override
  String get circleProgressNotTrackedNote => '서클의 성경 진행률은 아직 추적되지 않습니다.';

  @override
  String get circleVisibilityPublic => '공개';

  @override
  String get circleVisibilityPrivate => '비공개';

  @override
  String get circleRoleOwnerSuffix => '소유자';

  @override
  String get circleRoleAdminSuffix => '관리자';

  @override
  String get circleCreateFailedError => '서클을 만들 수 없습니다. 연결 상태를 확인하고 다시 시도하세요.';

  @override
  String get circleCreatedTitle => '서클이 생성되었습니다';

  @override
  String circleCreatedPublicBody(String name) {
    return '$name은 공개 서클입니다: 누구나 찾아서 가입할 수 있습니다.';
  }

  @override
  String circleCreatedPrivateBody(String name) {
    return '$name은 비공개 서클입니다: 초대 코드를 공유하여 다른 사람을 가입시키세요.';
  }

  @override
  String get circlesCreateHeaderTitle => '서클 만들기';

  @override
  String get circleNameHint => '서클 이름';

  @override
  String get circleDescriptionHintOptional => '이 서클은 무엇을 위한 것인가요? (선택 사항)';

  @override
  String get circleWhoCanFindLabel => '누가 이 서클을 찾을 수 있나요?';

  @override
  String get circlePublicNote => '누구나 공개 서클을 찾아서 가입할 수 있습니다.';

  @override
  String get circlePrivateNote => '비공개 서클은 초대 코드로만 가입할 수 있습니다.';

  @override
  String get circleLanguageHintOptional => '언어 (선택 사항)';

  @override
  String get circleCountryHintOptional => '국가 (선택 사항)';

  @override
  String get circleCreatingEllipsis => '만드는 중…';

  @override
  String get circleCreateSubmitButton => '서클 만들기';

  @override
  String get circlesFindHeaderTitle => '공개 서클 찾기';

  @override
  String get circleSearchByNameHint => '이름으로 검색';

  @override
  String get circleJoinFailedError => '가입할 수 없습니다. 연결 상태를 확인하고 다시 시도하세요.';

  @override
  String get circleNoPublicCirclesYet => '아직 공개 서클이 없습니다.';

  @override
  String circleNoPublicCirclesMatch(String query) {
    return '\"$query\"와 일치하는 공개 서클이 없습니다.';
  }

  @override
  String get circleJoinedButton => '가입됨';

  @override
  String get circleJoiningEllipsis => '가입 중…';

  @override
  String get circleJoinButton => '가입';

  @override
  String get circleCodeInvalidError => '이 코드는 유효하지 않거나 더 이상 사용할 수 없습니다.';

  @override
  String get circleJoinedTitle => '가입됨';

  @override
  String circleJoinedBody(String name) {
    return '이제 $name의 일원입니다.';
  }

  @override
  String get circleJoinWithCodeTitle => '코드로 가입하기';

  @override
  String get circleJoinCodeInstructions => '서클에 초대 코드를 요청한 다음 아래에 입력하세요.';

  @override
  String get circleInvitationCodeHint => '초대 코드';

  @override
  String get circleJoinCircleButton => '서클 가입하기';

  @override
  String get circleSettingsUpdatedToast => '서클 설정이 업데이트되었습니다.';

  @override
  String get circleSaveFailedError => '저장할 수 없습니다. 연결 상태를 확인하고 다시 시도하세요.';

  @override
  String get circleCreateInviteFailedError => '초대를 만들 수 없습니다. 다시 시도하세요.';

  @override
  String get circleInviteRevokedToast => '초대가 취소되었습니다.';

  @override
  String get circleRevokeInviteFailedError => '초대를 취소할 수 없습니다.';

  @override
  String get circleInviteCodeCopiedToast => '초대 코드가 복사되었습니다.';

  @override
  String get circleCopyCodeFailedError => '코드를 복사할 수 없습니다.';

  @override
  String circleLeftToast(String name) {
    return '$name에서 나갔습니다.';
  }

  @override
  String get circleTransferOwnershipError => '이 서클을 나가기 전에 소유권을 이전하세요.';

  @override
  String get circleLeaveFailedError => '나갈 수 없습니다. 연결 상태를 확인하고 다시 시도하세요.';

  @override
  String get circleUpdatesLoadFailedError => '이 서클의 활동을 불러올 수 없습니다.';

  @override
  String get circleProgressLoadFailedError => '이 서클의 성경 진행률을 불러올 수 없습니다.';

  @override
  String get circlePrayersLoadFailedError => '이 서클의 기도 요청을 불러올 수 없습니다.';

  @override
  String get circleMembersLoadFailedError => '이 서클의 구성원을 불러올 수 없습니다.';

  @override
  String get circleRemoveOwnerError => '서클 소유자는 제거할 수 없습니다.';

  @override
  String get circleRemoveForbiddenError => '이 서클의 구성원을 제거할 권한이 없습니다.';

  @override
  String circleRemoveAlreadyGoneError(String name) {
    return '$name님은 더 이상 이 서클의 구성원이 아닙니다.';
  }

  @override
  String get circleRemoveFailedError =>
      '구성원을 제거할 수 없습니다. 연결 상태를 확인하고 다시 시도하세요.';

  @override
  String get circlePrayerSignInError => '이 기도 요청을 업데이트하려면 다시 로그인하세요.';

  @override
  String get circlePrayerMarkAnswered => '응답된 기도로 표시';

  @override
  String get circlePrayerNotAuthorError => '작성자만 이 기도를 응답된 기도로 표시할 수 있습니다.';

  @override
  String get circlePrayerAccessError => '이 기도 요청에 더 이상 접근할 수 없습니다.';

  @override
  String get circlePrayerPostFailedError =>
      '요청을 게시할 수 없습니다. 연결 상태를 확인하고 다시 시도하세요.';

  @override
  String get circlePrayerPostForbiddenError => '더 이상 이 서클의 구성원이 아닙니다.';

  @override
  String get circleUnavailableError => '이 서클은 보관되어 기도 게시판을 읽기만 할 수 있습니다.';

  @override
  String get circleDetailTitle => '서클';

  @override
  String get circleLoadFailedError => '이 서클을 불러올 수 없습니다.';

  @override
  String get circleSettingsHeader => '서클 설정';

  @override
  String get circleEditSettingsButton => '설정 편집';

  @override
  String get circleLeavingEllipsis => '나가는 중…';

  @override
  String get circleLeaveCircleButton => '서클 나가기';

  @override
  String get circleEditCircleTitle => '서클 편집';

  @override
  String get circleDescriptionHintPlainOptional => '설명 (선택 사항)';

  @override
  String get circleLanguageHintPlain => '언어';

  @override
  String get circleCountryHintPlain => '국가';

  @override
  String get circleSavingEllipsis => '저장 중…';

  @override
  String get circleMembersHeader => '구성원';

  @override
  String circleJoinedOnLabel(String date) {
    return '$date에 가입함';
  }

  @override
  String get circleRoleOwnerBadge => '소유자';

  @override
  String get circleRoleAdminBadge => '관리자';

  @override
  String get circleRoleMemberBadge => '구성원';

  @override
  String get circleInvitationsHeader => '초대';

  @override
  String get circleCopyInviteCodeSemantics => '초대 코드 복사';

  @override
  String get circleRevokeInviteSemantics => '초대 취소';

  @override
  String get circleCreateInviteCodeButton => '초대 코드 만들기';

  @override
  String get circleTabUpdates => '소식';

  @override
  String get circleTabBible => '성경';

  @override
  String get circleTabPrayers => '기도';

  @override
  String get circleTabMembers => '멤버';

  @override
  String get circleInviteButton => '초대';

  @override
  String get circleListenButton => '듣기';

  @override
  String get circleBackToCirclesSemantics => '서클로 돌아가기';

  @override
  String get circleYouAreOwnerSuffix => '내가 소유자';

  @override
  String get circleYouAreAdminSuffix => '내가 관리자';

  @override
  String get circleStatBibleFinished => '성경 완독';

  @override
  String circleStatRoundLabel(int round) {
    return '$round회차';
  }

  @override
  String get circleStatPrayersThisWeek => '이번 주 기도';

  @override
  String get circleReadingTitle => '함께 읽는 성경';

  @override
  String get circleReadingRefresh => '함께 읽는 말씀 새로 고침';

  @override
  String get circleReadingEmpty => '아직 선택한 장이 없습니다.';

  @override
  String get circleReadingChoose => '장 선택';

  @override
  String get circleReadingOpen => '이 장 읽기';

  @override
  String circleReadingCount(int count) {
    return '이 장을 읽은 멤버 $count명';
  }

  @override
  String circleReadingSetBy(String name, String time) {
    return '선택한 사람: $name · $time';
  }

  @override
  String get circleReadingReadOnly => '이 서클이 함께 읽을 말씀을 변경할 수 없습니다.';

  @override
  String get circleReadingInvalid => '올바른 번역본, 성경 책과 장을 선택하세요.';

  @override
  String get circleUpdatesRefresh => '활동 새로 고침';

  @override
  String get circleUpdatesHeader => '최신 소식';

  @override
  String get circleUpdatesDashboardLabel => '대시보드';

  @override
  String get circleUpdatesEmptyNote => '아직 이 서클에 활동이 없습니다.';

  @override
  String circleUpdateAskedLabel(String name, String title) {
    return '$name님이 기도를 요청했습니다: “$title”';
  }

  @override
  String circleUpdatePrayedLabel(String name, String message) {
    return '$name님이 $message를 위해 기도했습니다';
  }

  @override
  String circleUpdateRequestAnsweredLabel(String name, String message) {
    return '$name님이 “$message”을 응답됨으로 표시했습니다';
  }

  @override
  String circleUpdateReadingChangedLabel(String name, String message) {
    return '$name님이 서클의 읽기를 $message(으)로 설정했습니다';
  }

  @override
  String circleBibleOverlineLabel(String language, int round) {
    return '우리 성경 · $language · $round회차';
  }

  @override
  String circleBibleFinishedBadge(int times) {
    return '$times회 완독';
  }

  @override
  String circleBibleVersesCounter(String read, String total) {
    return '$total절 중 $read절';
  }

  @override
  String get circleBibleRoundNote =>
      '이 목소리는 멤버만 들을 수 있습니다. 원하는 책에서 원하는 만큼 읽으세요. 모든 절을 다 읽으면 서클이 다음 회차를 시작합니다.';

  @override
  String get circleBooksHeader => '책';

  @override
  String get circleBooksAllLabel => '전체 66권';

  @override
  String circleBookVersesLabel(String read, String total) {
    return '$total절 중 $read절';
  }

  @override
  String circlePrayersNote(String circleName) {
    return '$circleName 멤버만 볼 수 있습니다. 기도 탭과 같은 벽, 나를 위한 기도, 기록을 사용합니다. 서클 기도 요청에는 일일 제한이 없습니다.';
  }

  @override
  String get circlePrayerTabWall => '벽';

  @override
  String get circlePrayerTabForMe => '나를 위한 기도';

  @override
  String get circlePrayerTabHistory => '기록';

  @override
  String get circlePrayerSearchHint => '요청 검색';

  @override
  String get circlePrayerSortNewest => '최신순';

  @override
  String get circlePrayerSortEndingSoon => '마감 임박순';

  @override
  String get circlePrayerFilterSaved => '저장됨';

  @override
  String get circlePrayerFilterNotPrayedToday => '오늘 기도 안 함';

  @override
  String get circlePrayerAskButton => '기도 요청하기';

  @override
  String get circlePrayerEmptyNote => '아직 기도 요청이 없습니다.';

  @override
  String get circlePrayerForMeEmptyNote => '내 요청에 대한 새 음성 기도가 아직 없습니다.';

  @override
  String get circlePrayerHistoryEmptyNote => '지난 요청이 아직 없습니다.';

  @override
  String get circlePrayerComposeTitle => '기도 요청하기';

  @override
  String get circleAskForPrayerHint => '어떤 마음을 나누고 싶으신가요?';

  @override
  String get circlePrayerPostButton => '게시';

  @override
  String get circlePrayerPostingEllipsis => '게시 중…';

  @override
  String circleMembersVersesReadLabel(int count) {
    return '$count절 읽음';
  }

  @override
  String get circleRemoveMemberButton => '제거';

  @override
  String circleMemberRemovedToast(String name) {
    return '$name님을 제거했습니다.';
  }

  @override
  String get circleInvitePeopleButton => '사람들 초대하기';

  @override
  String get pointsBalancePill => '내 잔액';

  @override
  String pointsPerDollarPill(int count) {
    return '$count 포인트 = \$1';
  }

  @override
  String get pointsStayInsideAppNote => '포인트는 앱 안에서만 사용됩니다';

  @override
  String get pointsAddPointsTitle => '포인트 추가';

  @override
  String get pointsDemoPackNote =>
      '데모 전용: 패키지를 탭하면 결제 없이 포인트가 추가됩니다. 실제 앱에서는 App Store / Google Play 인앱 결제를 사용합니다.';

  @override
  String get pointsActivityTitle => '활동';

  @override
  String pointsPackPurchaseToast(String points) {
    return '+$points 포인트 (데모)';
  }

  @override
  String pointsActivityBoughtTitle(String points) {
    return '$points포인트 구매';
  }

  @override
  String get pointsActivityDemoPurchaseSubtitle => '데모 구매, 결제 없음';

  @override
  String get pointsActivityLoveGiftSentTitle => '사랑의 선물 전송됨';

  @override
  String pointsActivitySplitEvenlySubtitle(int recipients) {
    return '기도해 준 $recipients명에게 균등하게 나눔';
  }

  @override
  String get pointsOfflineBooksHeader => '내 오프라인 책';

  @override
  String pointsOwnedCountSuffix(int count) {
    return '$count권 소유';
  }

  @override
  String get pointsSignInForOfflineNote =>
      '책을 구매하고 오프라인으로 읽으려면 이메일 계정으로 로그인하세요.';

  @override
  String get pointsBuyBookNote => '성경 탭의 책 페이지에서 책을 구매하면 인터넷 없이 읽을 수 있습니다.';

  @override
  String pointsBookDetailLabel(int chapters, String translation) {
    String _temp0 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters장',
      one: '1장',
    );
    return '$_temp0 · $translation';
  }

  @override
  String get pointsBoughtOnceNote =>
      '한 번 구매하면 모든 기기에서 당신의 것입니다. 다시 다운로드하는 것은 항상 무료입니다.';

  @override
  String get adminBackToHomeSemantics => '홈으로 돌아가기';

  @override
  String get adminModeratorsOnlyTitle => '모더레이터 전용';

  @override
  String get adminModeratorsOnlyBody => '신고 대기열은 모더레이터와 관리자를 위한 것입니다.';

  @override
  String get adminReportQueueTitle => '신고 대기열';

  @override
  String get adminTagLabel => '관리자';

  @override
  String get adminStatToReview => '검토 대기';

  @override
  String get adminStatTotalReports => '총 신고 건수';

  @override
  String get adminStatRemovedThisWeek => '이번 주 제거됨';

  @override
  String get adminQueueExplainer =>
      '6명의 청취자가 신고하면 목소리가 이곳으로 옵니다. 모더레이터가 결정하기 전까지는 아무것도 숨겨지지 않습니다: 유지하거나, 제거하고 다음 독자를 위해 구절을 다시 엽니다.';

  @override
  String get adminQueueEmptyNote => '검토할 것이 없습니다. 감사합니다!';

  @override
  String adminReportCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '신고',
      one: '신고',
    );
    return '$_temp0';
  }

  @override
  String adminReadByDetailLabel(String name, String detail) {
    return '$name님이 읽음 · $detail';
  }

  @override
  String get reportStatusReported => '신고됨';

  @override
  String get reportStatusFlagged => '검토 대상으로 표시됨';

  @override
  String get reportStatusKept => '유지됨';

  @override
  String get reportStatusRemoved => '제거됨 · 구절 재개방';

  @override
  String adminReasonCountLabel(String reason, int count) {
    return '$reason ×$count';
  }

  @override
  String get adminPlayReportedRecordingSemantics => '신고된 녹음 재생';

  @override
  String get adminStartReviewButton => '검토 시작';

  @override
  String get adminRemoveReopenButton => '제거, 구절 재개방';

  @override
  String get adminKeepButton => '유지';

  @override
  String adminRemovedToast(String reference) {
    return '$reference이 제거되었습니다. 구절이 다시 열렸습니다.';
  }

  @override
  String adminKeptToast(String reference) {
    return '$reference 유지됨';
  }

  @override
  String adminUnderReviewToast(String reference) {
    return '$reference이 검토 중입니다';
  }

  @override
  String get adminOfflineRetryError => '오프라인 상태입니다. 연결되면 다시 시도하세요.';

  @override
  String get accountKicker => '내 계정';

  @override
  String get accountExampleAccountLabel => '예시 계정';

  @override
  String get accountEditProfileButton => '프로필 편집';

  @override
  String get accountSignOutButton => '로그아웃';

  @override
  String get accountSigningOutEllipsis => '로그아웃 중…';

  @override
  String get editProfileTitle => '프로필 편집';

  @override
  String get editProfileNameHint => '이름';

  @override
  String get editProfileCityHint => '도시';

  @override
  String get editProfileCountryHint => '국가';

  @override
  String get editProfileChurchHint => '교회';

  @override
  String get editProfileNameTooLongError => '이름은 100자 이내로 입력하세요.';

  @override
  String get editProfileCityTooLongError => '도시는 100자 이내로 입력하세요.';

  @override
  String get editProfileCountryTooLongError => '국가는 100자 이내로 입력하세요.';

  @override
  String get editProfileChurchTooLongError => '교회는 150자 이내로 입력하세요.';

  @override
  String get editProfileFillOneFieldError => '최소 한 항목을 입력하세요.';

  @override
  String get editProfileUpdatedToast => '프로필이 업데이트되었습니다.';

  @override
  String get editProfileBadRequestError => '입력한 정보를 확인하고 다시 시도하세요.';

  @override
  String get editProfileUnauthorizedError => '프로필을 업데이트하려면 다시 로그인하세요.';

  @override
  String authNetworkError(String appName) {
    return '$appName에 연결할 수 없습니다. 연결 상태를 확인하세요.';
  }

  @override
  String get genericSomethingWentWrongError => '문제가 발생했습니다. 다시 시도하세요.';

  @override
  String get authCreateAccountTitle => '계정 만들기';

  @override
  String get authWelcomeBackTitle => '다시 오셨군요';

  @override
  String get authNameOptionalHint => '이름 (선택 사항)';

  @override
  String get authEmailHint => '이메일';

  @override
  String get authPasswordWithMinHint => '비밀번호 (최소 8자)';

  @override
  String get authPasswordHint => '비밀번호';

  @override
  String get authNameTooLongError => '이름은 100자 이내로 입력하세요.';

  @override
  String get authEnterEmailError => '이메일을 입력하세요.';

  @override
  String get authInvalidEmailError => '이메일 형식이 올바르지 않습니다.';

  @override
  String get authEnterPasswordError => '비밀번호를 입력하세요.';

  @override
  String get authPasswordTooShortError => '최소 8자를 사용하세요.';

  @override
  String get authBadRequestError => '이메일과 비밀번호를 확인하세요.';

  @override
  String get authUnauthorizedError => '이메일 또는 비밀번호가 잘못되었습니다.';

  @override
  String get authConflictError => '해당 이메일로 이미 계정이 있습니다.';

  @override
  String get authPleaseWaitEllipsis => '잠시 기다려 주세요…';

  @override
  String get authCreateAccountButton => '계정 만들기';

  @override
  String get authSignInButton => '로그인';

  @override
  String get authSignInInsteadButton => '대신 로그인하기';

  @override
  String get authSwitchToSignInLink => '계정이 있으신가요? 로그인';

  @override
  String get authSwitchToCreateLink => '처음이신가요? 계정 만들기';

  @override
  String get accountDiagnosticsButton => '진단';

  @override
  String get recorderYourRecordingLabel => '내 녹음';

  @override
  String get recorderListenBeforeUploadSubtitle => '업로드 전에 들어보세요';

  @override
  String get recorderSimulatedTakeNothingToPlayToast =>
      '시뮬레이션 녹음: 재생할 내용이 없습니다';

  @override
  String get recorderSimulatedPlaybackSubtitle => '시뮬레이션 재생';

  @override
  String recorderIdleNote(String label, int maxSeconds) {
    return '$label · 최대 $maxSeconds초';
  }

  @override
  String get recorderRecordingNote => '녹음 중… 탭하여 정지';

  @override
  String get recorderSimulatedDoneNote =>
      '시뮬레이션 녹음 (아직 마이크 없음). 다시 들어본 다음 업로드하세요.';

  @override
  String get recorderDoneNote => '다시 들어본 다음 업로드하세요.';

  @override
  String get recorderPauseButton => '일시정지';

  @override
  String get recorderResumeButton => '계속';

  @override
  String get recorderListenBackButton => '다시 듣기';

  @override
  String get recorderStopButton => '정지';

  @override
  String get recorderRecordAgainButton => '다시 녹음';

  @override
  String get recorderStopRecordingSemantics => '녹음 정지';

  @override
  String countdownHoursLeftSemantics(int hours) {
    return '$hours시간 남음';
  }

  @override
  String get voiceRowStopPlaybackSemantics => '재생 정지';

  @override
  String get microphoneDeniedError => '녹음하려면 마이크를 허용하세요. 기기 설정에서 변경할 수 있습니다.';

  @override
  String get microphoneStartFailedError => '마이크를 시작할 수 없습니다. 다시 시도하세요.';

  @override
  String get topBarAccountSemantics => '내 계정';

  @override
  String topBarRegionSemanticsWithCode(String country, String code) {
    return '국가 및 언어: $country, $code';
  }

  @override
  String topBarRegionSemanticsNoCode(String country) {
    return '국가 및 언어: $country';
  }

  @override
  String nowPlayingPositionSuffix(int index, int count) {
    return ' · $count개 중 $index번째';
  }

  @override
  String get nowPlayingErrorSubtitle => '재생할 수 없습니다. 녹음을 탭하여 다시 시도하세요.';

  @override
  String get nowPlayingLoadingSubtitle => '녹음 불러오는 중...';

  @override
  String get nowPlayingStopSemantics => '정지';
}
