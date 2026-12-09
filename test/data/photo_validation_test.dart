import 'dart:io';

import 'package:alacena/data/media/photo_validator.dart';
import 'package:alacena/domain/validation/input_validation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  late Directory directory;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('alacena-photo-test-');
  });

  tearDown(() async {
    if (await directory.exists()) await directory.delete(recursive: true);
  });

  test('accepts a decodable PNG', () async {
    final file = File('${directory.path}${Platform.pathSeparator}valid.png');
    await file.writeAsBytes(img.encodePng(img.Image(width: 2, height: 2)));

    expect((await validatePhotoFile(file)).isValid, isTrue);
  });

  test('rejects unsupported, corrupt, and oversized files', () async {
    final unsupported = File(
      '${directory.path}${Platform.pathSeparator}unsupported.txt',
    );
    await unsupported.writeAsString('not an image');
    expect(
      (await validatePhotoFile(unsupported)).code,
      InputValidationCode.photoUnsupported,
    );

    final corrupt = File(
      '${directory.path}${Platform.pathSeparator}corrupt.png',
    );
    await corrupt.writeAsBytes([
      0x89,
      0x50,
      0x4e,
      0x47,
      0x0d,
      0x0a,
      0x1a,
      0x0a,
      0x00,
    ]);
    expect(
      (await validatePhotoFile(corrupt)).code,
      InputValidationCode.photoUnreadable,
    );

    final oversized = File(
      '${directory.path}${Platform.pathSeparator}oversized.png',
    );
    await oversized.writeAsBytes(List<int>.filled(100, 0));
    expect(
      (await validatePhotoFile(oversized, maxBytes: 16)).code,
      InputValidationCode.photoTooLarge,
    );
  });
}
