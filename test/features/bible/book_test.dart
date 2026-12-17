import 'package:biblenprayer/features/bible/models/book.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Book book({int chapters = 50, int read = 0, int voiced = 0}) => Book(
    id: 'genesis',
    name: 'Genesis',
    order: 1,
    chapters: chapters,
    totalVerses: 1533,
    voicedVerses: voiced,
    chaptersRead: read,
  );

  group('reading progress counts chapters you marked read, not voices', () {
    test('Korean sourceVerses does not replace the catalogue canonical verses count', () {
      final korean = Book.fromJson({
        'id': 'genesis',
        'name': '창세기',
        'order': 1,
        'chapters': 50,
        'verses': 1533,
        'sourceVerses': 1532,
      });

      expect(korean.name, '창세기');
      expect(korean.chapters, 50);
      expect(korean.totalVerses, 1533);
      expect(korean.percentRead, 0);
    });

    test('the percentage is chapters read of the book\'s chapters', () {
      expect(book(read: 0).percentRead, 0);
      expect(book(read: 25).percentRead, 50);
      expect(book(read: 25, voiced: 0).percentVoiced, 0);
      expect(book(read: 0, voiced: 1533).percentRead, 0);
    });

    test('one chapter of a long book shows as started, and only the last one makes 100%', () {
      expect(book(chapters: 150, read: 1).percentRead, 1);
      expect(book(chapters: 150, read: 149).percentRead, 99);
      expect(book(chapters: 150, read: 150).percentRead, 100);
    });

    test('a book is read when every chapter is', () {
      expect(book(chapters: 4, read: 3).isRead, isFalse);
      expect(book(chapters: 4, read: 4).isRead, isTrue);
      expect(book(chapters: 4, read: 0, voiced: 1533).isRead, isFalse);
    });

    test('copyWith keeps or replaces the chapters read', () {
      expect(book(read: 2).copyWith(myVerse: 'Genesis 1:4').chaptersRead, 2);
      expect(book(read: 2).copyWith(chaptersRead: 5).chaptersRead, 5);
    });
  });
}
