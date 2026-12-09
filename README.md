<div align="center">

<p>
  <strong>Idioma / Language:</strong>
  <a href="README.md"><strong>Español</strong></a> |
  <a href="README.en.md">English</a>
</p>

<img src="assets/branding/alacena_banner.png" alt="Banner oficial de Alacena" width="100%" />

<br /><br />

<img src="assets/branding/alacena_logo.png" alt="Logo oficial de Alacena" width="128" />

# Alacena

**Gestión inteligente de despensa, compras, recetas y electrodomésticos de cocina — 100 % offline, gratuita, sin anuncios y Open Source.**

Desarrollada por **[Innovatech](https://innovatech1801.netlify.app/)** · [Sitio web de Alacena](https://app-alacena.netlify.app/)

[![Versión](https://img.shields.io/badge/versión-1.0.0%2B1-2E7D4F)](#historial-del-proyecto)
[![Licencia](https://img.shields.io/badge/licencia-Apache--2.0-blue)](LICENSE)
[![Plataforma](https://img.shields.io/badge/plataforma-Android%20%7C%20Flutter-0077B6)](#tecnologías-utilizadas)
[![Modo](https://img.shields.io/badge/privacidad-100%25%20Offline%20%C2%B7%20Sin%20Anuncios-C8553D)](#objetivos-de-la-aplicación)
[![Idiomas](https://img.shields.io/badge/idiomas-22%20(con%20RTL)-D97724)](#funcionalidades-principales-de-la-versión-100)
[![Pruebas](https://img.shields.io/badge/pruebas%20v1.0.0-193%2F193%20aprobadas-2E7D4F)](#ejecución-pruebas-y-compilación)

<p>
  <a href="https://app-alacena.netlify.app/"><strong>Web Oficial</strong></a> ·
  <a href="https://github.com/ronnyfeliz/alacena/releases/tag/v1.0.0"><strong>Release v1.0.0</strong></a> ·
  <a href="https://shrinki.cc/F11W"><strong>Descargar APK v1.0.0</strong></a> ·
  <a href="https://youtu.be/AHp8xx-lXGE"><strong>Video Demo (YouTube)</strong></a> ·
  <a href="https://youtube.com/shorts/-Xr4Gtp39hU"><strong>Reel Promocional (Shorts)</strong></a>
</p>

</div>

---

## Tabla de contenidos

1. [Descripción general](#descripción-general)
2. [Objetivos de la aplicación](#objetivos-de-la-aplicación)
3. [Video demostrativo y Reel oficial](#video-demostrativo-y-reel-oficial)
4. [Funcionalidades principales de la versión 1.0.0](#funcionalidades-principales-de-la-versión-100)
5. [Galería de capturas de pantalla](#galería-de-capturas-de-pantalla)
6. [Tecnologías utilizadas](#tecnologías-utilizadas)
7. [Arquitectura general](#arquitectura-general)
8. [Estructura del proyecto](#estructura-del-proyecto)
9. [Instalación y configuración](#instalación-y-configuración)
10. [Ejecución, pruebas y compilación](#ejecución-pruebas-y-compilación)
11. [Roadmap — Future Development](#roadmap--future-development)
12. [Historial del proyecto](#historial-del-proyecto)
13. [Descarga de Alacena](#descarga-de-alacena)
14. [Información de Innovatech](#información-de-innovatech)
15. [Información del desarrollador](#información-del-desarrollador)
16. [Enlaces oficiales y documentación adicional](#enlaces-oficiales-y-documentación-adicional)

---

## Descripción general

**Alacena** (`net.innovatech.alacena`) es una aplicación móvil desarrollada con Flutter y Dart por **Innovatech** para administrar de forma integral el inventario de alimentos del hogar, los productos básicos asumidos, la lista de compras con historial y estadísticas, un catálogo gastronómico con raíz dominicana y el registro de electrodomésticos de cocina.

Su diseño parte de una premisa **100 % offline-first**: todo el almacenamiento relacional, las fotografías del usuario, los cálculos de sugerencia, los avisos de vencimiento o agotamiento y las copias de seguridad permanecen exclusivamente dentro del dispositivo Android. La compilación de distribución (`release`) ni siquiera declara el permiso `INTERNET` en su manifiesto, eliminando anuncios, cuentas obligatorias y telemetría externa.

> [!NOTE]
> **Transparencia sobre capacidades inteligentes:** Tal como se documenta dentro de la propia aplicación (`/ai-disclosure`), Alacena **no utiliza modelos de IA generativa ni servicios en la nube** en la versión `1.0.0`. Sus sugerencias de platillos, compatibilidad de equipos, maridaje de bebidas y alertas inteligentes funcionan mediante motores algorítmicos locales y deterministas ejecutados en milisegundos en el dispositivo.

---

## Objetivos de la aplicación

En la rutina doméstica resulta habitual perder visibilidad de lo que queda en la despensa o nevera, repetir compras innecesarias en el supermercado o descubrir alimentos vencidos por falta de control. **Alacena 1.0.0** resuelve esta necesidad con objetivos claros:

* **Visibilidad y ahorro diario:** centralizar existencias reales, ubicaciones, fechas de vencimiento y productos agotados para reducir desperdicios y compras duplicadas.
* **Agilidad en tienda y cocina:** alternar al instante entre **Despensa** y **Compras** desde un registro rápido visual y convertir compras completadas en inventario mediante una única transacción segura.
* **Aprovechamiento culinario real:** proponer preparaciones compatibles con los ingredientes y electrodomésticos disponibles en casa, añadiendo cualquier ingrediente faltante a la lista de compras con un toque.
* **Autonomía, portabilidad y gratuidad total:** operar sin conexión, sin muros de pago ni publicidad, protegiendo los datos mediante respaldos locales `.alacena` verificados por integridad **SHA-256**.
* **Identidad local y alcance internacional:** combinar unidades y gastronomía cotidiana dominicana (`libra`, `paquete`, `lata`, *Locrio Dominicano*, *Mangú*, *Habichuelas con Dulce*) con traducción completa en **22 idiomas** (incluido soporte RTL para árabe).

---

## Video demostrativo y Reel oficial

Puedes conocer el funcionamiento real de **Alacena 1.0.0** antes de instalarla mediante sus materiales audiovisuales oficiales y su sitio web interactivo:

| Recurso | Descripción | Enlace oficial |
| :--- | :--- | :--- |
| **Video demostrativo completo** | Recorrido detallado por Despensa, Básicos asumidos, Registro rápido, Compras, Platillos, Electrodomésticos y Notificaciones | [Ver en YouTube (`youtu.be/AHp8xx-lXGE`)](https://youtu.be/AHp8xx-lXGE) |
| **Reel promocional (9:16)** | Presentación vertical breve de las principales ventajas de Alacena para el día a día | [Ver en YouTube Shorts (`youtube.com/shorts/-Xr4Gtp39hU`)](https://youtube.com/shorts/-Xr4Gtp39hU) |
| **Landing page oficial** | Presentación comercial, arquitectura visual, documentos PDF y galería interactiva | [Visitar `app-alacena.netlify.app`](https://app-alacena.netlify.app/) |

---

## Funcionalidades principales de la versión 1.0.0

| Módulo | Capacidades verificadas en la versión `1.0.0` |
| :--- | :--- |
| **Despensa (`PantryScreen`)** | Alta, edición, vista de solo lectura y borrado lógico; **11 unidades canónicas y locales**; fechas de caducidad, ubicación y notas (`<= 300` grafemas); fotografías validadas (`<= 5 MB`); barra de resumen superior; filtro insensible a acentos; marcado como **agotado** (`quantity = 0`) preservando la condición de básico asumido; e historial de movimientos (`/pantry-movements`). |
| **Registro rápido (`QuickCatalogScreen`)** | Catálogo unificado sobre índice precomputado en memoria $O(1)$ (`221` activos gráficos en `food_assets.json` sobre un catálogo de `235` alimentos en `food_catalog_i18n.json` en `22` idiomas, incluida la adición de *Jalea*). Permite alternar instantáneamente entre **Despensa** y **Compras**, buscar por nombre o alias, limpiar la búsqueda con `X` y ampliar fotos (`1x–5x`). |
| **Básicos asumidos (`AssumedBasicsScreen`)** | Clasificación determinista automática (`FoodCategorizer`) en **12 categorías** (*Frutas*, *Vegetales y verduras*, *Carnes*, *Pescados y mariscos*, *Lácteos y derivados*, *Cereales y granos*, *Legumbres*, *Panadería y harinas*, *Aceites y grasas*, *Condimentos y especias*, *Bebidas* y *Otros alimentos*) con secciones colapsables, accesos rápidos e insignias circulares. |
| **Lista de compras, Historial y Estadísticas** | Lista con filtros, compras recurrentes (`/recurring-purchases`), marcado atómico como comprado (`markBought`) que actualiza la despensa e inserta registro en `purchase_history` dentro de la misma transacción SQLite, acción **Deshacer** con control optimista de conflictos, estadísticas por rangos (`5`, `15` y `30` días) y **exportación local en JSON y TXT**. |
| **Platillos, Recetas propias y Maridaje** | Catálogo local de **326 platillos**: **75 recetas completas** bilingües ES/EN con ingredientes enlazados al 100 %, pasos detallados, tiempo, porciones y **15 familias / 73 variantes** (como *Locrio Dominicano* y postres tradicionales), junto a **251 fichas ilustradas** marcadas transparentemente *en preparación*. Incluye buscador global con botón `X`, sugeridor *Ideal* y *Aleatorio*, filtro *Mis platillos*, maridaje en `6` perfiles (`PairingEngine`), editor de recetas (`RecipeEditorScreen`) y envío de faltantes a Compras. |
| **Electrodomésticos (`Mis equipos`)** | Catálogo de **18 tipos de electrodomésticos** (`kKitchenAppliancesCatalog`, ampliado con *Freezer* y *Bebedero*), sección *Completa Tu Cocina*, detección automática de compatibilidad estricta u opcional con recetas (`ApplianceEngine`), diálogos obligatorios de confirmación al eliminar y campos opcionales de **marca**, **precio (`RD$`)** y **tiempo de adquisición** (`Años` / `Meses`). |
| **Notificaciones y Audio UX** | Motor local (`SmartNotificationEngine`) de **8 categorías** con hitos de caducidad (`5..0` días antes y `+5/+10/+30` después), detección automática al marcar un alimento como agotado, control de lectura **individual** y **masiva** persistente, notificaciones nativas Android (`expiration_reminders`, `stock_alerts`, `POST_NOTIFICATIONS` en Android 13+) y **7 efectos sonoros** con volumen y antirrebote de `180 ms`. |
| **Respaldos `.alacena`, Apariencia e Idiomas** | Copias de seguridad ZIP locales (`manifest.json` + `alacena.sqlite` + fotografías validadas) con verificación **SHA-256**, `PRAGMA integrity_check` y protección anti-Zip-Bomb; backups automáticos vía `WorkManager` cada `6 h` según frecuencia configurada y retención de `1` a `30` copias; temas claro y oscuro Material Design 3; **22 idiomas** integrados; centro legal, ayuda y créditos en 7 categorías. |

---

## Galería de capturas de pantalla

Todas las capturas proceden directamente de [`docs/screenshots/`](docs/screenshots/) (organizadas a partir del paquete visual oficial de `1.0.0`, sin ediciones ni datos sensibles):

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/01-home.jpg" alt="Pantalla principal de Alacena" width="185" /><br />
      <sub><strong>Inicio</strong><br />Resumen de despensa, compras, notificaciones y sugerencia del día.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/02-pantry.jpg" alt="Despensa en Alacena" width="185" /><br />
      <sub><strong>Despensa</strong><br />Inventario con búsqueda, filtros y acceso a básicos y movimientos.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/03-quick-register.jpg" alt="Registro rápido unificado" width="185" /><br />
      <sub><strong>Registro rápido</strong><br />Cambio instantáneo entre Despensa y Compras con búsqueda O(1).</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/04-assumed-basics.jpg" alt="Básicos asumidos por categoría" width="185" /><br />
      <sub><strong>Básicos asumidos</strong><br />Clasificación en 12 categorías con secciones desplegables.</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/05-shopping-list.jpg" alt="Lista de compras" width="185" /><br />
      <sub><strong>Lista de compras</strong><br />Artículos por comprar, recurrentes y acceso directo a estadísticas.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/06-shopping-history.jpg" alt="Historial de compras" width="185" /><br />
      <sub><strong>Historial de compras</strong><br />Registro cronológico transaccional con reversión y exportación.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/07-shopping-stats.jpg" alt="Estadísticas de compras" width="185" /><br />
      <sub><strong>Estadísticas</strong><br />Métricas por períodos (5, 15 y 30 días) y productos frecuentes.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/08-dishes-catalog.jpg" alt="Catálogo de platillos" width="185" /><br />
      <sub><strong>Platillos</strong><br />Sugerencias Ideal/Aleatorio, filtro Mis platillos y búsqueda global.</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/09-dish-detail.jpg" alt="Detalle de platillo Tostones con Ajo" width="185" /><br />
      <sub><strong>Detalle de platillo</strong><br />Coincidencia con despensa, variantes y agregado de faltantes.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/10-appliances.jpg" alt="Gestión de electrodomésticos" width="185" /><br />
      <sub><strong>Electrodomésticos</strong><br />Mis equipos con marca, precio y antigüedad opcionales.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/11-notifications.jpg" alt="Centro de notificaciones" width="185" /><br />
      <sub><strong>Centro de notificaciones</strong><br />Alertas por categoría con estado individual leído/pendiente.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/12-settings.jpg" alt="Ajustes e información institucional" width="185" /><br />
      <sub><strong>Ajustes</strong><br />Tema, idioma, sonidos, copias .alacena y soporte Innovatech.</sub>
    </td>
  </tr>
</table>

---

## Tecnologías utilizadas

| Categoría | Tecnología / Paquete (verificado en `pubspec.yaml` / `pubspec.lock`) | Función en Alacena |
| :--- | :--- | :--- |
| **Lenguaje principal** | Dart SDK (`^3.12.0`) | Lógica de dominio, capa de datos, estado reactivo e interfaz Flutter. |
| **Framework UI y diseño** | Flutter SDK (`>=3.44.0`), Material Design 3 | Interfaz fluida con tema claro/oscuro, fuente local `Nunito` y soporte responsivo. |
| **Estado y navegación** | `flutter_riverpod` `3.5.0`, `go_router` `18.1.4` | Gestión de estado reactiva y árbol declarativo de **32 rutas** con shell persistente. |
| **Persistencia local** | `sqflite` `2.4.6`, `shared_preferences` `2.5.6`, `path_provider` `2.1.6` | Base SQLite `alacena.db` (esquema v9 en modo WAL) y preferencias persistentes. |
| **Notificaciones y segundo plano** | `flutter_local_notifications` `23.0.4`, `workmanager` `0.10.10`, `timezone` `0.11.2`, `flutter_timezone` `5.1.1`, `permission_handler` `13.0.2` | Canales Android nativos, solicitud de permiso `POST_NOTIFICATIONS` y backups periódicos. |
| **Multimedia, archivos e integridad** | `image_picker` `1.2.4`, `image` `4.13.1`, `audioplayers` `6.8.1`, `archive` `4.7.1`, `crypto` `3.0.8`, `file_picker` `13.4.1`, `share_plus` `13.3.1` | Validación binaria de fotos (`<= 5 MB`), 7 efectos sonoros y paquetes ZIP `.alacena` con SHA-256. |
| **Localización y utilidades** | `flutter_localizations`, `intl` `0.20.2`, `uuid` `4.6.0`, `url_launcher` `6.3.3`, `package_info_plus` `10.2.2`, `characters` `1.4.1` | 22 idiomas (`AppLocalizations` + `ExtL10n`), conteo por grafemas y enlaces externos voluntarios. |
| **Compilación y pruebas** | Gradle `9.3.1`, AGP `9.1.1`, Kotlin `2.3.20`, Java `17`, `compileSdk 37`, `flutter_lints` `6.0.0`, `sqflite_common_ffi` `2.4.7`, `flutter_launcher_icons`, `flutter_native_splash` | Empaquetado APK/AAB firmado (`key.properties` condicional), análisis estático y 41 suites de prueba en escritorio. |

*(En total: **26** dependencias directas de ejecución y **4** de desarrollo, resolviendo **161** paquetes totales bloqueados en [`pubspec.lock`](pubspec.lock)).*

---

## Arquitectura general

Alacena implementa una arquitectura estratificada **Layered Offline-First** que separa estrictamente las reglas de negocio puras de la persistencia SQLite y los adaptadores de plataforma Android:

```text
+-------------------------------------------------------------------+
|               CAPA PRESENTATION (lib/presentation/, app.dart)     |
|  - Pantallas y GoRouter (32 rutas, StatefulShellRoute + Rail)     |
|  - Providers Riverpod (app, appliances, smart_notifications)      |
|  - Componentes compartidos: AppDialogs, AppToast, ImageViewer     |
+---------------------------------+---------------------------------+
                                  | Contratos e interfaces
                                  v
+-------------------------------------------------------------------+
|                   CAPA DOMAIN (lib/domain/)                       |
|  - Entidades inmutables y validadores (InputValidation, grafemas) |
|  - Motores locales: SuggestionEngine, PairingEngine,              |
|    ApplianceEngine, SmartNotificationEngine, FoodCategorizer      |
|  - Contratos abstractos de repositorio (repositories.dart)        |
+---------------------------------+---------------------------------+
                                  | Implementaciones concretas
                                  v
+-------------------------------------------------------------------+
|                    CAPA DATA & PLATFORM (lib/data/)               |
|  - AppDatabase (SQLite WAL schemaVersion = 9, 9 tablas,           |
|    4 triggers, 7 índices, _AsyncMutex + background isolation)     |
|  - LocalRepositories (transacciones ACID: markBought & reversión) |
|  - BackupService (.alacena SHA-256), SoundEffects, LocalErrorLog  |
|  - ExpirationNotifications (canales Android 13+)                  |
+-------------------------------------------------------------------+
  Transversal (lib/core/ + lib/l10n/): AppTheme Material 3 & 22 L10n
```

### Aspectos clave de ingeniería verificados

* **Concurrencia segura entre UI y `WorkManager`:** `AppDatabase.background()` utiliza una conexión aislada (`singleInstance: false`) con serialización por `_AsyncMutex`, archivo `.lock` entre procesos y reapertura automática, evitando condiciones de carrera `database_closed` al programar respaldos en segundo plano.
* **Integridad SQLite (`schemaVersion = 9`):** 9 tablas principales (`ingredients`, `ingredient_aliases`, `pantry_items`, `shopping_items`, `purchase_history`, `dishes`, `dish_ingredients`, `assumed_basics`, `notification_events`) con modo WAL, claves foráneas activas, borrado lógico (`deleted_at`) y triggers v9 que permiten existencias en cero en Despensa manteniendo cantidad estrictamente positiva en Lista de compras.
* **Rendimiento optimizado:** consultas SQLite consolidadas por lotes (`327 -> 2` en carga de platillos; `221 -> 2` en catálogo alimentario), caché de inicialización `ensureSeeded()` e índice $O(1)$ en Registro rápido con normalización memoizada (`Expando`).
* **Superficie de seguridad y privacidad:** `android:allowBackup="false"`, cero permiso `INTERNET` en APK/AAB `release`, preservación de `@drawable/ic_stat_alacena` frente a `R8` (`android/app/src/main/res/raw/keep.xml`), bitácora rotativa privada (`alacena_errors.log`) y protección global de arranque en [`lib/main.dart`](lib/main.dart) (`runZonedGuarded` + `ErrorWidget` controlado `ALA-UI-001`).

---

## Estructura del proyecto

```text
alacena/
├── android/                            # Proyecto nativo Android (Gradle Kotlin DSL, Java 17, compileSdk 37)
│   ├── app/build.gradle.kts            # Configuración de compilación y firma condicional (key.properties)
│   ├── app/src/main/AndroidManifest.xml# Permisos mínimos (sin INTERNET) y receptores locales
│   ├── app/src/main/res/raw/keep.xml   # Regla R8 para conservar @drawable/ic_stat_alacena en release
│   ├── key.properties.example          # Plantilla no sensible para firma release local
│   └── local.properties.example        # Plantilla de rutas Android/Flutter SDK
├── assets/
│   ├── appliances/                     # 18 fotografías de electrodomésticos + CREDITS.txt
│   ├── branding/                       # Logotipos, banners e isotipos oficiales de Alacena e Innovatech
│   ├── data/                           # dishes.json (326), food_catalog_i18n.json (235), food_assets.json (221)
│   ├── dishes/                         # Catálogo visual de platillos, SOURCES.md y CREDITS.txt
│   ├── food/                           # Imágenes organizadas por categorías + _sources/CREDITOS.txt
│   ├── fonts/Nunito.ttf                # Tipografía local empaquetada
│   └── sounds/                         # 7 efectos de audio (.mp3/.wav) + CREDITS.txt
├── docs/
│   └── screenshots/                    # 12 capturas oficiales seleccionadas para documentación del repositorio
├── lib/                                # 69 archivos Dart (40 módulos de arquitectura + 29 archivos l10n)
│   ├── core/theme/                     # Paleta corporativa Alacena/Innovatech y ThemeData Material 3
│   ├── data/                           # audio/, backup/, database/, logging/, media/, notifications/, repositories/
│   ├── domain/                         # entities/, models/, repositories/, services/, validation/
│   ├── l10n/                           # 22 archivos ARB + locale_utils.dart + generated_ext/ (596 claves)
│   ├── presentation/                   # providers/, screens/, widgets/
│   ├── app.dart                        # Navegación GoRouter (32 rutas) y vistas núcleo
│   └── main.dart                       # Punto de entrada, ProviderScope y captura global de errores
├── test/                               # 41 suites *_test.dart (dominio, migraciones SQLite, backups, l10n y UI)
├── analysis_options.yaml               # Reglas de análisis estático (flutter_lints)
├── CHANGELOG.md                        # Registro histórico de la versión 1.0.0+1
├── l10n.yaml                           # Configuración de generación de AppLocalizations
├── LICENSE                             # Apache License 2.0
├── NOTICE                              # Requisitos obligatorios de atribución y protección de marca
├── pubspec.lock                        # Versiones exactas bloqueadas (161 paquetes)
├── pubspec.yaml                        # Manifiesto de dependencias y activos (version: 1.0.0+1)
├── README.md                           # Documentación principal en español
├── README.en.md                        # Documentación equivalente en inglés
└── SECURITY.md                         # Política de privacidad local y reporte responsable de vulnerabilidades
```

---

## Instalación y configuración

### Requisitos previos

* **Flutter SDK** estable (`>=3.44.0`) con **Dart SDK `^3.12.0`**.
* **Android Studio / Android SDK** (Platform `37` configurado y licencias aceptadas con `flutter doctor --android-licenses`).
* **JDK 17** para compilación Android con Gradle.
* Dispositivo físico o emulador Android (opcional para ejecución en vivo).

### Pasos de configuración

1. **Clonar el repositorio:**
   ```bash
   git clone https://github.com/ronnyfeliz/alacena.git
   cd alacena
   ```
2. **Instalar dependencias y generar localización:**
   ```bash
   flutter pub get
   flutter gen-l10n
   ```
3. **Configuración local opcional (no versionada):**
   * `android/local.properties`: suele generarse automáticamente con `flutter pub get`. Usa [`android/local.properties.example`](android/local.properties.example) como guía para `sdk.dir` y `flutter.sdk`.
   * **Firma de lanzamiento (`release`):** el repositorio **no contiene** archivos `.jks`, contraseñas ni `key.properties`. Para firmar un paquete release propio, copia [`android/key.properties.example`](android/key.properties.example) a `android/key.properties` apuntando a un keystore almacenado fuera del repositorio. En ausencia de ese archivo, Gradle utilizará firma de depuración únicamente para pruebas locales.

Alacena no utiliza archivos `.env`, claves de API ni servicios remotos en la nube.

---

## Ejecución, pruebas y compilación

### Análisis estático y pruebas automatizadas

```bash
flutter analyze --no-pub
flutter test --no-pub -j 2
```

En la verificación previa al cierre de la versión `1.0.0` (8 de diciembre de 2026) se obtuvo `flutter analyze`: **0 incidencias** y **`193/193` pruebas aprobadas** a través de 41 archivos de prueba (dominio, migraciones SQLite FFI `v1->v9`, copias `.alacena`, audio, notificaciones, cobertura de 22 idiomas y flujos UI).

### Ejecución en modo desarrollo

```bash
flutter run
```

### Compilación de distribución Android

```bash
# APK de distribución
flutter build apk --release

# Android App Bundle (formato para tienda)
flutter build appbundle --release
```

Los artefactos resultantes se generan en `build/app/outputs/flutter-apk/app-release.apk` y `build/app/outputs/bundle/release/app-release.aab`.

---

## Roadmap — Future Development

Esta hoja de ruta refleja fielmente la documentación técnica oficial del proyecto (*Arquitectura*, *Release v1.0.0*, *Información General* y *Roadmap consolidado v1.0.1*), diferenciando claramente entre lo implementado hoy en `1.0.0`, los trabajos de consolidación en curso y las etapas planificadas sin comprometer fechas de lanzamiento.

### Resumen por etapas de evolución

```text
v1.0.0   [Completado]  -> Base Android 100 % offline: Despensa, Registro rápido, Básicos, Compras, 326 platillos, 18 equipos, Backups .alacena, 22 idiomas
   │
v1.0.1   [Planificado] -> Múltiples listas, precios y subtotales, presupuestos (diario/semanal/mensual/anual), estadísticas gráficas, comparador local, exportación TXT/PNG/PDF y ampliación de catálogos
   │
v1.0.1.x [Planificado] -> Versiones offline de escritorio (Windows y Linux) con portabilidad .alacena y exportación PDF / Excel (.xlsx)
   │
v1.0.2+  [Largo plazo] -> Mercado RD y cotización (sujeto a fuentes fiables) -> v1.0.3 Grupos familiares -> v1.0.4+ Extensión Web y nube opcional
```

### 1. Completado (Alacena `1.0.0`)

| Iniciativa | Área | Descripción y estado verificado | Objetivo y beneficio actual |
| :--- | :--- | :--- | :--- |
| **Despensa e inventario agotado** | Gestión de despensa | CRUD, 11 unidades, fechas de vencimiento, fotos validadas y manejo transaccional `quantity = 0` (`schemaVersion = 9`). | Control exacto del hogar sin perder básicos asumidos ni duplicar registros. |
| **Registro rápido unificado y Básicos asumidos** | Productos y compras | Catálogo visual con índice $O(1)$ entre Despensa/Compras y 12 categorías desplegables de básicos. | Agregar o retirar productos en segundos con respuesta inmediata. |
| **Compras, historial y exportación JSON/TXT** | Productos y compras | Marcado atómico comprado -> despensa, reversión segura, estadísticas 5/15/30 días y exportación local. | Trazabilidad confiable de compras y respaldo portable de datos. |
| **Catálogo culinario, recetas propias y equipos** | Experiencia de usuario / Electrodomésticos | 326 platillos (75 con receta completa ES/EN + variantes), editor propio, maridaje y 18 equipos con marca/precio/tiempo opcionales. | Aprovechar al máximo los ingredientes y equipos disponibles en casa. |
| **Notificaciones locales, Audio, Backups `.alacena` y 22 idiomas** | Notificaciones / Infraestructura | Avisos Android locales configurables, lectura individual persistente, 7 efectos de sonido y copias ZIP SHA-256 con `WorkManager`. | Autonomía total sin Internet, privacidad garantizada y recuperación segura. |

### 2. En desarrollo (Consolidación editorial, modular y legal)

> [!IMPORTANT]
> Los siguientes puntos constan explícitamente documentados en los informes técnicos (`Alacena_Arquitectura_v1.0.0`, `Alacena_Release_v1.0.0` y `Reporte_Desarrollo_Alacena_v1.0.0`) como frentes activos de cierre técnico y saneamiento tras el lanzamiento `1.0.0`, antes de publicar en tiendas comerciales masivas:

| Iniciativa | Área | Descripción | Objetivo y beneficio esperado | Estado actual |
| :--- | :--- | :--- | :--- | :--- |
| **Completado editorial de 251 platillos** | Experiencia de usuario | Dotar de ingredientes estructurados, pasos y variantes a los 251 platillos ilustrados actualmente etiquetados *en preparación*. | Elevar las recomendaciones reales sobre el total de 326 platillos. | Documentado / En preparación |
| **Saneamiento de licencias multimedia y audio** | Infraestructura / Seguridad | Reemplazar `open-sound.mp3` (observado en `assets/sounds/CREDITS.txt`) y completar verificación editorial/comercial indicada en `assets/dishes/SOURCES.md`. | Garantizar aptitud legal para publicación en Google Play y distribuidores comerciales. | Auditado / Pendiente de cierre |
| **Modularización de `lib/app.dart`** | Mantenimiento e infraestructura | Extraer gradualmente pantallas núcleo hacia archivos dedicados en `lib/presentation/screens/` siguiendo el patrón de `appliances_screen.dart` y `recipe_editor_screen.dart`. | Reducir acoplamiento estructural y acelerar pruebas y nuevas funciones. | Identificado en arquitectura |
| **Revisión nativa de idiomas y texto RTL** | Experiencia de usuario | Validación lingüística y de maquetación por hablantes nativos en idiomas secundarios fuera del par ES/EN (especialmente árabe RTL). | Pulir naturalidad y legibilidad en los 22 idiomas integrados. | Pendiente de revisión externa |

### 3. Planificado (Expansión local y multiplataforma — sin fecha comprometida)

* **Productos, Compras y Finanzas personales (`v1.0.1` — Prioridad alta, 100 % offline):**
  * **Listas de compras múltiples e inteligentes:** creación y gestión independiente por período (día/semana/mes) o propósito, reutilización de listas, relación con agotamientos/caducidades, precios por producto, subtotales y costo total comparado contra presupuesto.
  * **Presupuestos y límites de gasto:** configuración de límites **diario, semanal, mensual y anual**, historial cronológico de gastos, cálculo automático tras compras completadas y alertas preventivas progresivas al `75 %`, `90 %` y `100 %` sin bloquear nunca la libertad del usuario.
  * **Estadísticas avanzadas y analítica en Despensa:** gráficos de barras, circulares y de líneas para consumo y presupuesto, rankings personales y panel analítico propio dentro de Despensa (incluyendo valor estimado cuando existan precios registrados).
  * **Comparador local de productos:** comparación de presentaciones, marcas y precio por unidad de medida para identificar la opción más conveniente.
  * **Exportación documental ampliada en Android:** exportación de listas e inventarios en **TXT**, **PNG** y reportes en **PDF** compartibles mediante el selector nativo del sistema.
  * **Enriquecimiento de catálogos y UX (`IDEAS.txt`):** sonido `success` consistente al marcar recetas o bebidas favoritas, ampliación del catálogo de alimentos básicos y electrodomésticos, y descubrimiento de bebidas *Ideal* y *Aleatorio*.
* **Escritorio Offline (`v1.0.1.x` — Prioridad media):**
  * **Versiones nativas para Windows y Linux:** compilación completamente offline con paridad de inventario, listas, platillos, estadísticas y presupuestos, intercambio portable de respaldos `.alacena` entre Android y ordenador, y exportación en **PDF y Excel (`.xlsx`)** orientada a flujos de escritorio *(sujeta a auditoría previa de plugins nativos en PC)*.

### 4. Visión a largo plazo (Ecosistema comercial, hogar compartido y web/nube opcional)

* **Ecosistema Comercial Mercado — República Dominicana (`v1.0.2` — Sujeto a fuentes confiables):** directorio de supermercados y establecimientos dominicanos con comparación por tienda e historial de precios en caché offline; cotización inteligente de listas y rankings comerciales agregados únicamente cuando existan acuerdos o fuentes comerciales confiables, **prohibiendo** enviar inventarios o historiales privados del usuario.
* **Grupos familiares y espacios compartidos (`v1.0.3` — Colaboración optativa):** inventario, listas, historial y presupuestos compartidos del hogar con roles, permisos, trazabilidad de autoría y aislamiento estricto de datos personales privados.
* **Extensión Web y sincronización en la nube opcional (`v1.0.4+`):** acceso web y respaldo/sincronización remota estrictamente opcionales, **preservando íntegramente el funcionamiento local sin crear cuenta**.
* **Propuestas exploratorias sujetas a evaluación de viabilidad:**
  * *Asistente conversacional local de cocina:* apoyo en cocina y despensa operando íntegramente en local sin APIs externas, condicionado al impacto en tamaño del paquete y RAM.
  * *Videos externos opcionales en YouTube para recetas:* enlaces bajo demanda cuando exista conectividad, sin afectar la lectura offline completa.
  * *Seguimiento diario informativo de alimentación e hidratación:* utilidad ligera opcional con consejos domésticos básicos y aviso explícito de que **Alacena no es ni será una aplicación médica o de healthcare**.

---

## Historial del proyecto

| Hito / Referencia | Fecha exacta documentada | Detalle verificado |
| :--- | :--- | :--- |
| **Inicio del proyecto** | **30 de noviembre de 2026** | Concepción inicial, arquitectura base, paleta corporativa, internacionalización inicial en 22 idiomas y primeros módulos SQLite/WorkManager. |
| **Última actualización de esta etapa de desarrollo (`1.0.0`)** | **8 de diciembre de 2026** | Cierre de auditoría Release (`flutter analyze: 0`, `193/193` pruebas aprobadas, migración SQLite `schemaVersion = 9`, firma Release RSA-4096 e instalación física verificada en Android). |
| **Publicación en GitHub Releases (`v1.0.0`)** | **8 de diciembre de 2026** (UTC-4) · [`2026-12-09T00:25:07Z`](https://github.com/ronnyfeliz/alacena/releases/tag/v1.0.0) | Creación del lanzamiento estable `Alacena — v1.0.0` (etiqueta `v1.0.0`) con los artefactos `Alacena-v1.0.0.apk` (`118,148,432` bytes) y `Alacena-v1.0.0.apk.sha256`. |
| **Versión actual** | **`1.0.0`** (`1.0.0+1`) | Línea base activa en producción Android bajo licencia Apache-2.0. |

> [!NOTE]
> Las fechas de los commits en Git reflejan el momento en que el código consolidado fue inicializado y publicado en GitHub; las fechas históricas documentadas arriba corresponden al ciclo real de ingeniería registrado en el repositorio documental de Innovatech y al lanzamiento publicado en GitHub Releases.

---

## Descarga de Alacena

Puedes obtener **Alacena 1.0.0** para Android a través de los canales oficiales verificados:

* **Acceso directo de descarga (`v1.0.0`):** **[https://shrinki.cc/F11W](https://shrinki.cc/F11W)** *(enlace comprobado operativo mediante HTTP `200` el 9 de diciembre de 2026)*.
* **Descarga directa desde GitHub Releases (`v1.0.0`):** **[Alacena — v1.0.0 (`Alacena-v1.0.0.apk`)](https://github.com/ronnyfeliz/alacena/releases/tag/v1.0.0)** · incluye archivo de suma de verificación `Alacena-v1.0.0.apk.sha256` (`112.7 MiB`, paquete `net.innovatech.alacena`, compatibilidad `armeabi-v7a`, `arm64-v8a` y `x86_64`).
* **Landing page de descarga e información:** **[https://app-alacena.netlify.app/](https://app-alacena.netlify.app/)**.

---

## Información de Innovatech

<div align="center">

<img src="assets/branding/innovatech_logo.png" alt="Logo oficial de Innovatech" width="160" />

</div>

**Alacena** es un producto desarrollado y mantenido por **Innovatech** (`Copyright 2026 Innovatech`, República Dominicana).

* **Sitio web oficial:** [https://innovatech1801.netlify.app/](https://innovatech1801.netlify.app/)
* **Correo corporativo y soporte:** [innovatech.1801@gmail.com](mailto:innovatech.1801@gmail.com)
* **Teléfono corporativo:** `+1 809-756-0288`
* **Licencia y atribución:** Código abierto bajo [Apache License 2.0](LICENSE) y [NOTICE](NOTICE). Cualquier proyecto nuevo o derivado que tome Alacena como base debe conservar ambos archivos legales, acreditar explícitamente a **Innovatech** y al repositorio original, indicar modificaciones realizadas y respetar las restricciones sobre marcas oficiales (`assets/branding/`) y créditos de recursos en `assets/`.

---

## Información del desarrollador

Contacto directo del desarrollador del proyecto (**independiente del contacto corporativo de Innovatech**):

* **Desarrollador:** **Ronny Feliz**
* **LinkedIn:** [https://www.linkedin.com/in/ronnyfeliz2/](https://www.linkedin.com/in/ronnyfeliz2/)
* **Correo electrónico:** [blxst608@gmail.com](mailto:blxst608@gmail.com)
* **Instagram:** [https://www.instagram.com/blxst_608/](https://www.instagram.com/blxst_608/)

---

## Enlaces oficiales y documentación adicional

* **Repositorio oficial:** [https://github.com/ronnyfeliz/alacena](https://github.com/ronnyfeliz/alacena)
* **Landing page de Alacena:** [https://app-alacena.netlify.app/](https://app-alacena.netlify.app/)
* **Sitio web oficial de Innovatech:** [https://innovatech1801.netlify.app/](https://innovatech1801.netlify.app/)
* **Video demostrativo (YouTube):** [https://youtu.be/AHp8xx-lXGE](https://youtu.be/AHp8xx-lXGE)
* **Reel promocional (YouTube Shorts):** [https://youtube.com/shorts/-Xr4Gtp39hU](https://youtube.com/shorts/-Xr4Gtp39hU)
* **Release oficial v1.0.0:** [https://github.com/ronnyfeliz/alacena/releases/tag/v1.0.0](https://github.com/ronnyfeliz/alacena/releases/tag/v1.0.0)
* **Acceso directo a descarga v1.0.0:** [https://shrinki.cc/F11W](https://shrinki.cc/F11W)
* **Documentos legales y técnicos incluidos en el repositorio:** [LICENSE](LICENSE) · [NOTICE](NOTICE) · [SECURITY.md](SECURITY.md) · [CHANGELOG.md](CHANGELOG.md)
* **Registros de créditos de medios en el paquete:** [Alimentos](assets/food/_sources/CREDITOS.txt) · [Platillos](assets/dishes/SOURCES.md) · [Catálogo de platillos](assets/dishes/catalog/CREDITS.txt) · [Electrodomésticos](assets/appliances/CREDITS.txt) · [Efectos de audio](assets/sounds/CREDITS.txt) · Tipografía `Nunito` (`assets/fonts/`).
