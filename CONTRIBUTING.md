# Guía de contribución — Alacena

Gracias por contribuir al desarrollo de **Alacena** (Innovatech). Para mantener la estabilidad, seguridad y coherencia del proyecto, ten en cuenta las siguientes pautas:

## Entorno y flujo de trabajo

1. Trabaja desde una rama descriptiva a partir de `main`.
2. Asegúrate de tener Flutter (`Dart ^3.12.0`) y Android SDK configurados.
3. Antes de abrir o fusionar cambios, ejecuta:
   ```bash
   flutter pub get
   flutter gen-l10n
   flutter analyze --no-pub
   flutter test --no-pub -j 2
   ```

## Reglas de calidad y arquitectura

* Respeta la separación entre capas (`lib/domain/`, `lib/data/`, `lib/presentation/`, `lib/core/`).
* **No incluyas secretos ni datos sensibles:** nunca agregues archivos `.jks`, `.keystore`, `android/key.properties`, `android/local.properties`, archivos `.env` con valores reales, bases de datos locales ni logs.
* **Localización (22 idiomas):** si agregas texto visible en la interfaz:
  * Actualiza los archivos ARB en `lib/l10n/` (con `app_es.arb` como base) o las tablas en `lib/l10n/generated_ext/`.
  * Mantén traducciones reales y sin marcadores `???` o fallbacks inadvertidos en los 22 idiomas admitidos (`es`, `en`, `pt`, `it`, `fr`, `ro`, `ru`, `ja`, `zh`, `ko`, `th`, `el`, `ar`, `sk`, `sv`, `fi`, `nb`, `de`, `da`, `cs`, `pl`, `zh_TW`).
  * Verifica la cobertura ejecutando `flutter test --no-pub test/l10n`.
* **Catálogo de alimentos y platillos:** cualquier nuevo alimento o recurso visual debe registrarse de forma idempotente (sin duplicados en migraciones/seeds) y documentar su fuente/licencia en `assets/food/_sources/CREDITOS.txt` o `assets/dishes/SOURCES.md`.
* **Bases de datos SQLite:** cualquier cambio de esquema debe incrementar `AppDatabase.schemaVersion` de forma segura e incluir pruebas de migración y persistencia en `test/data/`.

## Contacto

Para dudas técnicas o coordinación de aportes: **innovatech.1801@gmail.com**.
