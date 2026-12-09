// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Norwegian Bokmål (`nb`).
class AppLocalizationsNb extends AppLocalizations {
  AppLocalizationsNb([String locale = 'nb']) : super(locale);

  @override
  String get appName => 'Alacena';

  @override
  String get home => 'Hjem';

  @override
  String get pantry => 'Matbod';

  @override
  String get shopping => 'Handleliste';

  @override
  String get dishes => 'Retter';

  @override
  String get settings => 'Innstillinger';

  @override
  String get addItem => 'Legg til vare';

  @override
  String get emptyPantry => 'Matboden er tom.';

  @override
  String get randomDish => 'Tilfeldig rett';

  @override
  String get available => 'Har';

  @override
  String get missing => 'Mangler';

  @override
  String get addMissing => 'Legg manglende ingredienser til listen';

  @override
  String get theme => 'Tema';

  @override
  String get language => 'Språk';

  @override
  String get system => 'Systemvarsler';

  @override
  String get light => 'Lys';

  @override
  String get dark => 'Mørk';

  @override
  String get save => 'Lagre';

  @override
  String get cancel => 'Avbryt';

  @override
  String get delete => 'Slett';

  @override
  String get undo => 'Angre';

  @override
  String get shareDiagnosticLog => 'Del feillogg';

  @override
  String get bought => 'Kjøpt';

  @override
  String get itemName => 'Navn';

  @override
  String get inputNameRequired => 'Skriv inn et navn.';

  @override
  String inputNameMin(int min) {
    return 'Navnet må inneholde minst $min tegn.';
  }

  @override
  String inputNameMax(int max) {
    return 'Navnet kan ikke være lengre enn $max tegn.';
  }

  @override
  String get inputNameNeedsLetter =>
      'Skriv inn et gyldig navn med minst én bokstav.';

  @override
  String get inputQuantityRequired => 'Skriv inn en mengde.';

  @override
  String get inputQuantityInvalid =>
      'Skriv inn et gyldig tall, for eksempel 2 eller 2,5.';

  @override
  String get inputQuantityPositive => 'Mengden må være større enn 0.';

  @override
  String inputQuantityMax(int max) {
    return 'Mengden kan ikke overstige $max.';
  }

  @override
  String inputQuantityPrecision(int n) {
    return 'Denne enheten tillater maksimalt $n desimaler.';
  }

  @override
  String get inputUnitRequired => 'Velg en enhet.';

  @override
  String inputUnitUnsupported(String unit) {
    return 'Enheten $unit passer ikke for dette produktet.';
  }

  @override
  String get inputDateTooFar =>
      'Datoen kan ikke være mer enn 10 år fram i tid.';

  @override
  String get inputExpiredWarning =>
      'Dette produktet har allerede gått ut på dato.';

  @override
  String inputIntegerRange(int min, int max) {
    return 'Skriv inn et tall mellom $min og $max.';
  }

  @override
  String get inputPhotoUnsupported =>
      'Formatet støttes ikke. Bruk JPG, PNG eller WebP.';

  @override
  String inputPhotoTooLarge(int max) {
    return 'Bildet overskrider maksimal størrelse på $max MB.';
  }

  @override
  String get inputPhotoUnreadable => 'Bildet kunne ikke leses. Velg et annet.';

  @override
  String get inputReviewFields => 'Kontroller de markerte feltene.';

  @override
  String get duplicateTitle => 'Et produkt med samme pakning finnes allerede.';

  @override
  String get duplicateSum => 'Legg til eksisterende';

  @override
  String get duplicateSeparate => 'Opprett separat';

  @override
  String get openSettings => 'Åpne innstillinger';

  @override
  String get inputPhotoPermission =>
      'Tillatelsen er deaktivert. Åpne innstillingene for å tillate tilgang.';

  @override
  String get category => 'Kategori';

  @override
  String get quantity => 'Mengde';

  @override
  String get location => 'Plassering';

  @override
  String get faq => 'Vanlige spørsmål';

  @override
  String get terms => 'Vilkår og betingelser';

  @override
  String get privacy => 'Personvernerklæring';

  @override
  String get aboutAlacena => 'Om Alacena';

  @override
  String get aboutInnovatech => 'Om Innovatech';

  @override
  String get noRecipes => 'Ingen retter for dette tidspunktet.';

  @override
  String get freeOffline => 'Gratis, reklamefri og fungerer offline.';

  @override
  String homeSummary(String count) {
    return 'Kjøkkenet organisert på din måte. $count varer hjemme.';
  }

  @override
  String get pantryDescription => 'Se gjennom og organiser matvarene dine.';

  @override
  String get shoppingDescription =>
      'Skriv ned det du trenger, og legg det til i matskapet.';

  @override
  String get dishIdeasDescription =>
      'Dominikanske ideer med det du har hjemme.';

  @override
  String get informationDescription => 'Informasjon, hjelp og vilkår.';

  @override
  String get quickRegistration => 'Hurtigregistrering';

  @override
  String get unitOptional => 'Enhet';

  @override
  String get chooseGallery => 'Velg fra galleri';

  @override
  String get takePhoto => 'Ta bilde';

  @override
  String get addPhoto => 'Legg til bilde';

  @override
  String get addPhotoOptional => 'Legg til bilde (valgfritt)';

  @override
  String get photoSelected => 'Bilde valgt';

  @override
  String expirationDate(String date) {
    return 'Utløper $date';
  }

  @override
  String get addExpirationOptional => 'Legg til utløpsdato (valgfritt)';

  @override
  String get emptyShopping => 'Handlelisten er tom.';

  @override
  String get assumedBasicsTitle => 'Antatte basisvarer';

  @override
  String get assumedBasicsDescription =>
      'Aktiverte ingredienser regnes som tilgjengelige i rettforslag, selv om de ikke er registrert i matskapet.';

  @override
  String get dishTimeDescription =>
      'Basert på ingrediensene dine og tidspunktet på dagen';

  @override
  String get onlyOneMissing => 'Jeg mangler bare én ingrediens';

  @override
  String matchPercentage(int percent) {
    return '$percent% treff';
  }

  @override
  String get optionalIngredient => 'Valgfri';

  @override
  String get expirationNotificationTitle => 'Alacena: sjekk matvarene dine';

  @override
  String expirationNotificationBody(String name) {
    return '$name utløper i dag.';
  }

  @override
  String get expirationChannelName => 'Utløpspåminnelser';

  @override
  String get expirationChannelDescription =>
      'Lokale påminnelser om matvarers utløpsdatoer.';

  @override
  String loadingFailed(String error) {
    String _temp0 = intl.Intl.selectLogic(error, {'other': ''});
    return '${_temp0}Kunne ikke laste inn informasjonen. Prøv igjen.';
  }

  @override
  String get categoryGroceries => 'Dagligvarer';

  @override
  String get categoryMeat => 'Kjøtt';

  @override
  String get categoryDairy => 'Meieriprodukter';

  @override
  String get categoryGrains => 'Korn';

  @override
  String get categorySpices => 'Krydder';

  @override
  String get categoryCondiments => 'Krydderblandinger';

  @override
  String get categoryBeverages => 'Drikkevarer';

  @override
  String get categoryCleaning => 'Rengjøring';

  @override
  String get categoryOther => 'Annet';

  @override
  String get backupCopy =>
      'Gjenopprett sikkerhetskopi\nDato: [%date%] - Skjema: [%schema%] - [%photoSummary%] Dette erstatter nåværende data i Alacena. Hvis sluttkontrollen mislykkes, gjenopprettes den forrige databasen om mulig.\nInkluderte bilder: [%count%].\nDenne eldre sikkerhetskopien inneholder ikke bilder.\nSikkerhetskopier\nSikkerhetskopier opprettes og lagres lokalt. Automatiske sikkerhetskopier ligger i appens private lagring; eksporter en fil for å lagre den utenfor enheten. Android styrer når automatiske oppgaver kjøres.\nAutomatisk sikkerhetskopi\nSiste automatiske sikkerhetskopi\nFeil: [%error%]\nIngen automatisk sikkerhetskopi er fullført ennå.\nFrekvens\nDaglig\nUkentlig\nAutomatiske kopier å beholde\nOpprett og eksporter sikkerhetskopi\nGjenopprett en sikkerhetskopi\nSikkerhetskopier inkluderer databasen og lagrede bilder. Automatiske kopier beholdes opptil valgt grense, sammen med opptil fem manuelle eksporter. Avinstallasjon kan slette alle lokale kopier.\nFilen er ugyldig eller større enn 64 MB.\nKunne ikke åpne filvelger: [%error%]\nKunne ikke lese filen: [%error%]\nSikkerhetskopien er ugyldig: [%error%]\nKunne ikke gjenopprette sikkerhetskopien: [%error%]\nSikkerhetskopi gjenopprettet.\nKunne ikke opprette sikkerhetskopi: [%error%]\nSikkerhetskopi opprettet. Lagre den på et trygt sted.\nKunne ikke oppdatere automatisk tidsplan: [%error%]\nGjenopprett\nAlacena-sikkerhetskopi';

  @override
  String get soundCopy =>
      'Kunne ikke laste inn lydinnstillinger.\nLydeffekter\nKunne ikke lagre: [%error%]\nEffektvolum';

  @override
  String get infoCopy =>
      'Utviklet av Innovatech\nOffisiell Alacena-logo\nJuridisk informasjon\nBruk av kunstig intelligens\nAnerkjennelser\nÅpen kildekode-lisenser\nVis inkluderte lisenser\nSe lisensene for Flutter, Dart og avhengighetene som følger med Alacena.\nVis lisenser\nVersjon 1.0.0 - Utviklet av Innovatech\nVed uoverensstemmelse gjelder den spanske versjonen.\nLes fullversjonen på nettet\nKreditter og kilder';

  @override
  String get aboutAlacenaCopy =>
      'Hva er Alacena\nAlacena er en gratis, reklamefri offline-app for å organisere spiskammeret, handlelisten og dominikanske retter på enheten din.\nFormål\nHjelpe familier med å holde oversikt over hva de har, redusere matsvinn og enkelt planlegge innkjøp og måltider.\nHovedfunksjoner\nSpiskammerbeholdning, handleliste, historikk, oppskrifter og retter, lokale varsler, lokale sikkerhetskopier samt innstillinger for språk, utseende og lyd.\nFordeler\nDataene dine blir på enheten, appen virker uten internett og hjelper deg å raskt velge hva du skal kjøpe eller lage.\nVersjon\nVersjon 1.0.0 - Utviklet av Innovatech';

  @override
  String get aboutInnovatechCopy =>
      'Hvem vi er\nInnovatech utvikler apper, plattformer og digitale løsninger fra Baní, Peravia, Den dominikanske republikk.\nMisjon\nSkape nyttige, tilgjengelige og pålitelige digitale løsninger som forenkler hverdagen.\nVisjon\nBringe teknologi nærmere flere mennesker gjennom enkle produkter tilpasset deres behov.\nTjenester\nProgramvareutvikling, mobilapper, nettplattformer og digitale løsninger.\nKontakt\nE-post: innovatech.1801@gmail.com | Nettsted: https://innovatech1801.netlify.app/\nVersjoner og støtte\nBesøk det offisielle nettstedet for versjoner, støtte og kontaktkanaler. Den lenkede næringslisensen er en uformell kommersiell identifikasjon og utgjør ingen offentlig lisens eller foretaksregistrering.';

  @override
  String get innovatechLinkLabels =>
      'Offisielt nettsted\nPersonvernerklæring\nVilkår\nJuridisk merknad\nNæringslisens (uformell identifikasjon)';

  @override
  String get noteLabel => 'Notat';

  @override
  String get noteOptional => 'Valgfritt';

  @override
  String get noteSemanticLabel => 'Notat, valgfritt';

  @override
  String noteCounter(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String noteTooLong(int max) {
    return 'Notatet kan ikke være lengre enn $max tegn.';
  }

  @override
  String get editItem => 'Rediger vare';

  @override
  String get shareShoppingList => 'Del handleliste';

  @override
  String get quickAddWithNote => 'Legg til med notat';

  @override
  String get addNote => 'Legg til notat';

  @override
  String get faqCopy =>
      'Hvordan legger jeg til varer?\nTrykk på Legg til i Spiskammer og fyll inn navn, kategori, mengde og enhet.\nHvordan registrerer jeg kjøp?\nMerk kjøpte varer under Handleliste eller bruk historikken til å se registrerte kjøp.\nHvordan oppretter jeg kategorier?\nNår du oppretter eller redigerer en vare, velger du kategorien som passer best.\nHvordan flytter jeg varer?\nRediger varen og oppdater plassering eller mengde, eller bruk Bevegelser i Spiskammer.\nHvordan gjenoppretter jeg data?\nGå til Innstillinger > Sikkerhetskopier og bruk Gjenopprett sikkerhetskopi for å importere en .alacena-fil.';

  @override
  String get privacyCopy =>
      'Lagerstyring\nAlacena lagrer beholdningen, innkjøp og notater lokalt slik at du kan styre spiskammeret.\nLagret informasjon\nAppen kan lagre varenavn, mengder, kategorier, bilder, notater og innstillinger på enheten.\nSikkerhetskopier\nDu kan opprette lokale .alacena-sikkerhetskopier. De forlater kun enheten når du velger å eksportere dem.\nSynkronisering\nDet er ingen automatisk synkronisering eller overføring av data til Innovatech-servere i denne versjonen.\nInnovatech nettsted og støtte\nHvis du kontakter Innovatech via nett eller e-post, gjelder personvernerklæringen for den aktuelle kanalen.';

  @override
  String get termsCopy =>
      'Bruk av appen\nAlacena tilbys til personlig/lokal bruk for å administrere lager, innkjøp og oppskrifter på en lovlig og ansvarlig måte.\nLokal lagring\nData lagres lokalt på enheten din. Du er ansvarlig for å beskytte enheten og eksporterte sikkerhetskopier.\nSynkronisering\nGjeldende versjon synkroniserer ikke data i skyen og sender ikke beholdningen din automatisk.\nDataansvar\nKontroller utløpsdatoer, allergier, matens tilstand og matsikkerhet før tilberedning eller bruk.\nImmaterielle rettigheter og endringer\nAlacenas merke, design og programvare tilhører Innovatech eller lisensgivere. Innovatech kan oppdatere appen og disse vilkårene.';

  @override
  String get aiDisclosureCopy =>
      'Alacena kjører ingen modeller for kunstig intelligens og sender ikke lagerdata til AI-tjenester. Forslag til retter beregnes lokalt ved å sammenligne tilgjengelige ingredienser med tiden på døgnet.\nUnder utviklingen ble AI-verktøy brukt som støtte til programmering og skriving. Innovatech er fortsatt ansvarlig for gjennomgang av programvare og publisert innhold. Oppskrifter er veiledende; sjekk ingredienser, allergier, holdbarhet og trygg tilberedning.';

  @override
  String externalLinkFailed(String url) {
    return 'Kunne ikke åpne lenken: $url';
  }

  @override
  String get notifications => 'Varsler';

  @override
  String get noPendingNotifications => 'Ingen ventende utløpsvarsler.';

  @override
  String expiredDate(String date) {
    return 'Utløp $date';
  }

  @override
  String get backupFrequency => 'Frekvens for automatisk sikkerhetskopi';

  @override
  String get backupNever => 'Aldri';

  @override
  String get backupDaily => 'Daglig';

  @override
  String get backupWeekly => 'Ukentlig';

  @override
  String get backupMonthly => 'Månedlig';

  @override
  String get backupEveryThreeMonths => 'Hver 3. måned';

  @override
  String backupEveryNDays(int days) {
    return 'Hver $days. dag';
  }

  @override
  String get backupCustomDays => 'Dager mellom kopier';

  @override
  String get backupLast => 'Siste kopi';

  @override
  String get backupNext => 'Neste kopi';

  @override
  String get retry => 'Prøv igjen';

  @override
  String get dishDescriptionTitle => 'Beskrivelse';

  @override
  String get dishIngredientsTitle => 'Ingredienser';

  @override
  String get dishRecipeTitle => 'Oppskrift';

  @override
  String get locrioVariantsTitle => 'Locrio-varianter';

  @override
  String get baseRecipeTitle => 'Grunnoppskrift';

  @override
  String get relatedRecipesTitle => 'Relaterte oppskrifter';

  @override
  String get variantLabel => 'Variant';

  @override
  String get backupCustomRange => 'Skriv inn et tall mellom 1 og 365.';

  @override
  String get backupRetentionWarning =>
      'Når grensen nås, blir den eldste automatiske sikkerhetskopien slettet automatisk.';

  @override
  String backupRetentionDeleteConfirm(int count) {
    return 'Det finnes $count gyldige automatiske sikkerhetskopier over den nye grensen. Slette de $count eldste? Manuelle eksporter og sikkerhetskopier før gjenoppretting påvirkes ikke.';
  }

  @override
  String backupRetentionEvent(String date, int count) {
    return 'Sikkerhetskopien fra $date ble slettet på grunn av grensen på $count.';
  }

  @override
  String get shareRecipe => 'Del oppskrift';

  @override
  String get purchaseHistory => 'Kjøpshistorikk';

  @override
  String get purchaseHistoryEmpty =>
      'Det finnes ingen kjøp i historikken ennå.';

  @override
  String get purchaseReversalPrompt =>
      'Vil du angre kjøpet og legge varen tilbake på listen?';

  @override
  String get purchaseReversalConflict =>
      'Kjøpet kan ikke angres fordi lageret er endret etterpå. Ingen data ble endret.';

  @override
  String get purchaseReversalSuccess =>
      'Kjøpet er angret, og varen er tilbake på listen.';

  @override
  String get deletePurchasePrompt => 'Vil du slette denne kjøpsoppføringen?';

  @override
  String get newRecipe => 'Ny oppskrift';

  @override
  String get recipeNameSemantic => 'Oppskriftsnavn, påkrevd';

  @override
  String get recipeDescriptionLimit => 'Opptil 500 tegn';

  @override
  String get recipeMealTypes => 'Måltidstid';

  @override
  String get recipeServings => 'Porsjoner';

  @override
  String get recipePrepTime => 'Forberedelse (min)';

  @override
  String get recipeCookTime => 'Tilberedning (min)';

  @override
  String get recipeDifficulty => 'Vanskelighetsgrad';

  @override
  String get recipeEasy => 'Enkel';

  @override
  String get recipeMedium => 'Middels';

  @override
  String get recipeHard => 'Vanskelig';

  @override
  String get favoriteRecipe => 'Favoritt';

  @override
  String get recipeFindIngredient => 'Finn ingrediens';

  @override
  String get recipeIngredientQuantity => 'Mengde';

  @override
  String get recipeAtTaste => 'Etter smak';

  @override
  String get recipeStepLimit => 'Hvert steg må inneholde 1–500 tegn.';

  @override
  String get recipeNoteLimit => 'Opptil 1000 tegn';

  @override
  String get recipeBreakfast => 'Frokost';

  @override
  String get recipeLunch => 'Lunsj';

  @override
  String get recipeDinner => 'Middag';

  @override
  String get recipeAnytime => 'Når som helst';

  @override
  String get recipeDraftQuestion =>
      'Et lagret utkast ble funnet. Fortsette redigeringen?';

  @override
  String get recipeContinueDraft => 'Fortsett redigering';

  @override
  String get recipeDiscardDraft => 'Forkast utkast';

  @override
  String get recipeDiscardChanges => 'Forkaste endringer?';

  @override
  String recipeSimilarPrompt(String name) {
    return 'Mente du «$name»?';
  }

  @override
  String get recipeNameDuplicatePrompt =>
      'Du har allerede en oppskrift med dette navnet. Lagre likevel?';

  @override
  String get recipeSaveFailed => 'Kunne ikke lagre oppskriften. Prøv igjen.';

  @override
  String get recipeLoadFailed => 'Kunne ikke laste oppskriften.';

  @override
  String get recipeIngredientLimit => 'Maksimalt 60 ingredienser.';

  @override
  String get moveUp => 'Flytt opp';

  @override
  String get moveDown => 'Flytt ned';

  @override
  String get recipeAliases => 'Kallenavn, adskilt med komma';

  @override
  String get recipeSaved => 'Oppskrift lagret.';

  @override
  String get recipeDraftTitle => 'Oppskriftsutkast';

  @override
  String get recipeCreateIngredient => 'Opprett ingrediens';

  @override
  String get recipeDefaultUnit => 'Standardenhet';

  @override
  String get recipeNameDuplicate => 'Oppskriftsnavnet finnes allerede';

  @override
  String get recipeAddIngredient => 'Legg til ingrediens';

  @override
  String get recipeAddStep => 'Legg til steg';

  @override
  String get recipeUnsavedQuestion =>
      'Endringene dine blir lagret som et lokalt utkast.';

  @override
  String get recipeEdit => 'Rediger oppskrift';

  @override
  String get favoritesOnly => 'Kun favoritter';

  @override
  String get noFavoriteDishes => 'Du har ingen favorittretter ennå.';

  @override
  String get allFilter => 'Alle';

  @override
  String get breakfastFilter => 'Frokost';

  @override
  String get lunchFilter => 'Lunsj';

  @override
  String get snackFilter => 'Mellommåltid';

  @override
  String get dinnerFilter => 'Middag';

  @override
  String get drinksFilter => 'Drikke';

  @override
  String get dessertsFilter => 'Desserter';

  @override
  String get snacksFilter => 'Småsnacks';

  @override
  String get close => 'Lukk';

  @override
  String get edit => 'Rediger';

  @override
  String get expirationLabel => 'Utløpsdato';

  @override
  String get pantrySingleProduct => '1 registrert vare';

  @override
  String pantryMultipleProducts(int count) {
    return '$count registrerte varer';
  }

  @override
  String pantryFilteredCount(int shown, int total) {
    return 'Viser $shown av $total';
  }

  @override
  String get pantrySearchHint =>
      'Søk etter navn, kategori, plassering eller notat';

  @override
  String get clearSearch => 'Tøm søk';

  @override
  String get filtersLabel => 'Filtre';

  @override
  String get clearFilters => 'Fjern filtre';

  @override
  String get filterExpired => 'Utløpt';

  @override
  String get filterExpiringSoon => 'Utløper snart';

  @override
  String get filterNoExpiration => 'Uten utløpsdato';

  @override
  String get quantityAvailable => 'Tilgjengelig (> 1)';

  @override
  String get quantityLow => 'Lav beholdning (≤ 1)';

  @override
  String get quantityOut => 'Utsolgt';

  @override
  String get noFilterResults => 'Ingen varer passer til gjeldende filtre.';

  @override
  String get viewPhoto => 'Se bilde';

  @override
  String get zoomReset => 'Tilbakestill zoom';

  @override
  String get imageLoadFailed => 'Kunne ikke laste inn bildet.';

  @override
  String get recommendedDrinkTitle => 'Anbefalt drikke';

  @override
  String get recommendedDishTitle => 'Anbefalt rett';

  @override
  String get pairingReasonCitrusSavory =>
      'Frisk sitrussyre frisker opp og balanserer kraftige og friterte retter.';

  @override
  String get pairingReasonCitrusSeafood =>
      'Friske sitrustoner fremhever smaken av fisk og sjømat.';

  @override
  String get pairingReasonWarmBreakfast =>
      'Varme ristede toner passer naturlig til frokost og småretter.';

  @override
  String get pairingReasonWarmDessert =>
      'Den varme, kremede fylden harmonerer med tradisjonelle desserter.';

  @override
  String get pairingReasonHerbalLight =>
      'Urtepregede, milde noter passer fint til lette retter og varme supper.';

  @override
  String get pairingReasonSmoothieSavory =>
      'Kremet fruktsødme gir en fin kontrast til salte retter og frokost.';

  @override
  String get pairingReasonEarthyBalanced =>
      'Gir naturlig friskhet og myk kontrast til balanserte måltider.';

  @override
  String get pairingReasonFestiveRoast =>
      'Krydrede noter løfter tradisjonelle desserter og stekt kjøtt.';

  @override
  String get pairingReasonGeneral =>
      'En forfriskende og velbalansert kombinasjon til denne retten.';

  @override
  String recipeMinutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get idealDish => 'Ideell rett';

  @override
  String get idealDishSubtitle => 'Beste treff med spiskammeret ditt';

  @override
  String get randomDishTitle => 'Tilfeldig rett';

  @override
  String get randomDishSubtitle => 'La deg overraske med et tilfeldig valg';

  @override
  String get toastMarkedBought => 'Vare merket som kjøpt';

  @override
  String get toastShoppingDeleted => 'Vare slettet';

  @override
  String get toastPantryAdded => 'Vare lagt til i spiskammeret';

  @override
  String get toastPantryDeleted => 'Vare fjernet fra spiskammeret';

  @override
  String get toastChangesSaved => 'Endringer lagret';

  @override
  String get toastShoppingAdded => 'Vare lagt til i handlelisten';

  @override
  String get toastIngredientsAdded => 'Ingredienser lagt til i handlelisten';

  @override
  String get toastMarkedOutOfStock => 'Vare merket som utsolgt';

  @override
  String get toastRecipeDeleted => 'Oppskrift slettet';

  @override
  String get toastActionFailed => 'Kunne ikke fullføre handlingen';

  @override
  String get contextViewDetails => 'Vis detaljer';

  @override
  String get contextEditInfo => 'Rediger informasjon';

  @override
  String get contextEditQuantity => 'Rediger mengde';

  @override
  String get contextUpdateInfo => 'Oppdater informasjon';

  @override
  String get contextMarkOutOfStock => 'Merk som utsolgt';

  @override
  String get contextMarkBought => 'Merk som kjøpt';

  @override
  String get contextAddToShopping => 'Legg til i handlelisten';

  @override
  String get contextAddToPantry => 'Legg til i spiskammeret';

  @override
  String get contextViewRecipe => 'Vis hele oppskriften';

  @override
  String get contextAddFavorite => 'Legg til i favoritter';

  @override
  String get contextRemoveFavorite => 'Fjern fra favoritter';

  @override
  String get contextAddIngredientsToShopping => 'Legg ingredienser i listen';

  @override
  String get contextShare => 'Del';

  @override
  String get contextViewInfo => 'Vis informasjon';

  @override
  String get variantsTitle => 'Varianter';

  @override
  String get shoppingSearchHint =>
      'Søk etter navn, kategori, enhet eller notat';

  @override
  String get filterPending => 'Venter';

  @override
  String get filterBought => 'Kjøpt';

  @override
  String get filterToday => 'I dag';

  @override
  String get filterLast7Days => 'Siste 7 dager';

  @override
  String get filterOlder => 'Eldre';

  @override
  String get noShoppingFilterResults =>
      'Ingen varer passer til søket eller aktive filtre.';

  @override
  String get shoppingSingleItem => '1 vare på listen';

  @override
  String shoppingMultipleItems(int count) {
    return '$count varer på listen';
  }

  @override
  String get generalSettings => 'Generelle innstillinger';

  @override
  String get legalAndSupport => 'Juridisk og støtte';

  @override
  String get appliancesTitle => 'Kjøkkenapparater';

  @override
  String get appliancesDescription =>
      'Administrer kjøkkenapparatene dine for skreddersydde oppskriftsforslag.';

  @override
  String get soundsTitle => 'Lyder';

  @override
  String get creditsTitle => 'Anerkjennelser';

  @override
  String get legalHubTitle => 'Juridisk senter og kreditering';

  @override
  String get openSourceLicensesTitle => 'Åpen kildekode-lisenser';

  @override
  String get usageGuideTitle => 'Brukerveiledning';

  @override
  String get contactSupportTitle => 'Kontakt og støtte';

  @override
  String get backupsTitle => 'Sikkerhetskopier';

  @override
  String get innovatechTermsTitle => 'Innovatech vilkår';

  @override
  String get innovatechPrivacyTitle => 'Innovatech personvern';

  @override
  String get deviceDataPrivacyNote =>
      'Dataene dine forblir på enheten. Du kan eksportere databasen og tilknyttede bilder.';

  @override
  String get searchFoodHint => 'Søk matvare...';

  @override
  String get withPhotoFilter => 'Med bilde';

  @override
  String get missingFirstSort => 'Manglende først';

  @override
  String get noResultsLabel => 'Ingen resultater';

  @override
  String get selectOptionLabel => 'Velg alternativ';

  @override
  String get searchOptionHint => 'Søk alternativ...';
}
