// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get appName => 'Alacena';

  @override
  String get home => 'Acasă';

  @override
  String get pantry => 'Cămară';

  @override
  String get shopping => 'Cumpărături';

  @override
  String get dishes => 'Mâncăruri';

  @override
  String get settings => 'Setări';

  @override
  String get addItem => 'Adaugă articol';

  @override
  String get emptyPantry => 'Cămara ta este goală.';

  @override
  String get randomDish => 'Mâncare aleatorie';

  @override
  String get available => 'Am';

  @override
  String get missing => 'Lipsește';

  @override
  String get addMissing => 'Adaugă ingredientele lipsă pe listă';

  @override
  String get theme => 'Temă';

  @override
  String get language => 'Limbă';

  @override
  String get system => 'Sistem';

  @override
  String get light => 'Luminos';

  @override
  String get dark => 'Întunecat';

  @override
  String get save => 'Salvează';

  @override
  String get cancel => 'Anulează';

  @override
  String get delete => 'Șterge';

  @override
  String get undo => 'Anulează';

  @override
  String get shareDiagnosticLog => 'Partajează jurnalul de erori';

  @override
  String get bought => 'Cumpărat';

  @override
  String get itemName => 'Nume';

  @override
  String get inputNameRequired => 'Introdu un nume.';

  @override
  String inputNameMin(int min) {
    return 'Numele trebuie să aibă cel puțin $min caractere.';
  }

  @override
  String inputNameMax(int max) {
    return 'Numele nu poate depăși $max caractere.';
  }

  @override
  String get inputNameNeedsLetter =>
      'Introdu un nume valid care conține cel puțin o literă.';

  @override
  String get inputQuantityRequired => 'Introdu o cantitate.';

  @override
  String get inputQuantityInvalid =>
      'Introdu un număr valid, de exemplu 2 sau 2,5.';

  @override
  String get inputQuantityPositive =>
      'Cantitatea trebuie să fie mai mare decât 0.';

  @override
  String inputQuantityMax(int max) {
    return 'Cantitatea nu poate depăși $max.';
  }

  @override
  String inputQuantityPrecision(int n) {
    return 'Această unitate permite cel mult $n zecimale.';
  }

  @override
  String get inputUnitRequired => 'Alege o unitate.';

  @override
  String inputUnitUnsupported(String unit) {
    return 'Unitatea $unit nu este compatibilă cu acest produs.';
  }

  @override
  String get inputDateTooFar => 'Data nu poate depăși 10 ani.';

  @override
  String get inputExpiredWarning => 'Acest produs este deja expirat.';

  @override
  String inputIntegerRange(int min, int max) {
    return 'Introdu un număr între $min și $max.';
  }

  @override
  String get inputPhotoUnsupported =>
      'Format neacceptat. Folosește JPG, PNG sau WebP.';

  @override
  String inputPhotoTooLarge(int max) {
    return 'Imaginea depășește dimensiunea maximă de $max MB.';
  }

  @override
  String get inputPhotoUnreadable =>
      'Imaginea nu a putut fi citită. Alege alta.';

  @override
  String get inputReviewFields => 'Verifică câmpurile evidențiate.';

  @override
  String get duplicateTitle => 'Există deja un produs cu aceeași prezentare.';

  @override
  String get duplicateSum => 'Adaugă la cel existent';

  @override
  String get duplicateSeparate => 'Creează separat';

  @override
  String get openSettings => 'Deschide setările';

  @override
  String get inputPhotoPermission =>
      'Permisiunea este dezactivată. Deschide setările pentru a permite accesul.';

  @override
  String get category => 'Categorie';

  @override
  String get quantity => 'Cantitate';

  @override
  String get location => 'Locație';

  @override
  String get faq => 'Întrebări frecvente';

  @override
  String get terms => 'Termeni și condiții';

  @override
  String get privacy => 'Politica de confidențialitate';

  @override
  String get aboutAlacena => 'Despre Alacena';

  @override
  String get aboutInnovatech => 'Despre Innovatech';

  @override
  String get noRecipes => 'Nu există preparate pentru acest moment al zilei.';

  @override
  String get freeOffline => 'Gratuită, fără reclame și funcționează offline.';

  @override
  String homeSummary(String count) {
    return 'Bucătăria ta, organizată așa cum îți place. $count articole acasă.';
  }

  @override
  String get pantryDescription => 'Consultă și organizează alimentele.';

  @override
  String get shoppingDescription =>
      'Notează ce îți trebuie și adaugă în cămară.';

  @override
  String get dishIdeasDescription => 'Idei dominicane cu ce ai acasă.';

  @override
  String get informationDescription => 'Informații, ajutor și condiții.';

  @override
  String get quickRegistration => 'Adăugare rapidă';

  @override
  String get unitOptional => 'Unitate';

  @override
  String get chooseGallery => 'Alege din galerie';

  @override
  String get takePhoto => 'Fă o fotografie';

  @override
  String get addPhoto => 'Adaugă fotografie';

  @override
  String get addPhotoOptional => 'Adaugă fotografie (opțional)';

  @override
  String get photoSelected => 'Fotografie selectată';

  @override
  String expirationDate(String date) {
    return 'Expiră la $date';
  }

  @override
  String get addExpirationOptional => 'Adaugă data expirării (opțional)';

  @override
  String get emptyShopping => 'Lista de cumpărături este goală.';

  @override
  String get assumedBasicsTitle => 'Ingrediente de bază presupuse';

  @override
  String get assumedBasicsDescription =>
      'Ingredientele activate sunt considerate disponibile în sugestii, chiar dacă nu sunt înregistrate în cămară.';

  @override
  String get dishTimeDescription =>
      'În funcție de ingrediente și de momentul zilei';

  @override
  String get onlyOneMissing => 'Lipsește un singur ingredient';

  @override
  String matchPercentage(int percent) {
    return '$percent% potrivire';
  }

  @override
  String get optionalIngredient => 'Opțional';

  @override
  String get expirationNotificationTitle => 'Alacena: verifică alimentele';

  @override
  String expirationNotificationBody(String name) {
    return '$name expiră astăzi.';
  }

  @override
  String get expirationChannelName => 'Alerte de expirare';

  @override
  String get expirationChannelDescription =>
      'Alerte locale privind datele de expirare.';

  @override
  String loadingFailed(String error) {
    String _temp0 = intl.Intl.selectLogic(error, {'other': ''});
    return '${_temp0}Informațiile nu au putut fi încărcate. Încearcă din nou.';
  }

  @override
  String get categoryGroceries => 'Alimente';

  @override
  String get categoryMeat => 'Carne';

  @override
  String get categoryDairy => 'Lactate';

  @override
  String get categoryGrains => 'Cereale';

  @override
  String get categorySpices => 'Condimente';

  @override
  String get categoryCondiments => 'Ingrediente';

  @override
  String get categoryBeverages => 'Băuturi';

  @override
  String get categoryCleaning => 'Curățenie';

  @override
  String get categoryOther => 'Altele';

  @override
  String get backupCopy =>
      'Restaurare copie\nDată: [%date%] - Schemă: [%schema%] - [%photoSummary%] Aceasta va înlocui datele curente din Alacena. Dacă validarea finală eșuează, baza de date anterioară va fi restaurată dacă este posibil.\nFotografii incluse: [%count%].\nAceastă copie veche nu conține fotografii.\nCopii de rezervă\nCopiile sunt create și stocate local. Copia automată este păstrată în spațiul privat al aplicației; exportă una pentru a o salva în afara dispozitivului. Android decide când rulează sarcinile automate.\nCopie automată\nUltima copie automată\nEroare: [%error%]\nNu a fost finalizată încă nicio copie automată.\nFrecvență\nZilnică\nSăptămânală\nCopii automate păstrate\nCreează și exportă copie\nRestaurează o copie\nCopiile includ baza de date și fotografiile salvate în aplicație. Copiile automate sunt păstrate conform limitei alese, împreună cu până la cinci exporturi manuale. Dezinstalarea poate șterge toate copiile locale.\nFișierul este invalid sau depășește 64 MB.\nNu s-a putut deschide selectorul de fișiere: [%error%]\nNu s-a putut citi fișierul: [%error%]\nCopia de rezervă este invalidă: [%error%]\nNu s-a putut restaura copia: [%error%]\nCopia a fost restaurată cu succes.\nNu s-a putut crea copia: [%error%]\nCopie creată. Păstreaz-o într-un loc sigur.\nNu s-a putut actualiza programarea automată: [%error%]\nRestaurează\nCopie de rezervă Alacena';

  @override
  String get soundCopy =>
      'Nu s-au putut încărca setările de sunet.\nEfecte sonore\nNu s-a putut salva: [%error%]\nVolum efecte';

  @override
  String get infoCopy =>
      'Dezvoltată de Innovatech\nSigla oficială Alacena\nInformații legale\nUtilizarea inteligenței artificiale\nCredite\nLicențe open source\nVezi licențele incluse\nConsultă licențele Flutter, Dart și ale dependențelor incluse în Alacena.\nArată licențele\nVersiunea 1.0.0 - Dezvoltată de Innovatech\nÎn caz de neconcordanță, prevalează versiunea în limba spaniolă.\nCitește versiunea completă pe web\nCredite și atribuiri';

  @override
  String get aboutAlacenaCopy =>
      'Ce este Alacena\nAlacena este o aplicație gratuită, fără reclame și offline pentru organizarea cămării, a cumpărăturilor și a preparatelor dominicane de pe dispozitivul tău.\nObiectiv\nSă ajute familiile să urmărească ce au în casă, să reducă risipa și să planifice ușor cumpărăturile și mesele.\nFuncționalități principale\nInventar cămară, listă de cumpărături, istoric, rețete/preparate, notificări locale, copii de rezervă locale și setări pentru limbă, aspect și sunete.\nBeneficii\nDatele tale rămân pe dispozitiv, funcționează fără internet și te ajută să decizi rapid ce să cumperi sau să gătești.\nVersiune\nVersiunea 1.0.0 - Dezvoltată de Innovatech';

  @override
  String get aboutInnovatechCopy =>
      'Cine suntem\nInnovatech dezvoltă aplicații, platforme și soluții digitale din Baní, Peravia, Republica Dominicană.\nMisiune\nCrearea de soluții digitale utile, accesibile și de încredere care simplifică sarcinile zilnice.\nViziune\nApropierea tehnologiei de cât mai mulți oameni prin produse simple, centrate pe nevoile lor.\nServicii\nDezvoltare software, aplicații mobile, platforme web și soluții digitale.\nContact\nE-mail: innovatech.1801@gmail.com | Site: https://innovatech1801.netlify.app/\nVersiuni și suport\nConsultă site-ul oficial pentru versiuni, suport și canale de contact. Licența comercială asociată este o identificare comercială informală și nu constituie licență guvernamentală sau înregistrare la registrul comerțului.';

  @override
  String get innovatechLinkLabels =>
      'Site oficial\nPolitica de confidențialitate\nTermeni\nMențiuni legale\nLicență comercială (identificare informală)';

  @override
  String get noteLabel => 'Notă';

  @override
  String get noteOptional => 'Opțional';

  @override
  String get noteSemanticLabel => 'Notă, opțional';

  @override
  String noteCounter(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String noteTooLong(int max) {
    return 'Nota nu poate depăși $max caractere.';
  }

  @override
  String get editItem => 'Editează articolul';

  @override
  String get shareShoppingList => 'Distribuie lista de cumpărături';

  @override
  String get quickAddWithNote => 'Adaugă cu notă';

  @override
  String get addNote => 'Adaugă notă';

  @override
  String get faqCopy =>
      'Cum adaug produse?\nDin Cămară atinge Adaugă și completează numele, categoria, cantitatea și unitatea.\nCum înregistrez cumpărăturile?\nDin Cumpărături bifează articolele cumpărate sau folosește istoricul pentru a vedea achizițiile.\nCum creez categorii?\nCând creezi sau editezi un produs, alege categoria disponibilă cea mai potrivită.\nCum mut produse?\nEditează produsul și actualizează locația/cantitatea, sau folosește Mișcări în Cămară.\nCum restaurez datele?\nMergi la Setări > Copii de rezervă și folosește Restaurare copie pentru a importa un fișier .alacena.';

  @override
  String get privacyCopy =>
      'Gestionarea inventarului\nAlacena salvează inventarul, cumpărăturile și notele local pentru a-ți gestiona cămara.\nInformații stocate\nAplicația poate salva pe dispozitiv nume de produse, cantități, categorii, fotografii, note și preferințe.\nCopii de rezervă\nPoți crea copii locale .alacena. Acestea părăsesc dispozitivul doar când alegi să le exporți.\nSincronizare\nNu există sincronizare automată sau transmitere de date către serverele Innovatech în această versiune.\nSite și suport Innovatech\nDacă contactezi Innovatech prin web/e-mail, se aplică politica de confidențialitate a acelui canal.';

  @override
  String get termsCopy =>
      'Utilizarea aplicației\nAlacena este oferită pentru uz personal/local pentru gestionarea inventarului, cumpărăturilor și rețetelor în mod legal și responsabil.\nStocare locală\nDatele sunt salvate local pe dispozitiv. Ești responsabil de protejarea dispozitivului și a copiilor exportate.\nSincronizare\nVersiunea actuală nu sincronizează date în cloud și nu transmite automat inventarul.\nResponsabilitatea datelor\nVerifică expirările, alergiile, starea alimentelor și siguranța înainte de consum sau preparare.\nProprietate intelectuală și modificări\nMarca, designul și software-ul Alacena aparțin Innovatech sau licențiatorilor săi. Innovatech poate actualiza aplicația și acești termeni.';

  @override
  String get aiDisclosureCopy =>
      'Alacena nu rulează modele de inteligență artificială și nu trimite datele de inventar către servicii AI. Sugestiile de preparate sunt calculate local comparând ingredientele disponibile cu momentul zilei.\nÎn timpul dezvoltării au fost folosite instrumente AI pentru programare și redactare. Innovatech rămâne responsabilă pentru revizuirea software-ului și a conținutului publicat. Rețetele au scop informativ; verifică ingredientele, alergiile, expirările și siguranța preparării.';

  @override
  String externalLinkFailed(String url) {
    return 'Nu s-a putut deschide linkul: $url';
  }

  @override
  String get notifications => 'Notificări';

  @override
  String get noPendingNotifications =>
      'Nu există alerte de expirare în așteptare.';

  @override
  String expiredDate(String date) {
    return 'Expirat la $date';
  }

  @override
  String get backupFrequency => 'Frecvența automată de copie';

  @override
  String get backupNever => 'Niciodată';

  @override
  String get backupDaily => 'Zilnic';

  @override
  String get backupWeekly => 'Săptămânal';

  @override
  String get backupMonthly => 'Lunar';

  @override
  String get backupEveryThreeMonths => 'La fiecare 3 luni';

  @override
  String backupEveryNDays(int days) {
    return 'La fiecare $days zile';
  }

  @override
  String get backupCustomDays => 'Zile între copieri';

  @override
  String get backupLast => 'Ultima copie';

  @override
  String get backupNext => 'Următoarea copie';

  @override
  String get retry => 'Reîncearcă';

  @override
  String get dishDescriptionTitle => 'Descriere';

  @override
  String get dishIngredientsTitle => 'Ingrediente';

  @override
  String get dishRecipeTitle => 'Rețetă';

  @override
  String get locrioVariantsTitle => 'Variante de Locrio';

  @override
  String get baseRecipeTitle => 'Rețetă de bază';

  @override
  String get relatedRecipesTitle => 'Rețete similare';

  @override
  String get variantLabel => 'Variantă';

  @override
  String get backupCustomRange => 'Introduceți un număr de la 1 la 365.';

  @override
  String get backupRetentionWarning =>
      'Când limita este atinsă, cea mai veche copie automată va fi ștearsă automat.';

  @override
  String backupRetentionDeleteConfirm(int count) {
    return 'Există $count copii automate valide peste noua limită. Ștergi cele mai vechi $count? Exporturile manuale și copiile de siguranță înainte de restaurare nu vor fi afectate.';
  }

  @override
  String backupRetentionEvent(String date, int count) {
    return 'Copia din $date a fost ștearsă din cauza limitei de $count.';
  }

  @override
  String get shareRecipe => 'Distribuie rețeta';

  @override
  String get purchaseHistory => 'Istoricul cumpărăturilor';

  @override
  String get purchaseHistoryEmpty => 'Nu există încă achiziții în istoric.';

  @override
  String get purchaseReversalPrompt =>
      'Anulezi această achiziție și readaugi produsul în listă?';

  @override
  String get purchaseReversalConflict =>
      'Achiziția nu poate fi anulată deoarece stocul s-a modificat ulterior. Datele nu au fost modificate.';

  @override
  String get purchaseReversalSuccess =>
      'Achiziție anulată; produsul a revenit în listă.';

  @override
  String get deletePurchasePrompt =>
      'Ștergi această înregistrare de achiziție?';

  @override
  String get newRecipe => 'Rețetă nouă';

  @override
  String get recipeNameSemantic => 'Numele rețetei, obligatoriu';

  @override
  String get recipeDescriptionLimit => 'Maximum 500 de caractere';

  @override
  String get recipeMealTypes => 'Momentul mesei';

  @override
  String get recipeServings => 'Porții';

  @override
  String get recipePrepTime => 'Preparare (min)';

  @override
  String get recipeCookTime => 'Gătire (min)';

  @override
  String get recipeDifficulty => 'Dificultate';

  @override
  String get recipeEasy => 'Ușoară';

  @override
  String get recipeMedium => 'Medie';

  @override
  String get recipeHard => 'Dificilă';

  @override
  String get favoriteRecipe => 'Favorită';

  @override
  String get recipeFindIngredient => 'Caută ingredient';

  @override
  String get recipeIngredientQuantity => 'Cantitate';

  @override
  String get recipeAtTaste => 'După gust';

  @override
  String get recipeStepLimit =>
      'Fiecare pas trebuie să conțină 1–500 de caractere.';

  @override
  String get recipeNoteLimit => 'Maximum 1000 de caractere';

  @override
  String get recipeBreakfast => 'Mic dejun';

  @override
  String get recipeLunch => 'Prânz';

  @override
  String get recipeDinner => 'Cină';

  @override
  String get recipeAnytime => 'Oricând';

  @override
  String get recipeDraftQuestion =>
      'A fost găsită o ciornă salvată. Continui editarea?';

  @override
  String get recipeContinueDraft => 'Continuă editarea';

  @override
  String get recipeDiscardDraft => 'Șterge ciorna';

  @override
  String get recipeDiscardChanges => 'Renunți la modificări?';

  @override
  String recipeSimilarPrompt(String name) {
    return 'Ai vrut să spui «$name»?';
  }

  @override
  String get recipeNameDuplicatePrompt =>
      'Ai deja o rețetă cu acest nume. Salvezi oricum?';

  @override
  String get recipeSaveFailed => 'Nu s-a putut salva rețeta. Încearcă din nou.';

  @override
  String get recipeLoadFailed => 'Nu s-a putut încărca rețeta.';

  @override
  String get recipeIngredientLimit => 'Maximum 60 de ingrediente.';

  @override
  String get moveUp => 'Mută mai sus';

  @override
  String get moveDown => 'Mută mai jos';

  @override
  String get recipeAliases => 'Denumiri alternative, separate prin virgulă';

  @override
  String get recipeSaved => 'Rețetă salvată.';

  @override
  String get recipeDraftTitle => 'Ciornă rețetă';

  @override
  String get recipeCreateIngredient => 'Creează ingredient';

  @override
  String get recipeDefaultUnit => 'Unitate implicită';

  @override
  String get recipeNameDuplicate => 'Numele rețetei există deja';

  @override
  String get recipeAddIngredient => 'Adaugă ingredient';

  @override
  String get recipeAddStep => 'Adaugă pas';

  @override
  String get recipeUnsavedQuestion =>
      'Modificările tale vor fi salvate ca ciornă locală.';

  @override
  String get recipeEdit => 'Editează rețeta';

  @override
  String get favoritesOnly => 'Doar favorite';

  @override
  String get noFavoriteDishes => 'Nu ai încă preparate favorite.';

  @override
  String get allFilter => 'Toate';

  @override
  String get breakfastFilter => 'Mic dejun';

  @override
  String get lunchFilter => 'Prânz';

  @override
  String get snackFilter => 'Gustare';

  @override
  String get dinnerFilter => 'Cină';

  @override
  String get drinksFilter => 'Băuturi';

  @override
  String get dessertsFilter => 'Deserturi';

  @override
  String get snacksFilter => 'Gustări';

  @override
  String get close => 'Închide';

  @override
  String get edit => 'Editează';

  @override
  String get expirationLabel => 'Expirare';

  @override
  String get pantrySingleProduct => '1 produs înregistrat';

  @override
  String pantryMultipleProducts(int count) {
    return '$count produse înregistrate';
  }

  @override
  String pantryFilteredCount(int shown, int total) {
    return 'Se afișează $shown din $total';
  }

  @override
  String get pantrySearchHint => 'Caută după nume, categorie, locație sau notă';

  @override
  String get clearSearch => 'Șterge căutarea';

  @override
  String get filtersLabel => 'Filtre';

  @override
  String get clearFilters => 'Șterge filtrele';

  @override
  String get filterExpired => 'Expirate';

  @override
  String get filterExpiringSoon => 'Expiră curând';

  @override
  String get filterNoExpiration => 'Fără expirare';

  @override
  String get quantityAvailable => 'Disponibil (> 1)';

  @override
  String get quantityLow => 'Stoc redus (≤ 1)';

  @override
  String get quantityOut => 'Epuizat';

  @override
  String get noFilterResults =>
      'Niciun produs nu corespunde căutării sau filtrelor.';

  @override
  String get viewPhoto => 'Vezi fotografia';

  @override
  String get zoomReset => 'Resetează zoom';

  @override
  String get imageLoadFailed => 'Nu s-a putut încărca imaginea.';

  @override
  String get recommendedDrinkTitle => 'Băutură recomandată';

  @override
  String get recommendedDishTitle => 'Preparat recomandat';

  @override
  String get pairingReasonCitrusSavory =>
      'Aciditatea citrică și prospețimea echilibrează preparatele bogate și prăjite.';

  @override
  String get pairingReasonCitrusSeafood =>
      'Notele citrice pun în valoare prospețimea peștelui și a fructelor de mare.';

  @override
  String get pairingReasonWarmBreakfast =>
      'Notele calde și prăjite se potrivesc natural cu micul dejun și gustările.';

  @override
  String get pairingReasonWarmDessert =>
      'Textura sa caldă și cremoasă se armonizează cu deserturile tradiționale.';

  @override
  String get pairingReasonHerbalLight =>
      'Notele din plante și digestive completează mâncărurile ușoare și supele.';

  @override
  String get pairingReasonSmoothieSavory =>
      'Textura cremoasă și dulceața fructată contrastează plăcut cu gustările sărate.';

  @override
  String get pairingReasonEarthyBalanced =>
      'Oferă prospețime naturală și un contrast blând pentru mese echilibrate.';

  @override
  String get pairingReasonFestiveRoast =>
      'Notele condimentate evidențiază deserturile tradiționale și fripturile.';

  @override
  String get pairingReasonGeneral =>
      'O asociere răcoritoare și echilibrată pentru acest preparat.';

  @override
  String recipeMinutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get idealDish => 'Preparatul ideal';

  @override
  String get idealDishSubtitle => 'Cea mai bună potrivire cu cămara ta';

  @override
  String get randomDishTitle => 'Preparat aleatoriu';

  @override
  String get randomDishSubtitle => 'Lasă-te surprins de o alegere aleatorie';

  @override
  String get toastMarkedBought => 'Articol marcat ca cumpărat';

  @override
  String get toastShoppingDeleted => 'Articol șters';

  @override
  String get toastPantryAdded => 'Articol adăugat în cămară';

  @override
  String get toastPantryDeleted => 'Articol eliminat din cămară';

  @override
  String get toastChangesSaved => 'Modificări salvate';

  @override
  String get toastShoppingAdded => 'Articol adăugat pe lista de cumpărături';

  @override
  String get toastIngredientsAdded =>
      'Ingrediente adăugate în lista de cumpărături';

  @override
  String get toastMarkedOutOfStock => 'Articol marcat ca epuizat';

  @override
  String get toastRecipeDeleted => 'Rețetă ștearsă';

  @override
  String get toastActionFailed => 'Nu s-a putut finaliza acțiunea';

  @override
  String get contextViewDetails => 'Vezi detalii';

  @override
  String get contextEditInfo => 'Editează informațiile';

  @override
  String get contextEditQuantity => 'Editează cantitatea';

  @override
  String get contextUpdateInfo => 'Actualizează informațiile';

  @override
  String get contextMarkOutOfStock => 'Marchează ca epuizat';

  @override
  String get contextMarkBought => 'Marchează ca cumpărat';

  @override
  String get contextAddToShopping => 'Adaugă pe lista de cumpărături';

  @override
  String get contextAddToPantry => 'Adaugă în cămară';

  @override
  String get contextViewRecipe => 'Vezi rețeta completă';

  @override
  String get contextAddFavorite => 'Adaugă la favorite';

  @override
  String get contextRemoveFavorite => 'Elimină de la favorite';

  @override
  String get contextAddIngredientsToShopping => 'Adaugă ingredientele în listă';

  @override
  String get contextShare => 'Distribuie';

  @override
  String get contextViewInfo => 'Vezi informații';

  @override
  String get variantsTitle => 'Variante';

  @override
  String get shoppingSearchHint =>
      'Caută după nume, categorie, unitate sau notă';

  @override
  String get filterPending => 'În așteptare';

  @override
  String get filterBought => 'Cumpărate';

  @override
  String get filterToday => 'Astăzi';

  @override
  String get filterLast7Days => 'Ultimele 7 zile';

  @override
  String get filterOlder => 'Mai vechi';

  @override
  String get noShoppingFilterResults =>
      'Niciun articol nu corespunde căutării sau filtrelor active.';

  @override
  String get shoppingSingleItem => '1 articol pe listă';

  @override
  String shoppingMultipleItems(int count) {
    return '$count articole pe listă';
  }

  @override
  String get generalSettings => 'Setări generale';

  @override
  String get legalAndSupport => 'Informații legale și suport';

  @override
  String get appliancesTitle => 'Electrocasnice';

  @override
  String get appliancesDescription =>
      'Gestionează aparatele de bucătărie pentru recomandări personalizate.';

  @override
  String get soundsTitle => 'Sunete';

  @override
  String get creditsTitle => 'Credite';

  @override
  String get legalHubTitle => 'Centru legal și credite';

  @override
  String get openSourceLicensesTitle => 'Licențe open source';

  @override
  String get usageGuideTitle => 'Ghid de utilizare';

  @override
  String get contactSupportTitle => 'Contact și suport';

  @override
  String get backupsTitle => 'Copii de rezervă';

  @override
  String get innovatechTermsTitle => 'Termeni Innovatech';

  @override
  String get innovatechPrivacyTitle => 'Confidențialitate Innovatech';

  @override
  String get deviceDataPrivacyNote =>
      'Datele tale rămân pe dispozitiv. Poți exporta baza de date și fotografiile asociate.';

  @override
  String get searchFoodHint => 'Caută aliment...';

  @override
  String get withPhotoFilter => 'Cu foto';

  @override
  String get missingFirstSort => 'Lipsă mai întâi';

  @override
  String get noResultsLabel => 'Fără rezultate';

  @override
  String get selectOptionLabel => 'Selectează opțiunea';

  @override
  String get searchOptionHint => 'Caută opțiune...';
}
