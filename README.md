<div align="center">

<img src="assets/branding/alacena_banner.png" alt="Banner oficial de Alacena" width="100%" />

<br /><br />

<img src="assets/branding/alacena_logo.png" alt="Logo oficial de Alacena" width="128" />

# Alacena

**Aplicación móvil offline para gestionar despensa, compras, recetas, básicos del hogar y electrodomésticos de cocina.**

Desarrollada por **Innovatech** · [innovatech1801.netlify.app](https://innovatech1801.netlify.app/)

[![Versión](https://img.shields.io/badge/versión-1.0.0%2B1-5A8F3D)]()
[![Licencia](https://img.shields.io/badge/licencia-Apache--2.0-blue)](LICENSE)
[![Plataforma](https://img.shields.io/badge/plataforma-Android%20%7C%20Flutter-0077B6)]()
[![Idiomas](https://img.shields.io/badge/idiomas-22-D97724)]()
[![Privacidad](https://img.shields.io/badge/modo-100%25%20Offline-2E6F40)]()

</div>

---

## ¿Qué es Alacena?

**Alacena** es una aplicación Flutter diseñada para Android que permite organizar el inventario del hogar sin conexión a internet, sin anuncios y sin envío de datos a servidores externos. Todo el inventario, fotografías, historial de compras, recetas y respaldos permanecen almacenados localmente en el dispositivo del usuario.

### Problema que resuelve y objetivo

En el día a día resulta común olvidar qué alimentos hay disponibles en casa, comprar artículos duplicados o dejar que productos frescos venzan por falta de visibilidad. El objetivo de Alacena es ayudar a las familias a controlar existencias reales, reducir el desperdicio, planificar compras y decidir rápidamente qué preparar con lo que ya tienen en la cocina.

---

## Funcionalidades principales

* **Inventario de Despensa:** registro, edición, búsqueda multitoken, filtros por estado (*disponible*, *agotado*, *por vencer*) y categoría, ajuste rápido de cantidades, notas, ubicación y fotografías locales con visor ampliable.
* **Registro rápido unificado:** catálogo rápido optimizado (`QuickCatalogScreen`) para agregar o retirar alimentos en **Despensa** y **Compras** desde una misma vista con actualización instantánea y búsqueda por nombre o alias.
* **Lista de compras e historial:** administración de artículos pendientes, marcado transaccional como *comprado* (con traslado a despensa), reversión segura de compras, historial agrupado e **exportación local en formato JSON y TXT**.
* **Básicos asumidos:** control organizado por categorías de ingredientes esenciales del hogar.
* **Catálogo de platillos y recetas personalizadas:** catálogo local con **326 platillos** (con variantes agrupadas), sugerencias inteligentes según disponibilidad en despensa (`Ideal` y `Aleatorio`), emparejamiento de preparaciones y editor completo para crear o modificar recetas propias.
* **Electrodomésticos de cocina:** secciones *Completa Tu Cocina* y *Mis equipos* basadas en un catálogo de **19 electrodomésticos**, con cantidad, compatibilidad de platillos y campos opcionales de marca, precio y tiempo de uso.
* **Centro de notificaciones inteligentes y alertas Android:** generación local de avisos por vencimiento próximo, productos vencidos, productos agotados, stock bajo y recordatorios de respaldo, con marcado **individual** y **masivo** como leídas y notificaciones locales nativas de Android configurables.
* **Respaldos locales `.alacena`:** creación, exportación, restauración verificada y programación automática (`WorkManager`) en archivos ZIP con base SQLite, fotografías adjuntas, manifiesto e integridad SHA-256.
* **Audio, apariencia e internacionalización:** sistema global de **7 efectos de sonido** con control de volumen e interruptor individual, temas claro/oscuro y soporte completo en **22 idiomas** (incluyendo RTL para árabe).

---

## Tecnologías utilizadas

| Área | Tecnología / Paquete |
| :--- | :--- |
| Framework y lenguaje | Flutter & Dart (`SDK ^3.12.0`), Material 3 |
| Estado y navegación | `flutter_riverpod`, `go_router` |
| Base de datos y almacenamiento | `sqflite` (SQLite esquema v9), `sqflite_common_ffi` (pruebas), `shared_preferences`, `path_provider` |
| Notificaciones y tareas en segundo plano | `flutter_local_notifications`, `workmanager`, `timezone`, `flutter_timezone`, `permission_handler` |
| Multimedia, archivos e integridad | `image_picker`, `image`, `audioplayers`, `archive`, `crypto`, `file_picker`, `share_plus` |
| Internacionalización y utilidades | `flutter_localizations`, `intl`, `uuid`, `url_launcher`, `package_info_plus`, `characters` |
| Compilación Android | Gradle Kotlin DSL (`compileSdk 37`, Java 17), `flutter_launcher_icons`, `flutter_native_splash` |

---

## Arquitectura general y estructura del proyecto

La aplicación sigue una separación limpia por capas (`domain`, `data`, `presentation`, `core`, `l10n`):

```text
alacena/
├── android/                        # Configuración nativa Android (Gradle KTS, manifiesto, recursos)
│   ├── app/build.gradle.kts        # Configuración de compilación y firma condicional (key.properties)
│   ├── key.properties.example      # Plantilla de ejemplo para configuración de firma local
│   └── local.properties.example    # Plantilla de ejemplo para rutas locales de Android/Flutter SDK
├── assets/
│   ├── appliances/                 # Fotografías y créditos de electrodomésticos
│   ├── branding/                   # Logotipos, banners e íconos oficiales de Alacena e Innovatech
│   ├── data/                       # dishes.json (326 platillos), food_catalog_i18n.json (235), food_assets.json (221)
│   ├── dishes/                     # Catálogo visual de platillos y registro de fuentes (SOURCES.md)
│   ├── food/                       # Imágenes de alimentos organizadas por categoría y _sources/CREDITOS.txt
│   ├── fonts/                      # Tipografía Nunito
│   └── sounds/                     # Efectos de audio y CREDITS.txt
├── lib/
│   ├── core/theme/                 # Sistema visual, colores de marca y Material 3 (app_theme.dart)
│   ├── data/                       # SQLite (v9), repositorios locales, backups, audio, logs y notificaciones
│   ├── domain/                     # Modelos, contratos, categorización, motores de sugerencia y validación
│   ├── l10n/                       # 22 archivos ARB + generated_ext/ para textos extendidos en 22 idiomas
│   ├── presentation/               # Providers Riverpod, pantallas y componentes reutilizables
│   ├── app.dart                    # Navegación GoRouter y vistas principales
│   └── main.dart                   # Arranque seguro y manejo global de errores locales
├── test/                           # Suite de pruebas unitarias, base de datos, l10n y widgets
├── analysis_options.yaml           # Reglas de análisis estático (flutter_lints)
├── CHANGELOG.md
├── CONTRIBUTING.md
├── l10n.yaml                       # Generación de AppLocalizations a partir de app_es.arb
├── pubspec.lock
├── pubspec.yaml
└── SECURITY.md
```

---

## Requisitos para desarrollo

* **Flutter SDK** estable (con Dart `^3.12.0` incluido).
* **Android Studio / Android SDK** (Android SDK Platform 37 recomendado y licencias aceptadas mediante `flutter doctor --android-licenses`).
* **Java Development Kit (JDK) 17** para compilación Android Gradle.
* Un emulador o dispositivo Android físico con depuración USB habilitada (opcional para ejecución en vivo).

---

## Instalación y configuración del entorno

1. **Clonar el repositorio:**
   ```bash
   git clone https://github.com/ronnyfeliz/alacena.git
   cd alacena
   ```

2. **Instalar dependencias y generar archivos de localización:**
   ```bash
   flutter pub get
   flutter gen-l10n
   ```

3. **Configuración local opcional (no versionada):**
   * `android/local.properties`: normalmente lo genera automáticamente `flutter pub get`. Puedes usar [android/local.properties.example](android/local.properties.example) como referencia para `sdk.dir` y `flutter.sdk`.
   * **Firma de distribución (`release`):** este repositorio no incluye keystores ni contraseñas. Para firmar builds de lanzamiento localmente, copia [android/key.properties.example](android/key.properties.example) a `android/key.properties` y apunta `storeFile` a tu archivo `.jks` almacenado fuera del repositorio. Si `android/key.properties` no existe, Gradle usa firma `debug` únicamente para pruebas locales.

Alacena no utiliza `.env`, API keys, backend remoto ni credenciales de servicios en la nube.

---

## Ejecución, pruebas y compilación

### Análisis estático y pruebas automatizadas

```bash
flutter analyze --no-pub
flutter test --no-pub -j 2
```

> Nota: Las pruebas cubren lógica de dominio, migraciones y consultas SQLite (mediante `sqflite_common_ffi`), copias `.alacena`, validación de entrada, notificaciones, audio, cobertura de los 22 locales y flujos UI de extremo a extremo.

### Ejecución en modo desarrollo

```bash
flutter run
```

### Compilación de distribución Android

```bash
# Generar APK de distribución
flutter build apk --release

# Generar Android App Bundle (Google Play)
flutter build appbundle --release
```

Los artefactos resultantes se generan en `build/app/outputs/flutter-apk/app-release.apk` y `build/app/outputs/bundle/release/app-release.aab`.

---

## Estado del proyecto

* **Versión actual:** `1.0.0+1` (`versionName: 1.0.0`, `versionCode: 1`).
* **Plataforma activa configurada:** Android (`net.innovatech.alacena`), manteniendo capas `domain` y `data` desacopladas para futuras expansiones.
* **Verificación actual:** análisis estático limpio y suite completa de pruebas en verde.

---

## Desarrollado por Innovatech

<div align="center">

<img src="assets/branding/innovatech_logo.png" alt="Logo oficial de Innovatech" width="160" />

</div>

* **Sitio web oficial:** [https://innovatech1801.netlify.app/](https://innovatech1801.netlify.app/)
* **Correo electrónico:** [innovatech.1801@gmail.com](mailto:innovatech.1801@gmail.com)
* **Teléfono:** `+1 809-756-0288`

---

## Documentación adicional y créditos

* Licencia de código abierto: [LICENSE](LICENSE) (`Apache License 2.0`)
* Aviso obligatorio de atribución: [NOTICE](NOTICE)
* Guía para colaboradores: [CONTRIBUTING.md](CONTRIBUTING.md)
* Política de privacidad local y reporte de seguridad: [SECURITY.md](SECURITY.md)
* Historial de cambios: [CHANGELOG.md](CHANGELOG.md)
* Atribuciones de fuentes visuales y audio incluidas en el paquete:
  * Alimentos: [assets/food/_sources/CREDITOS.txt](assets/food/_sources/CREDITOS.txt)
  * Platillos y licencias pendientes de verificación editorial: [assets/dishes/SOURCES.md](assets/dishes/SOURCES.md) y [assets/dishes/catalog/CREDITS.txt](assets/dishes/catalog/CREDITS.txt)
  * Electrodomésticos: [assets/appliances/CREDITS.txt](assets/appliances/CREDITS.txt)
  * Efectos de sonido: [assets/sounds/CREDITS.txt](assets/sounds/CREDITS.txt)
  * Tipografía: fuente `Nunito` incluida localmente en `assets/fonts/`.

---

## Licencia y atribución obligatoria

El código fuente de **Alacena** es **Open Source** y se distribuye bajo la **[Apache License 2.0](LICENSE)** (`Copyright 2026 Innovatech`).

Puedes usar, estudiar, modificar, redistribuir o tomar este proyecto como **base para desarrollar un proyecto nuevo o derivado**, siempre que cumplas con las condiciones establecidas en `LICENSE` y [NOTICE](NOTICE):

1. **Atribución obligatoria:** debes otorgar crédito claro y visible a **Innovatech** como autor original de **Alacena** (`https://github.com/ronnyfeliz/alacena` · `https://innovatech1801.netlify.app/`) e incluir copia íntegra de los archivos [LICENSE](LICENSE) y [NOTICE](NOTICE).
2. **Registro de modificaciones:** en cualquier archivo que modifiques debes indicar de forma visible que realizaste cambios respecto al proyecto original.
3. **Protección de marca:** la licencia de código no autoriza utilizar el nombre comercial, logotipos oficiales o identidad visual de **Innovatech** o **Alacena** para respaldar o promocionar proyectos derivados (Apache-2.0, Sección 6).
4. **Recursos de terceros:** las fotografías, recetas, sonidos y fuentes de terceros mantienen sus propias licencias y créditos documentados en `assets/`.
