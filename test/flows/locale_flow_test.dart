import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/shared/locale/app_locale.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('switching the interface language changes the bottom bar labels, and the nav keys stay in English', (
    tester,
  ) async {
    await startApp(tester);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Prayers'), findsOneWidget);

    await tapKey(tester, 'top-bar-region');
    await tapKey(tester, 'region-interface-language-field');
    await tapKey(tester, 'interface-lang-ko');
    await tapText(tester, '완료');

    expect(find.text('홈'), findsOneWidget);
    expect(find.text('기도'), findsOneWidget);
    expect(find.text('Home'), findsNothing);

    // The identifiers tests rely on elsewhere never change with the displayed language.
    await tapKey(tester, 'nav-prayers');
    expect(find.text('기도'), findsWidgets);
  });

  testWidgets('the welcome screen is translated once an interface language is chosen', (tester) async {
    await startApp(tester, signedIn: false);
    expect(find.text('Read the Word together'), findsOneWidget);

    await services.locale.setLanguage(AppLocale.spanish);
    await settle(tester);

    expect(find.text('Leamos la Palabra juntos'), findsOneWidget);
    expect(find.text('Crear cuenta nueva'), findsOneWidget);
    expect(find.text('Read the Word together'), findsNothing);
  });

  testWidgets('the interface language is independent of the country and the Bible language', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-bible');
    final bibleLanguageBefore = services.bible.language;
    final countryBefore = services.region.country.code;

    await tapKey(tester, 'top-bar-region');
    await tapKey(tester, 'region-interface-language-field');
    await tapKey(tester, 'interface-lang-ja');
    await tapText(tester, '完了');

    expect(services.bible.language, bibleLanguageBefore);
    expect(services.region.country.code, countryBefore);

    await tapKey(tester, 'top-bar-region');
    await tapKey(tester, 'region-country-field');
    await enterField(tester, 'country-picker-search', 'Japan');
    await tapKey(tester, 'region-JP');
    await tapKey(tester, 'region-bible-language-field');
    await tapKey(tester, 'edition-de-tkw');
    await tapText(tester, '完了');

    expect(services.locale.language.code, 'ja');
  });

  testWidgets('Circles is translated once the interface language is Korean', (tester) async {
    await startApp(tester);
    await services.locale.setLanguage(AppLocale.korean);
    await settle(tester);

    await tapKey(tester, 'nav-circles');

    expect(find.text('내 서클'), findsOneWidget);
    expect(find.text('Your circles'), findsNothing);
  });

  testWidgets('Points is translated once the interface language is Korean', (tester) async {
    await startApp(tester);
    await services.locale.setLanguage(AppLocale.korean);
    await settle(tester);

    await goToRoute(tester, '/points');

    expect(find.text('활동'), findsOneWidget);
    expect(find.text('Activity'), findsNothing);
  });

  testWidgets('the moderation queue is translated once the interface language is Korean', (tester) async {
    await startApp(tester);
    await services.locale.setLanguage(AppLocale.korean);
    await settle(tester);

    await tapText(tester, '관리자: 신고 대기열');

    expect(find.text('신고 대기열'), findsOneWidget);
    expect(find.text('Report queue'), findsNothing);
  });

  testWidgets('the account sheet is translated once the interface language is Korean', (tester) async {
    await startApp(tester);
    await services.locale.setLanguage(AppLocale.korean);
    await settle(tester);

    await tapKey(tester, 'top-bar-avatar');

    expect(find.text('내 계정'), findsOneWidget);
    expect(find.text('로그아웃'), findsOneWidget);
    expect(find.text('Your account'), findsNothing);
    expect(find.text('Sign out'), findsNothing);
  });
}
