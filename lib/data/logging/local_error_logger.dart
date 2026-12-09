import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class LocalErrorLogger {
  const LocalErrorLogger._();

  static const _maxFileBytes = 128 * 1024;
  static const _logFileName = 'alacena_errors.log';

  static Future<File?> latestFile() async {
    final directory = await getApplicationSupportDirectory();
    final file = File(p.join(directory.path, _logFileName));
    return await file.exists() ? file : null;
  }

  static Future<void> record(Object error, StackTrace stackTrace) async {
    try {
      final directory = await getApplicationSupportDirectory();
      await directory.create(recursive: true);
      final log = File(p.join(directory.path, _logFileName));
      final record =
          '${DateTime.now().toUtc().toIso8601String()} '
          '${error.runtimeType}\n$stackTrace\n';
      final encodedRecord = utf8.encode(record);
      final boundedRecord = encodedRecord.length > _maxFileBytes
          ? utf8.decode(
              encodedRecord.sublist(encodedRecord.length - _maxFileBytes),
              allowMalformed: true,
            )
          : record;
      if (await log.exists() &&
          await log.length() + utf8.encode(boundedRecord).length >
              _maxFileBytes) {
        final oldest = File('${log.path}.2');
        final previous = File('${log.path}.1');
        if (await oldest.exists()) await oldest.delete();
        if (await previous.exists()) await previous.rename(oldest.path);
        await log.rename(previous.path);
      }
      await log.writeAsString(
        boundedRecord,
        mode: FileMode.append,
        flush: true,
      );
    } catch (loggingError, loggingStack) {
      developer.log(
        'Could not write the local diagnostic log.',
        name: 'alacena.errors',
        error: loggingError,
        stackTrace: loggingStack,
      );
    }
  }
}
