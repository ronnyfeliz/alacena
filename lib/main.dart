import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/backup/backup_scheduler.dart';
import 'data/logging/local_error_logger.dart';
import 'l10n/app_localizations.dart';

void main() {
  runZonedGuarded(
    () async {
      final binding = WidgetsFlutterBinding.ensureInitialized();
      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        unawaited(
          LocalErrorLogger.record(
            details.exception,
            details.stack ?? StackTrace.current,
          ),
        );
      };
      PlatformDispatcher.instance.onError = (error, stackTrace) {
        unawaited(LocalErrorLogger.record(error, stackTrace));
        return false;
      };
      ErrorWidget.builder = (details) => Builder(
        builder: (context) {
          unawaited(
            LocalErrorLogger.record(
              StateError('ALA-UI-001: ${details.exception}'),
              details.stack ?? StackTrace.current,
            ),
          );
          return Material(
            color: Theme.of(context).colorScheme.surface,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 44),
                    const SizedBox(height: 12),
                    Text(
                      AppLocalizations.of(
                            context,
                          )?.loadingFailed('ALA-UI-001') ??
                          'No fue posible cargar esta información. Inténtalo de nuevo.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: retryAppNavigation,
                      icon: const Icon(Icons.refresh),
                      label: Text(
                        AppLocalizations.of(context)?.retry ?? 'Reintentar',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
      FlutterNativeSplash.preserve(widgetsBinding: binding);
      await initializeDateFormatting();
      try {
        await const BackupScheduler().initialize();
      } catch (error, stackTrace) {
        await LocalErrorLogger.record(error, stackTrace);
        try {
          final preferences = await SharedPreferences.getInstance();
          await preferences.setString(
            automaticBackupLastErrorKey,
            'ALA-BK-002',
          );
        } catch (preferenceError, preferenceStackTrace) {
          await LocalErrorLogger.record(preferenceError, preferenceStackTrace);
        }
      } finally {
        FlutterNativeSplash.remove();
      }
      runApp(const ProviderScope(child: AlacenaApp()));
    },
    (error, stackTrace) {
      unawaited(LocalErrorLogger.record(error, stackTrace));
    },
  );
}
