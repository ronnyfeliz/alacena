// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get appName => 'Alacena';

  @override
  String get home => 'Domů';

  @override
  String get pantry => 'Spižírna';

  @override
  String get shopping => 'Nákupy';

  @override
  String get dishes => 'Jídla';

  @override
  String get settings => 'Nastavení';

  @override
  String get addItem => 'Přidat položku';

  @override
  String get emptyPantry => 'Vaše spižírna je prázdná.';

  @override
  String get randomDish => 'Náhodné jídlo';

  @override
  String get available => 'Mám';

  @override
  String get missing => 'Chybí';

  @override
  String get addMissing => 'Přidat chybějící suroviny do seznamu';

  @override
  String get theme => 'Vzhled';

  @override
  String get language => 'Jazyk';

  @override
  String get system => 'Systémová upozornění';

  @override
  String get light => 'Světlý';

  @override
  String get dark => 'Tmavý';

  @override
  String get save => 'Uložit';

  @override
  String get cancel => 'Zrušit';

  @override
  String get delete => 'Odstranit';

  @override
  String get undo => 'Vrátit zpět';

  @override
  String get shareDiagnosticLog => 'Sdílet protokol chyb';

  @override
  String get bought => 'Zakoupeno';

  @override
  String get itemName => 'Název';

  @override
  String get inputNameRequired => 'Zadejte název.';

  @override
  String inputNameMin(int min) {
    return 'Název musí mít alespoň $min znaků.';
  }

  @override
  String inputNameMax(int max) {
    return 'Název nesmí přesáhnout $max znaků.';
  }

  @override
  String get inputNameNeedsLetter =>
      'Zadejte platný název obsahující alespoň jedno písmeno.';

  @override
  String get inputQuantityRequired => 'Zadejte množství.';

  @override
  String get inputQuantityInvalid =>
      'Zadejte platné číslo, například 2 nebo 2,5.';

  @override
  String get inputQuantityPositive => 'Množství musí být větší než 0.';

  @override
  String inputQuantityMax(int max) {
    return 'Množství nesmí přesáhnout $max.';
  }

  @override
  String inputQuantityPrecision(int n) {
    return 'Tato jednotka povoluje nejvýše $n desetinných míst.';
  }

  @override
  String get inputUnitRequired => 'Vyberte jednotku.';

  @override
  String inputUnitUnsupported(String unit) {
    return 'Jednotka $unit není pro tento produkt vhodná.';
  }

  @override
  String get inputDateTooFar =>
      'Datum nesmí být více než 10 let v budoucnosti.';

  @override
  String get inputExpiredWarning =>
      'Tomuto produktu již vypršela doba použitelnosti.';

  @override
  String inputIntegerRange(int min, int max) {
    return 'Zadejte číslo od $min do $max.';
  }

  @override
  String get inputPhotoUnsupported =>
      'Nepodporovaný formát. Použijte JPG, PNG nebo WebP.';

  @override
  String inputPhotoTooLarge(int max) {
    return 'Obrázek překračuje maximální velikost $max MB.';
  }

  @override
  String get inputPhotoUnreadable => 'Obrázek nelze přečíst. Vyberte jiný.';

  @override
  String get inputReviewFields => 'Zkontrolujte označená pole.';

  @override
  String get duplicateTitle => 'Produkt se stejným balením již existuje.';

  @override
  String get duplicateSum => 'Přičíst k existujícímu';

  @override
  String get duplicateSeparate => 'Vytvořit samostatně';

  @override
  String get openSettings => 'Otevřít nastavení';

  @override
  String get inputPhotoPermission =>
      'Oprávnění je vypnuté. Povolte přístup v nastavení.';

  @override
  String get category => 'Kategorie';

  @override
  String get quantity => 'Množství';

  @override
  String get location => 'Umístění';

  @override
  String get faq => 'Časté dotazy';

  @override
  String get terms => 'Podmínky použití';

  @override
  String get privacy => 'Zásady ochrany soukromí';

  @override
  String get aboutAlacena => 'O aplikaci Alacena';

  @override
  String get aboutInnovatech => 'O společnosti Innovatech';

  @override
  String get noRecipes => 'Pro tuto denní dobu nejsou dostupná jídla.';

  @override
  String get freeOffline => 'Zdarma, bez reklam a funguje offline.';

  @override
  String homeSummary(String count) {
    return 'Kuchyň podle tvých představ. Doma máš $count položek.';
  }

  @override
  String get pantryDescription => 'Prohlížejte a organizujte své potraviny.';

  @override
  String get shoppingDescription =>
      'Zapište si, co potřebujete, a přidejte to do spíže.';

  @override
  String get dishIdeasDescription =>
      'Dominikánské nápady z toho, co máte doma.';

  @override
  String get informationDescription => 'Informace, nápověda a podmínky.';

  @override
  String get quickRegistration => 'Rychlé zadání';

  @override
  String get unitOptional => 'Jednotka';

  @override
  String get chooseGallery => 'Vybrat z galerie';

  @override
  String get takePhoto => 'Pořídit fotografii';

  @override
  String get addPhoto => 'Přidat fotografii';

  @override
  String get addPhotoOptional => 'Přidat fotografii (volitelné)';

  @override
  String get photoSelected => 'Fotografie vybrána';

  @override
  String expirationDate(String date) {
    return 'Datum spotřeby: $date';
  }

  @override
  String get addExpirationOptional => 'Přidat datum spotřeby (volitelné)';

  @override
  String get emptyShopping => 'Nákupní seznam je prázdný.';

  @override
  String get assumedBasicsTitle => 'Předpokládané základní suroviny';

  @override
  String get assumedBasicsDescription =>
      'Zapnuté suroviny se v návrzích jídel považují za dostupné, i když nejsou zapsané ve spíži.';

  @override
  String get dishTimeDescription => 'Podle surovin a denní doby';

  @override
  String get onlyOneMissing => 'Chybí už jen 1 surovina';

  @override
  String matchPercentage(int percent) {
    return '$percent% shoda';
  }

  @override
  String get optionalIngredient => 'Volitelné';

  @override
  String get expirationNotificationTitle => 'Alacena: zkontrolujte potraviny';

  @override
  String expirationNotificationBody(String name) {
    return 'Surovině $name dnes končí trvanlivost.';
  }

  @override
  String get expirationChannelName => 'Upozornění na trvanlivost';

  @override
  String get expirationChannelDescription =>
      'Místní upozornění na data spotřeby potravin.';

  @override
  String loadingFailed(String error) {
    String _temp0 = intl.Intl.selectLogic(error, {'other': ''});
    return '${_temp0}Informace se nepodařilo načíst. Zkuste to znovu.';
  }

  @override
  String get categoryGroceries => 'Potraviny';

  @override
  String get categoryMeat => 'Maso';

  @override
  String get categoryDairy => 'Mléčné výrobky';

  @override
  String get categoryGrains => 'Obiloviny';

  @override
  String get categorySpices => 'Koření';

  @override
  String get categoryCondiments => 'Dochucovadla';

  @override
  String get categoryBeverages => 'Nápoje';

  @override
  String get categoryCleaning => 'Čisticí prostředky';

  @override
  String get categoryOther => 'Ostatní';

  @override
  String get backupCopy =>
      'Obnovit zálohu\nDatum: [%date%] - Schéma: [%schema%] - [%photoSummary%] Tímto se nahradí aktuální data aplikace Alacena. Pokud závěrečné ověření selže, bude pokud možno obnovena předchozí databáze.\nPřiložené fotografie: [%count%].\nTato starší záloha neobsahuje fotografie.\nZálohy\nZálohy se vytvářejí a ukládají lokálně. Automatická záloha zůstává v soukromém úložišti aplikace; exportujte ji pro uložení mimo zařízení. Android řídí spouštění automatických úloh.\nAutomatická záloha\nPoslední automatická záloha\nChyba: [%error%]\nZatím nebyla dokončena žádná automatická záloha.\nFrekvence\nDenně\nTýdně\nUchovávané automatické zálohy\nVytvořit a exportovat zálohu\nObnovit zálohu\nZálohy obsahují databázi a uložené fotografie. Automatické zálohy se uchovávají podle zvoleného limitu spolu s až pěti ručními exporty. Odinstalace může smazat všechny místní zálohy.\nSoubor je neplatný nebo větší než 64 MB.\nNepodařilo se otevřít výběr souborů: [%error%]\nNepodařilo se přečíst soubor: [%error%]\nZáloha je neplatná: [%error%]\nNepodařilo se obnovit zálohu: [%error%]\nZáloha byla úspěšně obnovena.\nNepodařilo se vytvořit zálohu: [%error%]\nZáloha vytvořena. Uložte ji na bezpečné místo.\nNepodařilo se aktualizovat plán zálohování: [%error%]\nObnovit\nZáloha Alacena';

  @override
  String get soundCopy =>
      'Nastavení zvuku se nepodařilo načíst.\nZvukové efekty\nNepodařilo se uložit: [%error%]\nHlasitost efektů';

  @override
  String get infoCopy =>
      'Vyvinuto společností Innovatech\nOficiální logo Alacena\nPrávní informace\nVyužití umělé inteligence\nPoděkování\nOpen-source licence\nZobrazit zahrnuté licence\nProhlédněte si licence pro Flutter, Dart a závislosti zahrnuté v aplikaci Alacena.\nZobrazit licence\nVerze 1.0.0 - Vyvinuto společností Innovatech\nV případě rozporu má přednost španělská verze.\nPřečíst plnou verzi na webu\nPoděkování a zdroje';

  @override
  String get aboutAlacenaCopy =>
      'Co je Alacena\nAlacena je bezplatná offline aplikace bez reklam pro správu spíže, nákupního seznamu a dominikánských jídel přímo ve vašem zařízení.\nCíl\nPomáhat rodinám hlídat zásoby, omezit plýtvání potravinami a snadno plánovat nákupy i jídla.\nHlavní funkce\nEvidence spíže, nákupní seznam, historie, recepty a pokrmy, místní oznámení, místní zálohy a nastavení jazyka, vzhledu a zvuků.\nVýhody\nVaše data zůstávají v zařízení, aplikace funguje bez internetu a pomáhá rychle rozhodnout, co koupit nebo uvařit.\nVerze\nVerze 1.0.0 - Vyvinula společnost Innovatech';

  @override
  String get aboutInnovatechCopy =>
      'Kdo jsme\nInnovatech vyvíjí aplikace, platformy a digitální řešení z Baní, Peravia, Dominikánská republika.\nMise\nVytvářet užitečná, dostupná a spolehlivá digitální řešení, která usnadňují každodenní úkoly.\nVize\nPřiblížit technologie více lidem prostřednictvím jednoduchých produktů zaměřených na jejich potřeby.\nSlužby\nVývoj softwaru, mobilní aplikace, webové platformy a digitální řešení.\nKontakt\nE-mail: innovatech.1801@gmail.com | Web: https://innovatech1801.netlify.app/\nVerze a podpora\nNavštivte oficiální web pro verze, podporu a kontaktní kanály. Připojená obchodní licence je neformální obchodní označení a nepředstavuje státní licenci ani zápis do obchodního rejstříku.';

  @override
  String get innovatechLinkLabels =>
      'Oficiální web\nZásady ochrany soukromí\nPodmínky\nPrávní upozornění\nObchodní licence (neformální označení)';

  @override
  String get noteLabel => 'Poznámka';

  @override
  String get noteOptional => 'Volitelné';

  @override
  String get noteSemanticLabel => 'Poznámka, volitelné';

  @override
  String noteCounter(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String noteTooLong(int max) {
    return 'Poznámka nesmí překročit $max znaků.';
  }

  @override
  String get editItem => 'Upravit položku';

  @override
  String get shareShoppingList => 'Sdílet nákupní seznam';

  @override
  String get quickAddWithNote => 'Přidat s poznámkou';

  @override
  String get addNote => 'Přidat poznámku';

  @override
  String get faqCopy =>
      'Jak přidat produkty?\nVe Spíži klepněte na Přidat a vyplňte název, kategorii, množství a jednotku.\nJak zaznamenat nákupy?\nV Nákupu označte zakoupené položky nebo použijte historii nákupů.\nJak vytvořit kategorie?\nPři vytváření nebo úpravě produktu vyberte nejvhodnější dostupnou kategorii.\nJak přesunout produkty?\nUpravte produkt a změňte umístění či množství, nebo otevřete Pohyby ve Spíži.\nJak obnovit data?\nPřejděte do Nastavení > Zálohy a použijte Obnovit zálohu pro soubor .alacena.';

  @override
  String get privacyCopy =>
      'Správa zásob\nAlacena ukládá vaše zásoby, nákupy a poznámky lokálně pro správu spíže.\nUložené údaje\nAplikace může ukládat do zařízení názvy produktů, množství, kategorie, fotografie, poznámky a nastavení.\nZálohy\nMůžete vytvářet místní zálohy .alacena. Zařízení opustí pouze tehdy, když je sami exportujete.\nSynchronizace\nV této verzi neprobíhá žádná automatická synchronizace ani přenos dat na servery Innovatech.\nWeb a podpora Innovatech\nPokud kontaktujete Innovatech přes web nebo e-mail, platí zásady ochrany soukromí daného kanálu.';

  @override
  String get termsCopy =>
      'Používání aplikace\nAlacena je poskytována pro osobní a místní správu zásob, nákupů a receptů v souladu se zákonem.\nMístní úložiště\nData jsou uložena lokálně v zařízení. Jste odpovědní za zabezpečení zařízení a exportovaných záloh.\nSynchronizace\nSoučasná verze nesynchronizuje data do cloudu ani automaticky neodesílá vaše zásoby.\nOdpovědnost za data\nPřed přípravou nebo konzumací vždy zkontrolujte trvanlivost, alergeny, stav potravin a hygienu.\nDuševní vlastnictví a změny\nZnačka, design a software Alacena patří Innovatech nebo poskytovatelům licencí. Innovatech může aplikaci i tyto podmínky aktualizovat.';

  @override
  String get aiDisclosureCopy =>
      'Alacena nespouští modely umělé inteligence ani neodesílá data o zásobách do služeb AI. Návrhy jídel se počítají lokálně porovnáním dostupných surovin s denní dobou.\nBěhem vývoje byly použity nástroje AI jako podpora programování a tvorby textů. Innovatech odpovídá za kontrolu softwaru a publikovaného obsahu. Recepty jsou informativní; ověřte suroviny, alergeny, trvanlivost a bezpečnou přípravu.';

  @override
  String externalLinkFailed(String url) {
    return 'Odkaz se nepodařilo otevřít: $url';
  }

  @override
  String get notifications => 'Oznámení';

  @override
  String get noPendingNotifications => 'Žádná čekající upozornění na expiraci.';

  @override
  String expiredDate(String date) {
    return 'Vypršelo $date';
  }

  @override
  String get backupFrequency => 'Frekvence záloh';

  @override
  String get backupNever => 'Nikdy';

  @override
  String get backupDaily => 'Denně';

  @override
  String get backupWeekly => 'Týdně';

  @override
  String get backupMonthly => 'Měsíčně';

  @override
  String get backupEveryThreeMonths => 'Každé 3 měsíce';

  @override
  String backupEveryNDays(int days) {
    return 'Každých $days dní';
  }

  @override
  String get backupCustomDays => 'Počet dní mezi zálohami';

  @override
  String get backupLast => 'Poslední záloha';

  @override
  String get backupNext => 'Další záloha';

  @override
  String get retry => 'Opakovat';

  @override
  String get dishDescriptionTitle => 'Popis';

  @override
  String get dishIngredientsTitle => 'Suroviny';

  @override
  String get dishRecipeTitle => 'Recept';

  @override
  String get locrioVariantsTitle => 'Varianty Locrio';

  @override
  String get baseRecipeTitle => 'Základní recept';

  @override
  String get relatedRecipesTitle => 'Související recepty';

  @override
  String get variantLabel => 'Varianta';

  @override
  String get backupCustomRange => 'Zadejte číslo od 1 do 365.';

  @override
  String get backupRetentionWarning =>
      'Po dosažení limitu bude nejstarší automatická záloha automaticky smazána.';

  @override
  String backupRetentionDeleteConfirm(int count) {
    return 'Nad novým limitem je $count platných automatických záloh. Smazat $count nejstarších? Ruční exporty a zálohy před obnovením zůstanou nedotčeny.';
  }

  @override
  String backupRetentionEvent(String date, int count) {
    return 'Záloha ze dne $date byla smazána kvůli limitu $count.';
  }

  @override
  String get shareRecipe => 'Sdílet recept';

  @override
  String get purchaseHistory => 'Historie nákupů';

  @override
  String get purchaseHistoryEmpty => 'V historii zatím nejsou žádné nákupy.';

  @override
  String get purchaseReversalPrompt =>
      'Chcete tento nákup vrátit a přidat položku zpět do seznamu?';

  @override
  String get purchaseReversalConflict =>
      'Nákup nelze vrátit: zásoby se od nákupu změnily. Žádná data nebyla změněna.';

  @override
  String get purchaseReversalSuccess =>
      'Nákup byl vrácen a položka je zpět v seznamu.';

  @override
  String get deletePurchasePrompt =>
      'Opravdu chcete tento záznam nákupu odstranit?';

  @override
  String get newRecipe => 'Nový recept';

  @override
  String get recipeNameSemantic => 'Název receptu, povinné';

  @override
  String get recipeDescriptionLimit => 'Maximálně 500 znaků';

  @override
  String get recipeMealTypes => 'Čas jídla';

  @override
  String get recipeServings => 'Porce';

  @override
  String get recipePrepTime => 'Příprava (min)';

  @override
  String get recipeCookTime => 'Vaření (min)';

  @override
  String get recipeDifficulty => 'Obtížnost';

  @override
  String get recipeEasy => 'Snadná';

  @override
  String get recipeMedium => 'Střední';

  @override
  String get recipeHard => 'Náročná';

  @override
  String get favoriteRecipe => 'Oblíbený';

  @override
  String get recipeFindIngredient => 'Najít surovinu';

  @override
  String get recipeIngredientQuantity => 'Množství';

  @override
  String get recipeAtTaste => 'Podle chuti';

  @override
  String get recipeStepLimit => 'Každý krok musí mít 1–500 znaků.';

  @override
  String get recipeNoteLimit => 'Maximálně 1000 znaků';

  @override
  String get recipeBreakfast => 'Snídaně';

  @override
  String get recipeLunch => 'Oběd';

  @override
  String get recipeDinner => 'Večeře';

  @override
  String get recipeAnytime => 'Kdykoli';

  @override
  String get recipeDraftQuestion =>
      'Byl nalezen uložený koncept. Pokračovat v úpravách?';

  @override
  String get recipeContinueDraft => 'Pokračovat v úpravách';

  @override
  String get recipeDiscardDraft => 'Zahodit koncept';

  @override
  String get recipeDiscardChanges => 'Zahodit změny?';

  @override
  String recipeSimilarPrompt(String name) {
    return 'Měli jste na mysli «$name»?';
  }

  @override
  String get recipeNameDuplicatePrompt =>
      'Recept s tímto názvem již máte. Přesto uložit?';

  @override
  String get recipeSaveFailed =>
      'Recept se nepodařilo uložit. Zkuste to znovu.';

  @override
  String get recipeLoadFailed => 'Recept se nepodařilo načíst.';

  @override
  String get recipeIngredientLimit => 'Maximálně 60 surovin.';

  @override
  String get moveUp => 'Posunout nahoru';

  @override
  String get moveDown => 'Posunout dolů';

  @override
  String get recipeAliases => 'Alternativní názvy oddělené čárkou';

  @override
  String get recipeSaved => 'Recept uložen.';

  @override
  String get recipeDraftTitle => 'Koncept receptu';

  @override
  String get recipeCreateIngredient => 'Vytvořit surovinu';

  @override
  String get recipeDefaultUnit => 'Výchozí jednotka';

  @override
  String get recipeNameDuplicate => 'Název receptu již existuje';

  @override
  String get recipeAddIngredient => 'Přidat surovinu';

  @override
  String get recipeAddStep => 'Přidat krok';

  @override
  String get recipeUnsavedQuestion =>
      'Změny budou uloženy jako místní koncept.';

  @override
  String get recipeEdit => 'Upravit recept';

  @override
  String get favoritesOnly => 'Pouze oblíbené';

  @override
  String get noFavoriteDishes => 'Zatím nemáte žádná oblíbená jídla.';

  @override
  String get allFilter => 'Vše';

  @override
  String get breakfastFilter => 'Snídaně';

  @override
  String get lunchFilter => 'Oběd';

  @override
  String get snackFilter => 'Svačina';

  @override
  String get dinnerFilter => 'Večeře';

  @override
  String get drinksFilter => 'Nápoje';

  @override
  String get dessertsFilter => 'Dezerty';

  @override
  String get snacksFilter => 'Svačiny';

  @override
  String get close => 'Zavřít';

  @override
  String get edit => 'Upravit';

  @override
  String get expirationLabel => 'Datum spotřeby';

  @override
  String get pantrySingleProduct => '1 uložený produkt';

  @override
  String pantryMultipleProducts(int count) {
    return 'Uložené produkty: $count';
  }

  @override
  String pantryFilteredCount(int shown, int total) {
    return 'Zobrazeno $shown z $total';
  }

  @override
  String get pantrySearchHint =>
      'Hledat podle názvu, kategorie, místa nebo poznámky';

  @override
  String get clearSearch => 'Vymazat hledání';

  @override
  String get filtersLabel => 'Filtry';

  @override
  String get clearFilters => 'Vymazat filtry';

  @override
  String get filterExpired => 'Prošlé';

  @override
  String get filterExpiringSoon => 'Brzy vyprší';

  @override
  String get filterNoExpiration => 'Bez trvanlivosti';

  @override
  String get quantityAvailable => 'Dostupné (> 1)';

  @override
  String get quantityLow => 'Nízké zásoby (≤ 1)';

  @override
  String get quantityOut => 'Vyprodáno';

  @override
  String get noFilterResults =>
      'Aktuálním filtrům neodpovídají žádné produkty.';

  @override
  String get viewPhoto => 'Zobrazit fotografii';

  @override
  String get zoomReset => 'Obnovit přiblížení';

  @override
  String get imageLoadFailed => 'Obrázek se nepodařilo načíst.';

  @override
  String get recommendedDrinkTitle => 'Doporučený nápoj';

  @override
  String get recommendedDishTitle => 'Doporučené jídlo';

  @override
  String get pairingReasonCitrusSavory =>
      'Svěží citrusová kyselost vyvažuje výrazné a smažené pokrmy.';

  @override
  String get pairingReasonCitrusSeafood =>
      'Svěží citrusové tóny podtrhují chuť ryb a mořských plodů.';

  @override
  String get pairingReasonWarmBreakfast =>
      'Hřejivé pražené tóny se přirozeně hodí ke snídaním a svačinám.';

  @override
  String get pairingReasonWarmDessert =>
      'Hřejivý a krémový charakter ladí s tradičními dezerty.';

  @override
  String get pairingReasonHerbalLight =>
      'Bylinné a zklidňující tóny doplňují lehká jídla a teplé polévky.';

  @override
  String get pairingReasonSmoothieSavory =>
      'Krémová ovocná sladkost příjemně kontrastuje se slanými sousty.';

  @override
  String get pairingReasonEarthyBalanced =>
      'Přináší přirozenou svěžest a jemný kontrast k vyváženým jídlům.';

  @override
  String get pairingReasonFestiveRoast =>
      'Kořeněné tóny skvěle doplňují tradiční dezerty a pečená masa.';

  @override
  String get pairingReasonGeneral =>
      'Osvěžující a vyvážená kombinace k tomuto jídlu.';

  @override
  String recipeMinutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get idealDish => 'Ideální jídlo';

  @override
  String get idealDishSubtitle => 'Nejlepší shoda s vaší spíží';

  @override
  String get randomDishTitle => 'Náhodné jídlo';

  @override
  String get randomDishSubtitle => 'Nechte se překvapit náhodným výběrem';

  @override
  String get toastMarkedBought => 'Položka označena jako koupená';

  @override
  String get toastShoppingDeleted => 'Položka smazána';

  @override
  String get toastPantryAdded => 'Položka přidána do spíže';

  @override
  String get toastPantryDeleted => 'Položka odebrána ze spíže';

  @override
  String get toastChangesSaved => 'Změny uloženy';

  @override
  String get toastShoppingAdded => 'Položka přidána na nákupní seznam';

  @override
  String get toastIngredientsAdded => 'Suroviny přidány na nákupní seznam';

  @override
  String get toastMarkedOutOfStock => 'Položka označena jako vyprodaná';

  @override
  String get toastRecipeDeleted => 'Recept smazán';

  @override
  String get toastActionFailed => 'Akci se nepodařilo dokončit';

  @override
  String get contextViewDetails => 'Zobrazit podrobnosti';

  @override
  String get contextEditInfo => 'Upravit informace';

  @override
  String get contextEditQuantity => 'Upravit množství';

  @override
  String get contextUpdateInfo => 'Aktualizovat informace';

  @override
  String get contextMarkOutOfStock => 'Označit jako vyprodané';

  @override
  String get contextMarkBought => 'Označit jako koupené';

  @override
  String get contextAddToShopping => 'Přidat na nákupní seznam';

  @override
  String get contextAddToPantry => 'Přidat do spíže';

  @override
  String get contextViewRecipe => 'Zobrazit celý recept';

  @override
  String get contextAddFavorite => 'Přidat k oblíbeným';

  @override
  String get contextRemoveFavorite => 'Odebrat z oblíbených';

  @override
  String get contextAddIngredientsToShopping => 'Přidat suroviny na seznam';

  @override
  String get contextShare => 'Sdílet';

  @override
  String get contextViewInfo => 'Zobrazit informace';

  @override
  String get variantsTitle => 'Varianty';

  @override
  String get shoppingSearchHint =>
      'Hledat podle názvu, kategorie, jednotky nebo poznámky';

  @override
  String get filterPending => 'Nevyřízené';

  @override
  String get filterBought => 'Koupené';

  @override
  String get filterToday => 'Dnes';

  @override
  String get filterLast7Days => 'Posledních 7 dní';

  @override
  String get filterOlder => 'Starší';

  @override
  String get noShoppingFilterResults =>
      'Hledání nebo filtrům neodpovídají žádné položky.';

  @override
  String get shoppingSingleItem => '1 položka na seznamu';

  @override
  String shoppingMultipleItems(int count) {
    return '$count položek na seznamu';
  }

  @override
  String get generalSettings => 'Obecná nastavení';

  @override
  String get legalAndSupport => 'Právní informace a podpora';

  @override
  String get appliancesTitle => 'Kuchyňské spotřebiče';

  @override
  String get appliancesDescription =>
      'Spravujte kuchyňské spotřebiče a získejte recepty na míru.';

  @override
  String get soundsTitle => 'Zvuky';

  @override
  String get creditsTitle => 'Poděkování';

  @override
  String get legalHubTitle => 'Právní centrum a poděkování';

  @override
  String get openSourceLicensesTitle => 'Open-source licence';

  @override
  String get usageGuideTitle => 'Návod k použití';

  @override
  String get contactSupportTitle => 'Kontakt a podpora';

  @override
  String get backupsTitle => 'Zálohy';

  @override
  String get innovatechTermsTitle => 'Podmínky Innovatech';

  @override
  String get innovatechPrivacyTitle => 'Soukromí Innovatech';

  @override
  String get deviceDataPrivacyNote =>
      'Vaše data zůstávají v zařízení. Databázi a přiložené fotografie můžete exportovat.';

  @override
  String get searchFoodHint => 'Hledat potravinu...';

  @override
  String get withPhotoFilter => 'S fotografií';

  @override
  String get missingFirstSort => 'Chybějící nejdříve';

  @override
  String get noResultsLabel => 'Žádné výsledky';

  @override
  String get selectOptionLabel => 'Vybrat možnost';

  @override
  String get searchOptionHint => 'Hledat možnost...';
}
