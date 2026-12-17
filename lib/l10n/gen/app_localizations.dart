import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_tl.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('ja'),
    Locale('ko'),
    Locale('tl'),
  ];

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navBible.
  ///
  /// In en, this message translates to:
  /// **'Bible'**
  String get navBible;

  /// No description provided for @navPrayers.
  ///
  /// In en, this message translates to:
  /// **'Prayers'**
  String get navPrayers;

  /// No description provided for @navCircles.
  ///
  /// In en, this message translates to:
  /// **'Circles'**
  String get navCircles;

  /// No description provided for @navPoints.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get navPoints;

  /// No description provided for @regionSheetKicker.
  ///
  /// In en, this message translates to:
  /// **'Used across the whole app'**
  String get regionSheetKicker;

  /// No description provided for @regionSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Country and language'**
  String get regionSheetTitle;

  /// No description provided for @countryGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Country or region'**
  String get countryGroupLabel;

  /// No description provided for @bibleLanguageGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Bible language'**
  String get bibleLanguageGroupLabel;

  /// No description provided for @bibleSublabel.
  ///
  /// In en, this message translates to:
  /// **'Bible: {translation}'**
  String bibleSublabel(String translation);

  /// No description provided for @interfaceLanguageGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Interface language'**
  String get interfaceLanguageGroupLabel;

  /// No description provided for @regionNote.
  ///
  /// In en, this message translates to:
  /// **'Your country never changes your language. Someone in the Philippines can read in Korean. The language also picks the Bible translation.'**
  String get regionNote;

  /// No description provided for @interfaceLanguageNote.
  ///
  /// In en, this message translates to:
  /// **'This only changes the words the app shows you. It never changes your Bible language or your country.'**
  String get interfaceLanguageNote;

  /// No description provided for @doneButton.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneButton;

  /// No description provided for @countrySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search countries'**
  String get countrySearchHint;

  /// No description provided for @countrySearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No countries match your search.'**
  String get countrySearchEmpty;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Read the Word together'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'One verse, one voice. Prayer you can hear.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create new account'**
  String get welcomeCreateAccount;

  /// No description provided for @welcomeHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get welcomeHaveAccount;

  /// No description provided for @welcomeSignUpWith.
  ///
  /// In en, this message translates to:
  /// **'Sign up with'**
  String get welcomeSignUpWith;

  /// No description provided for @welcomeContinueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get welcomeContinueWithApple;

  /// No description provided for @welcomeContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get welcomeContinueWithGoogle;

  /// No description provided for @welcomeContinueWithFacebook.
  ///
  /// In en, this message translates to:
  /// **'Continue with Facebook'**
  String get welcomeContinueWithFacebook;

  /// No description provided for @welcomeSocialUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Social sign-in is not available yet. Use your email and password.'**
  String get welcomeSocialUnavailable;

  /// No description provided for @giftAmountEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount.'**
  String get giftAmountEmpty;

  /// No description provided for @giftAmountNotWhole.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number of points.'**
  String get giftAmountNotWhole;

  /// No description provided for @giftAmountNotPositive.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero.'**
  String get giftAmountNotPositive;

  /// No description provided for @giftAmountOverBalance.
  ///
  /// In en, this message translates to:
  /// **'That is more than your balance. Choose a smaller amount.'**
  String get giftAmountOverBalance;

  /// No description provided for @youChip.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youChip;

  /// No description provided for @loadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load this screen'**
  String get loadFailedTitle;

  /// No description provided for @loadFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get loadFailedBody;

  /// No description provided for @loadFailedRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get loadFailedRetry;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'BibleNPrayer'**
  String get appName;

  /// No description provided for @homeAdminReportQueue.
  ///
  /// In en, this message translates to:
  /// **'Admin: report queue'**
  String get homeAdminReportQueue;

  /// No description provided for @homeExampleDataNote.
  ///
  /// In en, this message translates to:
  /// **'Prototype with example data. In the real app the admin queue is a separate dashboard. Points and payments are not real.'**
  String get homeExampleDataNote;

  /// No description provided for @homeFeedTabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get homeFeedTabAll;

  /// No description provided for @homeFeedTabForYou.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get homeFeedTabForYou;

  /// No description provided for @homeFeedTabPrayerRequests.
  ///
  /// In en, this message translates to:
  /// **'Prayer requests'**
  String get homeFeedTabPrayerRequests;

  /// No description provided for @homeFeedTabVoices.
  ///
  /// In en, this message translates to:
  /// **'Voices'**
  String get homeFeedTabVoices;

  /// No description provided for @homeFeedCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You’re all caught up'**
  String get homeFeedCaughtUp;

  /// No description provided for @timeAgoNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get timeAgoNow;

  /// No description provided for @timeAgoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String timeAgoMinutes(int count);

  /// No description provided for @timeAgoHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String timeAgoHours(int count);

  /// No description provided for @timeAgoDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String timeAgoDays(int count);

  /// No description provided for @feedPrayerRequestLabel.
  ///
  /// In en, this message translates to:
  /// **'Prayer request'**
  String get feedPrayerRequestLabel;

  /// No description provided for @feedAskedForPrayer.
  ///
  /// In en, this message translates to:
  /// **'{name} asked for prayer'**
  String feedAskedForPrayer(String name);

  /// No description provided for @feedReadAVerse.
  ///
  /// In en, this message translates to:
  /// **'{name} read a verse'**
  String feedReadAVerse(String name);

  /// No description provided for @feedPrayedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of 100 prayed today'**
  String feedPrayedCount(int count);

  /// No description provided for @feedTapToHear.
  ///
  /// In en, this message translates to:
  /// **'Tap ▶ to hear it'**
  String get feedTapToHear;

  /// No description provided for @feedNewVoicesForRequest.
  ///
  /// In en, this message translates to:
  /// **'{count} new voice prayers for “{title}”'**
  String feedNewVoicesForRequest(int count, String title);

  /// No description provided for @feedThankYouHeader.
  ///
  /// In en, this message translates to:
  /// **'A thank-you for you'**
  String get feedThankYouHeader;

  /// No description provided for @feedLoveGiftPoints.
  ///
  /// In en, this message translates to:
  /// **'{points, plural, =1{Love gift +1 point} other{Love gift +{points} points}}'**
  String feedLoveGiftPoints(int points);

  /// No description provided for @feedLevelUpHeader.
  ///
  /// In en, this message translates to:
  /// **'You reached a new level'**
  String get feedLevelUpHeader;

  /// No description provided for @feedOpenCircle.
  ///
  /// In en, this message translates to:
  /// **'Open circle'**
  String get feedOpenCircle;

  /// No description provided for @feedCircleYourCircle.
  ///
  /// In en, this message translates to:
  /// **'{name} your circle'**
  String feedCircleYourCircle(String name);

  /// No description provided for @homeOpenVerseOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Open the verse of the day'**
  String get homeOpenVerseOfTheDay;

  /// No description provided for @homePlayVerseOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Play the verse of the day'**
  String get homePlayVerseOfTheDay;

  /// No description provided for @votdPill.
  ///
  /// In en, this message translates to:
  /// **'Verse of the day'**
  String get votdPill;

  /// No description provided for @votdOpenForVoice.
  ///
  /// In en, this message translates to:
  /// **'Open for a voice'**
  String get votdOpenForVoice;

  /// No description provided for @votdListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get votdListen;

  /// No description provided for @votdReferenceWaiting.
  ///
  /// In en, this message translates to:
  /// **'{reference} · Waiting for a voice'**
  String votdReferenceWaiting(String reference);

  /// No description provided for @votdReferenceReadBy.
  ///
  /// In en, this message translates to:
  /// **'{reference} · Read by {name}'**
  String votdReferenceReadBy(String reference, String name);

  /// No description provided for @journeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Today’s journey'**
  String get journeyTitle;

  /// No description provided for @journeyStepsCount.
  ///
  /// In en, this message translates to:
  /// **'3 steps'**
  String get journeyStepsCount;

  /// No description provided for @journeyVoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Read a verse'**
  String get journeyVoiceTitle;

  /// No description provided for @journeyVoiceAllDone.
  ///
  /// In en, this message translates to:
  /// **'You have voiced a verse in all 66 books.'**
  String get journeyVoiceAllDone;

  /// No description provided for @journeyVoiceStart.
  ///
  /// In en, this message translates to:
  /// **'Start with {book}: pick any open verse.'**
  String journeyVoiceStart(String book);

  /// No description provided for @journeyVoiceProgress.
  ///
  /// In en, this message translates to:
  /// **'{book} is next for you: {voiced} of 66 books voiced.'**
  String journeyVoiceProgress(String book, int voiced);

  /// No description provided for @journeyPrayTitle.
  ///
  /// In en, this message translates to:
  /// **'Pray for someone'**
  String get journeyPrayTitle;

  /// No description provided for @journeyPrayBody.
  ///
  /// In en, this message translates to:
  /// **'Send a 20-second voice prayer to a stranger.'**
  String get journeyPrayBody;

  /// No description provided for @journeyPrayOpenCount.
  ///
  /// In en, this message translates to:
  /// **'{count} open'**
  String journeyPrayOpenCount(int count);

  /// No description provided for @journeyForYouTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayers for you'**
  String get journeyForYouTitle;

  /// No description provided for @journeyNewCount.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String journeyNewCount(int count);

  /// No description provided for @journeyNewVoices.
  ///
  /// In en, this message translates to:
  /// **'{count} new voices across your {myCount} requests.'**
  String journeyNewVoices(int count, int myCount);

  /// No description provided for @journeyListenToRequests.
  ///
  /// In en, this message translates to:
  /// **'Listen to everyone praying for your {count} requests.'**
  String journeyListenToRequests(int count);

  /// No description provided for @levelNumber.
  ///
  /// In en, this message translates to:
  /// **'Level {number}'**
  String levelNumber(int number);

  /// No description provided for @levelName1.
  ///
  /// In en, this message translates to:
  /// **'Listener'**
  String get levelName1;

  /// No description provided for @levelName2.
  ///
  /// In en, this message translates to:
  /// **'Reader'**
  String get levelName2;

  /// No description provided for @levelName3.
  ///
  /// In en, this message translates to:
  /// **'Faithful Reader'**
  String get levelName3;

  /// No description provided for @levelName4.
  ///
  /// In en, this message translates to:
  /// **'Voice of the Word'**
  String get levelName4;

  /// No description provided for @levelName5.
  ///
  /// In en, this message translates to:
  /// **'Psalmist'**
  String get levelName5;

  /// No description provided for @levelBooksVoiced.
  ///
  /// In en, this message translates to:
  /// **'Books you voiced'**
  String get levelBooksVoiced;

  /// No description provided for @levelToNext.
  ///
  /// In en, this message translates to:
  /// **'To next level'**
  String get levelToNext;

  /// No description provided for @levelTopLevel.
  ///
  /// In en, this message translates to:
  /// **'Top level'**
  String get levelTopLevel;

  /// No description provided for @levelBooksCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 book} other{{count} books}}'**
  String levelBooksCount(int count);

  /// No description provided for @levelBooksOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{voiced} of {total}'**
  String levelBooksOfTotal(int voiced, int total);

  /// No description provided for @languageRaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Language race'**
  String get languageRaceTitle;

  /// No description provided for @languageRaceBiblesFinished.
  ///
  /// In en, this message translates to:
  /// **'Bibles finished'**
  String get languageRaceBiblesFinished;

  /// No description provided for @languageRaceRound.
  ///
  /// In en, this message translates to:
  /// **'Round {round} is {percent}% voiced'**
  String languageRaceRound(String round, int percent);

  /// No description provided for @languageRaceNote.
  ///
  /// In en, this message translates to:
  /// **'When every verse has a voice, that Bible is finished and a new round starts from Genesis 1:1.'**
  String get languageRaceNote;

  /// No description provided for @churchRaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Church race'**
  String get churchRaceTitle;

  /// No description provided for @churchRaceThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get churchRaceThisMonth;

  /// No description provided for @bibleScreenKicker.
  ///
  /// In en, this message translates to:
  /// **'One verse, one voice'**
  String get bibleScreenKicker;

  /// No description provided for @bibleScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'The Bible, read by all of us'**
  String get bibleScreenTitle;

  /// No description provided for @bibleBooksLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The {language} books could not load'**
  String bibleBooksLoadFailed(String language);

  /// No description provided for @bibleOldTestament.
  ///
  /// In en, this message translates to:
  /// **'Old Testament'**
  String get bibleOldTestament;

  /// No description provided for @bibleNewTestament.
  ///
  /// In en, this message translates to:
  /// **'New Testament'**
  String get bibleNewTestament;

  /// No description provided for @booksCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 book} other{{count} books}}'**
  String booksCountLabel(int count);

  /// No description provided for @tagRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get tagRead;

  /// No description provided for @tagDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get tagDownloaded;

  /// No description provided for @tagOwned.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get tagOwned;

  /// No description provided for @bibleChaptersReadDetail.
  ///
  /// In en, this message translates to:
  /// **'{read} / {total} {total, plural, =1{chapter} other{chapters}} read'**
  String bibleChaptersReadDetail(int read, int total);

  /// No description provided for @bibleYouVoiced.
  ///
  /// In en, this message translates to:
  /// **'You voiced {ref}'**
  String bibleYouVoiced(String ref);

  /// No description provided for @bibleVerseInBookFallback.
  ///
  /// In en, this message translates to:
  /// **'a verse in {book}'**
  String bibleVerseInBookFallback(String book);

  /// No description provided for @bibleOfflineKicker.
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get bibleOfflineKicker;

  /// No description provided for @bibleOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Your downloaded books'**
  String get bibleOfflineTitle;

  /// No description provided for @bibleOfflineKeepNote.
  ///
  /// In en, this message translates to:
  /// **'These read without internet. Voices, recording and the other books come back when you are connected.'**
  String get bibleOfflineKeepNote;

  /// No description provided for @bibleOfflineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{translation} · {count, plural, =1{1 chapter} other{{count} chapters}}'**
  String bibleOfflineSubtitle(String translation, int count);

  /// No description provided for @bibleTryToConnect.
  ///
  /// In en, this message translates to:
  /// **'Try to connect again'**
  String get bibleTryToConnect;

  /// No description provided for @bibleLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The Bible could not load'**
  String get bibleLoadFailedTitle;

  /// No description provided for @bibleBackToBooks.
  ///
  /// In en, this message translates to:
  /// **'Back to books'**
  String get bibleBackToBooks;

  /// No description provided for @bibleOneVersePerBook.
  ///
  /// In en, this message translates to:
  /// **'One verse per book'**
  String get bibleOneVersePerBook;

  /// No description provided for @bibleEveryBookVoiced.
  ///
  /// In en, this message translates to:
  /// **'You have voiced a verse in every book.'**
  String get bibleEveryBookVoiced;

  /// No description provided for @bibleNextBookIs.
  ///
  /// In en, this message translates to:
  /// **'{name} is your next book.'**
  String bibleNextBookIs(String name);

  /// No description provided for @bibleOneVerseYoursToVoice.
  ///
  /// In en, this message translates to:
  /// **'One verse in {book} is yours to voice'**
  String bibleOneVerseYoursToVoice(String book);

  /// No description provided for @bibleChooseChapter.
  ///
  /// In en, this message translates to:
  /// **'Choose a chapter, then an open verse'**
  String get bibleChooseChapter;

  /// No description provided for @bibleChapterHeroLine.
  ///
  /// In en, this message translates to:
  /// **'{chapters, plural, =1{1 chapter} other{{chapters} chapters}} · {percentRead}% read · {percentVoiced}% voiced'**
  String bibleChapterHeroLine(int chapters, int percentRead, int percentVoiced);

  /// No description provided for @bibleOfflineHeroLine.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 chapter} other{{count} chapters}} · reads offline'**
  String bibleOfflineHeroLine(int count);

  /// No description provided for @bibleOfflineReadingNote.
  ///
  /// In en, this message translates to:
  /// **'You are reading the copy on this device. Voices and recording need a connection.'**
  String get bibleOfflineReadingNote;

  /// No description provided for @bibleChaptersHeader.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get bibleChaptersHeader;

  /// No description provided for @bibleChapterLabelReadVoiced.
  ///
  /// In en, this message translates to:
  /// **'Chapter {n}, read and voiced'**
  String bibleChapterLabelReadVoiced(int n);

  /// No description provided for @bibleChapterLabelRead.
  ///
  /// In en, this message translates to:
  /// **'Chapter {n}, read'**
  String bibleChapterLabelRead(int n);

  /// No description provided for @bibleChapterLabelVoiced.
  ///
  /// In en, this message translates to:
  /// **'Chapter {n}, voiced'**
  String bibleChapterLabelVoiced(int n);

  /// No description provided for @bibleChapterLabelPlain.
  ///
  /// In en, this message translates to:
  /// **'Chapter {n}'**
  String bibleChapterLabelPlain(int n);

  /// No description provided for @bibleBookNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'This book is not available'**
  String get bibleBookNotAvailable;

  /// No description provided for @bibleConnectToRead.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to read this chapter.'**
  String get bibleConnectToRead;

  /// No description provided for @biblePlayChapter.
  ///
  /// In en, this message translates to:
  /// **'Play chapter'**
  String get biblePlayChapter;

  /// No description provided for @bibleDownloadedChapterNote.
  ///
  /// In en, this message translates to:
  /// **'Downloaded: this chapter reads without internet.'**
  String get bibleDownloadedChapterNote;

  /// No description provided for @bibleOfflineVoicesNote.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Voices and recording come back when you are connected.'**
  String get bibleOfflineVoicesNote;

  /// No description provided for @bibleVoiceServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice recordings are temporarily unavailable.'**
  String get bibleVoiceServiceUnavailable;

  /// No description provided for @bibleNoVoiceYet.
  ///
  /// In en, this message translates to:
  /// **'No verse in this chapter has a voice yet'**
  String get bibleNoVoiceYet;

  /// No description provided for @bibleBackToBook.
  ///
  /// In en, this message translates to:
  /// **'Back to {book}'**
  String bibleBackToBook(String book);

  /// No description provided for @bibleChapterOf.
  ///
  /// In en, this message translates to:
  /// **'Chapter {n} of {of}'**
  String bibleChapterOf(int n, int of);

  /// No description provided for @bibleVoicesUnavailableOffline.
  ///
  /// In en, this message translates to:
  /// **'Voices are unavailable offline'**
  String get bibleVoicesUnavailableOffline;

  /// No description provided for @bibleNextInLine.
  ///
  /// In en, this message translates to:
  /// **'Next in line. Tap to voice it.'**
  String get bibleNextInLine;

  /// No description provided for @bibleOpenWaitingForVoice.
  ///
  /// In en, this message translates to:
  /// **'Open, waiting for a voice'**
  String get bibleOpenWaitingForVoice;

  /// No description provided for @bibleUnderReviewSuffix.
  ///
  /// In en, this message translates to:
  /// **' · under review'**
  String get bibleUnderReviewSuffix;

  /// No description provided for @bibleMarkedAsRead.
  ///
  /// In en, this message translates to:
  /// **'Marked as read'**
  String get bibleMarkedAsRead;

  /// No description provided for @bibleMarkAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get bibleMarkAsRead;

  /// No description provided for @bibleTapToUnmark.
  ///
  /// In en, this message translates to:
  /// **'Tap again to unmark it.'**
  String get bibleTapToUnmark;

  /// No description provided for @bibleSavedOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device. It reaches your account when you are back online.'**
  String get bibleSavedOnDevice;

  /// No description provided for @bibleSignInToTrackReading.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your email account to track your reading.'**
  String get bibleSignInToTrackReading;

  /// No description provided for @offlineConnectRetry.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Connect and try again.'**
  String get offlineConnectRetry;

  /// No description provided for @bibleSignInToRecord.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your email account to record a verse.'**
  String get bibleSignInToRecord;

  /// No description provided for @bibleSignInToReport.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your email account to report a voice-over.'**
  String get bibleSignInToReport;

  /// No description provided for @bibleUploadedTitle.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get bibleUploadedTitle;

  /// No description provided for @bibleVoiceOfVerse.
  ///
  /// In en, this message translates to:
  /// **'You are the voice of {ref}.'**
  String bibleVoiceOfVerse(String ref);

  /// No description provided for @bibleOtherBooksLeft.
  ///
  /// In en, this message translates to:
  /// **'You can voice one verse in each of the other {count} books.'**
  String bibleOtherBooksLeft(int count);

  /// No description provided for @bibleReportSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Report sent'**
  String get bibleReportSentTitle;

  /// No description provided for @bibleReportThankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank you. {ref} now has {n, plural, =1{1 report} other{{n} reports}}.'**
  String bibleReportThankYou(String ref, int n);

  /// No description provided for @bibleReportAwaitingReview.
  ///
  /// In en, this message translates to:
  /// **'A moderator will listen and decide; it stays up until then.'**
  String get bibleReportAwaitingReview;

  /// No description provided for @bibleReportThreshold.
  ///
  /// In en, this message translates to:
  /// **'When six listeners report a voice-over, a moderator listens and decides.'**
  String get bibleReportThreshold;

  /// No description provided for @bibleOfflineNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'You are offline.'**
  String get bibleOfflineNoticeTitle;

  /// No description provided for @bibleBookTakenTitle.
  ///
  /// In en, this message translates to:
  /// **'You have already contributed a voice-over for this book.'**
  String get bibleBookTakenTitle;

  /// No description provided for @bibleForSomeoneElse.
  ///
  /// In en, this message translates to:
  /// **'One verse per book, so this one is for someone else.'**
  String get bibleForSomeoneElse;

  /// No description provided for @bibleThisVerseYoursToVoice.
  ///
  /// In en, this message translates to:
  /// **'This verse is yours to voice.'**
  String get bibleThisVerseYoursToVoice;

  /// No description provided for @bibleRecordListenUpload.
  ///
  /// In en, this message translates to:
  /// **'Record it, listen back, then upload. You can voice one verse in each book, and nobody can replace it.'**
  String get bibleRecordListenUpload;

  /// No description provided for @bibleReadVerseAloud.
  ///
  /// In en, this message translates to:
  /// **'Read the verse aloud'**
  String get bibleReadVerseAloud;

  /// No description provided for @bibleUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get bibleUploading;

  /// No description provided for @bibleUploadMyVerse.
  ///
  /// In en, this message translates to:
  /// **'Upload my verse'**
  String get bibleUploadMyVerse;

  /// No description provided for @bibleCouldNotPlayRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not play. Tap to retry.'**
  String get bibleCouldNotPlayRetry;

  /// No description provided for @bibleLoadingRecording.
  ///
  /// In en, this message translates to:
  /// **'Loading recording…'**
  String get bibleLoadingRecording;

  /// No description provided for @biblePlayingNow.
  ///
  /// In en, this message translates to:
  /// **'Playing'**
  String get biblePlayingNow;

  /// No description provided for @bibleUnderReviewTag.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get bibleUnderReviewTag;

  /// No description provided for @bibleActionPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get bibleActionPlay;

  /// No description provided for @bibleActionStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get bibleActionStop;

  /// No description provided for @bibleActionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get bibleActionRetry;

  /// No description provided for @biblePlayVerseLabel.
  ///
  /// In en, this message translates to:
  /// **'{action} {ref} read by {name}'**
  String biblePlayVerseLabel(String action, String ref, String name);

  /// No description provided for @bibleOneVoicePerVerseNote.
  ///
  /// In en, this message translates to:
  /// **'One voice per verse, first come, first served. Every accent and every age is welcome, so there is no voting on voices.'**
  String get bibleOneVoicePerVerseNote;

  /// No description provided for @bibleAwaitingReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Listeners reported this voice-over and a moderator is reviewing it. It stays up until a decision.'**
  String get bibleAwaitingReviewNote;

  /// No description provided for @bibleAlreadyReportedNote.
  ///
  /// In en, this message translates to:
  /// **'You have already reported this voice-over. A moderator will review it.'**
  String get bibleAlreadyReportedNote;

  /// No description provided for @bibleThisIsYourVerse.
  ///
  /// In en, this message translates to:
  /// **'This is your verse'**
  String get bibleThisIsYourVerse;

  /// No description provided for @bibleReportVoiceOver.
  ///
  /// In en, this message translates to:
  /// **'Report Voice-Over'**
  String get bibleReportVoiceOver;

  /// No description provided for @bibleWhatIsWrong.
  ///
  /// In en, this message translates to:
  /// **'What is wrong with this voice-over?'**
  String get bibleWhatIsWrong;

  /// No description provided for @bibleReportNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Tell the moderators what is wrong (optional)'**
  String get bibleReportNoteHint;

  /// No description provided for @bibleReportReasonNote.
  ///
  /// In en, this message translates to:
  /// **'Accents, age and pronunciation are never a reason to report. A moderator listens and decides.'**
  String get bibleReportReasonNote;

  /// No description provided for @bibleSendingReport.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get bibleSendingReport;

  /// No description provided for @bibleSendReport.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get bibleSendReport;

  /// No description provided for @genericBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get genericBack;

  /// No description provided for @reportReasonProfanity.
  ///
  /// In en, this message translates to:
  /// **'Profanity or offensive language'**
  String get reportReasonProfanity;

  /// No description provided for @reportReasonUnclear.
  ///
  /// In en, this message translates to:
  /// **'Unintelligible or unclear recording'**
  String get reportReasonUnclear;

  /// No description provided for @reportReasonWrongVerse.
  ///
  /// In en, this message translates to:
  /// **'Incorrect verse reading'**
  String get reportReasonWrongVerse;

  /// No description provided for @reportReasonInappropriate.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate or abusive content'**
  String get reportReasonInappropriate;

  /// No description provided for @reportReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reportReasonOther;

  /// No description provided for @editionSummary.
  ///
  /// In en, this message translates to:
  /// **'{language} · {translation} · Round {round}'**
  String editionSummary(String language, String translation, String round);

  /// No description provided for @editionPercentVoiced.
  ///
  /// In en, this message translates to:
  /// **'{percent}% voiced'**
  String editionPercentVoiced(int percent);

  /// No description provided for @editionOfVerses.
  ///
  /// In en, this message translates to:
  /// **'of {total} verses'**
  String editionOfVerses(String total);

  /// No description provided for @editionIntro.
  ///
  /// In en, this message translates to:
  /// **'First come, first served: each verse has one voice. You can voice one verse in each of the 66 books, and anyone is welcome: kids, grandparents, every accent. You have voiced {voiced} of 66.'**
  String editionIntro(int voiced);

  /// No description provided for @bibleThisChapterKicker.
  ///
  /// In en, this message translates to:
  /// **'This chapter'**
  String get bibleThisChapterKicker;

  /// No description provided for @bibleEveryVerseVoiced.
  ///
  /// In en, this message translates to:
  /// **'Every verse has a voice'**
  String get bibleEveryVerseVoiced;

  /// No description provided for @bibleNextOpenVerseKicker.
  ///
  /// In en, this message translates to:
  /// **'Next open verse'**
  String get bibleNextOpenVerseKicker;

  /// No description provided for @bibleVoiceVerseLabel.
  ///
  /// In en, this message translates to:
  /// **'Voice {book} {chapter}:{verse}'**
  String bibleVoiceVerseLabel(String book, int chapter, int verse);

  /// No description provided for @textSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get textSizeSmall;

  /// No description provided for @textSizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get textSizeMedium;

  /// No description provided for @textSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get textSizeLarge;

  /// No description provided for @textSizeSemantics.
  ///
  /// In en, this message translates to:
  /// **'{label} text'**
  String textSizeSemantics(String label);

  /// No description provided for @offlineReadOffline.
  ///
  /// In en, this message translates to:
  /// **'Read offline'**
  String get offlineReadOffline;

  /// No description provided for @offlineLibraryLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Your library could not load.'**
  String get offlineLibraryLoadFailed;

  /// No description provided for @offlineSignInToBuy.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your email account to buy books and read them offline.'**
  String get offlineSignInToBuy;

  /// No description provided for @offlineDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading {book} ({translation})… {percent}%'**
  String offlineDownloading(String book, String translation, int percent);

  /// No description provided for @offlineOnDeviceNote.
  ///
  /// In en, this message translates to:
  /// **'{book} ({translation}) is on this device and reads without internet.'**
  String offlineOnDeviceNote(String book, String translation);

  /// No description provided for @offlineRemoveFromDevice.
  ///
  /// In en, this message translates to:
  /// **'Remove from this device'**
  String get offlineRemoveFromDevice;

  /// No description provided for @offlineKeepForeverNote.
  ///
  /// In en, this message translates to:
  /// **'You keep the book: download it again any time, free.'**
  String get offlineKeepForeverNote;

  /// No description provided for @offlineOwnNote.
  ///
  /// In en, this message translates to:
  /// **'You own this book. Download it in any translation, as often as you like, without paying again.'**
  String get offlineOwnNote;

  /// No description provided for @offlineDownloadTranslation.
  ///
  /// In en, this message translates to:
  /// **'Download {translation}'**
  String offlineDownloadTranslation(String translation);

  /// No description provided for @offlineNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'This book is not available for download yet.'**
  String get offlineNotAvailable;

  /// No description provided for @offlineBuyOnceNote.
  ///
  /// In en, this message translates to:
  /// **'Buy {book} once to read it offline in every translation. Downloading again is always free.'**
  String offlineBuyOnceNote(String book);

  /// No description provided for @offlineBuyFor.
  ///
  /// In en, this message translates to:
  /// **'Buy for {price}'**
  String offlineBuyFor(String price);

  /// No description provided for @offlineFinishBuying.
  ///
  /// In en, this message translates to:
  /// **'Finish buying · {price}'**
  String offlineFinishBuying(String price);

  /// No description provided for @offlineSavedToast.
  ///
  /// In en, this message translates to:
  /// **'{book} saved for offline reading'**
  String offlineSavedToast(String book);

  /// No description provided for @offlineDownloadOfflineRetry.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Try the download again when you are connected.'**
  String get offlineDownloadOfflineRetry;

  /// No description provided for @offlineRemovedToast.
  ///
  /// In en, this message translates to:
  /// **'{book} removed from this device. You still own it.'**
  String offlineRemovedToast(String book);

  /// No description provided for @bibleVoicesFromDownloadNote.
  ///
  /// In en, this message translates to:
  /// **'You are offline. These voices play from your download. Recording comes back when you are connected.'**
  String get bibleVoicesFromDownloadNote;

  /// No description provided for @offlineStorageFull.
  ///
  /// In en, this message translates to:
  /// **'There is not enough space on this device. Free some space and try again.'**
  String get offlineStorageFull;

  /// No description provided for @offlineVoicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Voices offline'**
  String get offlineVoicesTitle;

  /// No description provided for @offlineVoicesNote.
  ///
  /// In en, this message translates to:
  /// **'Download the readers\' voices of {book} to listen without internet. They take more space than the text.'**
  String offlineVoicesNote(String book);

  /// No description provided for @offlineVoicesDownload.
  ///
  /// In en, this message translates to:
  /// **'Download voices'**
  String get offlineVoicesDownload;

  /// No description provided for @offlineVoicesPreparing.
  ///
  /// In en, this message translates to:
  /// **'Getting the list of voices…'**
  String get offlineVoicesPreparing;

  /// No description provided for @offlineVoicesDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading voices… {done} of {total}'**
  String offlineVoicesDownloading(int done, int total);

  /// No description provided for @offlineVoicesCancel.
  ///
  /// In en, this message translates to:
  /// **'Stop download'**
  String get offlineVoicesCancel;

  /// No description provided for @offlineVoicesOnDevice.
  ///
  /// In en, this message translates to:
  /// **'The voices of {book} are on this device and play without internet.'**
  String offlineVoicesOnDevice(String book);

  /// No description provided for @offlineVoicesRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove voices only'**
  String get offlineVoicesRemove;

  /// No description provided for @offlineVoicesSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Voices of {book} saved for offline listening'**
  String offlineVoicesSavedToast(String book);

  /// No description provided for @offlineVoicesRemovedToast.
  ///
  /// In en, this message translates to:
  /// **'Voices of {book} removed from this device'**
  String offlineVoicesRemovedToast(String book);

  /// No description provided for @offlineVoicesStoppedToast.
  ///
  /// In en, this message translates to:
  /// **'Download stopped. The voices already saved stay, and the next download picks up from there.'**
  String get offlineVoicesStoppedToast;

  /// No description provided for @offlineVoicesNoneYet.
  ///
  /// In en, this message translates to:
  /// **'No voices are ready to download for this book yet.'**
  String get offlineVoicesNoneYet;

  /// No description provided for @purchaseSandboxSaveNote.
  ///
  /// In en, this message translates to:
  /// **'Save {book} ({translation}) on this device using the local sandbox.'**
  String purchaseSandboxSaveNote(String book, String translation);

  /// No description provided for @purchaseSavingBook.
  ///
  /// In en, this message translates to:
  /// **'Saving book…'**
  String get purchaseSavingBook;

  /// No description provided for @purchaseTestDownload.
  ///
  /// In en, this message translates to:
  /// **'Test download (no charge)'**
  String get purchaseTestDownload;

  /// No description provided for @purchasePriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get purchasePriceLabel;

  /// No description provided for @purchaseTranslationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Translations'**
  String get purchaseTranslationsLabel;

  /// No description provided for @purchaseTranslationsValue.
  ///
  /// In en, this message translates to:
  /// **'All, now and later'**
  String get purchaseTranslationsValue;

  /// No description provided for @purchaseDownloadsLabel.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get purchaseDownloadsLabel;

  /// No description provided for @purchaseDownloadsValue.
  ///
  /// In en, this message translates to:
  /// **'Free, any time'**
  String get purchaseDownloadsValue;

  /// No description provided for @purchasePayOnceNote.
  ///
  /// In en, this message translates to:
  /// **'You pay once. Reinstalling the app or signing in on another phone keeps the book yours.'**
  String get purchasePayOnceNote;

  /// No description provided for @purchaseStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting…'**
  String get purchaseStarting;

  /// No description provided for @purchaseContinueToPayment.
  ///
  /// In en, this message translates to:
  /// **'Continue to payment'**
  String get purchaseContinueToPayment;

  /// No description provided for @purchaseSandboxNote.
  ///
  /// In en, this message translates to:
  /// **'Test payment (sandbox): no money moves. Real payments will use the App Store or Google Play.'**
  String get purchaseSandboxNote;

  /// No description provided for @purchasePayFor.
  ///
  /// In en, this message translates to:
  /// **'Pay {price} for {book}?'**
  String purchasePayFor(String price, String book);

  /// No description provided for @purchasePay.
  ///
  /// In en, this message translates to:
  /// **'Pay {price}'**
  String purchasePay(String price);

  /// No description provided for @purchaseCardDeclined.
  ///
  /// In en, this message translates to:
  /// **'Card declined'**
  String get purchaseCardDeclined;

  /// No description provided for @purchaseCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get purchaseCancel;

  /// No description provided for @purchaseConfirming.
  ///
  /// In en, this message translates to:
  /// **'Confirming the payment with the provider…'**
  String get purchaseConfirming;

  /// No description provided for @purchaseAlreadyOwnTitle.
  ///
  /// In en, this message translates to:
  /// **'You already own it'**
  String get purchaseAlreadyOwnTitle;

  /// No description provided for @purchaseDownloadFromBookPage.
  ///
  /// In en, this message translates to:
  /// **'Download it from the book page.'**
  String get purchaseDownloadFromBookPage;

  /// No description provided for @purchaseCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'{book} is yours'**
  String purchaseCompleteTitle(String book);

  /// No description provided for @purchaseCompleteBody.
  ///
  /// In en, this message translates to:
  /// **'Paid {price}. Download it now to read without internet; downloading again is always free.'**
  String purchaseCompleteBody(String price);

  /// No description provided for @purchasePendingNote.
  ///
  /// In en, this message translates to:
  /// **'The payment is still being processed. Your book appears here as soon as the provider confirms it.'**
  String get purchasePendingNote;

  /// No description provided for @purchaseCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get purchaseCheckAgain;

  /// No description provided for @purchaseDeclinedNote.
  ///
  /// In en, this message translates to:
  /// **'The payment was declined, so nothing was charged and the book is not yours yet.'**
  String get purchaseDeclinedNote;

  /// No description provided for @purchaseCancelledNote.
  ///
  /// In en, this message translates to:
  /// **'You cancelled the payment. Nothing was charged.'**
  String get purchaseCancelledNote;

  /// No description provided for @purchaseRefundNote.
  ///
  /// In en, this message translates to:
  /// **'This payment will be refunded: you already own this book.'**
  String get purchaseRefundNote;

  /// No description provided for @purchasePaymentsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Payments are not available on this device yet.'**
  String get purchasePaymentsUnavailable;

  /// No description provided for @purchaseSignInToBuy.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your email account to buy books.'**
  String get purchaseSignInToBuy;

  /// No description provided for @purchaseCouldNotSave.
  ///
  /// In en, this message translates to:
  /// **'Could not save this book. Try again.'**
  String get purchaseCouldNotSave;

  /// No description provided for @loadingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loadingEllipsis;

  /// No description provided for @genericOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get genericOpen;

  /// No description provided for @genericOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get genericOk;

  /// No description provided for @genericClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get genericClear;

  /// No description provided for @prayerWallKicker.
  ///
  /// In en, this message translates to:
  /// **'Prayer Wall'**
  String get prayerWallKicker;

  /// No description provided for @askForPrayerKicker.
  ///
  /// In en, this message translates to:
  /// **'Ask for prayer'**
  String get askForPrayerKicker;

  /// No description provided for @wallOpenRequestsKicker.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 open request} other{{count} open requests}}'**
  String wallOpenRequestsKicker(int count);

  /// No description provided for @wallNeedsVoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Someone needs your voice'**
  String get wallNeedsVoiceTitle;

  /// No description provided for @mineOpenRequestsKicker.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} open requests'**
  String mineOpenRequestsKicker(int count, int max);

  /// No description provided for @minePrayerRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your prayer requests'**
  String get minePrayerRequestsTitle;

  /// No description provided for @historyPastRequestsKicker.
  ///
  /// In en, this message translates to:
  /// **'Your past requests'**
  String get historyPastRequestsKicker;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer history'**
  String get historyTitle;

  /// No description provided for @wallLoadMoreRequests.
  ///
  /// In en, this message translates to:
  /// **'Load more requests'**
  String get wallLoadMoreRequests;

  /// No description provided for @askForPrayerButton.
  ///
  /// In en, this message translates to:
  /// **'Ask for prayer'**
  String get askForPrayerButton;

  /// No description provided for @prayerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search requests'**
  String get prayerSearchHint;

  /// No description provided for @wallSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get wallSortNewest;

  /// No description provided for @wallSortEndingSoon.
  ///
  /// In en, this message translates to:
  /// **'Ending soon'**
  String get wallSortEndingSoon;

  /// No description provided for @wallFilterSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get wallFilterSaved;

  /// No description provided for @wallFilterNotPrayedToday.
  ///
  /// In en, this message translates to:
  /// **'Not prayed today'**
  String get wallFilterNotPrayedToday;

  /// No description provided for @filtersButtonActive.
  ///
  /// In en, this message translates to:
  /// **'Filters {count}'**
  String filtersButtonActive(int count);

  /// No description provided for @filtersButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersButtonLabel;

  /// No description provided for @filtersTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersTitle;

  /// No description provided for @genericCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get genericCategory;

  /// No description provided for @categoryAllOption.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoryAllOption;

  /// No description provided for @filterPrayerCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Prayer count'**
  String get filterPrayerCountLabel;

  /// No description provided for @filterLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get filterLanguageLabel;

  /// No description provided for @languageNameEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageNameEnglish;

  /// No description provided for @filterShowRequests.
  ///
  /// In en, this message translates to:
  /// **'Show requests'**
  String get filterShowRequests;

  /// No description provided for @wallEmptyFilteredTitle.
  ///
  /// In en, this message translates to:
  /// **'No requests match these filters'**
  String get wallEmptyFilteredTitle;

  /// No description provided for @wallEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No open prayer requests yet'**
  String get wallEmptyTitle;

  /// No description provided for @wallEmptyFilteredBody.
  ///
  /// In en, this message translates to:
  /// **'Try another search or clear a filter.'**
  String get wallEmptyFilteredBody;

  /// No description provided for @wallEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap Ask for prayer to share a request.'**
  String get wallEmptyBody;

  /// No description provided for @prayerTabWall.
  ///
  /// In en, this message translates to:
  /// **'Wall'**
  String get prayerTabWall;

  /// No description provided for @prayerTabForMe.
  ///
  /// In en, this message translates to:
  /// **'For me'**
  String get prayerTabForMe;

  /// No description provided for @prayerTabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get prayerTabHistory;

  /// No description provided for @prayerCategoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get prayerCategoryHealth;

  /// No description provided for @prayerCategoryFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get prayerCategoryFamily;

  /// No description provided for @prayerCategoryWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get prayerCategoryWork;

  /// No description provided for @prayerCategoryExams.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get prayerCategoryExams;

  /// No description provided for @prayerCategoryFaith.
  ///
  /// In en, this message translates to:
  /// **'Faith'**
  String get prayerCategoryFaith;

  /// No description provided for @prayerCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get prayerCategoryOther;

  /// No description provided for @prayerCategoryDefault.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get prayerCategoryDefault;

  /// No description provided for @requestRemoveFromSaved.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get requestRemoveFromSaved;

  /// No description provided for @requestSaveRequest.
  ///
  /// In en, this message translates to:
  /// **'Save request'**
  String get requestSaveRequest;

  /// No description provided for @requestSavedUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update saved requests. Try again.'**
  String get requestSavedUpdateFailed;

  /// No description provided for @requestDayPill.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String requestDayPill(int day);

  /// No description provided for @requestWhoPrayedToday.
  ///
  /// In en, this message translates to:
  /// **'Who prayed today'**
  String get requestWhoPrayedToday;

  /// No description provided for @requestNoOnePrayedYet.
  ///
  /// In en, this message translates to:
  /// **'No one has prayed yet. Be the first voice.'**
  String get requestNoOnePrayedYet;

  /// No description provided for @morePrayersLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{+ 1 more prayer} other{+ {count} more prayers}}'**
  String morePrayersLinkLabel(int count);

  /// No description provided for @requestFullListen.
  ///
  /// In en, this message translates to:
  /// **'Full · listen'**
  String get requestFullListen;

  /// No description provided for @requestPrayButton.
  ///
  /// In en, this message translates to:
  /// **'Pray'**
  String get requestPrayButton;

  /// No description provided for @requestYouPrayedTag.
  ///
  /// In en, this message translates to:
  /// **'You prayed'**
  String get requestYouPrayedTag;

  /// No description provided for @requestVoiceDuration.
  ///
  /// In en, this message translates to:
  /// **'Voice · {duration}'**
  String requestVoiceDuration(String duration);

  /// No description provided for @requestPlayYourRequest.
  ///
  /// In en, this message translates to:
  /// **'Play your request'**
  String get requestPlayYourRequest;

  /// No description provided for @requestPlayTheirRequest.
  ///
  /// In en, this message translates to:
  /// **'Play their request'**
  String get requestPlayTheirRequest;

  /// No description provided for @requestRetryYourRequestRecording.
  ///
  /// In en, this message translates to:
  /// **'Retry your request recording'**
  String get requestRetryYourRequestRecording;

  /// No description provided for @requestRetryTheirRequestRecording.
  ///
  /// In en, this message translates to:
  /// **'Retry their request recording'**
  String get requestRetryTheirRequestRecording;

  /// No description provided for @requestStopYourRequest.
  ///
  /// In en, this message translates to:
  /// **'Stop your request'**
  String get requestStopYourRequest;

  /// No description provided for @requestStopTheirRequest.
  ///
  /// In en, this message translates to:
  /// **'Stop their request'**
  String get requestStopTheirRequest;

  /// No description provided for @writtenRequestLabel.
  ///
  /// In en, this message translates to:
  /// **'Written request'**
  String get writtenRequestLabel;

  /// No description provided for @yourRequestLabel.
  ///
  /// In en, this message translates to:
  /// **'Your request'**
  String get yourRequestLabel;

  /// No description provided for @theirRequestLabel.
  ///
  /// In en, this message translates to:
  /// **'Their request'**
  String get theirRequestLabel;

  /// No description provided for @requestRecordingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Request recording unavailable or expired'**
  String get requestRecordingUnavailable;

  /// No description provided for @voicesLoadAllFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load every prayer. Check your connection and retry.'**
  String get voicesLoadAllFailed;

  /// No description provided for @voicesNoneForRequest.
  ///
  /// In en, this message translates to:
  /// **'No prayer recordings are available for this request.'**
  String get voicesNoneForRequest;

  /// No description provided for @playPrayerFromName.
  ///
  /// In en, this message translates to:
  /// **'Play prayer from {name}'**
  String playPrayerFromName(String name);

  /// No description provided for @retryPrayerFromName.
  ///
  /// In en, this message translates to:
  /// **'Retry prayer from {name}'**
  String retryPrayerFromName(String name);

  /// No description provided for @stopPrayerFromName.
  ///
  /// In en, this message translates to:
  /// **'Stop prayer from {name}'**
  String stopPrayerFromName(String name);

  /// No description provided for @prayerRecordingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Prayer recording unavailable or expired'**
  String get prayerRecordingUnavailable;

  /// No description provided for @locationNotShared.
  ///
  /// In en, this message translates to:
  /// **'Location not shared'**
  String get locationNotShared;

  /// No description provided for @requestLocationDuration.
  ///
  /// In en, this message translates to:
  /// **'{location} · {duration}'**
  String requestLocationDuration(String location, String duration);

  /// No description provided for @myRequestsAcrossKicker.
  ///
  /// In en, this message translates to:
  /// **'Across your requests'**
  String get myRequestsAcrossKicker;

  /// No description provided for @myRequestsPlayNewTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Play 1 new prayer} other{Play {count} new prayers}}'**
  String myRequestsPlayNewTitle(int count);

  /// No description provided for @myRequestsLimitNote.
  ///
  /// In en, this message translates to:
  /// **'You can have up to {max} requests open at once'**
  String myRequestsLimitNote(int max);

  /// No description provided for @myRequestsAtLimitSuffix.
  ///
  /// In en, this message translates to:
  /// **'. You are at the limit, so a new request can be posted when one ends'**
  String get myRequestsAtLimitSuffix;

  /// No description provided for @myRequestsHistoryDeletedNote.
  ///
  /// In en, this message translates to:
  /// **'When a request’s 24 hours end, its voices are deleted and it moves to History with the names of everyone who prayed.'**
  String get myRequestsHistoryDeletedNote;

  /// No description provided for @myRequestsHistoryRetainedNote.
  ///
  /// In en, this message translates to:
  /// **'When a request’s 24 hours end, its recordings are deleted and its status and prayer names are retained.'**
  String get myRequestsHistoryRetainedNote;

  /// No description provided for @myRequestOpenSemantics.
  ///
  /// In en, this message translates to:
  /// **'Open {title}'**
  String myRequestOpenSemantics(String title);

  /// No description provided for @requestKindText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get requestKindText;

  /// No description provided for @requestKindVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get requestKindVoice;

  /// No description provided for @requestAnonymousLabel.
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get requestAnonymousLabel;

  /// No description provided for @requestYourNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get requestYourNameLabel;

  /// No description provided for @myRequestsPrayedCountChip.
  ///
  /// In en, this message translates to:
  /// **'{count} / {max} prayed'**
  String myRequestsPrayedCountChip(int count, int max);

  /// No description provided for @myRequestsNewBadge.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String myRequestsNewBadge(int count);

  /// No description provided for @myRequestsPlayNew.
  ///
  /// In en, this message translates to:
  /// **'Play new'**
  String get myRequestsPlayNew;

  /// No description provided for @myRequestsPlayAll.
  ///
  /// In en, this message translates to:
  /// **'Play all'**
  String get myRequestsPlayAll;

  /// No description provided for @myRequestCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get myRequestCancelButton;

  /// No description provided for @myRequestCancellingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Cancelling…'**
  String get myRequestCancellingEllipsis;

  /// No description provided for @myRequestCancelConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel request?'**
  String get myRequestCancelConfirmTitle;

  /// No description provided for @myRequestCancelConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This removes it from your active prayer requests. It cannot be reopened; you can post a new request afterward.'**
  String get myRequestCancelConfirmBody;

  /// No description provided for @myRequestCancelledToast.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled.'**
  String get myRequestCancelledToast;

  /// No description provided for @myRequestBackSemantics.
  ///
  /// In en, this message translates to:
  /// **'Back to your requests'**
  String get myRequestBackSemantics;

  /// No description provided for @hoursLeftChip.
  ///
  /// In en, this message translates to:
  /// **'{hours}h left'**
  String hoursLeftChip(int hours);

  /// No description provided for @postedAnonymously.
  ///
  /// In en, this message translates to:
  /// **'Posted anonymously'**
  String get postedAnonymously;

  /// No description provided for @postedWithName.
  ///
  /// In en, this message translates to:
  /// **'Posted with your name'**
  String get postedWithName;

  /// No description provided for @godAnsweredLabel.
  ///
  /// In en, this message translates to:
  /// **'God answered'**
  String get godAnsweredLabel;

  /// No description provided for @prayersCountChip.
  ///
  /// In en, this message translates to:
  /// **'{count} / {max} prayers'**
  String prayersCountChip(int count, int max);

  /// No description provided for @peoplePrayedForYou.
  ///
  /// In en, this message translates to:
  /// **'people prayed for you'**
  String get peoplePrayedForYou;

  /// No description provided for @yourWrittenRequestLabel.
  ///
  /// In en, this message translates to:
  /// **'Your written request'**
  String get yourWrittenRequestLabel;

  /// No description provided for @giftSentLabel.
  ///
  /// In en, this message translates to:
  /// **'Gift sent'**
  String get giftSentLabel;

  /// No description provided for @loveGiftLabel.
  ///
  /// In en, this message translates to:
  /// **'Love gift'**
  String get loveGiftLabel;

  /// No description provided for @markingLabel.
  ///
  /// In en, this message translates to:
  /// **'Marking'**
  String get markingLabel;

  /// No description provided for @historyDeletedKeepNote.
  ///
  /// In en, this message translates to:
  /// **'The voices are kept for {hours} more hours, then deleted to save storage. Your request text and the names of everyone who prayed stay in History, so you can pray again or thank them later.'**
  String historyDeletedKeepNote(int hours);

  /// No description provided for @historyRetainedKeepNote.
  ///
  /// In en, this message translates to:
  /// **'The voices are kept for {hours} more hours, then deleted. The request status and names of people who prayed are retained.'**
  String historyRetainedKeepNote(int hours);

  /// No description provided for @noPrayersYetFinePrint.
  ///
  /// In en, this message translates to:
  /// **'No prayers yet. Your request is on the wall now.'**
  String get noPrayersYetFinePrint;

  /// No description provided for @voiceNewBadge.
  ///
  /// In en, this message translates to:
  /// **'new'**
  String get voiceNewBadge;

  /// No description provided for @myRequestMarkedAnsweredToast.
  ///
  /// In en, this message translates to:
  /// **'Request marked answered. Your replies are in History.'**
  String get myRequestMarkedAnsweredToast;

  /// No description provided for @requestUpdateFailedToast.
  ///
  /// In en, this message translates to:
  /// **'Could not update this request. Try again.'**
  String get requestUpdateFailedToast;

  /// No description provided for @historyApiUnavailableNote.
  ///
  /// In en, this message translates to:
  /// **'The Prayer API currently provides active requests only. Previous requests and expired rounds are not available here yet.'**
  String get historyApiUnavailableNote;

  /// No description provided for @historyUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'History is not available yet'**
  String get historyUnavailableTitle;

  /// No description provided for @historyUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Your previous requests and their prayer rounds will appear here when the API supports History.'**
  String get historyUnavailableBody;

  /// No description provided for @historyActiveKeepNote.
  ///
  /// In en, this message translates to:
  /// **'Voice prayers are deleted after 24 hours. What stays here is the text, its status, and the names of everyone who prayed, across every round.'**
  String get historyActiveKeepNote;

  /// No description provided for @historyLoadMoreButton.
  ///
  /// In en, this message translates to:
  /// **'Load more history'**
  String get historyLoadMoreButton;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No past requests yet'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Requests you create will appear here after their first round ends.'**
  String get historyEmptyBody;

  /// No description provided for @historyMarkedAnsweredToast.
  ///
  /// In en, this message translates to:
  /// **'Praise God! You can now send a love gift.'**
  String get historyMarkedAnsweredToast;

  /// No description provided for @historyRoundEndedStatus.
  ///
  /// In en, this message translates to:
  /// **'Round ended'**
  String get historyRoundEndedStatus;

  /// No description provided for @historyStillPrayingStatus.
  ///
  /// In en, this message translates to:
  /// **'Still praying'**
  String get historyStillPrayingStatus;

  /// No description provided for @voiceRequestLabel.
  ///
  /// In en, this message translates to:
  /// **'Voice request'**
  String get voiceRequestLabel;

  /// No description provided for @historyPeoplePrayedSuffix.
  ///
  /// In en, this message translates to:
  /// **' people prayed'**
  String get historyPeoplePrayedSuffix;

  /// No description provided for @historyRoundLabel.
  ///
  /// In en, this message translates to:
  /// **'Round {round}'**
  String historyRoundLabel(int round);

  /// No description provided for @historySinceLabel.
  ///
  /// In en, this message translates to:
  /// **'Since {since}'**
  String historySinceLabel(String since);

  /// No description provided for @historyOnWallNow.
  ///
  /// In en, this message translates to:
  /// **'On the wall now'**
  String get historyOnWallNow;

  /// No description provided for @historyLastPosted.
  ///
  /// In en, this message translates to:
  /// **'Last posted {date}'**
  String historyLastPosted(String date);

  /// No description provided for @prayAgainButton.
  ///
  /// In en, this message translates to:
  /// **'Pray again'**
  String get prayAgainButton;

  /// No description provided for @historyPostedTodayButton.
  ///
  /// In en, this message translates to:
  /// **'Posted today'**
  String get historyPostedTodayButton;

  /// No description provided for @historyRoundOpenStatus.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get historyRoundOpenStatus;

  /// No description provided for @historyRoundExpiredStatus.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get historyRoundExpiredStatus;

  /// No description provided for @historyRoundCancelledStatus.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get historyRoundCancelledStatus;

  /// No description provided for @historyRequestCancelledStatus.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get historyRequestCancelledStatus;

  /// No description provided for @historyRoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{status} · {count} prayers'**
  String historyRoundSubtitle(String status, int count);

  /// No description provided for @noRecordingsForRound.
  ///
  /// In en, this message translates to:
  /// **'No prayer recordings are available for this round.'**
  String get noRecordingsForRound;

  /// No description provided for @recordingExpiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Recording expired'**
  String get recordingExpiredLabel;

  /// No description provided for @recordingUnavailableLabel.
  ///
  /// In en, this message translates to:
  /// **'Recording unavailable'**
  String get recordingUnavailableLabel;

  /// No description provided for @historyPrayerLocationStatus.
  ///
  /// In en, this message translates to:
  /// **'{location} · {status}'**
  String historyPrayerLocationStatus(String location, String status);

  /// No description provided for @whatCanWePrayForTitle.
  ///
  /// In en, this message translates to:
  /// **'What can we pray for?'**
  String get whatCanWePrayForTitle;

  /// No description provided for @titleFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Short title, e.g. Healing for my mother'**
  String get titleFieldHint;

  /// No description provided for @howToShareLabel.
  ///
  /// In en, this message translates to:
  /// **'How do you want to share it?'**
  String get howToShareLabel;

  /// No description provided for @tellUsInYourVoiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Tell us in your own voice'**
  String get tellUsInYourVoiceLabel;

  /// No description provided for @writeRequestBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Write what you would like people to pray for. Strangers will answer with their voice.'**
  String get writeRequestBodyHint;

  /// No description provided for @writeRequestLabel.
  ///
  /// In en, this message translates to:
  /// **'Write your request'**
  String get writeRequestLabel;

  /// No description provided for @addVoiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Add your voice'**
  String get addVoiceLabel;

  /// No description provided for @writeOrVoiceRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Write a request or record your voice.'**
  String get writeOrVoiceRequiredError;

  /// No description provided for @charCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} / {max}'**
  String charCountLabel(int count, int max);

  /// No description provided for @postAnonymouslyLabel.
  ///
  /// In en, this message translates to:
  /// **'Post anonymously'**
  String get postAnonymouslyLabel;

  /// No description provided for @onlyCityShownSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Only your city is shown'**
  String get onlyCityShownSubtitle;

  /// No description provided for @newRequestRetentionNote.
  ///
  /// In en, this message translates to:
  /// **'Your request stays open for 24 hours and takes up to 100 voice prayers. When the day ends, both request and prayer recordings are deleted; request details and prayer names are retained.'**
  String get newRequestRetentionNote;

  /// No description provided for @openRequestLimitError.
  ///
  /// In en, this message translates to:
  /// **'You already have three requests open.'**
  String get openRequestLimitError;

  /// No description provided for @postRequestFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not post your request. Check your connection and try again.'**
  String get postRequestFailedError;

  /// No description provided for @postingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Posting…'**
  String get postingEllipsis;

  /// No description provided for @postRequestButton.
  ///
  /// In en, this message translates to:
  /// **'Post request'**
  String get postRequestButton;

  /// No description provided for @requestPostedTitle.
  ///
  /// In en, this message translates to:
  /// **'Request posted'**
  String get requestPostedTitle;

  /// No description provided for @requestPostedBody.
  ///
  /// In en, this message translates to:
  /// **'People can pray for you for the next 24 hours. Today’s prayer recordings appear under “For me”.'**
  String get requestPostedBody;

  /// No description provided for @requestLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'You have {max} open requests'**
  String requestLimitTitle(int max);

  /// No description provided for @requestLimitBody.
  ///
  /// In en, this message translates to:
  /// **'To keep the wall fair, each person can have up to {max} requests open at once. A new one can be posted as soon as one of yours ends.'**
  String requestLimitBody(int max);

  /// No description provided for @prayAgainPostFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not post this round. Check your connection and try again.'**
  String get prayAgainPostFailedError;

  /// No description provided for @prayAgainPostedTitle.
  ///
  /// In en, this message translates to:
  /// **'Round {round} is on the wall'**
  String prayAgainPostedTitle(int round);

  /// No description provided for @prayAgainPostedBody.
  ///
  /// In en, this message translates to:
  /// **'“{title}” is open for another 24 hours. The {count} people who prayed before stay on your list.'**
  String prayAgainPostedBody(String title, String count);

  /// No description provided for @prayAgainKicker.
  ///
  /// In en, this message translates to:
  /// **'Pray again · round {round}'**
  String prayAgainKicker(int round);

  /// No description provided for @prayAgainPostItTitle.
  ///
  /// In en, this message translates to:
  /// **'Post it for another 24 hours'**
  String get prayAgainPostItTitle;

  /// No description provided for @prayAgainVoiceExpiredNote.
  ///
  /// In en, this message translates to:
  /// **'Your recording has expired. This round shares your request title as text.'**
  String get prayAgainVoiceExpiredNote;

  /// No description provided for @prayAgainTextSharedNote.
  ///
  /// In en, this message translates to:
  /// **'Your original request will be shared again. Previous rounds and the people who prayed stay in History.'**
  String get prayAgainTextSharedNote;

  /// No description provided for @prayedSoFarLabel.
  ///
  /// In en, this message translates to:
  /// **'Prayed so far'**
  String get prayedSoFarLabel;

  /// No description provided for @peopleCountValue.
  ///
  /// In en, this message translates to:
  /// **'{count} people'**
  String peopleCountValue(String count);

  /// No description provided for @thisRoundLabel.
  ///
  /// In en, this message translates to:
  /// **'This round'**
  String get thisRoundLabel;

  /// No description provided for @thisRoundValue.
  ///
  /// In en, this message translates to:
  /// **'24 hours · up to {max} prayers'**
  String thisRoundValue(int max);

  /// No description provided for @limitLabel.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get limitLabel;

  /// No description provided for @oneActiveRoundValue.
  ///
  /// In en, this message translates to:
  /// **'One active round at a time'**
  String get oneActiveRoundValue;

  /// No description provided for @postAgainButton.
  ///
  /// In en, this message translates to:
  /// **'Post again'**
  String get postAgainButton;

  /// No description provided for @waitThenSendAgainError.
  ///
  /// In en, this message translates to:
  /// **'Please wait a moment, then tap Send again.'**
  String get waitThenSendAgainError;

  /// No description provided for @recordingStillHereError.
  ///
  /// In en, this message translates to:
  /// **'Your recording is still here. You can send the same take again.'**
  String get recordingStillHereError;

  /// No description provided for @alreadyPrayedTodayError.
  ///
  /// In en, this message translates to:
  /// **'You have already prayed for this request today.'**
  String get alreadyPrayedTodayError;

  /// No description provided for @requestReachedMaxPrayersError.
  ///
  /// In en, this message translates to:
  /// **'This request reached 100 prayers. You can still listen.'**
  String get requestReachedMaxPrayersError;

  /// No description provided for @requestExpiredError.
  ///
  /// In en, this message translates to:
  /// **'This request has ended.'**
  String get requestExpiredError;

  /// No description provided for @sendPrayerFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not send your prayer. Check your connection and try again.'**
  String get sendPrayerFailedError;

  /// No description provided for @prayerSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer sent'**
  String get prayerSentTitle;

  /// No description provided for @prayerSentBody.
  ///
  /// In en, this message translates to:
  /// **'Your voice is available to them until this request day ends, then the recording is deleted.'**
  String get prayerSentBody;

  /// No description provided for @requestEndedTitle.
  ///
  /// In en, this message translates to:
  /// **'This request has ended'**
  String get requestEndedTitle;

  /// No description provided for @requestEndedBody.
  ///
  /// In en, this message translates to:
  /// **'The 24-hour prayer day is over. Its recordings are no longer available.'**
  String get requestEndedBody;

  /// No description provided for @requestSheetKicker.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours left · {author}, {place}'**
  String requestSheetKicker(int hours, String author, String place);

  /// No description provided for @voicePrayersHeader.
  ///
  /// In en, this message translates to:
  /// **'Voice prayers'**
  String get voicePrayersHeader;

  /// No description provided for @youPrayedBody.
  ///
  /// In en, this message translates to:
  /// **'Your 20-second prayer was delivered. They will hear your voice.'**
  String get youPrayedBody;

  /// No description provided for @prayForThemTitle.
  ///
  /// In en, this message translates to:
  /// **'Pray for them'**
  String get prayForThemTitle;

  /// No description provided for @cannotPrayOwnRequestNote.
  ///
  /// In en, this message translates to:
  /// **'You can\'t pray for your own request. Share it and others will.'**
  String get cannotPrayOwnRequestNote;

  /// No description provided for @speakShortPrayerLabel.
  ///
  /// In en, this message translates to:
  /// **'Speak a short prayer'**
  String get speakShortPrayerLabel;

  /// No description provided for @prayerPlaybackSampleText.
  ///
  /// In en, this message translates to:
  /// **'Lord, please be with them today. Amen.'**
  String get prayerPlaybackSampleText;

  /// No description provided for @sendingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get sendingEllipsis;

  /// No description provided for @sendInCountdown.
  ///
  /// In en, this message translates to:
  /// **'Send in {clock}'**
  String sendInCountdown(String clock);

  /// No description provided for @sendMyPrayerButton.
  ///
  /// In en, this message translates to:
  /// **'Send my prayer'**
  String get sendMyPrayerButton;

  /// No description provided for @requestFullBold.
  ///
  /// In en, this message translates to:
  /// **'This request is full.'**
  String get requestFullBold;

  /// No description provided for @requestFullRest.
  ///
  /// In en, this message translates to:
  /// **' {max} people have prayed, so recording is closed. You can still listen to every prayer.'**
  String requestFullRest(int max);

  /// No description provided for @thankYouSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Thank you sent'**
  String get thankYouSentTitle;

  /// No description provided for @thankYouSentBody.
  ///
  /// In en, this message translates to:
  /// **'{people} people just received {share} points each, with a note that their prayer for “{title}” was answered.'**
  String thankYouSentBody(String people, String share, String title);

  /// No description provided for @loveGiftKicker.
  ///
  /// In en, this message translates to:
  /// **'Love gift · {title}'**
  String loveGiftKicker(String title);

  /// No description provided for @thankPeopleWhoPrayedTitle.
  ///
  /// In en, this message translates to:
  /// **'Thank the {people} people who prayed'**
  String thankPeopleWhoPrayedTitle(String people);

  /// No description provided for @customAmountHint.
  ///
  /// In en, this message translates to:
  /// **'Custom amount'**
  String get customAmountHint;

  /// No description provided for @pointsSuffix.
  ///
  /// In en, this message translates to:
  /// **'points'**
  String get pointsSuffix;

  /// No description provided for @sharePerPersonValue.
  ///
  /// In en, this message translates to:
  /// **'{amount} points'**
  String sharePerPersonValue(String amount);

  /// No description provided for @youGiveLabel.
  ///
  /// In en, this message translates to:
  /// **'You give'**
  String get youGiveLabel;

  /// No description provided for @splitEvenlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Split evenly, each gets'**
  String get splitEvenlyLabel;

  /// No description provided for @balanceAfterLabel.
  ///
  /// In en, this message translates to:
  /// **'Your balance after'**
  String get balanceAfterLabel;

  /// No description provided for @loveGiftKeepNotePrefix.
  ///
  /// In en, this message translates to:
  /// **'Everyone who prayed'**
  String get loveGiftKeepNotePrefix;

  /// No description provided for @loveGiftKeepNoteRoundsClause.
  ///
  /// In en, this message translates to:
  /// **', in all {rounds} rounds,'**
  String loveGiftKeepNoteRoundsClause(int rounds);

  /// No description provided for @loveGiftKeepNoteSuffix.
  ///
  /// In en, this message translates to:
  /// **' gets the same share. Their voices were deleted after 24 hours, but their names were kept so they can be thanked, with a note that this prayer was answered.'**
  String get loveGiftKeepNoteSuffix;

  /// No description provided for @sendAmountPointsButton.
  ///
  /// In en, this message translates to:
  /// **'Send {amount} points'**
  String sendAmountPointsButton(String amount);

  /// No description provided for @sendPointsButton.
  ///
  /// In en, this message translates to:
  /// **'Send points'**
  String get sendPointsButton;

  /// No description provided for @genericClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get genericClose;

  /// No description provided for @genericCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get genericCancel;

  /// No description provided for @genericSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get genericSave;

  /// No description provided for @genericLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get genericLoadMore;

  /// No description provided for @circlesKicker.
  ///
  /// In en, this message translates to:
  /// **'Churches, fellowships, friends'**
  String get circlesKicker;

  /// No description provided for @circlesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your circles'**
  String get circlesTitle;

  /// No description provided for @circlesIntro.
  ///
  /// In en, this message translates to:
  /// **'Any group can make a circle: a church, a Bible study or a group of friends. Each reads its own Bible and prays together, with no limits inside.'**
  String get circlesIntro;

  /// No description provided for @circlesCreateButton.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get circlesCreateButton;

  /// No description provided for @circlesFindPublicButton.
  ///
  /// In en, this message translates to:
  /// **'Find public'**
  String get circlesFindPublicButton;

  /// No description provided for @circlesCodeButton.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get circlesCodeButton;

  /// No description provided for @circlesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your circles.'**
  String get circlesLoadFailed;

  /// No description provided for @circlesEmptyNote.
  ///
  /// In en, this message translates to:
  /// **'You have not joined a circle yet. Create one, find a public circle, or join with a code.'**
  String get circlesEmptyNote;

  /// No description provided for @circlesMemberCountNote.
  ///
  /// In en, this message translates to:
  /// **'Member counts are never shown, so a big church and a small group are equal. Circles are compared by how many times they have finished the Bible.'**
  String get circlesMemberCountNote;

  /// No description provided for @circlesDemoNote.
  ///
  /// In en, this message translates to:
  /// **'These circles are example data for the demo. Nothing here is saved or shared.'**
  String get circlesDemoNote;

  /// No description provided for @circleProgressNotTrackedShort.
  ///
  /// In en, this message translates to:
  /// **'Progress not tracked yet'**
  String get circleProgressNotTrackedShort;

  /// No description provided for @circleProgressNotTrackedNote.
  ///
  /// In en, this message translates to:
  /// **'Circle Bible progress is not tracked yet.'**
  String get circleProgressNotTrackedNote;

  /// No description provided for @circleVisibilityPublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get circleVisibilityPublic;

  /// No description provided for @circleVisibilityPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get circleVisibilityPrivate;

  /// No description provided for @circleRoleOwnerSuffix.
  ///
  /// In en, this message translates to:
  /// **'owner'**
  String get circleRoleOwnerSuffix;

  /// No description provided for @circleRoleAdminSuffix.
  ///
  /// In en, this message translates to:
  /// **'admin'**
  String get circleRoleAdminSuffix;

  /// No description provided for @circleCreateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not create your circle. Check your connection and try again.'**
  String get circleCreateFailedError;

  /// No description provided for @circleCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Circle created'**
  String get circleCreatedTitle;

  /// No description provided for @circleCreatedPublicBody.
  ///
  /// In en, this message translates to:
  /// **'{name} is public: anyone can find and join it.'**
  String circleCreatedPublicBody(String name);

  /// No description provided for @circleCreatedPrivateBody.
  ///
  /// In en, this message translates to:
  /// **'{name} is private: share an invitation code so others can join.'**
  String circleCreatedPrivateBody(String name);

  /// No description provided for @circlesCreateHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a circle'**
  String get circlesCreateHeaderTitle;

  /// No description provided for @circleNameHint.
  ///
  /// In en, this message translates to:
  /// **'Circle name'**
  String get circleNameHint;

  /// No description provided for @circleDescriptionHintOptional.
  ///
  /// In en, this message translates to:
  /// **'What is this circle for? (optional)'**
  String get circleDescriptionHintOptional;

  /// No description provided for @circleWhoCanFindLabel.
  ///
  /// In en, this message translates to:
  /// **'Who can find this circle?'**
  String get circleWhoCanFindLabel;

  /// No description provided for @circlePublicNote.
  ///
  /// In en, this message translates to:
  /// **'Anyone can find and join a public circle.'**
  String get circlePublicNote;

  /// No description provided for @circlePrivateNote.
  ///
  /// In en, this message translates to:
  /// **'A private circle is joined only with an invitation code.'**
  String get circlePrivateNote;

  /// No description provided for @circleLanguageHintOptional.
  ///
  /// In en, this message translates to:
  /// **'Language (optional)'**
  String get circleLanguageHintOptional;

  /// No description provided for @circleCountryHintOptional.
  ///
  /// In en, this message translates to:
  /// **'Country (optional)'**
  String get circleCountryHintOptional;

  /// No description provided for @circleCreatingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Creating…'**
  String get circleCreatingEllipsis;

  /// No description provided for @circleCreateSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Create circle'**
  String get circleCreateSubmitButton;

  /// No description provided for @circlesFindHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Find a public circle'**
  String get circlesFindHeaderTitle;

  /// No description provided for @circleSearchByNameHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get circleSearchByNameHint;

  /// No description provided for @circleJoinFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not join. Check your connection and try again.'**
  String get circleJoinFailedError;

  /// No description provided for @circleNoPublicCirclesYet.
  ///
  /// In en, this message translates to:
  /// **'No public circles yet.'**
  String get circleNoPublicCirclesYet;

  /// No description provided for @circleNoPublicCirclesMatch.
  ///
  /// In en, this message translates to:
  /// **'No public circles match “{query}”.'**
  String circleNoPublicCirclesMatch(String query);

  /// No description provided for @circleJoinedButton.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get circleJoinedButton;

  /// No description provided for @circleJoiningEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Joining…'**
  String get circleJoiningEllipsis;

  /// No description provided for @circleJoinButton.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get circleJoinButton;

  /// No description provided for @circleCodeInvalidError.
  ///
  /// In en, this message translates to:
  /// **'This code is invalid or no longer available.'**
  String get circleCodeInvalidError;

  /// No description provided for @circleJoinedTitle.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get circleJoinedTitle;

  /// No description provided for @circleJoinedBody.
  ///
  /// In en, this message translates to:
  /// **'You are now part of {name}.'**
  String circleJoinedBody(String name);

  /// No description provided for @circleJoinWithCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Join with a code'**
  String get circleJoinWithCodeTitle;

  /// No description provided for @circleJoinCodeInstructions.
  ///
  /// In en, this message translates to:
  /// **'Ask the circle for its invitation code, then enter it below.'**
  String get circleJoinCodeInstructions;

  /// No description provided for @circleInvitationCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Invitation code'**
  String get circleInvitationCodeHint;

  /// No description provided for @circleJoinCircleButton.
  ///
  /// In en, this message translates to:
  /// **'Join circle'**
  String get circleJoinCircleButton;

  /// No description provided for @circleSettingsUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Circle settings updated.'**
  String get circleSettingsUpdatedToast;

  /// No description provided for @circleSaveFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Check your connection and try again.'**
  String get circleSaveFailedError;

  /// No description provided for @circleCreateInviteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not create an invitation. Try again.'**
  String get circleCreateInviteFailedError;

  /// No description provided for @circleInviteRevokedToast.
  ///
  /// In en, this message translates to:
  /// **'Invitation revoked.'**
  String get circleInviteRevokedToast;

  /// No description provided for @circleRevokeInviteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not revoke the invitation.'**
  String get circleRevokeInviteFailedError;

  /// No description provided for @circleInviteCodeCopiedToast.
  ///
  /// In en, this message translates to:
  /// **'Invitation code copied.'**
  String get circleInviteCodeCopiedToast;

  /// No description provided for @circleCopyCodeFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not copy the code.'**
  String get circleCopyCodeFailedError;

  /// No description provided for @circleLeftToast.
  ///
  /// In en, this message translates to:
  /// **'Left {name}.'**
  String circleLeftToast(String name);

  /// No description provided for @circleTransferOwnershipError.
  ///
  /// In en, this message translates to:
  /// **'Transfer ownership before leaving this circle.'**
  String get circleTransferOwnershipError;

  /// No description provided for @circleLeaveFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not leave. Check your connection and try again.'**
  String get circleLeaveFailedError;

  /// No description provided for @circleUpdatesLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not load this circle’s activity.'**
  String get circleUpdatesLoadFailedError;

  /// No description provided for @circleProgressLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not load this circle’s Bible progress.'**
  String get circleProgressLoadFailedError;

  /// No description provided for @circlePrayersLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not load this circle’s prayer requests.'**
  String get circlePrayersLoadFailedError;

  /// No description provided for @circleMembersLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not load this circle’s members.'**
  String get circleMembersLoadFailedError;

  /// No description provided for @circleRemoveOwnerError.
  ///
  /// In en, this message translates to:
  /// **'The circle’s owner cannot be removed.'**
  String get circleRemoveOwnerError;

  /// No description provided for @circleRemoveForbiddenError.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to remove members of this circle.'**
  String get circleRemoveForbiddenError;

  /// No description provided for @circleRemoveAlreadyGoneError.
  ///
  /// In en, this message translates to:
  /// **'{name} is no longer a member of this circle.'**
  String circleRemoveAlreadyGoneError(String name);

  /// No description provided for @circleRemoveFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not remove this member. Check your connection and try again.'**
  String get circleRemoveFailedError;

  /// No description provided for @circlePrayerSignInError.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to update this prayer request.'**
  String get circlePrayerSignInError;

  /// No description provided for @circlePrayerMarkAnswered.
  ///
  /// In en, this message translates to:
  /// **'Mark answered'**
  String get circlePrayerMarkAnswered;

  /// No description provided for @circlePrayerNotAuthorError.
  ///
  /// In en, this message translates to:
  /// **'Only the author can mark this request answered.'**
  String get circlePrayerNotAuthorError;

  /// No description provided for @circlePrayerAccessError.
  ///
  /// In en, this message translates to:
  /// **'You can no longer access this prayer request.'**
  String get circlePrayerAccessError;

  /// No description provided for @circlePrayerPostFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not post your request. Check your connection and try again.'**
  String get circlePrayerPostFailedError;

  /// No description provided for @circlePrayerPostForbiddenError.
  ///
  /// In en, this message translates to:
  /// **'You are no longer a member of this circle.'**
  String get circlePrayerPostForbiddenError;

  /// No description provided for @circleUnavailableError.
  ///
  /// In en, this message translates to:
  /// **'This circle is archived, so its prayer board is read-only.'**
  String get circleUnavailableError;

  /// No description provided for @circleDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get circleDetailTitle;

  /// No description provided for @circleLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not load this circle.'**
  String get circleLoadFailedError;

  /// No description provided for @circleSettingsHeader.
  ///
  /// In en, this message translates to:
  /// **'Circle settings'**
  String get circleSettingsHeader;

  /// No description provided for @circleEditSettingsButton.
  ///
  /// In en, this message translates to:
  /// **'Edit settings'**
  String get circleEditSettingsButton;

  /// No description provided for @circleLeavingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Leaving…'**
  String get circleLeavingEllipsis;

  /// No description provided for @circleLeaveCircleButton.
  ///
  /// In en, this message translates to:
  /// **'Leave circle'**
  String get circleLeaveCircleButton;

  /// No description provided for @circleEditCircleTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit circle'**
  String get circleEditCircleTitle;

  /// No description provided for @circleDescriptionHintPlainOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get circleDescriptionHintPlainOptional;

  /// No description provided for @circleLanguageHintPlain.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get circleLanguageHintPlain;

  /// No description provided for @circleCountryHintPlain.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get circleCountryHintPlain;

  /// No description provided for @circleSavingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get circleSavingEllipsis;

  /// No description provided for @circleMembersHeader.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get circleMembersHeader;

  /// No description provided for @circleJoinedOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Joined {date}'**
  String circleJoinedOnLabel(String date);

  /// No description provided for @circleRoleOwnerBadge.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get circleRoleOwnerBadge;

  /// No description provided for @circleRoleAdminBadge.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get circleRoleAdminBadge;

  /// No description provided for @circleRoleMemberBadge.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get circleRoleMemberBadge;

  /// No description provided for @circleInvitationsHeader.
  ///
  /// In en, this message translates to:
  /// **'Invitations'**
  String get circleInvitationsHeader;

  /// No description provided for @circleCopyInviteCodeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Copy invitation code'**
  String get circleCopyInviteCodeSemantics;

  /// No description provided for @circleRevokeInviteSemantics.
  ///
  /// In en, this message translates to:
  /// **'Revoke invitation'**
  String get circleRevokeInviteSemantics;

  /// No description provided for @circleCreateInviteCodeButton.
  ///
  /// In en, this message translates to:
  /// **'Create invitation code'**
  String get circleCreateInviteCodeButton;

  /// No description provided for @circleTabUpdates.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get circleTabUpdates;

  /// No description provided for @circleTabBible.
  ///
  /// In en, this message translates to:
  /// **'Bible'**
  String get circleTabBible;

  /// No description provided for @circleTabPrayers.
  ///
  /// In en, this message translates to:
  /// **'Prayers'**
  String get circleTabPrayers;

  /// No description provided for @circleTabMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get circleTabMembers;

  /// No description provided for @circleInviteButton.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get circleInviteButton;

  /// No description provided for @circleListenButton.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get circleListenButton;

  /// No description provided for @circleBackToCirclesSemantics.
  ///
  /// In en, this message translates to:
  /// **'Back to circles'**
  String get circleBackToCirclesSemantics;

  /// No description provided for @circleYouAreOwnerSuffix.
  ///
  /// In en, this message translates to:
  /// **'you are owner'**
  String get circleYouAreOwnerSuffix;

  /// No description provided for @circleYouAreAdminSuffix.
  ///
  /// In en, this message translates to:
  /// **'you are admin'**
  String get circleYouAreAdminSuffix;

  /// No description provided for @circleStatBibleFinished.
  ///
  /// In en, this message translates to:
  /// **'Bible finished'**
  String get circleStatBibleFinished;

  /// No description provided for @circleStatRoundLabel.
  ///
  /// In en, this message translates to:
  /// **'round {round}'**
  String circleStatRoundLabel(int round);

  /// No description provided for @circleStatPrayersThisWeek.
  ///
  /// In en, this message translates to:
  /// **'prayers this week'**
  String get circleStatPrayersThisWeek;

  /// No description provided for @circleReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Shared Bible reading'**
  String get circleReadingTitle;

  /// No description provided for @circleReadingRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh shared reading'**
  String get circleReadingRefresh;

  /// No description provided for @circleReadingEmpty.
  ///
  /// In en, this message translates to:
  /// **'No chapter has been selected yet.'**
  String get circleReadingEmpty;

  /// No description provided for @circleReadingChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a chapter'**
  String get circleReadingChoose;

  /// No description provided for @circleReadingOpen.
  ///
  /// In en, this message translates to:
  /// **'Read chapter'**
  String get circleReadingOpen;

  /// No description provided for @circleReadingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member has read this chapter} other{{count} members have read this chapter}}'**
  String circleReadingCount(int count);

  /// No description provided for @circleReadingSetBy.
  ///
  /// In en, this message translates to:
  /// **'Selected by {name} · {time}'**
  String circleReadingSetBy(String name, String time);

  /// No description provided for @circleReadingReadOnly.
  ///
  /// In en, this message translates to:
  /// **'You cannot change this circle’s reading selection.'**
  String get circleReadingReadOnly;

  /// No description provided for @circleReadingInvalid.
  ///
  /// In en, this message translates to:
  /// **'Choose a valid translation, book, and chapter.'**
  String get circleReadingInvalid;

  /// No description provided for @circleUpdatesRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh updates'**
  String get circleUpdatesRefresh;

  /// No description provided for @circleUpdatesHeader.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get circleUpdatesHeader;

  /// No description provided for @circleUpdatesDashboardLabel.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get circleUpdatesDashboardLabel;

  /// No description provided for @circleUpdatesEmptyNote.
  ///
  /// In en, this message translates to:
  /// **'No activity yet in this circle.'**
  String get circleUpdatesEmptyNote;

  /// No description provided for @circleUpdateAskedLabel.
  ///
  /// In en, this message translates to:
  /// **'{name} asked for prayer: “{title}”'**
  String circleUpdateAskedLabel(String name, String title);

  /// No description provided for @circleUpdatePrayedLabel.
  ///
  /// In en, this message translates to:
  /// **'{name} prayed for {message}'**
  String circleUpdatePrayedLabel(String name, String message);

  /// No description provided for @circleUpdateRequestAnsweredLabel.
  ///
  /// In en, this message translates to:
  /// **'{name} marked “{message}” answered'**
  String circleUpdateRequestAnsweredLabel(String name, String message);

  /// No description provided for @circleUpdateReadingChangedLabel.
  ///
  /// In en, this message translates to:
  /// **'{name} set the circle’s reading to {message}'**
  String circleUpdateReadingChangedLabel(String name, String message);

  /// No description provided for @circleBibleOverlineLabel.
  ///
  /// In en, this message translates to:
  /// **'Our Bible · {language} · Round {round}'**
  String circleBibleOverlineLabel(String language, int round);

  /// No description provided for @circleBibleFinishedBadge.
  ///
  /// In en, this message translates to:
  /// **'Finished {times}×'**
  String circleBibleFinishedBadge(int times);

  /// No description provided for @circleBibleVersesCounter.
  ///
  /// In en, this message translates to:
  /// **'{read} of {total} verses'**
  String circleBibleVersesCounter(String read, String total);

  /// No description provided for @circleBibleRoundNote.
  ///
  /// In en, this message translates to:
  /// **'Only members hear these voices. Read as many verses as you like, in any book. When every verse is read, the circle starts the next round.'**
  String get circleBibleRoundNote;

  /// No description provided for @circleBooksHeader.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get circleBooksHeader;

  /// No description provided for @circleBooksAllLabel.
  ///
  /// In en, this message translates to:
  /// **'All 66'**
  String get circleBooksAllLabel;

  /// No description provided for @circleBookVersesLabel.
  ///
  /// In en, this message translates to:
  /// **'{read} / {total} verses'**
  String circleBookVersesLabel(String read, String total);

  /// No description provided for @circlePrayersNote.
  ///
  /// In en, this message translates to:
  /// **'Only members of {circleName} see these. Same wall, For me and History as the Prayers tab. Circle requests have no daily limit.'**
  String circlePrayersNote(String circleName);

  /// No description provided for @circlePrayerTabWall.
  ///
  /// In en, this message translates to:
  /// **'Wall'**
  String get circlePrayerTabWall;

  /// No description provided for @circlePrayerTabForMe.
  ///
  /// In en, this message translates to:
  /// **'For me'**
  String get circlePrayerTabForMe;

  /// No description provided for @circlePrayerTabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get circlePrayerTabHistory;

  /// No description provided for @circlePrayerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search requests'**
  String get circlePrayerSearchHint;

  /// No description provided for @circlePrayerSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get circlePrayerSortNewest;

  /// No description provided for @circlePrayerSortEndingSoon.
  ///
  /// In en, this message translates to:
  /// **'Ending soon'**
  String get circlePrayerSortEndingSoon;

  /// No description provided for @circlePrayerFilterSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get circlePrayerFilterSaved;

  /// No description provided for @circlePrayerFilterNotPrayedToday.
  ///
  /// In en, this message translates to:
  /// **'Not prayed today'**
  String get circlePrayerFilterNotPrayedToday;

  /// No description provided for @circlePrayerAskButton.
  ///
  /// In en, this message translates to:
  /// **'Ask for prayer'**
  String get circlePrayerAskButton;

  /// No description provided for @circlePrayerEmptyNote.
  ///
  /// In en, this message translates to:
  /// **'No prayer requests yet.'**
  String get circlePrayerEmptyNote;

  /// No description provided for @circlePrayerForMeEmptyNote.
  ///
  /// In en, this message translates to:
  /// **'No new voice prayers for your requests yet.'**
  String get circlePrayerForMeEmptyNote;

  /// No description provided for @circlePrayerHistoryEmptyNote.
  ///
  /// In en, this message translates to:
  /// **'No past requests yet.'**
  String get circlePrayerHistoryEmptyNote;

  /// No description provided for @circlePrayerComposeTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask for prayer'**
  String get circlePrayerComposeTitle;

  /// No description provided for @circleAskForPrayerHint.
  ///
  /// In en, this message translates to:
  /// **'What\'s on your heart?'**
  String get circleAskForPrayerHint;

  /// No description provided for @circlePrayerPostButton.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get circlePrayerPostButton;

  /// No description provided for @circlePrayerPostingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Posting…'**
  String get circlePrayerPostingEllipsis;

  /// No description provided for @circleMembersVersesReadLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} verses read'**
  String circleMembersVersesReadLabel(int count);

  /// No description provided for @circleRemoveMemberButton.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get circleRemoveMemberButton;

  /// No description provided for @circleMemberRemovedToast.
  ///
  /// In en, this message translates to:
  /// **'{name} removed.'**
  String circleMemberRemovedToast(String name);

  /// No description provided for @circleInvitePeopleButton.
  ///
  /// In en, this message translates to:
  /// **'Invite people'**
  String get circleInvitePeopleButton;

  /// No description provided for @pointsBalancePill.
  ///
  /// In en, this message translates to:
  /// **'Your balance'**
  String get pointsBalancePill;

  /// No description provided for @pointsPerDollarPill.
  ///
  /// In en, this message translates to:
  /// **'{count} pts = \$1'**
  String pointsPerDollarPill(int count);

  /// No description provided for @pointsStayInsideAppNote.
  ///
  /// In en, this message translates to:
  /// **'Points stay inside the app'**
  String get pointsStayInsideAppNote;

  /// No description provided for @pointsAddPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Add points'**
  String get pointsAddPointsTitle;

  /// No description provided for @pointsDemoPackNote.
  ///
  /// In en, this message translates to:
  /// **'Demo only: tapping a pack adds points without charging anything. The real app would use App Store / Google Play in-app purchase.'**
  String get pointsDemoPackNote;

  /// No description provided for @pointsActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get pointsActivityTitle;

  /// No description provided for @pointsPackPurchaseToast.
  ///
  /// In en, this message translates to:
  /// **'+{points} points (demo)'**
  String pointsPackPurchaseToast(String points);

  /// No description provided for @pointsActivityBoughtTitle.
  ///
  /// In en, this message translates to:
  /// **'Bought {points} points'**
  String pointsActivityBoughtTitle(String points);

  /// No description provided for @pointsActivityDemoPurchaseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Demo purchase, no charge'**
  String get pointsActivityDemoPurchaseSubtitle;

  /// No description provided for @pointsActivityLoveGiftSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Love gift sent'**
  String get pointsActivityLoveGiftSentTitle;

  /// No description provided for @pointsActivitySplitEvenlySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Split evenly among {recipients} people who prayed'**
  String pointsActivitySplitEvenlySubtitle(int recipients);

  /// No description provided for @pointsOfflineBooksHeader.
  ///
  /// In en, this message translates to:
  /// **'Your offline books'**
  String get pointsOfflineBooksHeader;

  /// No description provided for @pointsOwnedCountSuffix.
  ///
  /// In en, this message translates to:
  /// **'{count} owned'**
  String pointsOwnedCountSuffix(int count);

  /// No description provided for @pointsSignInForOfflineNote.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your email account to buy books and read them offline.'**
  String get pointsSignInForOfflineNote;

  /// No description provided for @pointsBuyBookNote.
  ///
  /// In en, this message translates to:
  /// **'Buy a book from its page in the Bible tab to read it without internet.'**
  String get pointsBuyBookNote;

  /// No description provided for @pointsBookDetailLabel.
  ///
  /// In en, this message translates to:
  /// **'{chapters, plural, =1{1 chapter} other{{chapters} chapters}} · {translation}'**
  String pointsBookDetailLabel(int chapters, String translation);

  /// No description provided for @pointsBoughtOnceNote.
  ///
  /// In en, this message translates to:
  /// **'Bought once, yours on every device. Downloading again is always free.'**
  String get pointsBoughtOnceNote;

  /// No description provided for @adminBackToHomeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get adminBackToHomeSemantics;

  /// No description provided for @adminModeratorsOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Moderators only'**
  String get adminModeratorsOnlyTitle;

  /// No description provided for @adminModeratorsOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'The report queue is for moderators and admins.'**
  String get adminModeratorsOnlyBody;

  /// No description provided for @adminReportQueueTitle.
  ///
  /// In en, this message translates to:
  /// **'Report queue'**
  String get adminReportQueueTitle;

  /// No description provided for @adminTagLabel.
  ///
  /// In en, this message translates to:
  /// **'ADMIN'**
  String get adminTagLabel;

  /// No description provided for @adminStatToReview.
  ///
  /// In en, this message translates to:
  /// **'to review'**
  String get adminStatToReview;

  /// No description provided for @adminStatTotalReports.
  ///
  /// In en, this message translates to:
  /// **'reports in total'**
  String get adminStatTotalReports;

  /// No description provided for @adminStatRemovedThisWeek.
  ///
  /// In en, this message translates to:
  /// **'removed this week'**
  String get adminStatRemovedThisWeek;

  /// No description provided for @adminQueueExplainer.
  ///
  /// In en, this message translates to:
  /// **'A voice-over comes here when six listeners report it. Nothing is hidden until a moderator decides: keep it, or remove it and reopen the verse for the next reader.'**
  String get adminQueueExplainer;

  /// No description provided for @adminQueueEmptyNote.
  ///
  /// In en, this message translates to:
  /// **'Nothing to review. Thank you!'**
  String get adminQueueEmptyNote;

  /// No description provided for @adminReportCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{REPORT} other{REPORTS}}'**
  String adminReportCountLabel(int count);

  /// No description provided for @adminReadByDetailLabel.
  ///
  /// In en, this message translates to:
  /// **'Read by {name} · {detail}'**
  String adminReadByDetailLabel(String name, String detail);

  /// No description provided for @reportStatusReported.
  ///
  /// In en, this message translates to:
  /// **'Reported'**
  String get reportStatusReported;

  /// No description provided for @reportStatusFlagged.
  ///
  /// In en, this message translates to:
  /// **'Flagged for review'**
  String get reportStatusFlagged;

  /// No description provided for @reportStatusKept.
  ///
  /// In en, this message translates to:
  /// **'Kept'**
  String get reportStatusKept;

  /// No description provided for @reportStatusRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed · verse reopened'**
  String get reportStatusRemoved;

  /// No description provided for @adminReasonCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{reason} ×{count}'**
  String adminReasonCountLabel(String reason, int count);

  /// No description provided for @adminPlayReportedRecordingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Play reported recording'**
  String get adminPlayReportedRecordingSemantics;

  /// No description provided for @adminStartReviewButton.
  ///
  /// In en, this message translates to:
  /// **'Start review'**
  String get adminStartReviewButton;

  /// No description provided for @adminRemoveReopenButton.
  ///
  /// In en, this message translates to:
  /// **'Remove, reopen verse'**
  String get adminRemoveReopenButton;

  /// No description provided for @adminKeepButton.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get adminKeepButton;

  /// No description provided for @adminRemovedToast.
  ///
  /// In en, this message translates to:
  /// **'{reference} removed. The verse is open again.'**
  String adminRemovedToast(String reference);

  /// No description provided for @adminKeptToast.
  ///
  /// In en, this message translates to:
  /// **'{reference} kept'**
  String adminKeptToast(String reference);

  /// No description provided for @adminUnderReviewToast.
  ///
  /// In en, this message translates to:
  /// **'{reference} is under review'**
  String adminUnderReviewToast(String reference);

  /// No description provided for @adminOfflineRetryError.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Try again when you are connected.'**
  String get adminOfflineRetryError;

  /// No description provided for @accountKicker.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get accountKicker;

  /// No description provided for @accountExampleAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Example account'**
  String get accountExampleAccountLabel;

  /// No description provided for @accountEditProfileButton.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get accountEditProfileButton;

  /// No description provided for @accountSignOutButton.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountSignOutButton;

  /// No description provided for @accountSigningOutEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Signing out…'**
  String get accountSigningOutEllipsis;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileTitle;

  /// No description provided for @editProfileNameHint.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get editProfileNameHint;

  /// No description provided for @editProfileCityHint.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get editProfileCityHint;

  /// No description provided for @editProfileCountryHint.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get editProfileCountryHint;

  /// No description provided for @editProfileChurchHint.
  ///
  /// In en, this message translates to:
  /// **'Church'**
  String get editProfileChurchHint;

  /// No description provided for @editProfileNameTooLongError.
  ///
  /// In en, this message translates to:
  /// **'Keep your name under 100 characters.'**
  String get editProfileNameTooLongError;

  /// No description provided for @editProfileCityTooLongError.
  ///
  /// In en, this message translates to:
  /// **'Keep your city under 100 characters.'**
  String get editProfileCityTooLongError;

  /// No description provided for @editProfileCountryTooLongError.
  ///
  /// In en, this message translates to:
  /// **'Keep your country under 100 characters.'**
  String get editProfileCountryTooLongError;

  /// No description provided for @editProfileChurchTooLongError.
  ///
  /// In en, this message translates to:
  /// **'Keep your church under 150 characters.'**
  String get editProfileChurchTooLongError;

  /// No description provided for @editProfileFillOneFieldError.
  ///
  /// In en, this message translates to:
  /// **'Fill in at least one field.'**
  String get editProfileFillOneFieldError;

  /// No description provided for @editProfileUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Profile updated.'**
  String get editProfileUpdatedToast;

  /// No description provided for @editProfileBadRequestError.
  ///
  /// In en, this message translates to:
  /// **'Check your details and try again.'**
  String get editProfileBadRequestError;

  /// No description provided for @editProfileUnauthorizedError.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to update your profile.'**
  String get editProfileUnauthorizedError;

  /// No description provided for @authNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Can’t reach {appName}. Check your connection.'**
  String authNetworkError(String appName);

  /// No description provided for @genericSomethingWentWrongError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get genericSomethingWentWrongError;

  /// No description provided for @authCreateAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authCreateAccountTitle;

  /// No description provided for @authWelcomeBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authWelcomeBackTitle;

  /// No description provided for @authNameOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get authNameOptionalHint;

  /// No description provided for @authEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailHint;

  /// No description provided for @authPasswordWithMinHint.
  ///
  /// In en, this message translates to:
  /// **'Password (at least 8 characters)'**
  String get authPasswordWithMinHint;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordHint;

  /// No description provided for @authNameTooLongError.
  ///
  /// In en, this message translates to:
  /// **'Keep your name under 100 characters.'**
  String get authNameTooLongError;

  /// No description provided for @authEnterEmailError.
  ///
  /// In en, this message translates to:
  /// **'Enter your email.'**
  String get authEnterEmailError;

  /// No description provided for @authInvalidEmailError.
  ///
  /// In en, this message translates to:
  /// **'That doesn’t look like an email.'**
  String get authInvalidEmailError;

  /// No description provided for @authEnterPasswordError.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get authEnterPasswordError;

  /// No description provided for @authPasswordTooShortError.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get authPasswordTooShortError;

  /// No description provided for @authBadRequestError.
  ///
  /// In en, this message translates to:
  /// **'Check your email and password.'**
  String get authBadRequestError;

  /// No description provided for @authUnauthorizedError.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get authUnauthorizedError;

  /// No description provided for @authConflictError.
  ///
  /// In en, this message translates to:
  /// **'That email already has an account.'**
  String get authConflictError;

  /// No description provided for @authPleaseWaitEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Please wait…'**
  String get authPleaseWaitEllipsis;

  /// No description provided for @authCreateAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccountButton;

  /// No description provided for @authSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignInButton;

  /// No description provided for @authSignInInsteadButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in instead'**
  String get authSignInInsteadButton;

  /// No description provided for @authSwitchToSignInLink.
  ///
  /// In en, this message translates to:
  /// **'Have an account? Sign in'**
  String get authSwitchToSignInLink;

  /// No description provided for @authSwitchToCreateLink.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get authSwitchToCreateLink;

  /// No description provided for @accountDiagnosticsButton.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get accountDiagnosticsButton;

  /// No description provided for @recorderYourRecordingLabel.
  ///
  /// In en, this message translates to:
  /// **'Your recording'**
  String get recorderYourRecordingLabel;

  /// No description provided for @recorderListenBeforeUploadSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Listen before you upload'**
  String get recorderListenBeforeUploadSubtitle;

  /// No description provided for @recorderSimulatedTakeNothingToPlayToast.
  ///
  /// In en, this message translates to:
  /// **'Simulated take: nothing to play back'**
  String get recorderSimulatedTakeNothingToPlayToast;

  /// No description provided for @recorderSimulatedPlaybackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Simulated playback'**
  String get recorderSimulatedPlaybackSubtitle;

  /// No description provided for @recorderIdleNote.
  ///
  /// In en, this message translates to:
  /// **'{label} · up to {maxSeconds} seconds'**
  String recorderIdleNote(String label, int maxSeconds);

  /// No description provided for @recorderRecordingNote.
  ///
  /// In en, this message translates to:
  /// **'Recording… tap to stop'**
  String get recorderRecordingNote;

  /// No description provided for @recorderSimulatedDoneNote.
  ///
  /// In en, this message translates to:
  /// **'Simulated take (no microphone yet). Listen back, then upload.'**
  String get recorderSimulatedDoneNote;

  /// No description provided for @recorderDoneNote.
  ///
  /// In en, this message translates to:
  /// **'Listen back, then upload.'**
  String get recorderDoneNote;

  /// No description provided for @recorderPauseButton.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get recorderPauseButton;

  /// No description provided for @recorderResumeButton.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get recorderResumeButton;

  /// No description provided for @recorderListenBackButton.
  ///
  /// In en, this message translates to:
  /// **'Listen back'**
  String get recorderListenBackButton;

  /// No description provided for @recorderStopButton.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get recorderStopButton;

  /// No description provided for @recorderRecordAgainButton.
  ///
  /// In en, this message translates to:
  /// **'Record again'**
  String get recorderRecordAgainButton;

  /// No description provided for @recorderStopRecordingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get recorderStopRecordingSemantics;

  /// No description provided for @countdownHoursLeftSemantics.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours left'**
  String countdownHoursLeftSemantics(int hours);

  /// No description provided for @voiceRowStopPlaybackSemantics.
  ///
  /// In en, this message translates to:
  /// **'Stop playback'**
  String get voiceRowStopPlaybackSemantics;

  /// No description provided for @microphoneDeniedError.
  ///
  /// In en, this message translates to:
  /// **'Allow the microphone to record. You can change it in your device settings.'**
  String get microphoneDeniedError;

  /// No description provided for @microphoneStartFailedError.
  ///
  /// In en, this message translates to:
  /// **'The microphone could not start. Please try again.'**
  String get microphoneStartFailedError;

  /// No description provided for @topBarAccountSemantics.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get topBarAccountSemantics;

  /// No description provided for @topBarRegionSemanticsWithCode.
  ///
  /// In en, this message translates to:
  /// **'Country and language: {country}, {code}'**
  String topBarRegionSemanticsWithCode(String country, String code);

  /// No description provided for @topBarRegionSemanticsNoCode.
  ///
  /// In en, this message translates to:
  /// **'Country and language: {country}'**
  String topBarRegionSemanticsNoCode(String country);

  /// No description provided for @nowPlayingPositionSuffix.
  ///
  /// In en, this message translates to:
  /// **' · {index} of {count}'**
  String nowPlayingPositionSuffix(int index, int count);

  /// No description provided for @nowPlayingErrorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Could not play. Tap the recording to retry.'**
  String get nowPlayingErrorSubtitle;

  /// No description provided for @nowPlayingLoadingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Loading recording...'**
  String get nowPlayingLoadingSubtitle;

  /// No description provided for @nowPlayingStopSemantics.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get nowPlayingStopSemantics;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'ja', 'ko', 'tl'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'tl':
      return AppLocalizationsTl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
