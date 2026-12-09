import 'package:alacena/app.dart';
import 'package:alacena/data/notifications/notification_preferences.dart';
import 'package:alacena/l10n/app_localizations.dart';
import 'package:alacena/presentation/providers/app_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget appWith(Widget child) => ProviderScope(
    overrides: [
      notificationPreferencesProvider.overrideWith(
        (ref) async => const NotificationPreferences(),
      ),
    ],
    child: MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );

  testWidgets('notification settings show delivery and category controls', (
    tester,
  ) async {
    await tester.pumpWidget(appWith(const NotificationSettingsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Activar notificaciones'), findsOneWidget);
    expect(find.text('Solo notificación del sistema'), findsOneWidget);
    expect(find.text('Solo popup interno'), findsOneWidget);
    expect(find.text('Ambas'), findsOneWidget);
    expect(find.text('Vencimientos próximos'), findsOneWidget);
    expect(find.text('Productos agotándose'), findsOneWidget);
    expect(find.text('Recordatorios de compras'), findsOneWidget);
    expect(find.text('Actualizaciones de la aplicación'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Avisos importantes'), 400);
    expect(find.text('Avisos importantes'), findsOneWidget);
  });

  testWidgets('FAQ separates Alacena and Innovatech topics', (tester) async {
    await tester.pumpWidget(appWith(const FaqScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Preguntas frecuentes de Alacena'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Preguntas frecuentes de Innovatech'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Preguntas frecuentes de Innovatech'), findsOneWidget);
  });
}
