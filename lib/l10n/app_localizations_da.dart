// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Danish (`da`).
class AppLocalizationsDa extends AppLocalizations {
  AppLocalizationsDa([String locale = 'da']) : super(locale);

  @override
  String get appName => 'Alacena';

  @override
  String get home => 'Hjem';

  @override
  String get pantry => 'Spisekammer';

  @override
  String get shopping => 'Indkøb';

  @override
  String get dishes => 'Retter';

  @override
  String get settings => 'Indstillinger';

  @override
  String get addItem => 'Tilføj vare';

  @override
  String get emptyPantry => 'Dit spisekammer er tomt.';

  @override
  String get randomDish => 'Tilfældig ret';

  @override
  String get available => 'Har';

  @override
  String get missing => 'Mangler';

  @override
  String get addMissing => 'Føj manglende ingredienser til listen';

  @override
  String get theme => 'Tema';

  @override
  String get language => 'Sprog';

  @override
  String get system => 'Systemmeddelelser';

  @override
  String get light => 'Lys';

  @override
  String get dark => 'Mørk';

  @override
  String get save => 'Gem';

  @override
  String get cancel => 'Annuller';

  @override
  String get delete => 'Slet';

  @override
  String get undo => 'Fortryd';

  @override
  String get shareDiagnosticLog => 'Del fejllog';

  @override
  String get bought => 'Købt';

  @override
  String get itemName => 'Navn';

  @override
  String get inputNameRequired => 'Indtast et navn.';

  @override
  String inputNameMin(int min) {
    return 'Navnet skal indeholde mindst $min tegn.';
  }

  @override
  String inputNameMax(int max) {
    return 'Navnet må højst indeholde $max tegn.';
  }

  @override
  String get inputNameNeedsLetter =>
      'Indtast et gyldigt navn med mindst ét bogstav.';

  @override
  String get inputQuantityRequired => 'Indtast en mængde.';

  @override
  String get inputQuantityInvalid =>
      'Indtast et gyldigt tal, f.eks. 2 eller 2,5.';

  @override
  String get inputQuantityPositive => 'Mængden skal være større end 0.';

  @override
  String inputQuantityMax(int max) {
    return 'Mængden må ikke overstige $max.';
  }

  @override
  String inputQuantityPrecision(int n) {
    return 'Denne enhed tillader højst $n decimaler.';
  }

  @override
  String get inputUnitRequired => 'Vælg en enhed.';

  @override
  String inputUnitUnsupported(String unit) {
    return 'Enheden $unit passer ikke til dette produkt.';
  }

  @override
  String get inputDateTooFar => 'Datoen må ikke være mere end 10 år fremme.';

  @override
  String get inputExpiredWarning => 'Dette produkt er allerede udløbet.';

  @override
  String inputIntegerRange(int min, int max) {
    return 'Indtast et tal mellem $min og $max.';
  }

  @override
  String get inputPhotoUnsupported =>
      'Formatet understøttes ikke. Brug JPG, PNG eller WebP.';

  @override
  String inputPhotoTooLarge(int max) {
    return 'Billedet overskrider den maksimale størrelse på $max MB.';
  }

  @override
  String get inputPhotoUnreadable =>
      'Billedet kunne ikke læses. Vælg et andet.';

  @override
  String get inputReviewFields => 'Kontrollér de markerede felter.';

  @override
  String get duplicateTitle =>
      'Et produkt med samme emballage findes allerede.';

  @override
  String get duplicateSum => 'Læg til det eksisterende';

  @override
  String get duplicateSeparate => 'Opret separat';

  @override
  String get openSettings => 'Åbn indstillinger';

  @override
  String get inputPhotoPermission =>
      'Tilladelsen er slået fra. Åbn indstillingerne for at tillade adgang.';

  @override
  String get category => 'Kategori';

  @override
  String get quantity => 'Mængde';

  @override
  String get location => 'Placering';

  @override
  String get faq => 'Ofte stillede spørgsmål';

  @override
  String get terms => 'Vilkår og betingelser';

  @override
  String get privacy => 'Privatlivspolitik';

  @override
  String get aboutAlacena => 'Om Alacena';

  @override
  String get aboutInnovatech => 'Om Innovatech';

  @override
  String get noRecipes => 'Der er ingen retter til dette tidspunkt på dagen.';

  @override
  String get freeOffline => 'Gratis, reklamefri og fungerer offline.';

  @override
  String homeSummary(String count) {
    return 'Dit køkken organiseret på din måde. $count varer derhjemme.';
  }

  @override
  String get pantryDescription => 'Se og organiser dine fødevarer.';

  @override
  String get shoppingDescription =>
      'Skriv det, du mangler, på listen, og flyt det til køkkenlageret.';

  @override
  String get dishIdeasDescription =>
      'Dominikanske idéer med det, du har derhjemme.';

  @override
  String get informationDescription => 'Information, hjælp og vilkår.';

  @override
  String get quickRegistration => 'Hurtig registrering';

  @override
  String get unitOptional => 'Enhed';

  @override
  String get chooseGallery => 'Vælg fra galleri';

  @override
  String get takePhoto => 'Tag et billede';

  @override
  String get addPhoto => 'Tilføj foto';

  @override
  String get addPhotoOptional => 'Tilføj foto (valgfrit)';

  @override
  String get photoSelected => 'Foto valgt';

  @override
  String expirationDate(String date) {
    return 'Udløber $date';
  }

  @override
  String get addExpirationOptional => 'Tilføj udløbsdato (valgfrit)';

  @override
  String get emptyShopping => 'Din indkøbsliste er tom.';

  @override
  String get assumedBasicsTitle => 'Antagne basisvarer';

  @override
  String get assumedBasicsDescription =>
      'Aktiverede ingredienser regnes som tilgængelige i retforslag, selvom de ikke er registreret i køkkenlageret.';

  @override
  String get dishTimeDescription =>
      'Ud fra dine ingredienser og tidspunktet på dagen';

  @override
  String get onlyOneMissing => 'Jeg mangler kun 1 ingrediens';

  @override
  String matchPercentage(int percent) {
    return '$percent% match';
  }

  @override
  String get optionalIngredient => 'Valgfri';

  @override
  String get expirationNotificationTitle => 'Alacena: tjek dine fødevarer';

  @override
  String expirationNotificationBody(String name) {
    return '$name udløber i dag.';
  }

  @override
  String get expirationChannelName => 'Udløbspåmindelser';

  @override
  String get expirationChannelDescription =>
      'Lokale påmindelser om fødevarers udløbsdatoer.';

  @override
  String loadingFailed(String error) {
    String _temp0 = intl.Intl.selectLogic(error, {'other': ''});
    return '${_temp0}Oplysningerne kunne ikke indlæses. Prøv igen.';
  }

  @override
  String get categoryGroceries => 'Dagligvarer';

  @override
  String get categoryMeat => 'Kød';

  @override
  String get categoryDairy => 'Mejeriprodukter';

  @override
  String get categoryGrains => 'Korn';

  @override
  String get categorySpices => 'Krydderier';

  @override
  String get categoryCondiments => 'Krydderier';

  @override
  String get categoryBeverages => 'Drikkevarer';

  @override
  String get categoryCleaning => 'Rengøring';

  @override
  String get categoryOther => 'Andet';

  @override
  String get backupCopy =>
      'Gendan sikkerhedskopi\nDato: [%date%] - Skema: [%schema%] - [%photoSummary%] Dette erstatter nuværende Alacena-data. Hvis den endelige validering fejler, gendannes den tidligere database om muligt.\nInkluderede billeder: [%count%].\nDenne ældre sikkerhedskopi indeholder ingen billeder.\nSikkerhedskopier\nSikkerhedskopier oprettes og gemmes lokalt. Automatiske kopier gemmes i appens private lager; eksporter en kopi for at gemme den uden for enheden. Android styrer, hvornår automatiske opgaver kører.\nAutomatisk sikkerhedskopi\nSeneste automatiske sikkerhedskopi\nFejl: [%error%]\nDer er endnu ikke gennemført nogen automatisk sikkerhedskopi.\nHyppighed\nDagligt\nUgentligt\nAutomatiske sikkerhedskopier der beholdes\nOpret og eksporter sikkerhedskopi\nGendan en sikkerhedskopi\nSikkerhedskopier omfatter databasen og gemte fotos. Automatiske kopier gemmes op til den valgte grænse samt op til fem manuelle eksporter. Afinstallation kan slette alle lokale kopier.\nFilen er ugyldig eller større end 64 MB.\nKunne ikke åbne filvælger: [%error%]\nKunne ikke læse filen: [%error%]\nSikkerhedskopien er ugyldig: [%error%]\nKunne ikke gendanne sikkerhedskopien: [%error%]\nSikkerhedskopi gendannet.\nKunne ikke oprette sikkerhedskopi: [%error%]\nSikkerhedskopi oprettet. Gem den et sikkert sted.\nKunne ikke opdatere automatisk tidsplan: [%error%]\nGendan\nAlacena-sikkerhedskopi';

  @override
  String get soundCopy =>
      'Kunne ikke indlæse lydindstillinger.\nLydeffekter\nKunne ikke gemme: [%error%]\nLydstyrke for effekter';

  @override
  String get infoCopy =>
      'Udviklet af Innovatech\nOfficielt Alacena-logo\nJuridiske oplysninger\nBrug af kunstig intelligens\nAnerkendelser\nOpen source-licenser\nSe inkluderede licenser\nSe licenserne for Flutter, Dart og de afhængigheder der følger med Alacena.\nVis licenser\nVersion 1.0.0 - Udviklet af Innovatech\nVed uoverensstemmelse har den spanske version forrang.\nLæs hele versionen på nettet\nKreditter og kilder';

  @override
  String get aboutAlacenaCopy =>
      'Hvad er Alacena\nAlacena er en gratis, reklamefri offline-app til at organisere dit spisekammer, indkøb og dominikanske retter på din enhed.\nFormål\nHjælpe familier med at holde styr på deres varer, mindske madspild og nemt planlægge indkøb og måltider.\nHovedfunktioner\nSpisekammerbeholdning, indkøbsliste, historik, opskrifter og retter, lokale notifikationer, lokale sikkerhedskopier samt sprog-, udseende- og lydindstillinger.\nFordele\nDine data forbliver på enheden, appen fungerer uden internet og hjælper dig hurtigt med at vælge, hvad du skal købe eller lave.\nVersion\nVersion 1.0.0 - Udviklet af Innovatech';

  @override
  String get aboutInnovatechCopy =>
      'Hvem er vi\nInnovatech udvikler apps, platforme og digitale løsninger fra Baní, Peravia, Den Dominikanske Republik.\nMission\nSkabe nyttige, tilgængelige og pålidelige digitale løsninger, der gør hverdagen lettere.\nVision\nBring teknologi tættere på flere mennesker gennem enkle produkter fokuseret på deres behov.\nTjenester\nSoftwareudvikling, mobilapps, webplatforme og digitale løsninger.\nKontakt\nE-mail: innovatech.1801@gmail.com | Websted: https://innovatech1801.netlify.app/\nVersioner og support\nBesøg det officielle websted for versioner, support og kontaktkanaler. Den tilknyttede erhvervslicens er en uformel kommerciel identifikation og udgør ikke en statslig tilladelse eller erhvervsregistrering.';

  @override
  String get innovatechLinkLabels =>
      'Officielt websted\nPrivatlivspolitik\nVilkår\nJuridisk meddelelse\nErhvervslicens (uformel identifikation)';

  @override
  String get noteLabel => 'Note';

  @override
  String get noteOptional => 'Valgfrit';

  @override
  String get noteSemanticLabel => 'Note, valgfri';

  @override
  String noteCounter(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String noteTooLong(int max) {
    return 'Noten må højst være $max tegn.';
  }

  @override
  String get editItem => 'Rediger vare';

  @override
  String get shareShoppingList => 'Del indkøbsliste';

  @override
  String get quickAddWithNote => 'Tilføj med note';

  @override
  String get addNote => 'Tilføj note';

  @override
  String get faqCopy =>
      'Hvordan tilføjer jeg varer?\nTryk på Tilføj i Spisekammer og udfyld navn, kategori, mængde og enhed.\nHvordan registrerer jeg køb?\nMarker købte varer under Indkøb eller brug historikken til at se registrerede køb.\nHvordan opretter jeg kategorier?\nNår du opretter eller redigerer en vare, vælger du den tilgængelige kategori der passer bedst.\nHvordan flytter jeg varer?\nRediger varen og opdater placering/mængde, eller brug Bevægelser i Spisekammer.\nHvordan gendanner jeg data?\nGå til Indstillinger > Sikkerhedskopier og brug Gendan sikkerhedskopi til at importere en .alacena-fil.';

  @override
  String get privacyCopy =>
      'Lagerstyring\nAlacena gemmer din beholdning, indkøb og noter lokalt, så du kan styre dit spisekammer.\nGemte data\nAppen kan gemme varenavne, mængder, kategorier, billeder, noter og indstillinger på enheden.\nSikkerhedskopier\nDu kan oprette lokale .alacena-kopier. De forlader kun enheden, hvis du selv eksporterer dem.\nSynkronisering\nDer er ingen automatisk synkronisering eller dataoverførsel til Innovatech-servere i denne version.\nInnovatech websted og support\nKontakter du Innovatech via web/e-mail, gælder privatlivspolitikken for den pågældende kanal.';

  @override
  String get termsCopy =>
      'Brug af appen\nAlacena leveres til personlig/lokal brug til at håndtere lager, indkøb og opskrifter på lovlig og ansvarlig vis.\nLokal lagring\nData gemmes lokalt på din enhed. Du er ansvarlig for at beskytte enheden og eksporterede sikkerhedskopier.\nSynkronisering\nDen nuværende version synkroniserer ikke data i skyen og sender ikke automatisk din beholdning.\nDataansvar\nTjek altid udløbsdatoer, allergier, fødevarekvalitet og sikkerhed før brug eller tilberedning.\nImmaterielle rettigheder og ændringer\nAlacenas varemærke, design og software tilhører Innovatech eller licensgivere. Innovatech kan opdatere appen og disse vilkår.';

  @override
  String get aiDisclosureCopy =>
      'Alacena kører ingen kunstig intelligens-modeller og sender ikke lagerdata til AI-tjenester. Retforslag beregnes lokalt ved at sammenligne tilgængelige ingredienser med tidspunktet på dagen.\nUnder udviklingen blev AI-værktøjer brugt som hjælp til programmering og tekstskrivning. Innovatech er fortsat ansvarlig for gennemgang af software og udgivet indhold. Opskrifter er vejledende; tjek ingredienser, allergier, holdbarhed og sikker tilberedning.';

  @override
  String externalLinkFailed(String url) {
    return 'Kunne ikke åbne link: $url';
  }

  @override
  String get notifications => 'Notifikationer';

  @override
  String get noPendingNotifications => 'Ingen afventende udløbspåmindelser.';

  @override
  String expiredDate(String date) {
    return 'Udløb $date';
  }

  @override
  String get backupFrequency => 'Hyppighed for automatisk sikkerhedskopier';

  @override
  String get backupNever => 'Aldrig';

  @override
  String get backupDaily => 'Daglig';

  @override
  String get backupWeekly => 'Ugentlig';

  @override
  String get backupMonthly => 'Månedlig';

  @override
  String get backupEveryThreeMonths => 'Hver 3. måned';

  @override
  String backupEveryNDays(int days) {
    return 'Hver $days. dag';
  }

  @override
  String get backupCustomDays => 'Dage mellem kopier';

  @override
  String get backupLast => 'Sidste kopi';

  @override
  String get backupNext => 'Næste kopi';

  @override
  String get retry => 'Prøv igen';

  @override
  String get dishDescriptionTitle => 'Beskrivelse';

  @override
  String get dishIngredientsTitle => 'Ingredienser';

  @override
  String get dishRecipeTitle => 'Opskrift';

  @override
  String get locrioVariantsTitle => 'Locrio-varianter';

  @override
  String get baseRecipeTitle => 'Basisopskrift';

  @override
  String get relatedRecipesTitle => 'Relaterede opskrifter';

  @override
  String get variantLabel => 'Variant';

  @override
  String get backupCustomRange => 'Angiv et tal fra 1 til 365.';

  @override
  String get backupRetentionWarning =>
      'Når grænsen nås, slettes den ældste automatiske sikkerhedskopi automatisk.';

  @override
  String backupRetentionDeleteConfirm(int count) {
    return 'Der er $count gyldige automatiske sikkerhedskopier over den nye grænse. Slet de $count ældste? Manuelle eksporter og sikkerhedskopier før gendannelse påvirkes ikke.';
  }

  @override
  String backupRetentionEvent(String date, int count) {
    return 'Sikkerhedskopien fra $date blev slettet på grund af grænsen på $count.';
  }

  @override
  String get shareRecipe => 'Del opskrift';

  @override
  String get purchaseHistory => 'Købshistorik';

  @override
  String get purchaseHistoryEmpty => 'Der er endnu ingen køb i historikken.';

  @override
  String get purchaseReversalPrompt =>
      'Vil du fortryde købet og føje varen tilbage til din liste?';

  @override
  String get purchaseReversalConflict =>
      'Købet kan ikke fortrydes: lageret er ændret siden købet. Ingen data blev ændret.';

  @override
  String get purchaseReversalSuccess =>
      'Købet er fortrudt, og varen er tilbage på listen.';

  @override
  String get deletePurchasePrompt => 'Vil du slette denne købspost?';

  @override
  String get newRecipe => 'Ny opskrift';

  @override
  String get recipeNameSemantic => 'Opskriftsnavn, påkrævet';

  @override
  String get recipeDescriptionLimit => 'Op til 500 tegn';

  @override
  String get recipeMealTypes => 'Måltidstidspunkt';

  @override
  String get recipeServings => 'Portioner';

  @override
  String get recipePrepTime => 'Forberedelse (min)';

  @override
  String get recipeCookTime => 'Tilberedning (min)';

  @override
  String get recipeDifficulty => 'Sværhedsgrad';

  @override
  String get recipeEasy => 'Nem';

  @override
  String get recipeMedium => 'Mellem';

  @override
  String get recipeHard => 'Svær';

  @override
  String get favoriteRecipe => 'Favorit';

  @override
  String get recipeFindIngredient => 'Find ingrediens';

  @override
  String get recipeIngredientQuantity => 'Mængde';

  @override
  String get recipeAtTaste => 'Efter smag';

  @override
  String get recipeStepLimit => 'Hvert trin skal være på 1–500 tegn.';

  @override
  String get recipeNoteLimit => 'Op til 1000 tegn';

  @override
  String get recipeBreakfast => 'Morgenmad';

  @override
  String get recipeLunch => 'Frokost';

  @override
  String get recipeDinner => 'Aftensmad';

  @override
  String get recipeAnytime => 'Når som helst';

  @override
  String get recipeDraftQuestion =>
      'Der blev fundet en gemt kladde. Vil du fortsætte redigeringen?';

  @override
  String get recipeContinueDraft => 'Fortsæt redigering';

  @override
  String get recipeDiscardDraft => 'Kassér kladde';

  @override
  String get recipeDiscardChanges => 'Kassér ændringer?';

  @override
  String recipeSimilarPrompt(String name) {
    return 'Mente du «$name»?';
  }

  @override
  String get recipeNameDuplicatePrompt =>
      'Du har allerede en opskrift med dette navn. Gem alligevel?';

  @override
  String get recipeSaveFailed => 'Kunne ikke gemme opskriften. Prøv igen.';

  @override
  String get recipeLoadFailed => 'Kunne ikke indlæse opskriften.';

  @override
  String get recipeIngredientLimit => 'Maksimalt 60 ingredienser.';

  @override
  String get moveUp => 'Flyt op';

  @override
  String get moveDown => 'Flyt ned';

  @override
  String get recipeAliases => 'Kaldenavne, adskilt med komma';

  @override
  String get recipeSaved => 'Opskrift gemt.';

  @override
  String get recipeDraftTitle => 'Opskriftskladde';

  @override
  String get recipeCreateIngredient => 'Opret ingrediens';

  @override
  String get recipeDefaultUnit => 'Standardenhed';

  @override
  String get recipeNameDuplicate => 'Opskriftsnavnet findes allerede';

  @override
  String get recipeAddIngredient => 'Tilføj ingrediens';

  @override
  String get recipeAddStep => 'Tilføj trin';

  @override
  String get recipeUnsavedQuestion =>
      'Dine ændringer gemmes som en lokal kladde.';

  @override
  String get recipeEdit => 'Rediger opskrift';

  @override
  String get favoritesOnly => 'Kun favoritter';

  @override
  String get noFavoriteDishes => 'Du har ingen favoritretter endnu.';

  @override
  String get allFilter => 'Alle';

  @override
  String get breakfastFilter => 'Morgenmad';

  @override
  String get lunchFilter => 'Frokost';

  @override
  String get snackFilter => 'Mellemmåltid';

  @override
  String get dinnerFilter => 'Aftensmad';

  @override
  String get drinksFilter => 'Drikkevarer';

  @override
  String get dessertsFilter => 'Desserter';

  @override
  String get snacksFilter => 'Små snacks';

  @override
  String get close => 'Luk';

  @override
  String get edit => 'Rediger';

  @override
  String get expirationLabel => 'Udløbsdato';

  @override
  String get pantrySingleProduct => '1 registreret vare';

  @override
  String pantryMultipleProducts(int count) {
    return '$count registrerede varer';
  }

  @override
  String pantryFilteredCount(int shown, int total) {
    return 'Viser $shown af $total';
  }

  @override
  String get pantrySearchHint =>
      'Søg efter navn, kategori, placering eller note';

  @override
  String get clearSearch => 'Ryd søgning';

  @override
  String get filtersLabel => 'Filtre';

  @override
  String get clearFilters => 'Ryd filtre';

  @override
  String get filterExpired => 'Udløbet';

  @override
  String get filterExpiringSoon => 'Udløber snart';

  @override
  String get filterNoExpiration => 'Ingen udløbsdato';

  @override
  String get quantityAvailable => 'På lager (> 1)';

  @override
  String get quantityLow => 'Lav beholdning (≤ 1)';

  @override
  String get quantityOut => 'Udsolgt';

  @override
  String get noFilterResults => 'Ingen varer matcher de aktuelle filtre.';

  @override
  String get viewPhoto => 'Se billede';

  @override
  String get zoomReset => 'Nulstil zoom';

  @override
  String get imageLoadFailed => 'Billedet kunne ikke indlæses.';

  @override
  String get recommendedDrinkTitle => 'Anbefalet drik';

  @override
  String get recommendedDishTitle => 'Anbefalet ret';

  @override
  String get pairingReasonCitrusSavory =>
      'Frisk citrussyre opfrisker og balancerer fyldige og stegte retter.';

  @override
  String get pairingReasonCitrusSeafood =>
      'Sprøde citrusnoter fremhæver friskheden i fisk og skaldyr.';

  @override
  String get pairingReasonWarmBreakfast =>
      'Varme ristede noter passer naturligt til morgenmad og snacks.';

  @override
  String get pairingReasonWarmDessert =>
      'Den varme, cremede fylde harmonerer med traditionelle desserter.';

  @override
  String get pairingReasonHerbalLight =>
      'Urteagtige, milde noter passer perfekt til lette retter og varme supper.';

  @override
  String get pairingReasonSmoothieSavory =>
      'Cremet frugtsødme giver en dejlig kontrast til salte retter og morgenmad.';

  @override
  String get pairingReasonEarthyBalanced =>
      'Tilfører naturlig friskhed og mild balance til hverdagsretter.';

  @override
  String get pairingReasonFestiveRoast =>
      'Krydrede noter løfter traditionelle desserter og stegt kød.';

  @override
  String get pairingReasonGeneral =>
      'En forfriskende og velafbalanceret kombination til denne ret.';

  @override
  String recipeMinutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get idealDish => 'Ideel ret';

  @override
  String get idealDishSubtitle => 'Bedste match til dit spisekammer';

  @override
  String get randomDishTitle => 'Tilfældig ret';

  @override
  String get randomDishSubtitle => 'Bliv overrasket med et tilfældigt valg';

  @override
  String get toastMarkedBought => 'Vare markeret som købt';

  @override
  String get toastShoppingDeleted => 'Vare slettet';

  @override
  String get toastPantryAdded => 'Vare føjet til spisekammeret';

  @override
  String get toastPantryDeleted => 'Vare fjernet fra spisekammeret';

  @override
  String get toastChangesSaved => 'Ændringer gemt';

  @override
  String get toastShoppingAdded => 'Vare føjet til indkøbslisten';

  @override
  String get toastIngredientsAdded => 'Ingredienser føjet til indkøbslisten';

  @override
  String get toastMarkedOutOfStock => 'Vare markeret som udsolgt';

  @override
  String get toastRecipeDeleted => 'Opskrift slettet';

  @override
  String get toastActionFailed => 'Handlingen kunne ikke gennemføres';

  @override
  String get contextViewDetails => 'Se detaljer';

  @override
  String get contextEditInfo => 'Rediger oplysninger';

  @override
  String get contextEditQuantity => 'Rediger antal';

  @override
  String get contextUpdateInfo => 'Opdater oplysninger';

  @override
  String get contextMarkOutOfStock => 'Marker som udsolgt';

  @override
  String get contextMarkBought => 'Marker som købt';

  @override
  String get contextAddToShopping => 'Føj til indkøbsliste';

  @override
  String get contextAddToPantry => 'Føj til spisekammer';

  @override
  String get contextViewRecipe => 'Se hele opskriften';

  @override
  String get contextAddFavorite => 'Føj til favoritter';

  @override
  String get contextRemoveFavorite => 'Fjern fra favoritter';

  @override
  String get contextAddIngredientsToShopping => 'Føj ingredienser til listen';

  @override
  String get contextShare => 'Del';

  @override
  String get contextViewInfo => 'Se oplysninger';

  @override
  String get variantsTitle => 'Varianter';

  @override
  String get shoppingSearchHint => 'Søg efter navn, kategori, enhed eller note';

  @override
  String get filterPending => 'Afventer';

  @override
  String get filterBought => 'Købt';

  @override
  String get filterToday => 'I dag';

  @override
  String get filterLast7Days => 'Seneste 7 dage';

  @override
  String get filterOlder => 'Ældre';

  @override
  String get noShoppingFilterResults =>
      'Ingen varer matcher din søgning eller aktive filtre.';

  @override
  String get shoppingSingleItem => '1 vare på listen';

  @override
  String shoppingMultipleItems(int count) {
    return '$count varer på listen';
  }

  @override
  String get generalSettings => 'Generelle indstillinger';

  @override
  String get legalAndSupport => 'Juridisk og support';

  @override
  String get appliancesTitle => 'Køkkenapparater';

  @override
  String get appliancesDescription =>
      'Administrer dine køkkenapparater for personlige opskriftsforslag.';

  @override
  String get soundsTitle => 'Lyde';

  @override
  String get creditsTitle => 'Anerkendelser';

  @override
  String get legalHubTitle => 'Juridisk center og credits';

  @override
  String get openSourceLicensesTitle => 'Open source-licenser';

  @override
  String get usageGuideTitle => 'Brugsvejledning';

  @override
  String get contactSupportTitle => 'Kontakt og support';

  @override
  String get backupsTitle => 'Sikkerhedskopier';

  @override
  String get innovatechTermsTitle => 'Innovatech vilkår';

  @override
  String get innovatechPrivacyTitle => 'Innovatech privatliv';

  @override
  String get deviceDataPrivacyNote =>
      'Dine data bliver på enheden. Du kan eksportere databasen og tilknyttede billeder.';

  @override
  String get searchFoodHint => 'Søg fødevare...';

  @override
  String get withPhotoFilter => 'Med billede';

  @override
  String get missingFirstSort => 'Manglende først';

  @override
  String get noResultsLabel => 'Ingen resultater';

  @override
  String get selectOptionLabel => 'Vælg indstilling';

  @override
  String get searchOptionHint => 'Søg valgmulighed...';
}
