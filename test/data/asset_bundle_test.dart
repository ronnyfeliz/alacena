import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Guards the shipped image catalog: every image referenced by the seed data
/// must exist on disk and be included in the Flutter asset bundle. Flutter does
/// not bundle directories recursively, so a missing `pubspec.yaml` entry means
/// the picture silently fails to load on the device.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('dish images missing from earlier builds now load', () async {
    // These four directories were missing from `pubspec.yaml`, so the device
    // showed no photo even though the database rows were correct.
    const paths = [
      'assets/dishes/catalog/lunch/ensaladas/lunch-ensaladas-ensalada-de-aguacate.webp',
      'assets/dishes/catalog/lunch/ensaladas/lunch-ensaladas-ensalada-malaguena-desktop.jpg',
      'assets/dishes/catalog/lunch/ensaladas/lunch-ensaladas-ensalada-rusa-desktop.jpg',
      'assets/dishes/catalog/desserts/arroz-con-leche/desserts-arroz-con-leche.jpg',
    ];
    for (final path in paths) {
      final data = await rootBundle.load(path);
      expect(data.lengthInBytes, greaterThan(1000), reason: path);
    }
  });

  test('dish and food images are declared as Flutter assets', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final declared = RegExp(r'^\s*-\s+(assets/\S+)', multiLine: true)
        .allMatches(pubspec)
        .map((m) => m.group(1)!.replaceAll('\\', '/'))
        .map(
          (path) =>
              path.endsWith('/') ? path.substring(0, path.length - 1) : path,
        )
        .toSet();

    bool isBundled(String path) {
      final normalized = path.replaceAll('\\', '/');
      if (declared.contains(normalized)) return true;
      final slash = normalized.lastIndexOf('/');
      if (slash <= 0) return false;
      return declared.contains(normalized.substring(0, slash));
    }

    final missing = <String>[];

    void check(String label, Object? image) {
      if (image is! String || image.isEmpty) return;
      if (!File(image).existsSync()) {
        missing.add('$label: file not found ($image)');
        return;
      }
      if (!isBundled(image)) {
        missing.add('$label: directory not declared in pubspec.yaml ($image)');
      }
    }

    final dishes =
        jsonDecode(File('assets/data/dishes.json').readAsStringSync())
            as List<Object?>;
    for (final dish in dishes.cast<Map<String, Object?>>()) {
      final content = dish['content'] as Map<String, Object?>?;
      final spanish = content?['es'] as Map<String, Object?>?;
      final name = spanish?['name'] ?? dish['id'];
      check('dish $name', dish['image']);
    }

    final foods =
        jsonDecode(File('assets/data/food_assets.json').readAsStringSync())
            as List<Object?>;
    for (final food in foods.cast<Map<String, Object?>>()) {
      final name = food['name'] ?? food['id'];
      check(
        'food $name',
        food['path'] ??
            food['image'] ??
            food['image_asset'] ??
            food['imageAsset'],
      );
    }

    expect(missing, isEmpty, reason: missing.join('\n'));
  });
}
