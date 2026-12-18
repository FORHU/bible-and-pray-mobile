import 'package:biblenprayer/features/notifications/models/notification_target.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a reading reminder opens the last chapter, or the Bible tab', () {
    final last = notificationTarget({'type': 'reading', 'book': 'JHN', 'chapter': '3'});
    expect(last, isA<ReadingTarget>());
    expect((last! as ReadingTarget).location, '/bible/JHN/3');
    expect((notificationTarget({'type': 'reading'})! as ReadingTarget).location, '/bible');
  });

  test('a prayer opens the request; a circle prayer opens the circle on Prayers', () {
    expect((notificationTarget({'type': 'prayer', 'requestId': 'abc_1'})! as PrayerTarget).requestId, 'abc_1');
    final circle = notificationTarget({'type': 'circle_prayer', 'circleId': 'c-9', 'requestId': 'r'});
    expect((circle! as CirclePrayerTarget).location, '/circles/c-9?tab=prayers');
  });

  test('anything unexpected opens nothing', () {
    expect(notificationTarget({}), isNull);
    expect(notificationTarget({'type': 'other'}), isNull);
    expect(notificationTarget({'type': 'prayer'}), isNull);
    expect(notificationTarget({'type': 'circle_prayer', 'circleId': '../admin'}), isNull);
    expect(notificationTarget({'type': 'prayer', 'requestId': 'a' * 65}), isNull);
  });
}
