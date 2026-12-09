// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appName => 'Alacena';

  @override
  String get home => 'Home';

  @override
  String get pantry => 'Dispensa';

  @override
  String get shopping => 'Spesa';

  @override
  String get dishes => 'Piatti';

  @override
  String get settings => 'Impostazioni';

  @override
  String get addItem => 'Aggiungi elemento';

  @override
  String get emptyPantry => 'La tua dispensa è vuota.';

  @override
  String get randomDish => 'Piatto casuale';

  @override
  String get available => 'Disponibile';

  @override
  String get missing => 'Manca';

  @override
  String get addMissing => 'Aggiungi gli ingredienti mancanti alla lista';

  @override
  String get theme => 'Tema';

  @override
  String get language => 'Lingua';

  @override
  String get system => 'Sistema';

  @override
  String get light => 'Chiaro';

  @override
  String get dark => 'Scuro';

  @override
  String get save => 'Salva';

  @override
  String get cancel => 'Annulla';

  @override
  String get delete => 'Elimina';

  @override
  String get undo => 'Annulla';

  @override
  String get shareDiagnosticLog => 'Condividi registro errori';

  @override
  String get bought => 'Acquistato';

  @override
  String get itemName => 'Nome';

  @override
  String get inputNameRequired => 'Inserisci un nome.';

  @override
  String inputNameMin(int min) {
    return 'Il nome deve contenere almeno $min caratteri.';
  }

  @override
  String inputNameMax(int max) {
    return 'Il nome non può superare $max caratteri.';
  }

  @override
  String get inputNameNeedsLetter =>
      'Inserisci un nome valido con almeno una lettera.';

  @override
  String get inputQuantityRequired => 'Inserisci una quantità.';

  @override
  String get inputQuantityInvalid =>
      'Inserisci un numero valido, ad esempio 2 o 2,5.';

  @override
  String get inputQuantityPositive => 'La quantità deve essere maggiore di 0.';

  @override
  String inputQuantityMax(int max) {
    return 'La quantità non può superare $max.';
  }

  @override
  String inputQuantityPrecision(int n) {
    return 'Questa unità consente al massimo $n decimali.';
  }

  @override
  String get inputUnitRequired => 'Scegli un’unità.';

  @override
  String inputUnitUnsupported(String unit) {
    return 'L’unità $unit non è compatibile con questo prodotto.';
  }

  @override
  String get inputDateTooFar => 'La data non può superare i 10 anni.';

  @override
  String get inputExpiredWarning => 'Questo prodotto è già scaduto.';

  @override
  String inputIntegerRange(int min, int max) {
    return 'Inserisci un numero tra $min e $max.';
  }

  @override
  String get inputPhotoUnsupported =>
      'Formato non supportato. Usa JPG, PNG o WebP.';

  @override
  String inputPhotoTooLarge(int max) {
    return 'L’immagine supera la dimensione massima di $max MB.';
  }

  @override
  String get inputPhotoUnreadable =>
      'Impossibile leggere l’immagine. Scegline un’altra.';

  @override
  String get inputReviewFields => 'Controlla i campi evidenziati.';

  @override
  String get duplicateTitle =>
      'Esiste già un prodotto con la stessa presentazione.';

  @override
  String get duplicateSum => 'Aggiungi a quello esistente';

  @override
  String get duplicateSeparate => 'Crea separatamente';

  @override
  String get openSettings => 'Apri le impostazioni';

  @override
  String get inputPhotoPermission =>
      'Il permesso è disattivato. Apri le impostazioni per consentire l’accesso.';

  @override
  String get category => 'Categoria';

  @override
  String get quantity => 'Quantità';

  @override
  String get location => 'Posizione';

  @override
  String get faq => 'Domande frequenti';

  @override
  String get terms => 'Termini e condizioni';

  @override
  String get privacy => 'Informativa sulla privacy';

  @override
  String get aboutAlacena => 'Informazioni su Alacena';

  @override
  String get aboutInnovatech => 'Informazioni su Innovatech';

  @override
  String get noRecipes => 'Nessun piatto per questo momento della giornata.';

  @override
  String get freeOffline => 'Gratis, senza pubblicità e funziona offline.';

  @override
  String homeSummary(String count) {
    return 'La tua cucina, organizzata a modo tuo. $count articoli in casa.';
  }

  @override
  String get pantryDescription => 'Consulta e organizza i tuoi alimenti.';

  @override
  String get shoppingDescription =>
      'Annota ciò che ti serve e aggiungilo alla dispensa.';

  @override
  String get dishIdeasDescription => 'Idee dominicane con ciò che hai in casa.';

  @override
  String get informationDescription => 'Informazioni, assistenza e condizioni.';

  @override
  String get quickRegistration => 'Inserimento rapido';

  @override
  String get unitOptional => 'Unità';

  @override
  String get chooseGallery => 'Scegli dalla galleria';

  @override
  String get takePhoto => 'Scatta una foto';

  @override
  String get addPhoto => 'Aggiungi foto';

  @override
  String get addPhotoOptional => 'Aggiungi foto (facoltativa)';

  @override
  String get photoSelected => 'Foto selezionata';

  @override
  String expirationDate(String date) {
    return 'Scade il $date';
  }

  @override
  String get addExpirationOptional => 'Aggiungi scadenza (facoltativa)';

  @override
  String get emptyShopping => 'La lista della spesa è vuota.';

  @override
  String get assumedBasicsTitle => 'Ingredienti di base presunti';

  @override
  String get assumedBasicsDescription =>
      'Gli ingredienti attivati sono considerati disponibili nei suggerimenti anche se non sono registrati in dispensa.';

  @override
  String get dishTimeDescription =>
      'In base agli ingredienti e all\'ora del giorno';

  @override
  String get onlyOneMissing => 'Manca un solo ingrediente';

  @override
  String matchPercentage(int percent) {
    return '$percent% compatibile';
  }

  @override
  String get optionalIngredient => 'Facoltativo';

  @override
  String get expirationNotificationTitle =>
      'Alacena: controlla i tuoi alimenti';

  @override
  String expirationNotificationBody(String name) {
    return '$name scade oggi.';
  }

  @override
  String get expirationChannelName => 'Promemoria scadenze';

  @override
  String get expirationChannelDescription =>
      'Promemoria locali sulle date di scadenza.';

  @override
  String loadingFailed(String error) {
    String _temp0 = intl.Intl.selectLogic(error, {'other': ''});
    return '${_temp0}Impossibile caricare queste informazioni. Riprova.';
  }

  @override
  String get categoryGroceries => 'Alimenti';

  @override
  String get categoryMeat => 'Carni';

  @override
  String get categoryDairy => 'Latticini';

  @override
  String get categoryGrains => 'Cereali';

  @override
  String get categorySpices => 'Spezie';

  @override
  String get categoryCondiments => 'Condimenti';

  @override
  String get categoryBeverages => 'Bevande';

  @override
  String get categoryCleaning => 'Pulizia';

  @override
  String get categoryOther => 'Altro';

  @override
  String get backupCopy =>
      'Ripristina backup\nData: [%date%] - Schema: [%schema%] - [%photoSummary%] Questo sostituirà i dati attuali di Alacena. Se la verifica finale fallisce, il database precedente verrà ripristinato se possibile.\nFoto incluse: [%count%].\nQuesto vecchio backup non contiene foto.\nBackup\nI backup vengono creati e salvati localmente. Il backup automatico resta nell\'archivio privato dell\'app; esportalo per conservarlo fuori dal dispositivo. Android gestisce l\'esecuzione delle attività automatiche.\nBackup automatico\nUltimo backup automatico\nErrore: [%error%]\nNessun backup automatico ancora completato.\nFrequenza\nGiornaliera\nSettimanale\nBackup automatici da conservare\nCrea ed esporta backup\nRipristina un backup\nI backup includono il database e le foto salvate nell\'app. I backup automatici sono conservati fino al limite scelto, insieme a fino a cinque esportazioni manuali. Disinstallare l\'app può eliminare tutti i backup locali.\nIl file non è valido o supera 64 MB.\nImpossibile aprire il selettore file: [%error%]\nImpossibile leggere il file: [%error%]\nIl backup non è valido: [%error%]\nImpossibile ripristinare il backup: [%error%]\nBackup ripristinato con successo.\nImpossibile creare il backup: [%error%]\nBackup creato. Conservalo in un luogo sicuro.\nImpossibile aggiornare la pianificazione automatica: [%error%]\nRipristina\nBackup di Alacena';

  @override
  String get soundCopy =>
      'Impossibile caricare le impostazioni audio.\nEffetti sonori\nImpossibile salvare: [%error%]\nVolume effetti';

  @override
  String get infoCopy =>
      'Sviluppata da Innovatech\nLogo ufficiale di Alacena\nInformazioni legali\nUso dell\'intelligenza artificiale\nCrediti\nLicenze open source\nVedi licenze incluse\nConsulta le licenze di Flutter, Dart e delle dipendenze incluse in Alacena.\nMostra licenze\nVersione 1.0.0 - Sviluppata da Innovatech\nIn caso di discrepanza prevale la versione spagnola.\nLeggi la versione completa sul web\nCrediti e attribuzioni';

  @override
  String get aboutAlacenaCopy =>
      'Cos\'è Alacena\nAlacena è un\'app gratuita, senza pubblicità e offline per organizzare dispensa, spesa e piatti dominicani direttamente sul tuo dispositivo.\nObiettivo\nAiutare le famiglie a tenere sotto controllo le scorte, ridurre gli sprechi e pianificare facilmente spesa e pasti.\nFunzionalità principali\nInventario dispensa, lista della spesa, cronologia, ricette/piatti, notifiche locali, backup locali e impostazioni di lingua, aspetto e suoni.\nVantaggi\nI tuoi dati restano sul dispositivo, funziona senza internet e ti aiuta a decidere rapidamente cosa comprare o cucinare.\nVersione\nVersione 1.0.0 - Sviluppata da Innovatech';

  @override
  String get aboutInnovatechCopy =>
      'Chi siamo\nInnovatech sviluppa app, piattaforme e soluzioni digitali da Baní, Peravia, Repubblica Dominicana.\nMissione\nCreare soluzioni digitali utili, accessibili e affidabili per semplificare le attività quotidiane.\nVisione\nAvvicinare la tecnologia a più persone attraverso prodotti semplici e centrati sui loro bisogni.\nServizi\nSviluppo software, app mobili, piattaforme web e soluzioni digitali.\nContatti\nE-mail: innovatech.1801@gmail.com | Sito web: https://innovatech1801.netlify.app/\nVersioni e supporto\nVisita il sito ufficiale per versioni, supporto e canali di contatto. La licenza commerciale collegata è un\'identificazione commerciale informale e non costituisce licenza governativa o registro delle imprese.';

  @override
  String get innovatechLinkLabels =>
      'Sito ufficiale\nInformativa sulla privacy\nTermini\nNote legali\nLicenza commerciale (identificazione informale)';

  @override
  String get noteLabel => 'Nota';

  @override
  String get noteOptional => 'Facoltativo';

  @override
  String get noteSemanticLabel => 'Nota, facoltativo';

  @override
  String noteCounter(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String noteTooLong(int max) {
    return 'La nota non può superare $max caratteri.';
  }

  @override
  String get editItem => 'Modifica articolo';

  @override
  String get shareShoppingList => 'Condividi lista della spesa';

  @override
  String get quickAddWithNote => 'Aggiungi con nota';

  @override
  String get addNote => 'Aggiungi nota';

  @override
  String get faqCopy =>
      'Come aggiungo prodotti?\nDa Dispensa tocca Aggiungi e inserisci nome, categoria, quantità e unità.\nCome registro gli acquisti?\nDa Spesa contrassegna gli articoli acquistati o usa la cronologia per rivedere gli acquisti.\nCome creo categorie?\nQuando crei o modifichi un prodotto, scegli la categoria disponibile più adatta.\nCome sposto prodotti?\nModifica il prodotto aggiornando posizione o quantità, oppure usa Movimenti in Dispensa.\nCome ripristino i dati?\nVai in Impostazioni > Backup e usa Ripristina backup per importare un file .alacena.';

  @override
  String get privacyCopy =>
      'Gestione inventario\nAlacena memorizza localmente inventario, spesa e note per permetterti di gestire la dispensa.\nDati archiviati\nL\'app può salvare sul dispositivo nomi di prodotti, quantità, categorie, foto, note e preferenze.\nBackup\nPuoi creare backup locali .alacena. Lasciano il dispositivo solo quando scegli di esportarli.\nSincronizzazione\nIn questa versione non c\'è sincronizzazione automatica né invio di dati ai server di Innovatech.\nSito web e supporto Innovatech\nSe contatti Innovatech via web/e-mail, si applica l\'informativa sulla privacy di quel canale.';

  @override
  String get termsCopy =>
      'Utilizzo dell\'app\nAlacena è fornita per uso personale/locale per gestire inventario, spesa e ricette in modo legale e responsabile.\nArchiviazione locale\nI dati sono salvati localmente sul dispositivo. Sei responsabile della protezione del dispositivo e dei backup esportati.\nSincronizzazione\nLa versione attuale non sincronizza dati nel cloud né trasmette il tuo inventario.\nResponsabilità sui dati\nVerifica sempre scadenze, allergie, stato degli alimenti e sicurezza prima di preparare o consumare.\nProprietà intellettuale e modifiche\nMarchio, design e software di Alacena appartengono a Innovatech o ai suoi licenziatari. Innovatech può aggiornare l\'app e questi termini.';

  @override
  String get aiDisclosureCopy =>
      'Alacena non esegue modelli di intelligenza artificiale né invia dati dell\'inventario a servizi di IA. I suggerimenti dei piatti vengono calcolati localmente confrontando ingredienti disponibili e orario della giornata.\nDurante lo sviluppo sono stati usati strumenti di IA come supporto alla programmazione e alla stesura. Innovatech rimane responsabile della revisione del software e dei contenuti pubblicati. Le ricette sono informative; verifica ingredienti, allergie, scadenze e sicurezza alimentare.';

  @override
  String externalLinkFailed(String url) {
    return 'Impossibile aprire il link: $url';
  }

  @override
  String get notifications => 'Notifiche';

  @override
  String get noPendingNotifications => 'Nessun avviso di scadenza in sospeso.';

  @override
  String expiredDate(String date) {
    return 'Scaduto il $date';
  }

  @override
  String get backupFrequency => 'Frequenza dei backup automatici';

  @override
  String get backupNever => 'Mai';

  @override
  String get backupDaily => 'Giornalmente';

  @override
  String get backupWeekly => 'Settimanalmente';

  @override
  String get backupMonthly => 'Mensilmente';

  @override
  String get backupEveryThreeMonths => 'Ogni 3 mesi';

  @override
  String backupEveryNDays(int days) {
    return 'Ogni $days giorni';
  }

  @override
  String get backupCustomDays => 'Giorni tra i backup';

  @override
  String get backupLast => 'Ultimo backup';

  @override
  String get backupNext => 'Prossimo backup';

  @override
  String get retry => 'Riprova';

  @override
  String get dishDescriptionTitle => 'Descrizione';

  @override
  String get dishIngredientsTitle => 'Ingredienti';

  @override
  String get dishRecipeTitle => 'Ricetta';

  @override
  String get locrioVariantsTitle => 'Varianti di Locrio';

  @override
  String get baseRecipeTitle => 'Ricetta base';

  @override
  String get relatedRecipesTitle => 'Ricette correlate';

  @override
  String get variantLabel => 'Variante';

  @override
  String get backupCustomRange => 'Inserisci un numero da 1 a 365.';

  @override
  String get backupRetentionWarning =>
      'Raggiunto il limite, il backup automatico più vecchio verrà eliminato automaticamente.';

  @override
  String backupRetentionDeleteConfirm(int count) {
    return 'Sono presenti $count backup automatici validi oltre il nuovo limite. Eliminare i $count più vecchi? Esportazioni manuali e backup pre-ripristino resteranno intatti.';
  }

  @override
  String backupRetentionEvent(String date, int count) {
    return 'Il backup del $date è stato eliminato per il limite di $count.';
  }

  @override
  String get shareRecipe => 'Condividi ricetta';

  @override
  String get purchaseHistory => 'Cronologia acquisti';

  @override
  String get purchaseHistoryEmpty =>
      'Non ci sono ancora acquisti nella cronologia.';

  @override
  String get purchaseReversalPrompt =>
      'Annullare questo acquisto e riportare l’articolo nella lista?';

  @override
  String get purchaseReversalConflict =>
      'Impossibile annullare: la dispensa è cambiata dopo l’acquisto. Nessun dato è stato modificato.';

  @override
  String get purchaseReversalSuccess =>
      'Acquisto annullato; l’articolo è tornato nella lista.';

  @override
  String get deletePurchasePrompt =>
      'Eliminare questo acquisto dalla cronologia?';

  @override
  String get newRecipe => 'Nuova ricetta';

  @override
  String get recipeNameSemantic => 'Nome ricetta, obbligatorio';

  @override
  String get recipeDescriptionLimit => 'Massimo 500 caratteri';

  @override
  String get recipeMealTypes => 'Momento del pasto';

  @override
  String get recipeServings => 'Porzioni';

  @override
  String get recipePrepTime => 'Preparazione (min)';

  @override
  String get recipeCookTime => 'Cottura (min)';

  @override
  String get recipeDifficulty => 'Difficoltà';

  @override
  String get recipeEasy => 'Facile';

  @override
  String get recipeMedium => 'Media';

  @override
  String get recipeHard => 'Difficile';

  @override
  String get favoriteRecipe => 'Preferita';

  @override
  String get recipeFindIngredient => 'Cerca ingrediente';

  @override
  String get recipeIngredientQuantity => 'Quantità';

  @override
  String get recipeAtTaste => 'Quanto basta';

  @override
  String get recipeStepLimit =>
      'Ogni passaggio deve contenere tra 1 e 500 caratteri.';

  @override
  String get recipeNoteLimit => 'Massimo 1000 caratteri';

  @override
  String get recipeBreakfast => 'Colazione';

  @override
  String get recipeLunch => 'Pranzo';

  @override
  String get recipeDinner => 'Cena';

  @override
  String get recipeAnytime => 'Qualsiasi momento';

  @override
  String get recipeDraftQuestion =>
      'Trovata una bozza salvata. Continuare a modificarla?';

  @override
  String get recipeContinueDraft => 'Continua a modificare';

  @override
  String get recipeDiscardDraft => 'Scarta bozza';

  @override
  String get recipeDiscardChanges => 'Scartare le modifiche?';

  @override
  String recipeSimilarPrompt(String name) {
    return 'Intendevi «$name»?';
  }

  @override
  String get recipeNameDuplicatePrompt =>
      'Hai già una ricetta con questo nome. Salvare comunque?';

  @override
  String get recipeSaveFailed => 'Impossibile salvare la ricetta. Riprova.';

  @override
  String get recipeLoadFailed => 'Impossibile caricare la ricetta.';

  @override
  String get recipeIngredientLimit => 'Massimo 60 ingredienti.';

  @override
  String get moveUp => 'Sposta su';

  @override
  String get moveDown => 'Sposta giù';

  @override
  String get recipeAliases => 'Sinonimi, separati da virgole';

  @override
  String get recipeSaved => 'Ricetta salvata.';

  @override
  String get recipeDraftTitle => 'Bozza ricetta';

  @override
  String get recipeCreateIngredient => 'Crea ingrediente';

  @override
  String get recipeDefaultUnit => 'Unità predefinita';

  @override
  String get recipeNameDuplicate => 'Il nome della ricetta esiste già';

  @override
  String get recipeAddIngredient => 'Aggiungi ingrediente';

  @override
  String get recipeAddStep => 'Aggiungi passaggio';

  @override
  String get recipeUnsavedQuestion =>
      'Le modifiche verranno salvate come bozza locale.';

  @override
  String get recipeEdit => 'Modifica ricetta';

  @override
  String get favoritesOnly => 'Solo preferiti';

  @override
  String get noFavoriteDishes => 'Non hai ancora piatti preferiti.';

  @override
  String get allFilter => 'Tutti';

  @override
  String get breakfastFilter => 'Colazione';

  @override
  String get lunchFilter => 'Pranzo';

  @override
  String get snackFilter => 'Merenda';

  @override
  String get dinnerFilter => 'Cena';

  @override
  String get drinksFilter => 'Bevande';

  @override
  String get dessertsFilter => 'Dolci';

  @override
  String get snacksFilter => 'Spuntini';

  @override
  String get close => 'Chiudi';

  @override
  String get edit => 'Modifica';

  @override
  String get expirationLabel => 'Scadenza';

  @override
  String get pantrySingleProduct => '1 prodotto registrato';

  @override
  String pantryMultipleProducts(int count) {
    return '$count prodotti registrati';
  }

  @override
  String pantryFilteredCount(int shown, int total) {
    return 'Visualizzati $shown di $total';
  }

  @override
  String get pantrySearchHint => 'Cerca per nome, categoria, posizione o nota';

  @override
  String get clearSearch => 'Cancella ricerca';

  @override
  String get filtersLabel => 'Filtri';

  @override
  String get clearFilters => 'Cancella filtri';

  @override
  String get filterExpired => 'Scaduti';

  @override
  String get filterExpiringSoon => 'In scadenza';

  @override
  String get filterNoExpiration => 'Senza scadenza';

  @override
  String get quantityAvailable => 'Disponibile (> 1)';

  @override
  String get quantityLow => 'Scorta bassa (≤ 1)';

  @override
  String get quantityOut => 'Esaurito';

  @override
  String get noFilterResults =>
      'Nessun prodotto corrisponde ai criteri attuali.';

  @override
  String get viewPhoto => 'Vedi foto';

  @override
  String get zoomReset => 'Ripristina zoom';

  @override
  String get imageLoadFailed => 'Impossibile caricare l\'immagine.';

  @override
  String get recommendedDrinkTitle => 'Bevanda consigliata';

  @override
  String get recommendedDishTitle => 'Piatto consigliato';

  @override
  String get pairingReasonCitrusSavory =>
      'La sua acidità agrumata rinfresca ed equilibra piatti ricchi e fritture.';

  @override
  String get pairingReasonCitrusSeafood =>
      'Le note agrumate esaltano la freschezza di pesce e frutti di mare.';

  @override
  String get pairingReasonWarmBreakfast =>
      'Le sue note calde e tostate accompagnano bene colazioni e spuntini.';

  @override
  String get pairingReasonWarmDessert =>
      'Il suo corpo caldo e cremoso armonizza con i dolci tradizionali.';

  @override
  String get pairingReasonHerbalLight =>
      'Le sue note erbacee e digestive completano piatti leggeri e zuppe.';

  @override
  String get pairingReasonSmoothieSavory =>
      'La consistenza cremosa e la dolcezza fruttata contrastano con i piatti salati.';

  @override
  String get pairingReasonEarthyBalanced =>
      'Dona freschezza naturale e un contrasto morbido a piatti equilibrati.';

  @override
  String get pairingReasonFestiveRoast =>
      'Le sue note speziate valorizzano dolci tradizionali e carni arrosto.';

  @override
  String get pairingReasonGeneral =>
      'Abbinamento rinfrescante ed equilibrato per questo piatto.';

  @override
  String recipeMinutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get idealDish => 'Piatto ideale';

  @override
  String get idealDishSubtitle => 'Migliore compatibilità con la tua dispensa';

  @override
  String get randomDishTitle => 'Piatto casuale';

  @override
  String get randomDishSubtitle => 'Lasciati sorprendere da una scelta casuale';

  @override
  String get toastMarkedBought => 'Articolo segnato come acquistato';

  @override
  String get toastShoppingDeleted => 'Articolo eliminato';

  @override
  String get toastPantryAdded => 'Articolo aggiunto alla dispensa';

  @override
  String get toastPantryDeleted => 'Articolo rimosso dalla dispensa';

  @override
  String get toastChangesSaved => 'Modifiche salvate';

  @override
  String get toastShoppingAdded => 'Articolo aggiunto alla lista della spesa';

  @override
  String get toastIngredientsAdded =>
      'Ingredienti aggiunti alla lista della spesa';

  @override
  String get toastMarkedOutOfStock => 'Articolo segnato come esaurito';

  @override
  String get toastRecipeDeleted => 'Ricetta eliminata';

  @override
  String get toastActionFailed => 'Impossibile completare l\'azione';

  @override
  String get contextViewDetails => 'Vedi dettagli';

  @override
  String get contextEditInfo => 'Modifica informazioni';

  @override
  String get contextEditQuantity => 'Modifica quantità';

  @override
  String get contextUpdateInfo => 'Aggiorna informazioni';

  @override
  String get contextMarkOutOfStock => 'Segna come esaurito';

  @override
  String get contextMarkBought => 'Segna come acquistato';

  @override
  String get contextAddToShopping => 'Aggiungi alla lista della spesa';

  @override
  String get contextAddToPantry => 'Aggiungi alla dispensa';

  @override
  String get contextViewRecipe => 'Vedi ricetta completa';

  @override
  String get contextAddFavorite => 'Aggiungi ai preferiti';

  @override
  String get contextRemoveFavorite => 'Rimuovi dai preferiti';

  @override
  String get contextAddIngredientsToShopping =>
      'Aggiungi ingredienti alla lista';

  @override
  String get contextShare => 'Condividi';

  @override
  String get contextViewInfo => 'Vedi informazioni';

  @override
  String get variantsTitle => 'Varianti';

  @override
  String get shoppingSearchHint => 'Cerca per nome, categoria, unità o nota';

  @override
  String get filterPending => 'In sospeso';

  @override
  String get filterBought => 'Acquistati';

  @override
  String get filterToday => 'Oggi';

  @override
  String get filterLast7Days => 'Ultimi 7 giorni';

  @override
  String get filterOlder => 'Meno recenti';

  @override
  String get noShoppingFilterResults =>
      'Nessun articolo corrisponde alla ricerca o ai filtri.';

  @override
  String get shoppingSingleItem => '1 articolo nella lista';

  @override
  String shoppingMultipleItems(int count) {
    return '$count articoli nella lista';
  }

  @override
  String get generalSettings => 'Impostazioni generali';

  @override
  String get legalAndSupport => 'Informazioni legali e supporto';

  @override
  String get appliancesTitle => 'Elettrodomestici';

  @override
  String get appliancesDescription =>
      'Gestisci i tuoi elettrodomestici e ricevi consigli su misura.';

  @override
  String get soundsTitle => 'Suoni';

  @override
  String get creditsTitle => 'Crediti';

  @override
  String get legalHubTitle => 'Centro legale e crediti';

  @override
  String get openSourceLicensesTitle => 'Licenze open source';

  @override
  String get usageGuideTitle => 'Guida all\'uso';

  @override
  String get contactSupportTitle => 'Contatti e supporto';

  @override
  String get backupsTitle => 'Backup';

  @override
  String get innovatechTermsTitle => 'Termini Innovatech';

  @override
  String get innovatechPrivacyTitle => 'Privacy Innovatech';

  @override
  String get deviceDataPrivacyNote =>
      'I tuoi dati restano sul dispositivo. Puoi esportare database e foto associate.';

  @override
  String get searchFoodHint => 'Cerca alimento...';

  @override
  String get withPhotoFilter => 'Con foto';

  @override
  String get missingFirstSort => 'Prima i mancanti';

  @override
  String get noResultsLabel => 'Nessun risultato';

  @override
  String get selectOptionLabel => 'Seleziona opzione';

  @override
  String get searchOptionHint => 'Cerca opzione...';
}
