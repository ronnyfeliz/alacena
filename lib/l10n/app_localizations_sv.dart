// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get appName => 'Alacena';

  @override
  String get home => 'Hem';

  @override
  String get pantry => 'Skafferi';

  @override
  String get shopping => 'Inköp';

  @override
  String get dishes => 'Rätter';

  @override
  String get settings => 'Inställningar';

  @override
  String get addItem => 'Lägg till vara';

  @override
  String get emptyPantry => 'Ditt skafferi är tomt.';

  @override
  String get randomDish => 'Slumpad rätt';

  @override
  String get available => 'Finns';

  @override
  String get missing => 'Saknas';

  @override
  String get addMissing => 'Lägg till saknade ingredienser i listan';

  @override
  String get theme => 'Tema';

  @override
  String get language => 'Språk';

  @override
  String get system => 'Systemmeddelanden';

  @override
  String get light => 'Ljust';

  @override
  String get dark => 'Mörkt';

  @override
  String get save => 'Spara';

  @override
  String get cancel => 'Avbryt';

  @override
  String get delete => 'Ta bort';

  @override
  String get undo => 'Ångra';

  @override
  String get shareDiagnosticLog => 'Dela fellogg';

  @override
  String get bought => 'Köpt';

  @override
  String get itemName => 'Namn';

  @override
  String get inputNameRequired => 'Ange ett namn.';

  @override
  String inputNameMin(int min) {
    return 'Namnet måste innehålla minst $min tecken.';
  }

  @override
  String inputNameMax(int max) {
    return 'Namnet får inte överstiga $max tecken.';
  }

  @override
  String get inputNameNeedsLetter =>
      'Ange ett giltigt namn med minst en bokstav.';

  @override
  String get inputQuantityRequired => 'Ange en mängd.';

  @override
  String get inputQuantityInvalid =>
      'Ange ett giltigt tal, till exempel 2 eller 2,5.';

  @override
  String get inputQuantityPositive => 'Mängden måste vara större än 0.';

  @override
  String inputQuantityMax(int max) {
    return 'Mängden får inte överstiga $max.';
  }

  @override
  String inputQuantityPrecision(int n) {
    return 'Den här enheten tillåter högst $n decimaler.';
  }

  @override
  String get inputUnitRequired => 'Välj en enhet.';

  @override
  String inputUnitUnsupported(String unit) {
    return 'Enheten $unit passar inte för den här produkten.';
  }

  @override
  String get inputDateTooFar => 'Datumet får inte ligga mer än 10 år framåt.';

  @override
  String get inputExpiredWarning => 'Den här produkten har redan gått ut.';

  @override
  String inputIntegerRange(int min, int max) {
    return 'Ange ett tal mellan $min och $max.';
  }

  @override
  String get inputPhotoUnsupported =>
      'Formatet stöds inte. Använd JPG, PNG eller WebP.';

  @override
  String inputPhotoTooLarge(int max) {
    return 'Bilden överskrider maxstorleken $max MB.';
  }

  @override
  String get inputPhotoUnreadable => 'Bilden kunde inte läsas. Välj en annan.';

  @override
  String get inputReviewFields => 'Kontrollera de markerade fälten.';

  @override
  String get duplicateTitle => 'En produkt med samma förpackning finns redan.';

  @override
  String get duplicateSum => 'Lägg till i befintlig';

  @override
  String get duplicateSeparate => 'Skapa separat';

  @override
  String get openSettings => 'Öppna inställningar';

  @override
  String get inputPhotoPermission =>
      'Behörigheten är avstängd. Öppna inställningarna för att tillåta åtkomst.';

  @override
  String get category => 'Kategori';

  @override
  String get quantity => 'Mängd';

  @override
  String get location => 'Plats';

  @override
  String get faq => 'Vanliga frågor';

  @override
  String get terms => 'Villkor';

  @override
  String get privacy => 'Integritetspolicy';

  @override
  String get aboutAlacena => 'Om Alacena';

  @override
  String get aboutInnovatech => 'Om Innovatech';

  @override
  String get noRecipes => 'Inga rätter för den här tiden på dagen.';

  @override
  String get freeOffline => 'Gratis, reklamfri och fungerar offline.';

  @override
  String homeSummary(String count) {
    return 'Ett kök i ordning på ditt sätt. $count saker hemma.';
  }

  @override
  String get pantryDescription => 'Visa och organisera dina livsmedel.';

  @override
  String get shoppingDescription =>
      'Skriv upp vad du behöver och lägg till det i skafferiet.';

  @override
  String get dishIdeasDescription => 'Dominikanska idéer med det du har hemma.';

  @override
  String get informationDescription => 'Information, hjälp och villkor.';

  @override
  String get quickRegistration => 'Snabbregistrering';

  @override
  String get unitOptional => 'Enhet';

  @override
  String get chooseGallery => 'Välj från galleriet';

  @override
  String get takePhoto => 'Ta ett foto';

  @override
  String get addPhoto => 'Lägg till foto';

  @override
  String get addPhotoOptional => 'Lägg till foto (valfritt)';

  @override
  String get photoSelected => 'Foto valt';

  @override
  String expirationDate(String date) {
    return 'Går ut $date';
  }

  @override
  String get addExpirationOptional => 'Lägg till utgångsdatum (valfritt)';

  @override
  String get emptyShopping => 'Inköpslistan är tom.';

  @override
  String get assumedBasicsTitle => 'Antagna basvaror';

  @override
  String get assumedBasicsDescription =>
      'Aktiverade ingredienser räknas som tillgängliga i maträttsförslag även om de inte finns i skafferiet.';

  @override
  String get dishTimeDescription => 'Utifrån ingredienser och tid på dagen';

  @override
  String get onlyOneMissing => 'Bara 1 ingrediens saknas';

  @override
  String matchPercentage(int percent) {
    return '$percent% matchning';
  }

  @override
  String get optionalIngredient => 'Valfri';

  @override
  String get expirationNotificationTitle =>
      'Alacena: kontrollera dina livsmedel';

  @override
  String expirationNotificationBody(String name) {
    return '$name går ut i dag.';
  }

  @override
  String get expirationChannelName => 'Utgångspåminnelser';

  @override
  String get expirationChannelDescription =>
      'Lokala påminnelser om livsmedels utgångsdatum.';

  @override
  String loadingFailed(String error) {
    String _temp0 = intl.Intl.selectLogic(error, {'other': ''});
    return '${_temp0}Det gick inte att läsa in informationen. Försök igen.';
  }

  @override
  String get categoryGroceries => 'Matvaror';

  @override
  String get categoryMeat => 'Kött';

  @override
  String get categoryDairy => 'Mejeriprodukter';

  @override
  String get categoryGrains => 'Spannmål';

  @override
  String get categorySpices => 'Kryddor';

  @override
  String get categoryCondiments => 'Smaksättningar';

  @override
  String get categoryBeverages => 'Drycker';

  @override
  String get categoryCleaning => 'Rengöring';

  @override
  String get categoryOther => 'Övrigt';

  @override
  String get backupCopy =>
      'Återställ säkerhetskopia\nDatum: [%date%] - Schema: [%schema%] - [%photoSummary%] Detta ersätter nuvarande data i Alacena. Om den slutliga kontrollen misslyckas återställs den tidigare databasen om möjligt.\nInkluderade foton: [%count%].\nDenna äldre säkerhetskopia innehåller inga foton.\nSäkerhetskopior\nSäkerhetskopior skapas och sparas lokalt. Automatiska kopior sparas i appens privata lagring; exportera en fil för att spara utanför enheten. Android bestämmer när automatiska jobb körs.\nAutomatisk säkerhetskopia\nSenaste automatiska säkerhetskopian\nFel: [%error%]\nIngen automatisk säkerhetskopia har slutförts ännu.\nFrekvens\nDagligen\nVeckovis\nAutomatiska säkerhetskopior att behålla\nSkapa och exportera säkerhetskopia\nÅterställ en säkerhetskopia\nSäkerhetskopior omfattar databasen och sparade foton. Automatiska kopior sparas upp till vald gräns samt upp till fem manuella exporter. Avinstallation kan ta bort alla lokala kopior.\nFilen är ogiltig eller större än 64 MB.\nDet gick inte att öppna filväljaren: [%error%]\nDet gick inte att läsa filen: [%error%]\nSäkerhetskopian är ogiltig: [%error%]\nDet gick inte att återställa säkerhetskopian: [%error%]\nSäkerhetskopian har återställts.\nDet gick inte att skapa säkerhetskopian: [%error%]\nSäkerhetskopia skapad. Spara den på en säker plats.\nDet gick inte att uppdatera det automatiska schemat: [%error%]\nÅterställ\nAlacena-säkerhetskopia';

  @override
  String get soundCopy =>
      'Det gick inte att läsa in ljudinställningarna.\nLjudeffekter\nDet gick inte att spara: [%error%]\nEffektvolym';

  @override
  String get infoCopy =>
      'Utvecklad av Innovatech\nOfficiell Alacena-logotyp\nJuridisk information\nAnvändning av artificiell intelligens\nTack och källor\nÖppen källkod-licenser\nVisa inkluderade licenser\nSe licenser för Flutter, Dart och de beroenden som ingår i Alacena.\nVisa licenser\nVersion 1.0.0 - Utvecklad av Innovatech\nVid eventuella avvikelser gäller den spanska versionen.\nLäs den fullständiga versionen på webben\nTack och källor';

  @override
  String get aboutAlacenaCopy =>
      'Vad är Alacena\nAlacena är en gratis, reklamfri offline-app för att organisera skafferi, inköp och dominikanska rätter direkt på din enhet.\nSyfte\nHjälpa familjer att hålla koll på vad de har hemma, minska matsvinn och enkelt planera inköp och måltider.\nHuvudfunktioner\nSkafferilager, inköpslista, historik, recept och rätter, lokala aviseringar, lokala säkerhetskopior samt inställningar för språk, utseende och ljud.\nFördelar\nDina data stannar på enheten, appen fungerar utan internet och hjälper dig snabbt avgöra vad som ska köpas eller lagas.\nVersion\nVersion 1.0.0 - Utvecklad av Innovatech';

  @override
  String get aboutInnovatechCopy =>
      'Vilka vi är\nInnovatech utvecklar appar, plattformar och digitala lösningar från Baní, Peravia, Dominikanska republiken.\nUppdrag\nSkapa användbara, tillgängliga och pålitliga digitala lösningar som förenklar vardagen.\nVision\nGöra teknik mer tillgänglig genom enkla produkter anpassade efter människors behov.\nTjänster\nMjukvaruutveckling, mobilappar, webbplattformar och digitala lösningar.\nKontakt\nE-post: innovatech.1801@gmail.com | Webbplats: https://innovatech1801.netlify.app/\nVersioner och support\nBesök den officiella webbplatsen för versioner, support och kontaktkanaler. Den länkade företagslicensen är en informell kommersiell identifiering och utgör ingen myndighetslicens eller bolagsregistrering.';

  @override
  String get innovatechLinkLabels =>
      'Officiell webbplats\nIntegritetspolicy\nVillkor\nJuridiskt meddelande\nFöretagslicens (informell identifiering)';

  @override
  String get noteLabel => 'Anteckning';

  @override
  String get noteOptional => 'Valfritt';

  @override
  String get noteSemanticLabel => 'Anteckning, valfri';

  @override
  String noteCounter(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String noteTooLong(int max) {
    return 'Anteckningen får inte vara längre än $max tecken.';
  }

  @override
  String get editItem => 'Redigera vara';

  @override
  String get shareShoppingList => 'Dela inköpslista';

  @override
  String get quickAddWithNote => 'Lägg till med anteckning';

  @override
  String get addNote => 'Lägg till anteckning';

  @override
  String get faqCopy =>
      'Hur lägger jag till produkter?\nTryck på Lägg till under Skafferi och fyll i namn, kategori, antal och enhet.\nHur registrerar jag köp?\nMarkera köpta varor under Inköp eller använd historiken för att granska köp.\nHur skapar jag kategorier?\nNär du skapar eller redigerar en produkt väljer du den kategori som passar bäst.\nHur flyttar jag produkter?\nRedigera produkten och ändra plats eller antal, eller använd Händelser i Skafferi.\nHur återställer jag data?\nGå till Inställningar > Säkerhetskopior och välj Återställ säkerhetskopia för en .alacena-fil.';

  @override
  String get privacyCopy =>
      'Lagerhantering\nAlacena lagrar ditt lager, dina inköp och anteckningar lokalt så att du kan sköta ditt skafferi.\nLagrad information\nAppen kan lagra produktnamn, mängder, kategorier, foton, anteckningar och inställningar på enheten.\nSäkerhetskopior\nDu kan skapa lokala .alacena-kopior. De lämnar bara enheten när du väljer att exportera dem.\nSynkronisering\nIngen automatisk synkronisering eller dataöverföring till Innovatechs servrar sker i denna version.\nInnovatechs webbplats och support\nOm du kontaktar Innovatech via webb eller e-post gäller integritetspolicyn för den kontaktkanalen.';

  @override
  String get termsCopy =>
      'Användning av appen\nAlacena tillhandahålls för personligt/lokalt bruk för att hantera lager, inköp och recept lagligt och ansvarsfullt.\nLokal lagring\nData lagras lokalt på din enhet. Du ansvarar för att skydda enheten och exporterade säkerhetskopior.\nSynkronisering\nDen här versionen synkroniserar inga data i molnet och skickar inte automatiskt ditt lager.\nDataansvar\nKontrollera alltid utgångsdatum, allergier, matens skick och säkerhet före tillagning eller förtäring.\nImmateriella rättigheter och ändringar\nAlacenas varumärke, design och programvara tillhör Innovatech eller dess licensgivare. Innovatech kan uppdatera appen och dessa villkor.';

  @override
  String get aiDisclosureCopy =>
      'Alacena kör inga AI-modeller och skickar inga lagerdata till AI-tjänster. Rättförslag beräknas lokalt genom att jämföra tillgängliga ingredienser med tiden på dygnet.\nUnder utvecklingen användes AI-verktyg som stöd för programmering och textarbete. Innovatech ansvarar fortsatt för granskning av programvara och publicerat innehåll. Recept är informativa; kontrollera ingredienser, allergier, bäst före-datum och säker tillagning.';

  @override
  String externalLinkFailed(String url) {
    return 'Det gick inte att öppna länken: $url';
  }

  @override
  String get notifications => 'Aviseringar';

  @override
  String get noPendingNotifications => 'Inga väntande utgångspåminnelser.';

  @override
  String expiredDate(String date) {
    return 'Utgick $date';
  }

  @override
  String get backupFrequency => 'Frekvens för automatiska säkerhetskopior';

  @override
  String get backupNever => 'Aldrig';

  @override
  String get backupDaily => 'Dagligen';

  @override
  String get backupWeekly => 'Varje vecka';

  @override
  String get backupMonthly => 'Varje månad';

  @override
  String get backupEveryThreeMonths => 'Var 3:e månad';

  @override
  String backupEveryNDays(int days) {
    return 'Var $days:e dag';
  }

  @override
  String get backupCustomDays => 'Dagar mellan säkerhetskopior';

  @override
  String get backupLast => 'Senaste säkerhetskopia';

  @override
  String get backupNext => 'Nästa säkerhetskopia';

  @override
  String get retry => 'Försök igen';

  @override
  String get dishDescriptionTitle => 'Beskrivning';

  @override
  String get dishIngredientsTitle => 'Ingredienser';

  @override
  String get dishRecipeTitle => 'Recept';

  @override
  String get locrioVariantsTitle => 'Locrio-varianter';

  @override
  String get baseRecipeTitle => 'Grundrecept';

  @override
  String get relatedRecipesTitle => 'Relaterade recept';

  @override
  String get variantLabel => 'Variant';

  @override
  String get backupCustomRange => 'Ange ett tal mellan 1 och 365.';

  @override
  String get backupRetentionWarning =>
      'När gränsen nås tas den äldsta automatiska säkerhetskopian bort automatiskt.';

  @override
  String backupRetentionDeleteConfirm(int count) {
    return 'Det finns $count giltiga automatiska säkerhetskopior över den nya gränsen. Ta bort de $count äldsta? Manuella exporter och förhands-kopior påverkas inte.';
  }

  @override
  String backupRetentionEvent(String date, int count) {
    return 'Säkerhetskopian från $date togs bort på grund av gränsen på $count.';
  }

  @override
  String get shareRecipe => 'Dela recept';

  @override
  String get purchaseHistory => 'Köphistorik';

  @override
  String get purchaseHistoryEmpty => 'Det finns inga köp i historiken ännu.';

  @override
  String get purchaseReversalPrompt =>
      'Ångra köpet och lägga tillbaka varan i listan?';

  @override
  String get purchaseReversalConflict =>
      'Köpet kan inte ångras eftersom lagret har ändrats efter köpet. Inga data ändrades.';

  @override
  String get purchaseReversalSuccess =>
      'Köpet ångrades och varan lades tillbaka i listan.';

  @override
  String get deletePurchasePrompt => 'Vill du ta bort den här köpposten?';

  @override
  String get newRecipe => 'Nytt recept';

  @override
  String get recipeNameSemantic => 'Receptnamn, obligatoriskt';

  @override
  String get recipeDescriptionLimit => 'Högst 500 tecken';

  @override
  String get recipeMealTypes => 'Måltid';

  @override
  String get recipeServings => 'Portioner';

  @override
  String get recipePrepTime => 'Förberedelse (min)';

  @override
  String get recipeCookTime => 'Tillagning (min)';

  @override
  String get recipeDifficulty => 'Svårighetsgrad';

  @override
  String get recipeEasy => 'Lätt';

  @override
  String get recipeMedium => 'Medel';

  @override
  String get recipeHard => 'Svår';

  @override
  String get favoriteRecipe => 'Favorit';

  @override
  String get recipeFindIngredient => 'Hitta ingrediens';

  @override
  String get recipeIngredientQuantity => 'Mängd';

  @override
  String get recipeAtTaste => 'Efter smak';

  @override
  String get recipeStepLimit => 'Varje steg måste innehålla 1–500 tecken.';

  @override
  String get recipeNoteLimit => 'Högst 1000 tecken';

  @override
  String get recipeBreakfast => 'Frukost';

  @override
  String get recipeLunch => 'Lunch';

  @override
  String get recipeDinner => 'Middag';

  @override
  String get recipeAnytime => 'När som helst';

  @override
  String get recipeDraftQuestion =>
      'Ett sparat utkast hittades. Fortsätta redigera?';

  @override
  String get recipeContinueDraft => 'Fortsätt redigera';

  @override
  String get recipeDiscardDraft => 'Kassera utkast';

  @override
  String get recipeDiscardChanges => 'Kassera ändringar?';

  @override
  String recipeSimilarPrompt(String name) {
    return 'Menade du «$name»?';
  }

  @override
  String get recipeNameDuplicatePrompt =>
      'Du har redan ett recept med det här namnet. Spara ändå?';

  @override
  String get recipeSaveFailed =>
      'Det gick inte att spara receptet. Försök igen.';

  @override
  String get recipeLoadFailed => 'Det gick inte att läsa in receptet.';

  @override
  String get recipeIngredientLimit => 'Högst 60 ingredienser.';

  @override
  String get moveUp => 'Flytta upp';

  @override
  String get moveDown => 'Flytta ned';

  @override
  String get recipeAliases => 'Alternativa namn, separerade med kommatecken';

  @override
  String get recipeSaved => 'Recept sparat.';

  @override
  String get recipeDraftTitle => 'Receptutkast';

  @override
  String get recipeCreateIngredient => 'Skapa ingrediens';

  @override
  String get recipeDefaultUnit => 'Standardenhet';

  @override
  String get recipeNameDuplicate => 'Receptnamnet finns redan';

  @override
  String get recipeAddIngredient => 'Lägg till ingrediens';

  @override
  String get recipeAddStep => 'Lägg till steg';

  @override
  String get recipeUnsavedQuestion =>
      'Dina ändringar sparas som ett lokalt utkast.';

  @override
  String get recipeEdit => 'Redigera recept';

  @override
  String get favoritesOnly => 'Endast favoriter';

  @override
  String get noFavoriteDishes => 'Du har inga favoriträtter ännu.';

  @override
  String get allFilter => 'Alla';

  @override
  String get breakfastFilter => 'Frukost';

  @override
  String get lunchFilter => 'Lunch';

  @override
  String get snackFilter => 'Mellanmål';

  @override
  String get dinnerFilter => 'Middag';

  @override
  String get drinksFilter => 'Drycker';

  @override
  String get dessertsFilter => 'Efterrätter';

  @override
  String get snacksFilter => 'Tilltugg';

  @override
  String get close => 'Stäng';

  @override
  String get edit => 'Redigera';

  @override
  String get expirationLabel => 'Utgångsdatum';

  @override
  String get pantrySingleProduct => '1 registrerad produkt';

  @override
  String pantryMultipleProducts(int count) {
    return '$count registrerade produkter';
  }

  @override
  String pantryFilteredCount(int shown, int total) {
    return 'Visar $shown av $total';
  }

  @override
  String get pantrySearchHint =>
      'Sök på namn, kategori, plats eller anteckning';

  @override
  String get clearSearch => 'Rensa sökning';

  @override
  String get filtersLabel => 'Filter';

  @override
  String get clearFilters => 'Rensa filter';

  @override
  String get filterExpired => 'Utgångna';

  @override
  String get filterExpiringSoon => 'Går snart ut';

  @override
  String get filterNoExpiration => 'Utan bäst före';

  @override
  String get quantityAvailable => 'Tillgänglig (> 1)';

  @override
  String get quantityLow => 'Lågt saldo (≤ 1)';

  @override
  String get quantityOut => 'Slut';

  @override
  String get noFilterResults => 'Inga produkter matchar aktuella filter.';

  @override
  String get viewPhoto => 'Visa foto';

  @override
  String get zoomReset => 'Återställ zoom';

  @override
  String get imageLoadFailed => 'Det gick inte att läsa in bilden.';

  @override
  String get recommendedDrinkTitle => 'Rekommenderad dryck';

  @override
  String get recommendedDishTitle => 'Rekommenderad rätt';

  @override
  String get pairingReasonCitrusSavory =>
      'Frisk citrussyra fräschar upp och balanserar smakrika och friterade rätter.';

  @override
  String get pairingReasonCitrusSeafood =>
      'Friska citrustoner lyfter smaken av fisk och skaldjur.';

  @override
  String get pairingReasonWarmBreakfast =>
      'Varma rostade toner passar naturligt till frukost och mellanmål.';

  @override
  String get pairingReasonWarmDessert =>
      'Den varma, krämiga fylligheten harmonierar med traditionella desserter.';

  @override
  String get pairingReasonHerbalLight =>
      'Örtiga, lugnande toner kompletterar lätta rätter och varma soppor.';

  @override
  String get pairingReasonSmoothieSavory =>
      'Krämig fruktsötma ger fin kontrast mot salta tilltugg och frukost.';

  @override
  String get pairingReasonEarthyBalanced =>
      'Ger naturlig fräschör och mjuk kontrast till balanserade måltider.';

  @override
  String get pairingReasonFestiveRoast =>
      'Kryddiga toner lyfter traditionella efterrätter och ugnsstekt kött.';

  @override
  String get pairingReasonGeneral =>
      'En uppfriskande och välbalanserad kombination till denna rätt.';

  @override
  String recipeMinutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get idealDish => 'Perfekt rätt';

  @override
  String get idealDishSubtitle => 'Bästa matchningen med ditt skafferi';

  @override
  String get randomDishTitle => 'Slumpmässig rätt';

  @override
  String get randomDishSubtitle =>
      'Överraska dig själv med ett slumpmässigt val';

  @override
  String get toastMarkedBought => 'Vara markerad som köpt';

  @override
  String get toastShoppingDeleted => 'Vara borttagen';

  @override
  String get toastPantryAdded => 'Vara tillagd i skafferiet';

  @override
  String get toastPantryDeleted => 'Vara borttagen från skafferiet';

  @override
  String get toastChangesSaved => 'Ändringar sparade';

  @override
  String get toastShoppingAdded => 'Vara tillagd i inköpslistan';

  @override
  String get toastIngredientsAdded => 'Ingredienser tillagda i inköpslistan';

  @override
  String get toastMarkedOutOfStock => 'Vara markerad som slut';

  @override
  String get toastRecipeDeleted => 'Recept borttaget';

  @override
  String get toastActionFailed => 'Åtgärden kunde inte slutföras';

  @override
  String get contextViewDetails => 'Visa detaljer';

  @override
  String get contextEditInfo => 'Redigera information';

  @override
  String get contextEditQuantity => 'Redigera antal';

  @override
  String get contextUpdateInfo => 'Uppdatera information';

  @override
  String get contextMarkOutOfStock => 'Markera som slut';

  @override
  String get contextMarkBought => 'Markera som köpt';

  @override
  String get contextAddToShopping => 'Lägg till i inköpslistan';

  @override
  String get contextAddToPantry => 'Lägg till i skafferiet';

  @override
  String get contextViewRecipe => 'Visa hela receptet';

  @override
  String get contextAddFavorite => 'Lägg till i favoriter';

  @override
  String get contextRemoveFavorite => 'Ta bort från favoriter';

  @override
  String get contextAddIngredientsToShopping => 'Lägg ingredienser i listan';

  @override
  String get contextShare => 'Dela';

  @override
  String get contextViewInfo => 'Visa information';

  @override
  String get variantsTitle => 'Varianter';

  @override
  String get shoppingSearchHint =>
      'Sök på namn, kategori, enhet eller anteckning';

  @override
  String get filterPending => 'Väntande';

  @override
  String get filterBought => 'Köpta';

  @override
  String get filterToday => 'Idag';

  @override
  String get filterLast7Days => 'Senaste 7 dagarna';

  @override
  String get filterOlder => 'Äldre';

  @override
  String get noShoppingFilterResults =>
      'Inga artiklar matchar sökningen eller aktiva filter.';

  @override
  String get shoppingSingleItem => '1 vara på listan';

  @override
  String shoppingMultipleItems(int count) {
    return '$count varor på listan';
  }

  @override
  String get generalSettings => 'Allmänna inställningar';

  @override
  String get legalAndSupport => 'Juridik och support';

  @override
  String get appliancesTitle => 'Köksapparater';

  @override
  String get appliancesDescription =>
      'Hantera dina köksapparater för anpassade receptförslag.';

  @override
  String get soundsTitle => 'Ljud';

  @override
  String get creditsTitle => 'Tack och källor';

  @override
  String get legalHubTitle => 'Juridik och erkännanden';

  @override
  String get openSourceLicensesTitle => 'Öppen källkod-licenser';

  @override
  String get usageGuideTitle => 'Användarguide';

  @override
  String get contactSupportTitle => 'Kontakt och support';

  @override
  String get backupsTitle => 'Säkerhetskopior';

  @override
  String get innovatechTermsTitle => 'Innovatech villkor';

  @override
  String get innovatechPrivacyTitle => 'Innovatech integritet';

  @override
  String get deviceDataPrivacyNote =>
      'Dina data stannar på enheten. Du kan exportera databasen och tillhörande foton.';

  @override
  String get searchFoodHint => 'Sök livsmedel...';

  @override
  String get withPhotoFilter => 'Med foto';

  @override
  String get missingFirstSort => 'Saknade först';

  @override
  String get noResultsLabel => 'Inga resultat';

  @override
  String get selectOptionLabel => 'Välj alternativ';

  @override
  String get searchOptionHint => 'Sök alternativ...';
}
