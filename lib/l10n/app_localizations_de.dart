// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'Alacena';

  @override
  String get home => 'Start';

  @override
  String get pantry => 'Vorrat';

  @override
  String get shopping => 'Einkauf';

  @override
  String get dishes => 'Gerichte';

  @override
  String get settings => 'Einstellungen';

  @override
  String get addItem => 'Artikel hinzufügen';

  @override
  String get emptyPantry => 'Dein Vorrat ist leer.';

  @override
  String get randomDish => 'Zufälliges Gericht';

  @override
  String get available => 'Vorhanden';

  @override
  String get missing => 'Fehlt';

  @override
  String get addMissing => 'Fehlende Zutaten zur Liste hinzufügen';

  @override
  String get theme => 'Design';

  @override
  String get language => 'Sprache';

  @override
  String get system => 'Systemmeldungen';

  @override
  String get light => 'Hell';

  @override
  String get dark => 'Dunkel';

  @override
  String get save => 'Speichern';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get undo => 'Rückgängig';

  @override
  String get shareDiagnosticLog => 'Fehlerprotokoll teilen';

  @override
  String get bought => 'Gekauft';

  @override
  String get itemName => 'Name';

  @override
  String get inputNameRequired => 'Gib einen Namen ein.';

  @override
  String inputNameMin(int min) {
    return 'Der Name muss mindestens $min Zeichen enthalten.';
  }

  @override
  String inputNameMax(int max) {
    return 'Der Name darf höchstens $max Zeichen enthalten.';
  }

  @override
  String get inputNameNeedsLetter =>
      'Gib einen gültigen Namen mit mindestens einem Buchstaben ein.';

  @override
  String get inputQuantityRequired => 'Gib eine Menge ein.';

  @override
  String get inputQuantityInvalid =>
      'Gib eine gültige Zahl ein, zum Beispiel 2 oder 2,5.';

  @override
  String get inputQuantityPositive => 'Die Menge muss größer als 0 sein.';

  @override
  String inputQuantityMax(int max) {
    return 'Die Menge darf $max nicht überschreiten.';
  }

  @override
  String inputQuantityPrecision(int n) {
    return 'Diese Einheit erlaubt höchstens $n Nachkommastellen.';
  }

  @override
  String get inputUnitRequired => 'Wähle eine Einheit.';

  @override
  String inputUnitUnsupported(String unit) {
    return 'Die Einheit $unit passt nicht zu diesem Produkt.';
  }

  @override
  String get inputDateTooFar =>
      'Das Datum darf höchstens 10 Jahre in der Zukunft liegen.';

  @override
  String get inputExpiredWarning => 'Dieses Produkt ist bereits abgelaufen.';

  @override
  String inputIntegerRange(int min, int max) {
    return 'Gib eine Zahl zwischen $min und $max ein.';
  }

  @override
  String get inputPhotoUnsupported =>
      'Nicht unterstütztes Format. Verwende JPG, PNG oder WebP.';

  @override
  String inputPhotoTooLarge(int max) {
    return 'Das Bild überschreitet die maximale Größe von $max MB.';
  }

  @override
  String get inputPhotoUnreadable =>
      'Das Bild konnte nicht gelesen werden. Wähle ein anderes.';

  @override
  String get inputReviewFields => 'Überprüfe die markierten Felder.';

  @override
  String get duplicateTitle =>
      'Ein Produkt mit derselben Verpackung ist bereits vorhanden.';

  @override
  String get duplicateSum => 'Zum vorhandenen Produkt addieren';

  @override
  String get duplicateSeparate => 'Separat erstellen';

  @override
  String get openSettings => 'Einstellungen öffnen';

  @override
  String get inputPhotoPermission =>
      'Die Berechtigung ist deaktiviert. Erlaube den Zugriff in den Einstellungen.';

  @override
  String get category => 'Kategorie';

  @override
  String get quantity => 'Menge';

  @override
  String get location => 'Ort';

  @override
  String get faq => 'Häufige Fragen';

  @override
  String get terms => 'Nutzungsbedingungen';

  @override
  String get privacy => 'Datenschutzerklärung';

  @override
  String get aboutAlacena => 'Über Alacena';

  @override
  String get aboutInnovatech => 'Über Innovatech';

  @override
  String get noRecipes => 'Für diese Tageszeit gibt es keine Gerichte.';

  @override
  String get freeOffline => 'Kostenlos, werbefrei und offline nutzbar.';

  @override
  String homeSummary(String count) {
    return 'Deine Küche, ganz nach deinem Geschmack. $count Artikel zu Hause.';
  }

  @override
  String get pantryDescription =>
      'Sieh dir deine Lebensmittel an und organisiere sie.';

  @override
  String get shoppingDescription =>
      'Notiere, was du brauchst, und füge es der Vorratskammer hinzu.';

  @override
  String get dishIdeasDescription =>
      'Dominikanische Ideen mit dem, was du zu Hause hast.';

  @override
  String get informationDescription => 'Informationen, Hilfe und Bedingungen.';

  @override
  String get quickRegistration => 'Schnelleingabe';

  @override
  String get unitOptional => 'Einheit';

  @override
  String get chooseGallery => 'Aus Galerie auswählen';

  @override
  String get takePhoto => 'Foto aufnehmen';

  @override
  String get addPhoto => 'Foto hinzufügen';

  @override
  String get addPhotoOptional => 'Foto hinzufügen (optional)';

  @override
  String get photoSelected => 'Foto ausgewählt';

  @override
  String expirationDate(String date) {
    return 'Läuft ab am $date';
  }

  @override
  String get addExpirationOptional => 'Ablaufdatum hinzufügen (optional)';

  @override
  String get emptyShopping => 'Deine Einkaufsliste ist leer.';

  @override
  String get assumedBasicsTitle => 'Als vorhanden angenommene Grundzutaten';

  @override
  String get assumedBasicsDescription =>
      'Aktivierte Zutaten gelten bei Gerichtsvorschlägen als vorhanden, auch wenn sie nicht in der Vorratskammer eingetragen sind.';

  @override
  String get dishTimeDescription => 'Basierend auf Zutaten und Tageszeit';

  @override
  String get onlyOneMissing => 'Es fehlt nur noch 1 Zutat';

  @override
  String matchPercentage(int percent) {
    return '$percent % Übereinstimmung';
  }

  @override
  String get optionalIngredient => 'Optional';

  @override
  String get expirationNotificationTitle => 'Alacena: Lebensmittel prüfen';

  @override
  String expirationNotificationBody(String name) {
    return '$name läuft heute ab.';
  }

  @override
  String get expirationChannelName => 'Ablauf-Erinnerungen';

  @override
  String get expirationChannelDescription =>
      'Lokale Erinnerungen an Ablaufdaten von Lebensmitteln.';

  @override
  String loadingFailed(String error) {
    String _temp0 = intl.Intl.selectLogic(error, {'other': ''});
    return '${_temp0}Diese Informationen konnten nicht geladen werden. Bitte versuche es erneut.';
  }

  @override
  String get categoryGroceries => 'Lebensmittel';

  @override
  String get categoryMeat => 'Fleisch';

  @override
  String get categoryDairy => 'Milchprodukte';

  @override
  String get categoryGrains => 'Getreide';

  @override
  String get categorySpices => 'Gewürze';

  @override
  String get categoryCondiments => 'Würzmittel';

  @override
  String get categoryBeverages => 'Getränke';

  @override
  String get categoryCleaning => 'Reinigungsmittel';

  @override
  String get categoryOther => 'Sonstiges';

  @override
  String get backupCopy =>
      'Sicherung wiederherstellen\nDatum: [%date%] - Schema: [%schema%] - [%photoSummary%] Dadurch werden die aktuellen Alacena-Daten ersetzt. Schlägt die abschließende Prüfung fehl, wird nach Möglichkeit die vorherige Datenbank wiederhergestellt.\nEnthaltene Fotos: [%count%].\nDiese ältere Sicherung enthält keine Fotos.\nSicherungen\nSicherungen werden lokal erstellt und gespeichert. Automatische Sicherungen bleiben im privaten App-Speicher; exportiere eine Datei, um sie extern zu sichern. Android entscheidet, wann automatische Aufgaben ausgeführt werden.\nAutomatische Sicherung\nLetzte automatische Sicherung\nFehler: [%error%]\nEs wurde noch keine automatische Sicherung abgeschlossen.\nHäufigkeit\nTäglich\nWöchentlich\nZu behaltende automatische Sicherungen\nSicherung erstellen und exportieren\nSicherung wiederherstellen\nSicherungen enthalten die Datenbank und gespeicherte Fotos. Automatische Sicherungen werden gemäß dem gewählten Limit aufbewahrt, dazu bis zu fünf manuelle Exporte. Eine Deinstallation kann alle lokalen Sicherungen löschen.\nDie Datei ist ungültig oder größer als 64 MB.\nDateiauswahl konnte nicht geöffnet werden: [%error%]\nDatei konnte nicht gelesen werden: [%error%]\nDie Sicherung ist ungültig: [%error%]\nSicherung konnte nicht wiederhergestellt werden: [%error%]\nSicherung erfolgreich wiederhergestellt.\nSicherung konnte nicht erstellt werden: [%error%]\nSicherung erstellt. Bewahre sie sicher auf.\nAutomatischer Sicherungsplan konnte nicht aktualisiert werden: [%error%]\nWiederherstellen\nAlacena-Sicherung';

  @override
  String get soundCopy =>
      'Toneinstellungen konnten nicht geladen werden.\nToneffekte\nSpeichern fehlgeschlagen: [%error%]\nEffektlautstärke';

  @override
  String get infoCopy =>
      'Entwickelt von Innovatech\nOffizielles Alacena-Logo\nRechtliche Hinweise\nNutzung künstlicher Intelligenz\nDanksagungen\nOpen-Source-Lizenzen\nEnthaltene Lizenzen ansehen\nSieh dir die Lizenzen von Flutter, Dart und den in Alacena genutzten Paketen an.\nLizenzen anzeigen\nVersion 1.0.0 - Entwickelt von Innovatech\nIm Zweifelsfall gilt die spanische Fassung.\nVollständige Version im Web lesen\nDanksagungen und Nachweise';

  @override
  String get aboutAlacenaCopy =>
      'Was ist Alacena\nAlacena ist eine kostenlose, werbefreie Offline-App zum Verwalten deiner Vorratskammer, Einkaufsliste und dominikanischen Gerichte direkt auf deinem Gerät.\nZiel\nFamilien dabei unterstützen, ihre Vorräte im Blick zu behalten, Verschwendung zu reduzieren und Einkäufe sowie Mahlzeiten einfach zu planen.\nHauptfunktionen\nVorratsinventar, Einkaufsliste, Verlauf, Rezepte/Gerichte, lokale Benachrichtigungen, lokale Sicherungen sowie Einstellungen für Sprache, Darstellung und Töne.\nVorteile\nDeine Daten bleiben auf dem Gerät, die App funktioniert ohne Internet und hilft dir schnell zu entscheiden, was eingekauft oder gekocht werden soll.\nVersion\nVersion 1.0.0 - Entwickelt von Innovatech';

  @override
  String get aboutInnovatechCopy =>
      'Über uns\nInnovatech entwickelt Apps, Plattformen und digitale Lösungen aus Baní, Peravia, Dominikanische Republik.\nMission\nNützliche, zugängliche und zuverlässige digitale Lösungen schaffen, die Alltagsaufgaben erleichtern.\nVision\nTechnologie durch einfache, bedürfnisorientierte Produkte für mehr Menschen zugänglich machen.\nDienstleistungen\nSoftwareentwicklung, mobile Apps, Webplattformen und digitale Lösungen.\nKontakt\nE-Mail: innovatech.1801@gmail.com | Website: https://innovatech1801.netlify.app/\nVersionen und Support\nBesuche die offizielle Website für Versionen, Support und Kontaktkanäle. Die verlinkte Gewerbeangabe ist eine informelle geschäftliche Kennzeichnung und keine behördliche Lizenz oder Handelsregistereintragung.';

  @override
  String get innovatechLinkLabels =>
      'Offizielle Website\nDatenschutzerklärung\nNutzungsbedingungen\nImpressum\nGewerbeangabe (informelle Kennzeichnung)';

  @override
  String get noteLabel => 'Notiz';

  @override
  String get noteOptional => 'Nicht erforderlich';

  @override
  String get noteSemanticLabel => 'Notiz, optional';

  @override
  String noteCounter(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String noteTooLong(int max) {
    return 'Die Notiz darf höchstens $max Zeichen lang sein.';
  }

  @override
  String get editItem => 'Artikel bearbeiten';

  @override
  String get shareShoppingList => 'Einkaufsliste teilen';

  @override
  String get quickAddWithNote => 'Mit Notiz hinzufügen';

  @override
  String get addNote => 'Notiz hinzufügen';

  @override
  String get faqCopy =>
      'Wie füge ich Produkte hinzu?\nTippe unter Vorrat auf Hinzufügen und gib Name, Kategorie, Menge und Einheit ein.\nWie erfasse ich Einkäufe?\nHake gekaufte Artikel unter Einkauf ab oder nutze den Verlauf zur Einsicht erfasster Käufe.\nWie lege ich Kategorien an?\nWähle beim Erstellen oder Bearbeiten eines Produkts die passende verfügbare Kategorie aus.\nWie verschiebe ich Produkte?\nBearbeite das Produkt und aktualisiere Ort oder Menge, oder prüfe Bewegungen unter Vorrat.\nWie stelle ich Daten wieder her?\nGehe zu Einstellungen > Sicherungen und wähle Sicherung wiederherstellen für eine .alacena-Datei.';

  @override
  String get privacyCopy =>
      'Vorratsverwaltung\nAlacena speichert dein Inventar, deine Einkäufe und Notizen lokal auf deinem Gerät.\nGespeicherte Daten\nDie App kann Produktnamen, Mengen, Kategorien, Fotos, Notizen und Einstellungen lokal ablegen.\nSicherungen\nDu kannst lokale .alacena-Sicherungen erstellen. Sie verlassen das Gerät nur, wenn du sie aktiv exportierst.\nSynchronisierung\nIn dieser Version erfolgt keine Cloud-Synchronisierung oder Übertragung an Innovatech-Server.\nInnovatech Website & Support\nWenn du Innovatech per Web oder E-Mail kontaktierst, gilt die Datenschutzerklärung des jeweiligen Kanals.';

  @override
  String get termsCopy =>
      'App-Nutzung\nAlacena wird für den persönlichen, lokalen Gebrauch zur Verwaltung von Vorräten, Einkäufen und Rezepten bereitgestellt.\nLokale Speicherung\nDaten werden lokal auf deinem Gerät gespeichert. Du bist für den Schutz deines Geräts und exportierter Sicherungen verantwortlich.\nSynchronisierung\nDiese Version synchronisiert keine Daten in die Cloud und überträgt deinen Bestand nicht automatisch.\nDatenverantwortung\nPrüfe Haltbarkeit, Allergien, Zustand und Lebensmittelsicherheit vor Verzehr oder Zubereitung.\nUrheberrecht und Änderungen\nMarke, Design und Software von Alacena gehören Innovatech oder ihren Lizenzgebern. Innovatech kann App und Bedingungen aktualisieren.';

  @override
  String get aiDisclosureCopy =>
      'Alacena führt keine KI-Modelle aus und sendet keine Bestandsdaten an KI-Dienste. Gerichtsvorschläge werden lokal durch Abgleich verfügbarer Zutaten mit der Tageszeit berechnet.\nWährend der Entwicklung wurden KI-Werkzeuge zur Unterstützung bei Programmierung und Textarbeit genutzt. Innovatech bleibt für die Prüfung der Software und veröffentlichten Inhalte verantwortlich. Rezepte dienen zur Orientierung; prüfe Zutaten, Allergien, Haltbarkeit und sichere Zubereitung.';

  @override
  String externalLinkFailed(String url) {
    return 'Link konnte nicht geöffnet werden: $url';
  }

  @override
  String get notifications => 'Benachrichtigungen';

  @override
  String get noPendingNotifications =>
      'Keine Ablaufbenachrichtigungen ausstehend.';

  @override
  String expiredDate(String date) {
    return 'Abgelaufen am $date';
  }

  @override
  String get backupFrequency => 'Rhythmus der automatischen Sicherung';

  @override
  String get backupNever => 'Nie';

  @override
  String get backupDaily => 'Täglich';

  @override
  String get backupWeekly => 'Wöchentlich';

  @override
  String get backupMonthly => 'Monatlich';

  @override
  String get backupEveryThreeMonths => 'Alle 3 Monate';

  @override
  String backupEveryNDays(int days) {
    return 'Alle $days Tage';
  }

  @override
  String get backupCustomDays => 'Tage zwischen Sicherungen';

  @override
  String get backupLast => 'Letzte Sicherung';

  @override
  String get backupNext => 'Nächste Sicherung';

  @override
  String get retry => 'Wiederholen';

  @override
  String get dishDescriptionTitle => 'Beschreibung';

  @override
  String get dishIngredientsTitle => 'Zutaten';

  @override
  String get dishRecipeTitle => 'Rezept';

  @override
  String get locrioVariantsTitle => 'Locrio-Varianten';

  @override
  String get baseRecipeTitle => 'Grundrezept';

  @override
  String get relatedRecipesTitle => 'Ähnliche Rezepte';

  @override
  String get variantLabel => 'Variante';

  @override
  String get backupCustomRange => 'Gibt eine Zahl von 1 bis 365 ein.';

  @override
  String get backupRetentionWarning =>
      'Bei Erreichen des Limits wird die älteste automatische Sicherung automatisch gelöscht.';

  @override
  String backupRetentionDeleteConfirm(int count) {
    return 'Es gibt $count gültige automatische Sicherungen über dem neuen Limit. Die $count ältesten löschen? Manuelle Exporte und Vorsicherungen vor einer Wiederherstellung bleiben unberührt.';
  }

  @override
  String backupRetentionEvent(String date, int count) {
    return 'Die Sicherung vom $date wurde aufgrund des Limits von $count gelöscht.';
  }

  @override
  String get shareRecipe => 'Rezept teilen';

  @override
  String get purchaseHistory => 'Kaufverlauf';

  @override
  String get purchaseHistoryEmpty => 'Noch keine Einkäufe im Verlauf.';

  @override
  String get purchaseReversalPrompt =>
      'Möchtest du diesen Kauf rückgängig machen und den Artikel wieder zur Liste hinzufügen?';

  @override
  String get purchaseReversalConflict =>
      'Der Kauf kann nicht rückgängig gemacht werden: Der Bestand wurde seitdem geändert. Es wurden keine Daten geändert.';

  @override
  String get purchaseReversalSuccess =>
      'Kauf rückgängig gemacht; der Artikel wurde zur Liste hinzugefügt.';

  @override
  String get deletePurchasePrompt => 'Möchtest du diesen Kaufeintrag löschen?';

  @override
  String get newRecipe => 'Neues Rezept';

  @override
  String get recipeNameSemantic => 'Rezeptname, erforderlich';

  @override
  String get recipeDescriptionLimit => 'Maximal 500 Zeichen';

  @override
  String get recipeMealTypes => 'Mahlzeit';

  @override
  String get recipeServings => 'Portionen';

  @override
  String get recipePrepTime => 'Vorbereitung (Min.)';

  @override
  String get recipeCookTime => 'Kochzeit (Min.)';

  @override
  String get recipeDifficulty => 'Schwierigkeit';

  @override
  String get recipeEasy => 'Einfach';

  @override
  String get recipeMedium => 'Mittel';

  @override
  String get recipeHard => 'Schwer';

  @override
  String get favoriteRecipe => 'Favorit';

  @override
  String get recipeFindIngredient => 'Zutat suchen';

  @override
  String get recipeIngredientQuantity => 'Menge';

  @override
  String get recipeAtTaste => 'Nach Geschmack';

  @override
  String get recipeStepLimit => 'Jeder Schritt muss 1–500 Zeichen lang sein.';

  @override
  String get recipeNoteLimit => 'Maximal 1000 Zeichen';

  @override
  String get recipeBreakfast => 'Frühstück';

  @override
  String get recipeLunch => 'Mittagessen';

  @override
  String get recipeDinner => 'Abendessen';

  @override
  String get recipeAnytime => 'Jederzeit';

  @override
  String get recipeDraftQuestion =>
      'Ein gespeicherter Entwurf wurde gefunden. Weiter bearbeiten?';

  @override
  String get recipeContinueDraft => 'Weiter bearbeiten';

  @override
  String get recipeDiscardDraft => 'Entwurf verwerfen';

  @override
  String get recipeDiscardChanges => 'Änderungen verwerfen?';

  @override
  String recipeSimilarPrompt(String name) {
    return 'Meintest du „$name“?';
  }

  @override
  String get recipeNameDuplicatePrompt =>
      'Es gibt bereits ein Rezept mit diesem Namen. Trotzdem speichern?';

  @override
  String get recipeSaveFailed =>
      'Rezept konnte nicht gespeichert werden. Bitte erneut versuchen.';

  @override
  String get recipeLoadFailed => 'Rezept konnte nicht geladen werden.';

  @override
  String get recipeIngredientLimit => 'Maximal 60 Zutaten.';

  @override
  String get moveUp => 'Nach oben';

  @override
  String get moveDown => 'Nach unten';

  @override
  String get recipeAliases => 'Alternativnamen, durch Kommas getrennt';

  @override
  String get recipeSaved => 'Rezept gespeichert.';

  @override
  String get recipeDraftTitle => 'Rezeptentwurf';

  @override
  String get recipeCreateIngredient => 'Zutat erstellen';

  @override
  String get recipeDefaultUnit => 'Standardeinheit';

  @override
  String get recipeNameDuplicate => 'Rezeptname existiert bereits';

  @override
  String get recipeAddIngredient => 'Zutat hinzufügen';

  @override
  String get recipeAddStep => 'Schritt hinzufügen';

  @override
  String get recipeUnsavedQuestion =>
      'Deine Änderungen werden als lokaler Entwurf gespeichert.';

  @override
  String get recipeEdit => 'Rezept bearbeiten';

  @override
  String get favoritesOnly => 'Nur Favoriten';

  @override
  String get noFavoriteDishes => 'Du hast noch keine Lieblingsgerichte.';

  @override
  String get allFilter => 'Alle';

  @override
  String get breakfastFilter => 'Frühstück';

  @override
  String get lunchFilter => 'Mittagessen';

  @override
  String get snackFilter => 'Zwischenmahlzeit';

  @override
  String get dinnerFilter => 'Abendessen';

  @override
  String get drinksFilter => 'Getränke';

  @override
  String get dessertsFilter => 'Desserts';

  @override
  String get snacksFilter => 'Snacks & Häppchen';

  @override
  String get close => 'Schließen';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get expirationLabel => 'Ablaufdatum';

  @override
  String get pantrySingleProduct => '1 erfasstes Produkt';

  @override
  String pantryMultipleProducts(int count) {
    return '$count erfasste Produkte';
  }

  @override
  String pantryFilteredCount(int shown, int total) {
    return '$shown von $total angezeigt';
  }

  @override
  String get pantrySearchHint => 'Nach Name, Kategorie, Ort oder Notiz suchen';

  @override
  String get clearSearch => 'Suche löschen';

  @override
  String get filtersLabel => 'Filter';

  @override
  String get clearFilters => 'Filter zurücksetzen';

  @override
  String get filterExpired => 'Abgelaufen';

  @override
  String get filterExpiringSoon => 'Läuft bald ab';

  @override
  String get filterNoExpiration => 'Ohne Ablaufdatum';

  @override
  String get quantityAvailable => 'Verfügbar (> 1)';

  @override
  String get quantityLow => 'Geringer Bestand (≤ 1)';

  @override
  String get quantityOut => 'Aufgebraucht';

  @override
  String get noFilterResults =>
      'Keine Produkte entsprechen den aktuellen Filtern.';

  @override
  String get viewPhoto => 'Foto ansehen';

  @override
  String get zoomReset => 'Zoom zurücksetzen';

  @override
  String get imageLoadFailed => 'Bild konnte nicht geladen werden.';

  @override
  String get recommendedDrinkTitle => 'Empfohlenes Getränk';

  @override
  String get recommendedDishTitle => 'Empfohlenes Gericht';

  @override
  String get pairingReasonCitrusSavory =>
      'Die spritzige Zitrussäure erfrischt und gleicht kräftige oder frittierte Speisen aus.';

  @override
  String get pairingReasonCitrusSeafood =>
      'Frische Zitrusnoten unterstreichen Fisch und Meeresfrüchte ideal.';

  @override
  String get pairingReasonWarmBreakfast =>
      'Warme Röstnoten passen natürlich zu herzhaftem Frühstück und Gebäck.';

  @override
  String get pairingReasonWarmDessert =>
      'Der warme, cremige Charakter harmoniert mit traditionellen Nachspeisen.';

  @override
  String get pairingReasonHerbalLight =>
      'Kräutrige, bekömmliche Noten ergänzen leichte Speisen und Suppen.';

  @override
  String get pairingReasonSmoothieSavory =>
      'Die cremige Fruchtsüße kontrastiert angenehm mit herzhaften Snacks.';

  @override
  String get pairingReasonEarthyBalanced =>
      'Bringt natürliche Frische und einen milden Kontrast zu ausgewogenen Mahlzeiten.';

  @override
  String get pairingReasonFestiveRoast =>
      'Würzige Noten heben traditionelle Desserts und Braten hervor.';

  @override
  String get pairingReasonGeneral =>
      'Eine erfrischende, ausgewogene Begleitung zu diesem Gericht.';

  @override
  String recipeMinutesShort(int minutes) {
    return '$minutes Min.';
  }

  @override
  String get idealDish => 'Ideales Gericht';

  @override
  String get idealDishSubtitle => 'Beste Übereinstimmung mit deinem Vorrat';

  @override
  String get randomDishTitle => 'Zufälliges Gericht';

  @override
  String get randomDishSubtitle =>
      'Lass dich von einer Zufallsauswahl überraschen';

  @override
  String get toastMarkedBought => 'Artikel als gekauft markiert';

  @override
  String get toastShoppingDeleted => 'Artikel gelöscht';

  @override
  String get toastPantryAdded => 'Artikel zum Vorrat hinzugefügt';

  @override
  String get toastPantryDeleted => 'Artikel aus dem Vorrat entfernt';

  @override
  String get toastChangesSaved => 'Änderungen gespeichert';

  @override
  String get toastShoppingAdded => 'Artikel zur Einkaufsliste hinzugefügt';

  @override
  String get toastIngredientsAdded => 'Zutaten zur Einkaufsliste hinzugefügt';

  @override
  String get toastMarkedOutOfStock => 'Artikel als aufgebraucht markiert';

  @override
  String get toastRecipeDeleted => 'Rezept gelöscht';

  @override
  String get toastActionFailed => 'Aktion konnte nicht ausgeführt werden';

  @override
  String get contextViewDetails => 'Details ansehen';

  @override
  String get contextEditInfo => 'Infos bearbeiten';

  @override
  String get contextEditQuantity => 'Menge bearbeiten';

  @override
  String get contextUpdateInfo => 'Infos aktualisieren';

  @override
  String get contextMarkOutOfStock => 'Als aufgebraucht markieren';

  @override
  String get contextMarkBought => 'Als gekauft markieren';

  @override
  String get contextAddToShopping => 'Zur Einkaufsliste hinzufügen';

  @override
  String get contextAddToPantry => 'Zum Vorrat hinzufügen';

  @override
  String get contextViewRecipe => 'Vollständiges Rezept ansehen';

  @override
  String get contextAddFavorite => 'Zu Favoriten hinzufügen';

  @override
  String get contextRemoveFavorite => 'Aus Favoriten entfernen';

  @override
  String get contextAddIngredientsToShopping =>
      'Zutaten zur Einkaufsliste hinzufügen';

  @override
  String get contextShare => 'Teilen';

  @override
  String get contextViewInfo => 'Informationen ansehen';

  @override
  String get variantsTitle => 'Varianten';

  @override
  String get shoppingSearchHint =>
      'Nach Name, Kategorie, Einheit oder Notiz suchen';

  @override
  String get filterPending => 'Offen';

  @override
  String get filterBought => 'Gekauft';

  @override
  String get filterToday => 'Heute';

  @override
  String get filterLast7Days => 'Letzte 7 Tage';

  @override
  String get filterOlder => 'Älter';

  @override
  String get noShoppingFilterResults =>
      'Keine Artikel entsprechen der Suche oder den Filtern.';

  @override
  String get shoppingSingleItem => '1 Artikel auf der Liste';

  @override
  String shoppingMultipleItems(int count) {
    return '$count Artikel auf der Liste';
  }

  @override
  String get generalSettings => 'Allgemeine Einstellungen';

  @override
  String get legalAndSupport => 'Rechtliches & Support';

  @override
  String get appliancesTitle => 'Küchengeräte';

  @override
  String get appliancesDescription =>
      'Verwalte deine Küchengeräte für passende Rezeptvorschläge.';

  @override
  String get soundsTitle => 'Töne';

  @override
  String get creditsTitle => 'Danksagungen';

  @override
  String get legalHubTitle => 'Rechtliches & Danksagungen';

  @override
  String get openSourceLicensesTitle => 'Open-Source-Lizenzen';

  @override
  String get usageGuideTitle => 'Bedienungsanleitung';

  @override
  String get contactSupportTitle => 'Kontakt & Support';

  @override
  String get backupsTitle => 'Sicherungen';

  @override
  String get innovatechTermsTitle => 'Innovatech-Bedingungen';

  @override
  String get innovatechPrivacyTitle => 'Innovatech-Datenschutz';

  @override
  String get deviceDataPrivacyNote =>
      'Deine Daten bleiben auf dem Gerät. Du kannst die Datenbank und zugehörige Fotos exportieren.';

  @override
  String get searchFoodHint => 'Lebensmittel suchen...';

  @override
  String get withPhotoFilter => 'Mit Foto';

  @override
  String get missingFirstSort => 'Fehlende zuerst';

  @override
  String get noResultsLabel => 'Keine Ergebnisse';

  @override
  String get selectOptionLabel => 'Option wählen';

  @override
  String get searchOptionHint => 'Option suchen...';
}
