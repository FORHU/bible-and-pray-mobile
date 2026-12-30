import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/sheet.dart';
import '../../bible/models/book.dart';
import '../../bible/models/edition.dart';
import '../models/circle_experience.dart';

class CircleReadingPicker extends StatefulWidget {
  const CircleReadingPicker({super.key, this.initial});
  final CircleReadingReference? initial;

  @override
  State<CircleReadingPicker> createState() => _CircleReadingPickerState();
}

class _CircleReadingPickerState extends State<CircleReadingPicker> {
  List<Edition> _editions = [];
  List<Book> _books = [];
  String? _version;
  Book? _book;
  int _chapter = 1;
  bool _loading = true;
  bool _failed = false;
  bool _submitted = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _load(widget.initial?.version ?? services.bible.version);
  }

  Future<void> _load(String? desired) async {
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _failed = false;
      _version = desired;
    });
    try {
      final repo = services.bible.repository;
      final editions = _editions.isEmpty
          ? await repo.fetchEditions()
          : _editions;
      final version =
          editions.where((e) => e.id == desired).firstOrNull ?? editions.first;
      final books = await repo.fetchBooks(version.id);
      final initial = widget.initial;
      final book =
          books
              .where(
                (b) =>
                    version.id == initial?.version && b.id == initial?.bookId,
              )
              .firstOrNull ??
          books.first;
      if (!mounted || generation != _generation) return;
      setState(() {
        _editions = editions;
        _version = version.id;
        _books = books;
        _book = book;
        _chapter =
            initial != null &&
                version.id == initial.version &&
                book.id == initial.bookId &&
                initial.chapter <= book.chapters
            ? initial.chapter
            : 1;
        _loading = false;
      });
    } catch (_) {
      if (mounted && generation == _generation) {
        setState(() {
          _failed = true;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final book = _book;
    return SheetBody(
      children: [
        SheetHeader(
          kicker: l10n.circleReadingTitle,
          title: l10n.circleReadingChoose,
        ),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (_failed) ...[
          Text(l10n.loadFailedBody),
          AppButton(
            label: l10n.loadFailedRetry,
            onPressed: () => _load(_version),
          ),
        ] else if (book != null) ...[
          DropdownButton<String>(
            key: const Key('reading-version'),
            isExpanded: true,
            value: _version,
            items: [
              for (final edition in _editions)
                DropdownMenuItem(value: edition.id, child: Text(edition.fullName(l10n))),
            ],
            onChanged: (value) {
              if (value != null) _load(value);
            },
          ),
          DropdownButton<Book>(
            key: const Key('reading-book'),
            isExpanded: true,
            value: book,
            items: [
              for (final b in _books)
                DropdownMenuItem(value: b, child: Text(b.name)),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _book = value;
                  _chapter = 1;
                });
              }
            },
          ),
          DropdownButton<int>(
            key: const Key('reading-chapter'),
            isExpanded: true,
            value: _chapter,
            items: [
              for (var n = 1; n <= book.chapters; n++)
                DropdownMenuItem(
                  value: n,
                  child: Text(l10n.bibleChapterLabelPlain(n)),
                ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _chapter = value);
            },
          ),
          AppButton(
            key: const Key('reading-confirm'),
            label: l10n.genericSave,
            onPressed: () {
              if (_submitted) return;
              _submitted = true;
              Navigator.of(
                context,
              ).pop((version: _version!, bookId: book.id, chapter: _chapter));
            },
          ),
        ],
      ],
    );
  }
}
