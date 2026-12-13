import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final arbDir = Directory('lib/l10n');
  final templateFile = File('${arbDir.path}/app_en.arb');
  final template = jsonDecode(templateFile.readAsStringSync()) as Map<String, dynamic>;
  final templateKeys = template.keys.where((k) => !k.startsWith('@')).toSet();

  const locales = ['ko', 'es', 'tl', 'ja'];

  test('the English template has at least the keys this app ships with', () {
    expect(templateKeys, isNotEmpty);
  });

  for (final locale in locales) {
    test('app_$locale.arb has a translation for every English key, with no extra keys', () {
      final file = File('${arbDir.path}/app_$locale.arb');
      final catalog = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final catalogKeys = catalog.keys.where((k) => !k.startsWith('@')).toSet();

      final missing = templateKeys.difference(catalogKeys);
      final extra = catalogKeys.difference(templateKeys);

      expect(missing, isEmpty, reason: 'app_$locale.arb is missing: $missing');
      expect(extra, isEmpty, reason: 'app_$locale.arb has keys not in the English template: $extra');
    });

    test('app_$locale.arb has no empty message values', () {
      final file = File('${arbDir.path}/app_$locale.arb');
      final catalog = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;

      final empty = catalog.entries.where((e) => !e.key.startsWith('@') && (e.value as String).trim().isEmpty).map((e) => e.key).toList();

      expect(empty, isEmpty, reason: 'app_$locale.arb has empty values for: $empty');
    });

    test('app_$locale.arb mentions every declared placeholder of every message', () {
      final file = File('${arbDir.path}/app_$locale.arb');
      final catalog = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;

      final mismatches = <String>[];
      for (final key in templateKeys) {
        final metadata = template['@$key'] as Map<String, dynamic>?;
        final placeholders = (metadata?['placeholders'] as Map<String, dynamic>?)?.keys ?? const <String>[];
        final translatedMessage = catalog[key] as String;
        final missing = placeholders.where((name) => !translatedMessage.contains(name)).toList();
        if (missing.isNotEmpty) {
          mismatches.add('$key: missing $missing');
        }
      }

      expect(mismatches, isEmpty, reason: 'app_$locale.arb placeholder mismatches: $mismatches');
    });
  }
}
