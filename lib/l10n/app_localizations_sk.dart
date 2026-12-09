// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Slovak (`sk`).
class AppLocalizationsSk extends AppLocalizations {
  AppLocalizationsSk([String locale = 'sk']) : super(locale);

  @override
  String get appName => 'Alacena';

  @override
  String get home => 'Domov';

  @override
  String get pantry => 'Špajza';

  @override
  String get shopping => 'Nákup';

  @override
  String get dishes => 'Jedlá';

  @override
  String get settings => 'Nastavenia';

  @override
  String get addItem => 'Pridať položku';

  @override
  String get emptyPantry => 'Vaša špajza je prázdna.';

  @override
  String get randomDish => 'Náhodné jedlo';

  @override
  String get available => 'Mám';

  @override
  String get missing => 'Chýba';

  @override
  String get addMissing => 'Pridať chýbajúce suroviny do zoznamu';

  @override
  String get theme => 'Motív';

  @override
  String get language => 'Jazyk';

  @override
  String get system => 'Systémové hlásenia';

  @override
  String get light => 'Svetlý';

  @override
  String get dark => 'Tmavý';

  @override
  String get save => 'Uložiť';

  @override
  String get cancel => 'Zrušiť';

  @override
  String get delete => 'Odstrániť';

  @override
  String get undo => 'Vrátiť späť';

  @override
  String get shareDiagnosticLog => 'Zdieľať záznam chýb';

  @override
  String get bought => 'Kúpené';

  @override
  String get itemName => 'Názov';

  @override
  String get inputNameRequired => 'Zadajte názov.';

  @override
  String inputNameMin(int min) {
    return 'Názov musí mať aspoň $min znaky.';
  }

  @override
  String inputNameMax(int max) {
    return 'Názov nesmie presiahnuť $max znakov.';
  }

  @override
  String get inputNameNeedsLetter =>
      'Zadajte platný názov obsahujúci aspoň jedno písmeno.';

  @override
  String get inputQuantityRequired => 'Zadajte množstvo.';

  @override
  String get inputQuantityInvalid =>
      'Zadajte platné číslo, napríklad 2 alebo 2,5.';

  @override
  String get inputQuantityPositive => 'Množstvo musí byť väčšie ako 0.';

  @override
  String inputQuantityMax(int max) {
    return 'Množstvo nesmie presiahnuť $max.';
  }

  @override
  String inputQuantityPrecision(int n) {
    return 'Táto jednotka povoľuje najviac $n desatinných miest.';
  }

  @override
  String get inputUnitRequired => 'Vyberte jednotku.';

  @override
  String inputUnitUnsupported(String unit) {
    return 'Jednotka $unit nie je pre tento produkt vhodná.';
  }

  @override
  String get inputDateTooFar => 'Dátum nemôže byť o viac ako 10 rokov.';

  @override
  String get inputExpiredWarning =>
      'Tomuto produktu už uplynula doba spotreby.';

  @override
  String inputIntegerRange(int min, int max) {
    return 'Zadajte číslo od $min do $max.';
  }

  @override
  String get inputPhotoUnsupported =>
      'Nepodporovaný formát. Použite JPG, PNG alebo WebP.';

  @override
  String inputPhotoTooLarge(int max) {
    return 'Obrázok prekračuje maximálnu veľkosť $max MB.';
  }

  @override
  String get inputPhotoUnreadable =>
      'Obrázok sa nepodarilo načítať. Vyberte iný.';

  @override
  String get inputReviewFields => 'Skontrolujte označené polia.';

  @override
  String get duplicateTitle => 'Produkt s rovnakým balením už existuje.';

  @override
  String get duplicateSum => 'Pridať k existujúcemu';

  @override
  String get duplicateSeparate => 'Vytvoriť samostatne';

  @override
  String get openSettings => 'Otvoriť nastavenia';

  @override
  String get inputPhotoPermission =>
      'Povolenie je vypnuté. Povoľte prístup v nastaveniach.';

  @override
  String get category => 'Kategória';

  @override
  String get quantity => 'Množstvo';

  @override
  String get location => 'Umiestnenie';

  @override
  String get faq => 'Časté otázky';

  @override
  String get terms => 'Podmienky používania';

  @override
  String get privacy => 'Zásady ochrany súkromia';

  @override
  String get aboutAlacena => 'O aplikácii Alacena';

  @override
  String get aboutInnovatech => 'O spoločnosti Innovatech';

  @override
  String get noRecipes => 'Pre túto dennú dobu nie sú dostupné jedlá.';

  @override
  String get freeOffline => 'Zadarmo, bez reklám a funguje offline.';

  @override
  String homeSummary(String count) {
    return 'Kuchyňa usporiadaná podľa teba. Doma máš $count položiek.';
  }

  @override
  String get pantryDescription => 'Prezrite a usporiadajte si potraviny.';

  @override
  String get shoppingDescription =>
      'Zapíšte si, čo potrebujete, a pridajte to do špajze.';

  @override
  String get dishIdeasDescription =>
      'Dominikánske nápady z toho, čo máte doma.';

  @override
  String get informationDescription => 'Informácie, pomoc a podmienky.';

  @override
  String get quickRegistration => 'Rýchle pridanie';

  @override
  String get unitOptional => 'Jednotka';

  @override
  String get chooseGallery => 'Vybrať z galérie';

  @override
  String get takePhoto => 'Odfotiť';

  @override
  String get addPhoto => 'Pridať fotografiu';

  @override
  String get addPhotoOptional => 'Pridať fotografiu (voliteľné)';

  @override
  String get photoSelected => 'Fotografia vybraná';

  @override
  String expirationDate(String date) {
    return 'Dátum spotreby: $date';
  }

  @override
  String get addExpirationOptional => 'Pridať dátum spotreby (voliteľné)';

  @override
  String get emptyShopping => 'Zoznam nákupov je prázdny.';

  @override
  String get assumedBasicsTitle => 'Predpokladané základné suroviny';

  @override
  String get assumedBasicsDescription =>
      'Zapnuté suroviny sa v návrhoch jedál považujú za dostupné, aj keď nie sú v špajzi.';

  @override
  String get dishTimeDescription => 'Podľa surovín a dennej doby';

  @override
  String get onlyOneMissing => 'Chýba iba 1 surovina';

  @override
  String matchPercentage(int percent) {
    return '$percent% zhoda';
  }

  @override
  String get optionalIngredient => 'Voliteľné';

  @override
  String get expirationNotificationTitle => 'Alacena: skontrolujte potraviny';

  @override
  String expirationNotificationBody(String name) {
    return 'Surovine $name dnes uplynie dátum spotreby.';
  }

  @override
  String get expirationChannelName => 'Upozornenia na dátum spotreby';

  @override
  String get expirationChannelDescription =>
      'Miestne upozornenia na dátumy spotreby potravín.';

  @override
  String loadingFailed(String error) {
    String _temp0 = intl.Intl.selectLogic(error, {'other': ''});
    return '${_temp0}Informácie sa nepodarilo načítať. Skúste to znova.';
  }

  @override
  String get categoryGroceries => 'Potraviny';

  @override
  String get categoryMeat => 'Mäso';

  @override
  String get categoryDairy => 'Mliečne výrobky';

  @override
  String get categoryGrains => 'Obilniny';

  @override
  String get categorySpices => 'Koreniny';

  @override
  String get categoryCondiments => 'Dochucovadlá';

  @override
  String get categoryBeverages => 'Nápoje';

  @override
  String get categoryCleaning => 'Čistiace prostriedky';

  @override
  String get categoryOther => 'Ostatné';

  @override
  String get backupCopy =>
      'Obnoviť zálohu\nDátum: [%date%] - Schéma: [%schema%] - [%photoSummary%] Týmto sa nahradia aktuálne údaje Alacena. Ak záverečné overenie zlyhá, podľa možností sa obnoví predchádzajúca databáza.\nZahrnuté fotografie: [%count%].\nTáto staršia záloha neobsahuje fotografie.\nZálohy\nZálohy sa vytvárajú a ukladajú lokálne. Automatická záloha zostáva v súkromnom úložisku aplikácie; exportujte ju na uloženie mimo zariadenia. Android riadi spúšťanie automatických úloh.\nAutomatická záloha\nPosledná automatická záloha\nChyba: [%error%]\nZatiaľ nebola dokončená žiadna automatická záloha.\nFrekvencia\nDenne\nTýždenne\nPonechávané automatické zálohy\nVytvoriť a exportovať zálohu\nObnoviť zálohu\nZálohy obsahujú databázu a uložené fotografie. Automatické zálohy sa uchovávajú podľa zvoleného limitu spolu s najviac piatimi ručnými exportmi. Odinštalovanie môže vymazať všetky lokálne zálohy.\nSúbor je neplatný alebo väčší ako 64 MB.\nNepodarilo sa otvoriť výber súborov: [%error%]\nNepodarilo sa prečítať súbor: [%error%]\nZáloha je neplatná: [%error%]\nNepodarilo sa obnoviť zálohu: [%error%]\nZáloha bola úspešne obnovená.\nNepodarilo sa vytvoriť zálohu: [%error%]\nZáloha vytvorená. Uložte ju na bezpečné miesto.\nNepodarilo sa aktualizovať plán zálohovania: [%error%]\nObnoviť\nZáloha Alacena';

  @override
  String get soundCopy =>
      'Nastavenia zvuku sa nepodarilo načítať.\nZvukové efekty\nNepodarilo sa uložiť: [%error%]\nHlasitosť efektov';

  @override
  String get infoCopy =>
      'Vyvinuté spoločnosťou Innovatech\nOficiálne logo Alacena\nPrávne informácie\nPoužívanie umelej inteligencie\nPoďakovanie\nOpen-source licencie\nZobraziť zahrnuté licencie\nPozrite si licencie pre Flutter, Dart a knižnice zahrnuté v aplikácii Alacena.\nZobraziť licencie\nVerzia 1.0.0 - Vyvinuté spoločnosťou Innovatech\nV prípade nezrovnalostí má prednosť španielska verzia.\nPrečítať úplnú verziu na webe\nPoďakovanie a zdroje';

  @override
  String get aboutAlacenaCopy =>
      'Čo je Alacena\nAlacena je bezplatná offline aplikácia bez reklám na organizáciu špajze, nákupov a dominikánskych jedál priamo vo vašom zariadení.\nCieľ\nPomáhať rodinám sledovať zásoby, znižovať plytvanie potravinami a ľahko plánovať nákupy aj jedlá.\nHlavné funkcie\nEvidencia špajze, nákupný zoznam, história, recepty a jedlá, lokálne upozornenia, lokálne zálohy a nastavenia jazyka, vzhľadu a zvukov.\nVýhody\nVaše údaje zostávajú v zariadení, aplikácia funguje bez internetu a pomôže rýchlo rozhodnúť, čo kúpiť alebo uvariť.\nVerzia\nVerzia 1.0.0 - Vyvinula spoločnosť Innovatech';

  @override
  String get aboutInnovatechCopy =>
      'Kto sme\nInnovatech vyvíja aplikácie, platformy a digitálne riešenia z Baní, Peravia, Dominikánska republika.\nMisia\nVytvárať užitočné, dostupné a spoľahlivé digitálne riešenia uľahčujúce každodenné úlohy.\nVízia\nPriblížiť technológie väčšiemu počtu ľudí prostredníctvom jednoduchých produktov zameraných na ich potreby.\nSlužby\nVývoj softvéru, mobilné aplikácie, webové platformy a digitálne riešenia.\nKontakt\nE-mail: innovatech.1801@gmail.com | Web: https://innovatech1801.netlify.app/\nVerzie a podpora\nNavštívte oficiálnu stránku pre verzie, podporu a kontaktné kanály. Prepojená obchodná licencia je neformálne obchodné označenie a nepredstavuje vládnu licenciu ani obchodný register.';

  @override
  String get innovatechLinkLabels =>
      'Oficiálna stránka\nOchrana súkromia\nPodmienky\nPrávne oznámenie\nObchodná licencia (neformálne označenie)';

  @override
  String get noteLabel => 'Poznámka';

  @override
  String get noteOptional => 'Voliteľné';

  @override
  String get noteSemanticLabel => 'Poznámka, voliteľné';

  @override
  String noteCounter(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String noteTooLong(int max) {
    return 'Poznámka nesmie presiahnuť $max znakov.';
  }

  @override
  String get editItem => 'Upraviť položku';

  @override
  String get shareShoppingList => 'Zdieľať nákupný zoznam';

  @override
  String get quickAddWithNote => 'Pridať s poznámkou';

  @override
  String get addNote => 'Pridať poznámku';

  @override
  String get faqCopy =>
      'Ako pridať produkty?\nV Špajzi ťuknite na Pridať a vyplňte názov, kategóriu, množstvo a jednotku.\nAko zaznamenať nákupy?\nV Nákupoch označte kúpené položky alebo použite históriu nákupov.\nAko vytvoriť kategórie?\nPri vytváraní alebo úprave produktu vyberte najvhodnejšiu dostupnú kategóriu.\nAko presunúť produkty?\nUpravte produkt a aktualizujte polohu alebo množstvo, alebo otvorte Pohyby v Špajzi.\nAko obnoviť údaje?\nPrejdite do Nastavenia > Zálohy a použite Obnoviť zálohu pre súbor .alacena.';

  @override
  String get privacyCopy =>
      'Správa zásob\nAlacena ukladá vaše zásoby, nákupy a poznámky lokálne pre správu špajze.\nUložené údaje\nAplikácia môže v zariadení ukladať názvy produktov, množstvá, kategórie, fotografie, poznámky a nastavenia.\nZálohy\nMôžete vytvárať miestne zálohy .alacena. Zariadenie opustia iba vtedy, keď ich sami exportujete.\nSynchronizácia\nV tejto verzii neprebieha žiadna automatická synchronizácia ani prenos údajov na servery Innovatech.\nWeb a podpora Innovatech\nAk kontaktujete Innovatech cez web alebo e-mail, uplatnia sa zásady ochrany súkromia daného kanála.';

  @override
  String get termsCopy =>
      'Používanie aplikácie\nAlacena sa poskytuje na osobné a miestne spravovanie zásob, nákupov a receptov zákonným a zodpovedným spôsobom.\nMiestne úložisko\nÚdaje sú uložené lokálne v zariadení. Zodpovedáte za ochranu zariadenia a exportovaných záloh.\nSynchronizácia\nAktuálna verzia nesynchronizuje údaje v cloude ani automaticky neodosiela zásoby.\nZodpovednosť za údaje\nPred prípravou alebo konzumáciou vždy overte trvanlivosť, alergie, stav potravín a bezpečnosť.\nDuševné vlastníctvo a zmeny\nZnačka, dizajn a softvér Alacena patria spoločnosti Innovatech alebo poskytovateľom licencií. Innovatech môže aktualizovať aplikáciu a tieto podmienky.';

  @override
  String get aiDisclosureCopy =>
      'Alacena nespúšťa modely umelej inteligencie ani neodosiela údaje o zásobách do služieb AI. Návrhy jedál sa počítajú lokálne porovnaním dostupných surovín s denným časom.\nPočas vývoja boli použité nástroje AI na podporu programovania a tvorby textov. Innovatech zodpovedá za kontrolu softvéru a zverejneného obsahu. Recepty sú informačné; skontrolujte suroviny, alergie, trvanlivosť a bezpečnú prípravu.';

  @override
  String externalLinkFailed(String url) {
    return 'Nepodarilo sa otvoriť odkaz: $url';
  }

  @override
  String get notifications => 'Upozornenia';

  @override
  String get noPendingNotifications =>
      'Žiadne čakajúce pripomienky exspirácie.';

  @override
  String expiredDate(String date) {
    return 'Vypršalo $date';
  }

  @override
  String get backupFrequency => 'Frekvencia automatických záloh';

  @override
  String get backupNever => 'Nikdy';

  @override
  String get backupDaily => 'Denne';

  @override
  String get backupWeekly => 'Týždenne';

  @override
  String get backupMonthly => 'Mesačne';

  @override
  String get backupEveryThreeMonths => 'Každé 3 mesiace';

  @override
  String backupEveryNDays(int days) {
    return 'Každých $days dňí';
  }

  @override
  String get backupCustomDays => 'Dňi medzi zálohami';

  @override
  String get backupLast => 'Posledná záloha';

  @override
  String get backupNext => 'Ďalšia záloha';

  @override
  String get retry => 'Skúsiť znova';

  @override
  String get dishDescriptionTitle => 'Popis';

  @override
  String get dishIngredientsTitle => 'Suroviny';

  @override
  String get dishRecipeTitle => 'Recept';

  @override
  String get locrioVariantsTitle => 'Varianty Locrio';

  @override
  String get baseRecipeTitle => 'Základný recept';

  @override
  String get relatedRecipesTitle => 'Súvisiace recepty';

  @override
  String get variantLabel => 'Variant';

  @override
  String get backupCustomRange => 'Zadajte číslo od 1 do 365.';

  @override
  String get backupRetentionWarning =>
      'Po dosiahnutí limitu sa najstaršia automatická záloha automaticky odstráni.';

  @override
  String backupRetentionDeleteConfirm(int count) {
    return 'Nad novým limitom je $count platných automatických záloh. Odstrániť $count najstarších? Ručné exporty a predobnovovacie zálohy zostanú zachované.';
  }

  @override
  String backupRetentionEvent(String date, int count) {
    return 'Záloha zo dňa $date bola odstránená pre limit $count.';
  }

  @override
  String get shareRecipe => 'Zdieľať recept';

  @override
  String get purchaseHistory => 'História nákupov';

  @override
  String get purchaseHistoryEmpty => 'V histórii zatiaľ nie sú žiadne nákupy.';

  @override
  String get purchaseReversalPrompt =>
      'Vrátiť tento nákup a pridať položku späť do zoznamu?';

  @override
  String get purchaseReversalConflict =>
      'Nákup nemožno vrátiť, pretože zásoby sa odvtedy zmenili. Údaje sa nezmenili.';

  @override
  String get purchaseReversalSuccess =>
      'Nákup bol vrátený a položka je späť v zozname.';

  @override
  String get deletePurchasePrompt => 'Odstrániť tento záznam o nákupe?';

  @override
  String get newRecipe => 'Nový recept';

  @override
  String get recipeNameSemantic => 'Názov receptu, povinné';

  @override
  String get recipeDescriptionLimit => 'Maximálne 500 znakov';

  @override
  String get recipeMealTypes => 'Čas jedla';

  @override
  String get recipeServings => 'Porcie';

  @override
  String get recipePrepTime => 'Príprava (min)';

  @override
  String get recipeCookTime => 'Varenie (min)';

  @override
  String get recipeDifficulty => 'Náročnosť';

  @override
  String get recipeEasy => 'Ľahká';

  @override
  String get recipeMedium => 'Stredná';

  @override
  String get recipeHard => 'Náročná';

  @override
  String get favoriteRecipe => 'Obľúbený';

  @override
  String get recipeFindIngredient => 'Nájsť surovinu';

  @override
  String get recipeIngredientQuantity => 'Množstvo';

  @override
  String get recipeAtTaste => 'Podľa chuti';

  @override
  String get recipeStepLimit => 'Každý krok musí mať 1–500 znakov.';

  @override
  String get recipeNoteLimit => 'Maximálne 1000 znakov';

  @override
  String get recipeBreakfast => 'Raňajky';

  @override
  String get recipeLunch => 'Obed';

  @override
  String get recipeDinner => 'Večera';

  @override
  String get recipeAnytime => 'Kedykoľvek';

  @override
  String get recipeDraftQuestion =>
      'Našiel sa uložený koncept. Pokračovať v úpravách?';

  @override
  String get recipeContinueDraft => 'Pokračovať v úpravách';

  @override
  String get recipeDiscardDraft => 'Zahodiť koncept';

  @override
  String get recipeDiscardChanges => 'Zahodiť zmeny?';

  @override
  String recipeSimilarPrompt(String name) {
    return 'Mali ste na mysli «$name»?';
  }

  @override
  String get recipeNameDuplicatePrompt =>
      'Recept s týmto názvom už máte. Uložiť napriek tomu?';

  @override
  String get recipeSaveFailed => 'Recept sa nepodarilo uložiť. Skúste znova.';

  @override
  String get recipeLoadFailed => 'Recept sa nepodarilo načítať.';

  @override
  String get recipeIngredientLimit => 'Maximálne 60 surovín.';

  @override
  String get moveUp => 'Posunúť nahor';

  @override
  String get moveDown => 'Posunúť nadol';

  @override
  String get recipeAliases => 'Alternatívne názvy oddelené čiarkou';

  @override
  String get recipeSaved => 'Recept uložený.';

  @override
  String get recipeDraftTitle => 'Koncept receptu';

  @override
  String get recipeCreateIngredient => 'Vytvoriť surovinu';

  @override
  String get recipeDefaultUnit => 'Predvolená jednotka';

  @override
  String get recipeNameDuplicate => 'Názov receptu už existuje';

  @override
  String get recipeAddIngredient => 'Pridať surovinu';

  @override
  String get recipeAddStep => 'Pridať krok';

  @override
  String get recipeUnsavedQuestion => 'Zmeny sa uložia ako lokálny koncept.';

  @override
  String get recipeEdit => 'Upraviť recept';

  @override
  String get favoritesOnly => 'Iba obľúbené';

  @override
  String get noFavoriteDishes => 'Zatiaľ nemáte žiadne obľúbené jedlá.';

  @override
  String get allFilter => 'Všetko';

  @override
  String get breakfastFilter => 'Raňajky';

  @override
  String get lunchFilter => 'Obed';

  @override
  String get snackFilter => 'Olovrant';

  @override
  String get dinnerFilter => 'Večera';

  @override
  String get drinksFilter => 'Nápoje';

  @override
  String get dessertsFilter => 'Dezerty';

  @override
  String get snacksFilter => 'Pochúťky';

  @override
  String get close => 'Zavrieť';

  @override
  String get edit => 'Upraviť';

  @override
  String get expirationLabel => 'Dátum spotreby';

  @override
  String get pantrySingleProduct => '1 uložený produkt';

  @override
  String pantryMultipleProducts(int count) {
    return 'Uložené produkty: $count';
  }

  @override
  String pantryFilteredCount(int shown, int total) {
    return 'Zobrazené $shown z $total';
  }

  @override
  String get pantrySearchHint =>
      'Hľadať podľa názvu, kategórie, miesta alebo poznámky';

  @override
  String get clearSearch => 'Vymazať hľadanie';

  @override
  String get filtersLabel => 'Filtre';

  @override
  String get clearFilters => 'Vymazať filtre';

  @override
  String get filterExpired => 'Po záruke';

  @override
  String get filterExpiringSoon => 'Čoskoro vyprší';

  @override
  String get filterNoExpiration => 'Bez dátumu spotreby';

  @override
  String get quantityAvailable => 'Dostupné (> 1)';

  @override
  String get quantityLow => 'Nízke zásoby (≤ 1)';

  @override
  String get quantityOut => 'Minuté';

  @override
  String get noFilterResults =>
      'Aktuálnym filtrom nezodpovedajú žiadne produkty.';

  @override
  String get viewPhoto => 'Zobraziť fotografiu';

  @override
  String get zoomReset => 'Obnoviť priblíženie';

  @override
  String get imageLoadFailed => 'Obrázok sa nepodarilo načítať.';

  @override
  String get recommendedDrinkTitle => 'Odporúčaný nápoj';

  @override
  String get recommendedDishTitle => 'Odporúčané jedlo';

  @override
  String get pairingReasonCitrusSavory =>
      'Svieža citrusová kyslosť vyvažuje výrazné a vyprážané jedlá.';

  @override
  String get pairingReasonCitrusSeafood =>
      'Svieže citrusové tóny zvýrazňujú chuť rýb a morských plodov.';

  @override
  String get pairingReasonWarmBreakfast =>
      'Hrejivé pražené tóny sa prirodzene hodia k raňajkám a olovrantu.';

  @override
  String get pairingReasonWarmDessert =>
      'Hrejivé a krémové telo harmonizuje s tradičnými dezertmi.';

  @override
  String get pairingReasonHerbalLight =>
      'Bylinné a upokojujúce tóny dopĺňajú ľahké jedlá a teplé polievky.';

  @override
  String get pairingReasonSmoothieSavory =>
      'Krémová ovocná sladkosť príjemne kontrastuje so slanými pochúťkami.';

  @override
  String get pairingReasonEarthyBalanced =>
      'Prináša prirodzenú sviežosť a jemný kontrast k vyváženým jedlám.';

  @override
  String get pairingReasonFestiveRoast =>
      'Korenisté tóny pozdvihujú tradičné dezerty a pečené mäso.';

  @override
  String get pairingReasonGeneral =>
      'Osviežujúca a vyvážená kombinácia k tomuto jedlu.';

  @override
  String recipeMinutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get idealDish => 'Ideálne jedlo';

  @override
  String get idealDishSubtitle => 'Najlepšia zhoda s vašou špajzou';

  @override
  String get randomDishTitle => 'Náhodné jedlo';

  @override
  String get randomDishSubtitle => 'Nechajte sa prekvapiť náhodným výberom';

  @override
  String get toastMarkedBought => 'Položka označená ako kúpená';

  @override
  String get toastShoppingDeleted => 'Položka odstránená';

  @override
  String get toastPantryAdded => 'Položka pridaná do špajze';

  @override
  String get toastPantryDeleted => 'Položka odstránená zo špajze';

  @override
  String get toastChangesSaved => 'Zmeny uložené';

  @override
  String get toastShoppingAdded => 'Položka pridaná do nákupného zoznamu';

  @override
  String get toastIngredientsAdded => 'Suroviny pridané do nákupného zoznamu';

  @override
  String get toastMarkedOutOfStock => 'Položka označená ako minutá';

  @override
  String get toastRecipeDeleted => 'Recept odstránený';

  @override
  String get toastActionFailed => 'Akciu sa nepodarilo dokončiť';

  @override
  String get contextViewDetails => 'Zobraziť podrobnosti';

  @override
  String get contextEditInfo => 'Upraviť informácie';

  @override
  String get contextEditQuantity => 'Upraviť množstvo';

  @override
  String get contextUpdateInfo => 'Aktualizovať informácie';

  @override
  String get contextMarkOutOfStock => 'Označiť ako minuté';

  @override
  String get contextMarkBought => 'Označiť ako kúpené';

  @override
  String get contextAddToShopping => 'Pridať do nákupného zoznamu';

  @override
  String get contextAddToPantry => 'Pridať do špajze';

  @override
  String get contextViewRecipe => 'Zobraziť celý recept';

  @override
  String get contextAddFavorite => 'Pridať k obľúbeným';

  @override
  String get contextRemoveFavorite => 'Odstrániť z obľúbených';

  @override
  String get contextAddIngredientsToShopping => 'Pridať suroviny na zoznam';

  @override
  String get contextShare => 'Zdieľať';

  @override
  String get contextViewInfo => 'Zobraziť informácie';

  @override
  String get variantsTitle => 'Varianty';

  @override
  String get shoppingSearchHint =>
      'Hľadať podľa názvu, kategórie, jednotky alebo poznámky';

  @override
  String get filterPending => 'Čakajúce';

  @override
  String get filterBought => 'Kúpené';

  @override
  String get filterToday => 'Dnes';

  @override
  String get filterLast7Days => 'Posledných 7 dní';

  @override
  String get filterOlder => 'Staršie';

  @override
  String get noShoppingFilterResults =>
      'Hľadaniu ani filtrom nezodpovedajú žiadne položky.';

  @override
  String get shoppingSingleItem => '1 položka na zozname';

  @override
  String shoppingMultipleItems(int count) {
    return '$count položiek na zozname';
  }

  @override
  String get generalSettings => 'Všeobecné nastavenia';

  @override
  String get legalAndSupport => 'Právne informácie a podpora';

  @override
  String get appliancesTitle => 'Kuchynské spotrebiče';

  @override
  String get appliancesDescription =>
      'Spravujte kuchynské spotrebiče a získajte odporúčania na mieru.';

  @override
  String get soundsTitle => 'Zvuky';

  @override
  String get creditsTitle => 'Poďakovanie';

  @override
  String get legalHubTitle => 'Právne centrum a poďakovanie';

  @override
  String get openSourceLicensesTitle => 'Open-source licencie';

  @override
  String get usageGuideTitle => 'Návod na použitie';

  @override
  String get contactSupportTitle => 'Kontakt a podpora';

  @override
  String get backupsTitle => 'Zálohy';

  @override
  String get innovatechTermsTitle => 'Podmienky Innovatech';

  @override
  String get innovatechPrivacyTitle => 'Súkromie Innovatech';

  @override
  String get deviceDataPrivacyNote =>
      'Vaše údaje zostávajú v zariadení. Databázu a priložené fotografie môžete exportovať.';

  @override
  String get searchFoodHint => 'Hľadať potravinu...';

  @override
  String get withPhotoFilter => 'S fotografiou';

  @override
  String get missingFirstSort => 'Chýbajúce najskôr';

  @override
  String get noResultsLabel => 'Žiadne výsledky';

  @override
  String get selectOptionLabel => 'Vybrať možnosť';

  @override
  String get searchOptionHint => 'Hľadať možnosť...';
}
