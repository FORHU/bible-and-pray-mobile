/// Where tapping a notification leads, read from the data the API puts in each push.
sealed class NotificationTarget {
  const NotificationTarget();
}

/// A reading reminder: the chapter read last, or the Bible tab when there is none.
class ReadingTarget extends NotificationTarget {
  const ReadingTarget({this.book, this.chapter});

  final String? book;
  final int? chapter;

  String get location => book != null && chapter != null ? '/bible/$book/$chapter' : '/bible';
}

/// "Someone prayed for your request" on the Prayer Wall: that request's page under For me.
class PrayerTarget extends NotificationTarget {
  const PrayerTarget(this.requestId);

  final String requestId;
}

/// "Someone prayed for your request" in a Circle: the Circle's Prayers.
class CirclePrayerTarget extends NotificationTarget {
  const CirclePrayerTarget(this.circleId);

  final String circleId;

  String get location => '/circles/$circleId?tab=prayers';
}

// Ids go into a route path, so only plain id characters are accepted.
final _id = RegExp(r'^[A-Za-z0-9_-]{1,64}$');

NotificationTarget? notificationTarget(Map<String, String> data) {
  String? id(String key) {
    final value = data[key];
    return value != null && _id.hasMatch(value) ? value : null;
  }

  switch (data['type']) {
    case 'reading':
      final chapter = int.tryParse(data['chapter'] ?? '');
      final book = id('book');
      return chapter != null && chapter > 0 && book != null
          ? ReadingTarget(book: book, chapter: chapter)
          : const ReadingTarget();
    case 'prayer':
      final request = id('requestId');
      return request == null ? null : PrayerTarget(request);
    case 'circle_prayer':
      final circle = id('circleId');
      return circle == null ? null : CirclePrayerTarget(circle);
  }
  return null;
}
