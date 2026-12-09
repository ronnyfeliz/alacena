<div align="center">

<p>
  <strong>Language / Idioma:</strong>
  <a href="README.md">Español</a> |
  <a href="README.en.md"><strong>English</strong></a>
</p>

<img src="assets/branding/alacena_banner.png" alt="Official Alacena Banner" width="100%" />

<br /><br />

<img src="assets/branding/alacena_logo.png" alt="Official Alacena Logo" width="128" />

# Alacena

**Smart pantry, grocery list, recipe catalog, and kitchen appliance manager — 100% offline, free, ad-free, and Open Source.**

Developed by **[Innovatech](https://innovatech1801.netlify.app/)** · [Alacena Official Website](https://app-alacena.netlify.app/)

[![Version](https://img.shields.io/badge/version-1.0.0%2B1-2E7D4F)](#project-history)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Android%20%7C%20Flutter-0077B6)](#technology-stack)
[![Offline](https://img.shields.io/badge/privacy-100%25%20Offline%20%C2%B7%20No%20Ads-C8553D)](#application-goals)
[![Languages](https://img.shields.io/badge/languages-22%20(with%20RTL)-D97724)](#key-features-in-version-100)
[![Tests](https://img.shields.io/badge/tests%20v1.0.0-193%2F193%20passing-2E7D4F)](#running-tests-and-building)

<p>
  <a href="https://app-alacena.netlify.app/"><strong>Official Website</strong></a> ·
  <a href="https://github.com/ronnyfeliz/alacena/releases/tag/v1.0.0"><strong>Release v1.0.0</strong></a> ·
  <a href="https://shrinki.cc/F11W"><strong>Download APK v1.0.0</strong></a> ·
  <a href="https://youtu.be/AHp8xx-lXGE"><strong>Demo Video (YouTube)</strong></a> ·
  <a href="https://youtube.com/shorts/-Xr4Gtp39hU"><strong>Promo Reel (Shorts)</strong></a>
</p>

</div>

---

## Table of Contents

1. [Overview](#overview)
2. [Application Goals](#application-goals)
3. [Demo Video and Official Reel](#demo-video-and-official-reel)
4. [Key Features in Version 1.0.0](#key-features-in-version-100)
5. [Screenshot Gallery](#screenshot-gallery)
6. [Technology Stack](#technology-stack)
7. [System Architecture](#system-architecture)
8. [Project Structure](#project-structure)
9. [Installation and Setup](#installation-and-setup)
10. [Running, Tests, and Building](#running-tests-and-building)
11. [Roadmap — Future Development](#roadmap--future-development)
12. [Project History](#project-history)
13. [Download Alacena](#download-alacena)
14. [About Innovatech](#about-innovatech)
15. [Developer Information](#developer-information)
16. [Official Links and Additional Documentation](#official-links-and-additional-documentation)

---

## Overview

**Alacena** (`net.innovatech.alacena`) is an Android mobile application built with Flutter and Dart by **Innovatech** to help households manage pantry stock, assumed kitchen staples, grocery shopping with transactional history and analytics, a culturally grounded Dominican culinary catalog, and kitchen appliances.

Built around a strict **100% offline-first** architecture, all relational data, item photos, suggestion calculations, expiration or out-of-stock alerts, and `.alacena` backups remain privately on the user's phone. The release Android manifest does not even request the `INTERNET` permission—meaning zero advertisements, no mandatory accounts, and no telemetry leaving the device.

> [!NOTE]
> **Smart features transparency:** As clearly stated inside the app (`/ai-disclosure`), Alacena **does not run generative AI models or cloud services** in version `1.0.0`. Dish matching, appliance compatibility checks, drink pairings, and alert generation are powered by local deterministic algorithms executing in milliseconds on the device.

---

## Application Goals

In daily household routines, it is easy to lose track of what ingredients remain in the kitchen, buy duplicate groceries at the store, or discover expired fresh food too late. **Alacena 1.0.0** addresses these challenges with clear product principles:

* **Full household stock visibility:** centralize real quantities, storage locations, expiration dates, and out-of-stock items to prevent food waste and duplicate spending.
* **Fast grocery and pantry workflows:** switch seamlessly between **Pantry** and **Shopping** in a unified quick catalog and turn checked-off groceries into pantry inventory atomically.
* **Practical cooking decisions:** suggest meals matched against the actual ingredients and appliances available at home, sending missing items straight to the shopping list.
* **Autonomy, portability, and zero cost:** remain completely free, ad-free, and offline, backed by portable `.alacena` backup packages verified with **SHA-256** integrity digests.
* **Cultural warmth with global reach:** combine everyday culinary units (`lb`, `pack`, `can`, *Locrio Dominicano*, *Mangú*, *Habichuelas con Dulce*) with complete localization across **22 languages** (including Arabic RTL layout support).

---

## Demo Video and Official Reel

Explore **Alacena 1.0.0** in action through its official YouTube walkthrough, short promo reel, and interactive landing page:

| Resource | Description | Official Link |
| :--- | :--- | :--- |
| **Full Demo Video** | End-to-end walkthrough covering Pantry, Assumed Basics, Quick Register, Shopping, 326 Dishes, Appliances, and Notifications | [Watch on YouTube (`youtu.be/AHp8xx-lXGE`)](https://youtu.be/AHp8xx-lXGE) |
| **Promotional Reel (9:16)** | Fast vertical showcase highlighting Alacena's core benefits for everyday home organization | [Watch YouTube Shorts (`youtube.com/shorts/-Xr4Gtp39hU`)](https://youtube.com/shorts/-Xr4Gtp39hU) |
| **Official Landing Page** | Product overview, architecture diagram, PDF documentation viewer, and interactive screenshot gallery | [Visit `app-alacena.netlify.app`](https://app-alacena.netlify.app/) |

---

## Key Features in Version 1.0.0

| Module | Capabilities Verified in `1.0.0` |
| :--- | :--- |
| **Smart Pantry (`PantryScreen`)** | Full CRUD, read-only detail preview, and soft deletion; **11 canonical and local measurement units**; expiration tracking, storage location, notes (`<= 300` graphemes), validated photos (`<= 5 MB`); top summary bar; accent-insensitive search; **out-of-stock flagging** (`quantity = 0`) while keeping assumed-basic status; and stock movement log (`/pantry-movements`). |
| **Unified Quick Register (`QuickCatalogScreen`)** | $O(1)$ pre-indexed memory catalog (`221` visual assets mapped across `235` food items localized in `22` languages, including *Jalea* / jelly). Enables instant destination toggling between **Pantry** and **Shopping**, normalized alias search, single-tap clear (`X`), and `1x–5x` photo zoom. |
| **Categorized Assumed Basics (`AssumedBasicsScreen`)** | Deterministic classifier (`FoodCategorizer`) organizing household staples across **12 expandable categories** (*Fruits*, *Vegetables*, *Meats*, *Fish & Seafood*, *Dairy*, *Grains & Cereals*, *Legumes*, *Bakery & Flours*, *Oils & Fats*, *Condiments & Spices*, *Beverages*, and *Other Foods*) with quick jump chips and circular counters. |
| **Shopping List, History & Analytics** | Filtered shopping list, recurring purchases (`/recurring-purchases`), atomic `markBought` transition moving bought items into Pantry and `purchase_history` within a single SQLite transaction, conflict-safe **Undo**, `5`/`15`/`30`-day activity stats, and **local JSON & TXT export**. |
| **Dishes Catalog, Custom Recipes & Pairing** | Local database of **326 dishes**: **75 complete bilingual ES/EN recipes** with 100% linked ingredients, detailed steps, prep time, servings, and **15 recipe families / 73 variants** (including *Locrio Dominicano* and traditional desserts), alongside **251 illustrated entries** transparently marked *in preparation*. Includes global search with `X`, *Ideal* and *Random* suggestions (`SuggestionEngine`), *My Dishes* filter, `6`-profile beverage pairing (`PairingEngine`), custom recipe editor (`RecipeEditorScreen`), and one-tap missing-ingredient export to Shopping. |
| **Kitchen Appliances (`My Equipment`)** | Catalog of **18 appliance types** (`kKitchenAppliancesCatalog`, expanded with *Freezer* and *Water Dispenser*), *Complete Your Kitchen* recommendations, strict/optional recipe compatibility detection (`ApplianceEngine`), mandatory destructive confirmation dialogs, and optional **brand**, **price (`RD$`)**, and **ownership age** (`Years` / `Months`) fields. |
| **Smart Notifications & Global Audio UX** | Local 8-category notification engine (`SmartNotificationEngine`) with expiration milestones (`5..0` days before and `+5/+10/+30` days past), automatic alert triggers when items run out (`quantity = 0`), persistent **per-item** and bulk read tracking, configurable Android native channels (`expiration_reminders`, `stock_alerts`, `POST_NOTIFICATIONS` on Android 13+), and **7 sound effects** with global/per-category controls and `180 ms` debounce. |
| **`.alacena` Backups, Themes & 22 Languages** | Local ZIP backups (`manifest.json` + `alacena.sqlite` + validated photos) verified via **SHA-256**, `PRAGMA integrity_check`, and Zip-Bomb size/entry caps; periodic background scheduling via `WorkManager` every `6 h` with `1–30` retention limit; Material 3 light/dark themes; **22 languages**; legal center, FAQ, and 7-category attribution credits. |

---

## Screenshot Gallery

All screenshots below come directly from [`docs/screenshots/`](docs/screenshots/) (curated from the official `1.0.0` visual release set, unaltered and free of personal or sensitive test data):

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/01-home.jpg" alt="Alacena Home Screen" width="185" /><br />
      <sub><strong>Home</strong><br />Live summary of pantry, shopping list, notifications, and daily suggestion.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/02-pantry.jpg" alt="Alacena Pantry Screen" width="185" /><br />
      <sub><strong>Pantry</strong><br />Inventory search, status filters, assumed basics, and stock movements.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/03-quick-register.jpg" alt="Unified Quick Register" width="185" /><br />
      <sub><strong>Quick Register</strong><br />Instant switching between Pantry and Shopping backed by an O(1) index.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/04-assumed-basics.jpg" alt="Categorized Assumed Basics" width="185" /><br />
      <sub><strong>Assumed Basics</strong><br />Deterministic 12-category organization with collapsible groups.</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/05-shopping-list.jpg" alt="Shopping List Screen" width="185" /><br />
      <sub><strong>Shopping List</strong><br />Pending items, recurring groceries, and direct stats access.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/06-shopping-history.jpg" alt="Shopping History Screen" width="185" /><br />
      <sub><strong>Shopping History</strong><br />Transactional purchase log with conflict-safe undo and export.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/07-shopping-stats.jpg" alt="Shopping Statistics" width="185" /><br />
      <sub><strong>Statistics</strong><br />5-, 15-, and 30-day purchase metrics and top categories.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/08-dishes-catalog.jpg" alt="Dishes Catalog" width="185" /><br />
      <sub><strong>Dishes Catalog</strong><br />Ideal/Random picks, My Dishes filter, and instant global search.</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/09-dish-detail.jpg" alt="Dish Detail Screen" width="185" /><br />
      <sub><strong>Dish Detail</strong><br />Pantry match percentage, regional variants, and add-missing-items action.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/10-appliances.jpg" alt="Kitchen Appliances Manager" width="185" /><br />
      <sub><strong>Appliances</strong><br />Owned equipment tracking optional brand, price, and ownership age.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/11-notifications.jpg" alt="Smart Notification Center" width="185" /><br />
      <sub><strong>Notification Center</strong><br />Category filters with persistent per-item read/unread tracking.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/12-settings.jpg" alt="Settings and Innovatech Info" width="185" /><br />
      <sub><strong>Settings</strong><br />Theme, language, sound controls, backups, and Innovatech information.</sub>
    </td>
  </tr>
</table>

---

## Technology Stack

| Layer | Technology / Package (verified in `pubspec.yaml` / `pubspec.lock`) | Responsibility in Alacena |
| :--- | :--- | :--- |
| **Primary Language** | Dart SDK (`^3.12.0`) | Domain logic, SQLite data layer, reactive providers, and Flutter UI. |
| **UI Framework** | Flutter SDK (`>=3.44.0`), Material Design 3 | Responsive UI with light/dark themes and bundled `Nunito` typography. |
| **State & Navigation** | `flutter_riverpod` `3.5.0`, `go_router` `18.1.4` | Reactive dependency injection and a declarative **32-route** navigation tree. |
| **Local Persistence** | `sqflite` `2.4.6`, `shared_preferences` `2.5.6`, `path_provider` `2.1.6` | Relational SQLite (`alacena.db`, schema v9 WAL) and local user preferences. |
| **Notifications & Background Jobs** | `flutter_local_notifications` `23.0.4`, `workmanager` `0.10.10`, `timezone` `0.11.2`, `flutter_timezone` `5.1.1`, `permission_handler` `13.0.2` | Native Android channels, Android 13+ permission prompts, and scheduled backups. |
| **Media, Files & Integrity** | `image_picker` `1.2.4`, `image` `4.13.1`, `audioplayers` `6.8.1`, `archive` `4.7.1`, `crypto` `3.0.8`, `file_picker` `13.4.1`, `share_plus` `13.3.1` | Binary image decoding (`<= 5 MB`), 7 UI sound effects, and `.alacena` ZIP archives with SHA-256 verification. |
| **Localization & Utilities** | `flutter_localizations`, `intl` `0.20.2`, `uuid` `4.6.0`, `url_launcher` `6.3.3`, `package_info_plus` `10.2.2`, `characters` `1.4.1` | 22 languages (`AppLocalizations` + `ExtL10n`), grapheme-aware input limits, and user-initiated browser links. |
| **Build & Testing Tooling** | Gradle `9.3.1`, AGP `9.1.1`, Kotlin `2.3.20`, Java `17`, `compileSdk 37`, `flutter_lints` `6.0.0`, `sqflite_common_ffi` `2.4.7`, `flutter_launcher_icons`, `flutter_native_splash` | Conditional release APK/AAB signing (`key.properties`), static linting, and 41 FFI/widget test suites. |

*(Total resolved dependencies: **26** direct runtime dependencies and **4** dev dependencies across **161** locked packages in [`pubspec.lock`](pubspec.lock)).*

---

## System Architecture

Alacena uses a clean **Layered Offline-First Architecture** that decouples pure domain rules from SQLite persistence and Android platform APIs:

```text
+-------------------------------------------------------------------+
|              PRESENTATION LAYER (lib/presentation/, app.dart)     |
|  - Screens & GoRouter (32 routes, StatefulShellRoute + NavRail)   |
|  - Riverpod Providers (app, appliances, smart_notifications)      |
|  - Shared UI primitives: AppDialogs, AppToast, ImageViewerDialog  |
+---------------------------------+---------------------------------+
                                  | Contracts & Interfaces
                                  v
+-------------------------------------------------------------------+
|                     DOMAIN LAYER (lib/domain/)                    |
|  - Immutable models & validators (InputValidation, graphemes)     |
|  - Local engines: SuggestionEngine, PairingEngine,                |
|    ApplianceEngine, SmartNotificationEngine, FoodCategorizer      |
|  - Abstract repository interfaces (repositories.dart)             |
+---------------------------------+---------------------------------+
                                  | Concrete Adapters
                                  v
+-------------------------------------------------------------------+
|                  DATA & PLATFORM LAYER (lib/data/)                |
|  - AppDatabase (SQLite WAL schemaVersion = 9, 9 tables,           |
|    4 triggers, 7 indices, _AsyncMutex + background isolation)     |
|  - LocalRepositories (ACID markBought & conflict-safe undo)       |
|  - BackupService (.alacena SHA-256), SoundEffects, LocalErrorLog  |
|  - ExpirationNotifications (Android 13+ local channels)           |
+-------------------------------------------------------------------+
  Cross-cutting (lib/core/ + lib/l10n/): Material 3 Theme & 22 L10n
```

### Verified Engineering Highlights

* **Concurrency safety between UI and `WorkManager`:** `AppDatabase.background()` opens an isolated non-singleton connection (`singleInstance: false`) guarded by `_AsyncMutex`, an inter-process `.lock` file, and automatic reopen checks—preventing `database_closed` race conditions during scheduled backups.
* **Relational SQLite integrity (`schemaVersion = 9`):** 9 tables (`ingredients`, `ingredient_aliases`, `pantry_items`, `shopping_items`, `purchase_history`, `dishes`, `dish_ingredients`, `assumed_basics`, `notification_events`) using WAL mode, enforced foreign keys, soft deletes (`deleted_at`), and v9 validation triggers permitting zero quantity in Pantry while enforcing strictly positive quantities in Shopping.
* **Sub-second performance:** batched SQLite queries (`327 -> 2` for dishes; `221 -> 2` for the food catalog), memoized `ensureSeeded()` state, and an $O(1)$ pre-normalized `Expando` search index in Quick Register.
* **Security & privacy posture:** `android:allowBackup="false"`, zero `INTERNET` permission in release builds, explicit R8 preservation of `@drawable/ic_stat_alacena` in `android/app/src/main/res/raw/keep.xml`, private rotating diagnostic logs (`alacena_errors.log`), and guarded root error boundaries in [`lib/main.dart`](lib/main.dart) (`ALA-UI-001`).

---

## Project Structure

```text
alacena/
├── android/                            # Native Android project (Gradle Kotlin DSL, Java 17, compileSdk 37)
│   ├── app/build.gradle.kts            # Build & conditional release signing config (key.properties)
│   ├── app/src/main/AndroidManifest.xml# Minimal local permissions (no INTERNET) & local receivers
│   ├── app/src/main/res/raw/keep.xml   # R8 resource keep rule protecting @drawable/ic_stat_alacena
│   ├── key.properties.example          # Non-sensitive release keystore template
│   └── local.properties.example        # SDK path template
├── assets/
│   ├── appliances/                     # 18 appliance photographs + CREDITS.txt
│   ├── branding/                       # Official Alacena & Innovatech logos, icons, and banners
│   ├── data/                           # dishes.json (326), food_catalog_i18n.json (235), food_assets.json (221)
│   ├── dishes/                         # Dish photos catalog, SOURCES.md, and CREDITS.txt
│   ├── food/                           # Categorized food photos + _sources/CREDITOS.txt
│   ├── fonts/Nunito.ttf                # Bundled UI typeface
│   └── sounds/                         # 7 UI sound effects (.mp3/.wav) + CREDITS.txt
├── docs/
│   └── screenshots/                    # 12 curated app screenshots for repository documentation
├── lib/                                # 69 Dart files (40 architecture modules + 29 localization files)
│   ├── core/theme/                     # Brand palette tokens & Material 3 AppTheme
│   ├── data/                           # audio/, backup/, database/, logging/, media/, notifications/, repositories/
│   ├── domain/                         # entities/, models/, repositories/, services/, validation/
│   ├── l10n/                           # 22 ARB files + locale_utils.dart + generated_ext/ (596 keys)
│   ├── presentation/                   # providers/, screens/, widgets/
│   ├── app.dart                        # Declarative GoRouter (32 routes) & core screens
│   └── main.dart                       # App entry point, ProviderScope & global error boundary
├── test/                               # 41 test suites (domain, SQLite migrations, backups, l10n, widgets)
├── analysis_options.yaml               # Static analyzer rules (flutter_lints)
├── CHANGELOG.md                        # Release 1.0.0+1 changelog
├── l10n.yaml                           # AppLocalizations code generation config
├── LICENSE                             # Apache License 2.0
├── NOTICE                              # Mandatory attribution & trademark terms
├── pubspec.lock                        # Locked transitive versions (161 packages)
├── pubspec.yaml                        # Dependency & asset manifest (version: 1.0.0+1)
├── README.md                           # Spanish documentation (primary)
├── README.en.md                        # English documentation
└── SECURITY.md                         # Offline privacy model & vulnerability disclosure policy
```

---

## Installation and Setup

### Prerequisites

* **Flutter SDK** (`>=3.44.0`) including **Dart SDK `^3.12.0`**.
* **Android Studio / Android SDK** (Android Platform `37` recommended; accept licenses via `flutter doctor --android-licenses`).
* **JDK 17** for Android Gradle builds.
* Physical Android device with USB debugging enabled or Android emulator (optional for live runs).

### Local Setup Steps

1. **Clone the repository:**
   ```bash
   git clone https://github.com/ronnyfeliz/alacena.git
   cd alacena
   ```
2. **Install dependencies and generate localization classes:**
   ```bash
   flutter pub get
   flutter gen-l10n
   ```
3. **Optional local configuration (untracked):**
   * `android/local.properties`: typically generated by `flutter pub get`. See [`android/local.properties.example`](android/local.properties.example) for `sdk.dir` and `flutter.sdk`.
   * **Release signing:** this repository contains **no** keystores, `.env` secrets, or credentials. To sign release builds locally, copy [`android/key.properties.example`](android/key.properties.example) to `android/key.properties` pointing to an external `.jks` file outside the repo. Without `android/key.properties`, Gradle falls back to debug signing for local testing.

Alacena does not use `.env` files, cloud API keys, or remote backends.

---

## Running, Tests, and Building

### Static Analysis and Automated Test Suite

```bash
flutter analyze --no-pub
flutter test --no-pub -j 2
```

Prior to finalizing release `1.0.0` (December 8, 2026), verification confirmed **0 analyzer issues** and **`193/193` passing tests** across 41 test suites covering domain validation, FFI SQLite migrations `v1->v9`, `.alacena` archives, audio, notifications, all 22 locales, and widget workflows.

### Development Run

```bash
flutter run
```

### Android Release Builds

```bash
# Release APK
flutter build apk --release

# Android App Bundle (store packaging)
flutter build appbundle --release
```

Generated artifacts are placed under `build/app/outputs/flutter-apk/app-release.apk` and `build/app/outputs/bundle/release/app-release.aab`.

---

## Roadmap — Future Development

This roadmap reflects Alacena's documented evolution (*Architecture*, *Release v1.0.0*, *General Info*, and *Consolidated Roadmap v1.0.1*), maintaining strict transparency between what is shipped in `1.0.0`, ongoing consolidation items, and planned milestones—without fabricating release dates.

### Evolution Overview

```text
v1.0.0   [Completed]       -> Android Offline Core: Pantry, Quick Register, Assumed Basics, Shopping, 326 dishes, 18 appliances, .alacena backups, 22 locales
   │
v1.0.1   [Planned]         -> Multiple lists, item pricing & subtotals, budgets (daily/weekly/monthly/yearly), rich charts, local comparator, TXT/PNG/PDF export & catalog expansion
   │
v1.0.1.x [Planned]         -> Offline Desktop Apps (Windows & Linux) with .alacena portability and PDF / Excel (.xlsx) export
   │
v1.0.2+  [Long-Term Vision]-> Market RD & price quotes (pending reliable sources) -> v1.0.3 Family Groups -> v1.0.4+ Optional Web & Cloud Sync
```

### 1. Completed (Alacena `1.0.0`)

| Initiative | Area | Description & Verified State | Objective & Current User Benefit |
| :--- | :--- | :--- | :--- |
| **Pantry & Out-of-Stock Management** | Pantry Management | Full CRUD, 11 measurement units, expiration alerts, validated photos, and `quantity = 0` trigger support (`schemaVersion = 9`). | Accurate home stock control without losing assumed-basic tracking or duplicating rows. |
| **Unified Quick Register & Assumed Basics** | Products & Shopping | $O(1)$ indexed catalog toggling Pantry/Shopping and 12 collapsible staple categories. | Add or remove household products in seconds with zero lag. |
| **Shopping List, History & JSON/TXT Export** | Products & Shopping | Atomic bought -> pantry transactions, conflict-safe undo, 5/15/30-day stats, and local exports. | Reliable purchase history and portable plain-text/JSON records. |
| **Dishes, Custom Recipes & Appliances** | User Experience / Appliances | 326 dishes (75 complete ES/EN recipes + variants), recipe editor, pairing engine, and 18 appliances with optional brand/price/age. | Practical daily meal decisions tailored to real home ingredients and equipment. |
| **Smart Notifications, Audio UX, `.alacena` Backups & 22 Languages** | Notifications / Infrastructure | Local Android alerts, persistent per-item read tracking, 7 UI sounds, `WorkManager` backups with SHA-256 verification. | Full offline privacy, dependable data recovery, and multilingual accessibility. |

### 2. In Development (Editorial, Modular & Media Licensing Consolidation)

> [!IMPORTANT]
> The items below are explicitly tracked in the project's technical audit documents (`Alacena_Arquitectura_v1.0.0`, `Alacena_Release_v1.0.0`, and `Reporte_Desarrollo_Alacena_v1.0.0`) for post-`1.0.0` refinement prior to mass commercial store distribution:

| Initiative | Area | Description | Objective & Expected Benefit | Current Status |
| :--- | :--- | :--- | :--- | :--- |
| **Full Recipe Completion (251 Remaining Dishes)** | User Experience | Populate structured ingredients, quantities, steps, and variants for the 251 illustrated entries currently marked *in preparation*. | Maximize actionable recipe matching across the entire 326-dish catalog. | Documented / In preparation |
| **Commercial Media & Audio Licensing Cleanup** | Infrastructure & Security | Replace `open-sound.mp3` (flagged in `assets/sounds/CREDITS.txt`) and complete external image license verification tracked in `assets/dishes/SOURCES.md`. | Ensure clean commercial compliance for Google Play and public app stores. | Audited / Pending closure |
| **Modular Decomposition of `lib/app.dart`** | Maintenance & Infrastructure | Extract remaining core screens into dedicated files under `lib/presentation/screens/` following `appliances_screen.dart` and `recipe_editor_screen.dart`. | Lower structural coupling and speed up future feature maintenance. | Identified in architecture |
| **Native Review of Secondary Locales & RTL** | User Experience | Native linguistic and layout review beyond the primary ES/EN pair (especially Arabic RTL alignment). | Ensure natural phrasing across all 22 bundled locales. | Pending native review |

### 3. Planned (Local & Cross-Platform Expansion — No Fixed Release Dates)

* **Products, Shopping & Household Budgeting (`v1.0.1` — High Priority, 100% Offline):**
  * **Multiple Smart Shopping Lists:** create, duplicate, and organize independent lists by day, week, or purpose, link items to expiring/low stock, assign individual prices, and compute automatic subtotals and total list cost.
  * **Personal Budgets & Spending Limits:** configurable **daily, weekly, monthly, and yearly** spending caps, automatic expense logging from completed shopping, historical budget audit trails, and non-blocking preventive threshold warnings at `75%`, `90%`, and `100%`.
  * **Advanced Analytics & In-Pantry Stats:** interactive bar, pie, and line charts for consumption, waste trends, and budget tracking, plus a dedicated analytics view directly inside Pantry.
  * **Local Product Value Comparator:** compare unit prices (`price / quantity`) across packages and brands recorded locally to spot the best value.
  * **Expanded Android Exports:** export shopping lists, inventories, and budget reports locally in **TXT**, **PNG**, and **PDF** via Android Share Sheet.
  * **Catalog & UX Enhancements (`IDEAS.txt`):** trigger the centralized `success` sound consistently when favoriting recipes or drinks, expand staple food and kitchen appliance catalogs, and introduce *Ideal* / *Random* beverage recommendations.
* **Offline Desktop Editions (`v1.0.1.x` — Medium Priority):**
  * **Windows & Linux Applications:** native offline desktop builds maintaining full local parity for pantry, shopping, dishes, stats, and budgets, bidirectional `.alacena` backup compatibility with Android, and **PDF + Excel (`.xlsx`)** export tailored for desktop workflows *(subject to plugin compatibility verification)*.

### 4. Long-Term Vision (Commercial Directory, Shared Households & Optional Cloud)

* **Dominican Retail Ecosystem — Market Section (`v1.0.2` — Subject to Verified Data Sources):** directory of Dominican supermarkets and stores with per-store price comparison cached offline, smart list price quoting, and commercial rankings aggregated **without ever transmitting private user inventories or histories**.
* **Shared Household & Family Groups (`v1.0.3` — Opt-In Collaboration):** optional family spaces with roles, permissions, change attribution, shared grocery/budget views, and strict isolation of personal private records.
* **Optional Web Version & Cloud Sync (`v1.0.4+`):** browser access and optional remote backup/sync designed strictly as opt-in extensions—**always preserving 100% offline, account-free usage**.
* **Exploratory Proposals Subject to Feasibility:**
  * *Local Conversational Kitchen Assistant:* fully offline cooking/pantry helper with zero external LLM APIs, subject to APK footprint and RAM evaluation.
  * *Optional YouTube Prep Links on Recipes:* on-demand links when online, never blocking offline textual instructions.
  * *Optional Non-Clinical Meal & Hydration Log:* light everyday habit tips accompanied by an explicit disclaimer that **Alacena is not—and will never become—a medical or healthcare app**.

---

## Project History

| Milestone | Verified Date | Details |
| :--- | :--- | :--- |
| **Project Kickoff** | **November 30, 2026** | Initial architecture specification, visual palette, 22-locale scaffolding, and initial SQLite/WorkManager foundation. |
| **Final Development Update (`1.0.0` Cycle)** | **December 8, 2026** | Release audit sign-off (`flutter analyze: 0`, `193/193` tests passing, SQLite `schemaVersion = 9` migration, RSA-4096 signing, and cold-start validation on physical Android hardware). |
| **GitHub Releases Publication (`v1.0.0`)** | **December 8, 2026** (UTC-4) · [`2026-12-09T00:25:07Z`](https://github.com/ronnyfeliz/alacena/releases/tag/v1.0.0) | Official `Alacena — v1.0.0` stable release (`v1.0.0`) published with `Alacena-v1.0.0.apk` (`118,148,432` bytes) and `Alacena-v1.0.0.apk.sha256`. |
| **Current Version** | **`1.0.0`** (`1.0.0+1`) | Active stable Android release under Apache License 2.0. |

> [!NOTE]
> Git commit timestamps reflect when the consolidated source tree was initialized and pushed to GitHub; the project history dates above document the true engineering lifecycle recorded across Innovatech's official technical reports and the published `v1.0.0` GitHub Release.

---

## Download Alacena

Get **Alacena 1.0.0** for Android through its verified official channels:

* **Direct Download Access (`v1.0.0`):** **[https://shrinki.cc/F11W](https://shrinki.cc/F11W)** *(verified live HTTP `200` on December 9, 2026)*.
* **Official GitHub Release (`v1.0.0`):** **[Alacena — v1.0.0 (`Alacena-v1.0.0.apk`)](https://github.com/ronnyfeliz/alacena/releases/tag/v1.0.0)** · includes checksum file `Alacena-v1.0.0.apk.sha256` (`112.7 MiB`, Android ID `net.innovatech.alacena`, architectures `armeabi-v7a`, `arm64-v8a`, `x86_64`).
* **Official Product Landing Page:** **[https://app-alacena.netlify.app/](https://app-alacena.netlify.app/)**.

---

## About Innovatech

<div align="center">

<img src="assets/branding/innovatech_logo.png" alt="Official Innovatech Logo" width="160" />

</div>

**Alacena** is designed and maintained by **Innovatech** (`Copyright 2026 Innovatech`, Dominican Republic).

* **Official Website:** [https://innovatech1801.netlify.app/](https://innovatech1801.netlify.app/)
* **Corporate Email & Support:** [innovatech.1801@gmail.com](mailto:innovatech.1801@gmail.com)
* **Corporate Phone:** `+1 809-756-0288`
* **License & Attribution:** Open Source under **[Apache License 2.0](LICENSE)** and **[NOTICE](NOTICE)**. Any derivative project built on top of Alacena must preserve both legal files, provide clear attribution to **Innovatech** and the upstream repository, document file modifications, and respect restrictions on official brand assets (`assets/branding/`) and third-party media/audio credits under `assets/`.

---

## Developer Information

Direct contact for the project's developer (**separate from Innovatech's corporate channels**):

* **Developer:** **Ronny Feliz**
* **LinkedIn:** [https://www.linkedin.com/in/ronnyfeliz2/](https://www.linkedin.com/in/ronnyfeliz2/)
* **Personal Email:** [blxst608@gmail.com](mailto:blxst608@gmail.com)
* **Instagram:** [https://www.instagram.com/blxst_608/](https://www.instagram.com/blxst_608/)

---

## Official Links and Additional Documentation

* **Official GitHub Repository:** [https://github.com/ronnyfeliz/alacena](https://github.com/ronnyfeliz/alacena)
* **Alacena Landing Page:** [https://app-alacena.netlify.app/](https://app-alacena.netlify.app/)
* **Innovatech Official Website:** [https://innovatech1801.netlify.app/](https://innovatech1801.netlify.app/)
* **Full Demo Video (YouTube):** [https://youtu.be/AHp8xx-lXGE](https://youtu.be/AHp8xx-lXGE)
* **Promotional Reel (YouTube Shorts):** [https://youtube.com/shorts/-Xr4Gtp39hU](https://youtube.com/shorts/-Xr4Gtp39hU)
* **Official v1.0.0 Release:** [https://github.com/ronnyfeliz/alacena/releases/tag/v1.0.0](https://github.com/ronnyfeliz/alacena/releases/tag/v1.0.0)
* **Direct Download Link v1.0.0:** [https://shrinki.cc/F11W](https://shrinki.cc/F11W)
* **Repository Legal & Engineering Files:** [LICENSE](LICENSE) · [NOTICE](NOTICE) · [SECURITY.md](SECURITY.md) · [CHANGELOG.md](CHANGELOG.md)
* **Bundled Asset Attributions:** [Food Photos](assets/food/_sources/CREDITOS.txt) · [Dishes Sources](assets/dishes/SOURCES.md) · [Dish Catalog Credits](assets/dishes/catalog/CREDITS.txt) · [Appliances](assets/appliances/CREDITS.txt) · [Sound Effects](assets/sounds/CREDITS.txt) · `Nunito` Font (`assets/fonts/`).
