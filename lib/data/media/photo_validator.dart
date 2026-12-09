import 'dart:io';

import 'package:image/image.dart' as img;

import '../../domain/validation/input_validation.dart';

Future<ValidationResult> validatePhotoFile(
  File file, {
  int maxBytes = 5 * 1024 * 1024,
}) async {
  final length = await file.length();
  if (length > maxBytes) {
    return ValidationResult.failure(
      InputValidationCode.photoTooLarge,
      parameters: {'max': (maxBytes / (1024 * 1024)).ceil()},
    );
  }
  final bytes = await file.readAsBytes();
  final isJpeg =
      bytes.length >= 3 &&
      bytes[0] == 0xff &&
      bytes[1] == 0xd8 &&
      bytes[2] == 0xff;
  final isPng =
      bytes.length >= 8 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4e &&
      bytes[3] == 0x47 &&
      bytes[4] == 0x0d &&
      bytes[5] == 0x0a &&
      bytes[6] == 0x1a &&
      bytes[7] == 0x0a;
  final isWebP =
      bytes.length >= 12 &&
      String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
      String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP';
  if (!isJpeg && !isPng && !isWebP) {
    return const ValidationResult.failure(InputValidationCode.photoUnsupported);
  }
  try {
    final decoder = img.findDecoderForData(bytes);
    final info = decoder?.startDecode(bytes);
    if (decoder == null ||
        info == null ||
        info.width * info.height > 40000000 ||
        decoder.decodeFrame(0) == null) {
      return const ValidationResult.failure(
        InputValidationCode.photoUnreadable,
      );
    }
  } on FormatException {
    return const ValidationResult.failure(InputValidationCode.photoUnreadable);
  } on img.ImageException {
    return const ValidationResult.failure(InputValidationCode.photoUnreadable);
  } on RangeError {
    return const ValidationResult.failure(InputValidationCode.photoUnreadable);
  }
  return ValidationResult.success;
}
