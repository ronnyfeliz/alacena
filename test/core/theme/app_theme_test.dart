import 'package:alacena/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('light and dark semantic text colors meet AA contrast', () {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      final scheme = theme.colorScheme;
      expect(
        _contrast(scheme.primary, scheme.onPrimary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(scheme.secondary, scheme.onSecondary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(scheme.error, scheme.onError),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(scheme.surface, scheme.onSurface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(scheme.surfaceContainerHighest, scheme.onSurfaceVariant),
        greaterThanOrEqualTo(4.5),
      );
    }
  });

  test('input decoration has visible focused and error borders', () {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      final decoration = theme.inputDecorationTheme;
      expect(decoration.enabledBorder, isA<OutlineInputBorder>());
      expect(decoration.focusedBorder?.borderSide.width, greaterThan(1));
      expect(decoration.errorBorder?.borderSide.width, greaterThan(1));
      expect(
        _contrast(
          decoration.focusedBorder!.borderSide.color,
          decoration.fillColor!,
        ),
        greaterThanOrEqualTo(3),
      );
      expect(
        _contrast(
          decoration.errorBorder!.borderSide.color,
          decoration.fillColor!,
        ),
        greaterThanOrEqualTo(3),
      );
    }
  });
}

double _contrast(Color foreground, Color background) {
  final first = foreground.computeLuminance();
  final second = background.computeLuminance();
  final lighter = first > second ? first : second;
  final darker = first > second ? second : first;
  return (lighter + 0.05) / (darker + 0.05);
}
