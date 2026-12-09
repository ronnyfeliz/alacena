// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Finnish (`fi`).
class AppLocalizationsFi extends AppLocalizations {
  AppLocalizationsFi([String locale = 'fi']) : super(locale);

  @override
  String get appName => 'Alacena';

  @override
  String get home => 'Etusivu';

  @override
  String get pantry => 'Ruokakomero';

  @override
  String get shopping => 'Ostokset';

  @override
  String get dishes => 'Ruoat';

  @override
  String get settings => 'Asetukset';

  @override
  String get addItem => 'Lisää tuote';

  @override
  String get emptyPantry => 'Ruokakomerosi on tyhjä.';

  @override
  String get randomDish => 'Satunnainen ruoka';

  @override
  String get available => 'Löytyy';

  @override
  String get missing => 'Puuttuu';

  @override
  String get addMissing => 'Lisää puuttuvat ainekset listalle';

  @override
  String get theme => 'Teema';

  @override
  String get language => 'Kieli';

  @override
  String get system => 'Järjestelmä';

  @override
  String get light => 'Vaalea';

  @override
  String get dark => 'Tumma';

  @override
  String get save => 'Tallenna';

  @override
  String get cancel => 'Peruuta';

  @override
  String get delete => 'Poista';

  @override
  String get undo => 'Kumoa';

  @override
  String get shareDiagnosticLog => 'Jaa virheloki';

  @override
  String get bought => 'Ostettu';

  @override
  String get itemName => 'Nimi';

  @override
  String get inputNameRequired => 'Anna nimi.';

  @override
  String inputNameMin(int min) {
    return 'Nimessä on oltava vähintään $min merkkiä.';
  }

  @override
  String inputNameMax(int max) {
    return 'Nimessä saa olla enintään $max merkkiä.';
  }

  @override
  String get inputNameNeedsLetter =>
      'Anna kelvollinen nimi, jossa on vähintään yksi kirjain.';

  @override
  String get inputQuantityRequired => 'Anna määrä.';

  @override
  String get inputQuantityInvalid =>
      'Anna kelvollinen luku, esimerkiksi 2 tai 2,5.';

  @override
  String get inputQuantityPositive => 'Määrän on oltava suurempi kuin 0.';

  @override
  String inputQuantityMax(int max) {
    return 'Määrä saa olla enintään $max.';
  }

  @override
  String inputQuantityPrecision(int n) {
    return 'Tämä yksikkö sallii enintään $n desimaalia.';
  }

  @override
  String get inputUnitRequired => 'Valitse yksikkö.';

  @override
  String inputUnitUnsupported(String unit) {
    return 'Yksikkö $unit ei sovi tälle tuotteelle.';
  }

  @override
  String get inputDateTooFar => 'Päivämäärä ei voi olla yli 10 vuoden päässä.';

  @override
  String get inputExpiredWarning => 'Tämä tuote on jo vanhentunut.';

  @override
  String inputIntegerRange(int min, int max) {
    return 'Anna luku väliltä $min–$max.';
  }

  @override
  String get inputPhotoUnsupported =>
      'Tiedostomuotoa ei tueta. Käytä JPG-, PNG- tai WebP-muotoa.';

  @override
  String inputPhotoTooLarge(int max) {
    return 'Kuva ylittää enimmäiskoon $max Mt.';
  }

  @override
  String get inputPhotoUnreadable =>
      'Kuvaa ei voitu lukea. Valitse toinen kuva.';

  @override
  String get inputReviewFields => 'Tarkista merkityt kentät.';

  @override
  String get duplicateTitle => 'Samaa pakkausta oleva tuote on jo olemassa.';

  @override
  String get duplicateSum => 'Lisää olemassa olevaan';

  @override
  String get duplicateSeparate => 'Luo erillisenä';

  @override
  String get openSettings => 'Avaa asetukset';

  @override
  String get inputPhotoPermission =>
      'Käyttöoikeus ei ole käytössä. Salli käyttö asetuksista.';

  @override
  String get category => 'Luokka';

  @override
  String get quantity => 'Määrä';

  @override
  String get location => 'Sijainti';

  @override
  String get faq => 'Usein kysytyt kysymykset';

  @override
  String get terms => 'Käyttöehdot';

  @override
  String get privacy => 'Tietosuojakäytäntö';

  @override
  String get aboutAlacena => 'Tietoja Alacenasta';

  @override
  String get aboutInnovatech => 'Tietoja Innovatechista';

  @override
  String get noRecipes => 'Tälle vuorokaudenajalle ei ole ruokia.';

  @override
  String get freeOffline => 'Ilmainen, mainokseton ja toimii offline-tilassa.';

  @override
  String homeSummary(String count) {
    return 'Keittiö järjestyksessä omalla tavallasi. Kotona on $count tuotetta.';
  }

  @override
  String get pantryDescription => 'Selaa ja järjestä elintarvikkeesi.';

  @override
  String get shoppingDescription =>
      'Kirjaa tarvitsemasi tuotteet ja lisää ne ruokakomeroon.';

  @override
  String get dishIdeasDescription =>
      'Dominikaanisia ruokaideoita kotona olevista aineksista.';

  @override
  String get informationDescription => 'Tietoja, ohjeita ja käyttöehdot.';

  @override
  String get quickRegistration => 'Pikalisäys';

  @override
  String get unitOptional => 'Yksikkö';

  @override
  String get chooseGallery => 'Valitse galleriasta';

  @override
  String get takePhoto => 'Ota kuva';

  @override
  String get addPhoto => 'Lisää kuva';

  @override
  String get addPhotoOptional => 'Lisää kuva (valinnainen)';

  @override
  String get photoSelected => 'Kuva valittu';

  @override
  String expirationDate(String date) {
    return 'Vanhenee $date';
  }

  @override
  String get addExpirationOptional =>
      'Lisää viimeinen käyttöpäivä (valinnainen)';

  @override
  String get emptyShopping => 'Ostoslistasi on tyhjä.';

  @override
  String get assumedBasicsTitle => 'Oletetut perusraaka-aineet';

  @override
  String get assumedBasicsDescription =>
      'Käyttöön otetut ainekset katsotaan saatavilla oleviksi ruokaehdotuksissa, vaikka niitä ei olisi ruokakomerossa.';

  @override
  String get dishTimeDescription => 'Ainesten ja vuorokaudenajan perusteella';

  @override
  String get onlyOneMissing => 'Vain yksi ainesosa puuttuu';

  @override
  String matchPercentage(int percent) {
    return '$percent% sopivuus';
  }

  @override
  String get optionalIngredient => 'Valinnainen';

  @override
  String get expirationNotificationTitle => 'Alacena: tarkista elintarvikkeesi';

  @override
  String expirationNotificationBody(String name) {
    return '$name vanhenee tänään.';
  }

  @override
  String get expirationChannelName => 'Vanhentumismuistutukset';

  @override
  String get expirationChannelDescription =>
      'Paikalliset muistutukset elintarvikkeiden viimeisistä käyttöpäivistä.';

  @override
  String loadingFailed(String error) {
    String _temp0 = intl.Intl.selectLogic(error, {'other': ''});
    return '${_temp0}Tietojen lataaminen epäonnistui. Yritä uudelleen.';
  }

  @override
  String get categoryGroceries => 'Ruokaostokset';

  @override
  String get categoryMeat => 'Liha';

  @override
  String get categoryDairy => 'Maitotuotteet';

  @override
  String get categoryGrains => 'Viljat';

  @override
  String get categorySpices => 'Mausteet';

  @override
  String get categoryCondiments => 'Mausteseokset';

  @override
  String get categoryBeverages => 'Juomat';

  @override
  String get categoryCleaning => 'Siivous';

  @override
  String get categoryOther => 'Muut';

  @override
  String get backupCopy =>
      'Palauta varmuuskopio\nPäiväys: [%date%] - Rakenne: [%schema%] - [%photoSummary%] Tämä korvaa nykyiset Alacena-tiedot. Jos lopputarkistus epäonnistuu, edellinen tietokanta pyritään palauttamaan.\nMukana olevat kuvat: [%count%].\nTämä vanhempi varmuuskopio ei sisällä kuvia.\nVarmuuskopiot\nVarmuuskopiot luodaan ja tallennetaan paikallisesti. Automaattinen kopio säilytetään sovelluksen omassa muistissa; vie tiedosto talteen laitteen ulkopuolelle. Android määrittää automaattisten tehtävien ajoituksen.\nAutomaattinen varmuuskopio\nViimeisin automaattinen varmuuskopio\nVirhe: [%error%]\nAutomaattista varmuuskopiota ei ole vielä tehty.\nTiheys\nPäivittäin\nViikoittain\nSäilytettävät automaattiset kopiot\nLuo ja vie varmuuskopio\nPalauta varmuuskopio\nVarmuuskopiot sisältävät tietokannan ja sovellukseen tallennetut kuvat. Automaattiset kopiot säilytetään valitun rajan mukaan sekä lisäksi enintään viisi manuaalista vientiä. Poistaminen voi hävittää kaikki paikalliset kopiot.\nTiedosto on virheellinen tai yli 64 Mt.\nTiedostovalitsinta ei voitu avata: [%error%]\nTiedostoa ei voitu lukea: [%error%]\nVarmuuskopio on virheellinen: [%error%]\nVarmuuskopiota ei voitu palauttaa: [%error%]\nVarmuuskopio palautettu onnistuneesti.\nVarmuuskopiota ei voitu luoda: [%error%]\nVarmuuskopio luotu. Tallenna se turvalliseen paikkaan.\nAutomaattista aikataulua ei voitu päivittää: [%error%]\nPalauta\nAlacena-varmuuskopio';

  @override
  String get soundCopy =>
      'Ääniasetuksia ei voitu ladata.\nÄänitehosteet\nTallennus epäonnistui: [%error%]\nTehosteiden äänenvoimakkuus';

  @override
  String get infoCopy =>
      'Kehittänyt Innovatech\nAlacenan virallinen logo\nOikeudelliset tiedot\nTekoälyn käyttö\nTekijät ja lähteet\nAvoimen lähdekoodin lisenssit\nNäytä mukana olevat lisenssit\nTutustu Flutterin, Dartin ja Alacenan riippuvuuksien lisensseihin.\nNäytä lisenssit\nVersio 1.0.0 - Kehittänyt Innovatech\nRistiriitatilanteissa espanjankielinen versio on ensisijainen.\nLue täysi versio verkossa\nKiitokset ja lähteet';

  @override
  String get aboutAlacenaCopy =>
      'Mikä Alacena on\nAlacena on ilmainen, mainokseton offline-sovellus ruokakomeron, ostosten ja dominikaanisten ruokien hallintaan suoraan laitteellasi.\nTavoite\nAuttaa perheitä seuraamaan kotivarastoa, vähentämään ruokahävikkiä sekä suunnittelemaan ostokset ja ateriat helposti.\nPääominaisuudet\nRuokakomeron inventaario, ostoslista, historia, reseptit ja ruokalajit, paikalliset ilmoitukset, paikalliset varmuuskopiot sekä kieli-, ulkoasu- ja ääniasetukset.\nEdut\nTietosi pysyvät laitteella, sovellus toimii ilman nettiä ja auttaa päättämään nopeasti mitä ostaa tai valmistaa.\nVersio\nVersio 1.0.0 - Kehittänyt Innovatech';

  @override
  String get aboutInnovatechCopy =>
      'Keitä olemme\nInnovatech kehittää sovelluksia, alustoja ja digitaalisia ratkaisuja Banísta, Peraviasta, Dominikaanisesta tasavallasta.\nMissio\nLuoda hyödyllisiä, helppokäyttöisiä ja luotettavia digitaalisia ratkaisuja arjen helpottamiseksi.\nVisio\nTuoda teknologia lähemmäs ihmisiä yksinkertaisten ja tarvelähtöisten tuotteiden avulla.\nPalvelut\nOhjelmistokehitys, mobiilisovellukset, verkkopalvelut ja digitaaliset ratkaisut.\nYhteystiedot\nSähköposti: innovatech.1801@gmail.com | Sivusto: https://innovatech1801.netlify.app/\nVersiot ja tuki\nKatso viralliselta sivustolta versiot, tuki ja yhteydenottokanavat. Linkitetty elinkeinolupa on epävirallinen kaupallinen tunniste eikä viranomaislupa tai kaupparekisteri.';

  @override
  String get innovatechLinkLabels =>
      'Virallinen sivusto\nTietosuojakäytäntö\nEhdot\nOikeudellinen huomautus\nElinkeinolupa (epävirallinen tunniste)';

  @override
  String get noteLabel => 'Muistiinpano';

  @override
  String get noteOptional => 'Valinnainen';

  @override
  String get noteSemanticLabel => 'Muistiinpano, valinnainen';

  @override
  String noteCounter(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String noteTooLong(int max) {
    return 'Muistiinpano saa olla enintään $max merkkiä pitkä.';
  }

  @override
  String get editItem => 'Muokkaa tuotetta';

  @override
  String get shareShoppingList => 'Jaa ostoslista';

  @override
  String get quickAddWithNote => 'Lisää muistiinpanon kanssa';

  @override
  String get addNote => 'Lisää muistiinpano';

  @override
  String get faqCopy =>
      'Miten lisään tuotteita?\nNapauta Ruokakomero-näkymässä Lisää ja täytä nimi, kategoria, määrä ja yksikkö.\nMiten merkitsen ostokset?\nMerkitse ostetut tuotteet Ostokset-näkymässä tai tarkastele ostohistoriaa.\nMiten luon kategorioita?\nValitse tuotetta luodessasi tai muokatessasi sopivin käytettävissä oleva kategoria.\nMiten siirrän tuotteita?\nMuokkaa tuotteen sijaintia tai määrää, tai tarkastele Tapahtumia ruokakomerossa.\nMiten palautan tiedot?\nAvaa Asetukset > Varmuuskopiot ja tuo .alacena-tiedosto Palauta varmuuskopio -toiminnolla.';

  @override
  String get privacyCopy =>
      'Varastonhallinta\nAlacena tallentaa ruokakomeron, ostokset ja muistiinpanot paikallisesti laitteellesi.\nTallennetut tiedot\nSovellus voi tallentaa laitteelle tuotenimiä, määriä, kategorioita, kuvia, muistiinpanoja ja asetuksia.\nVarmuuskopiot\nVoit luoda paikallisia .alacena-varmuuskopioita. Ne poistuvat laitteelta vain, kun itse viet ne.\nSynkronointi\nTässä versiossa ei ole automaattista pilvisynkronointia eikä tiedonsiirtoa Innovatechin palvelimille.\nInnovatechin sivusto ja tuki\nJos otat yhteyttä Innovatechiin verkon tai sähköpostin kautta, noudatetaan kyseisen kanavan tietosuojakäytäntöä.';

  @override
  String get termsCopy =>
      'Sovelluksen käyttö\nAlacena tarjotaan henkilökohtaiseen ja paikalliseen käyttöön varaston, ostosten ja reseptien hallintaan laillisesti ja vastuullisesti.\nPaikallinen tallennus\nTiedot tallennetaan paikallisesti laitteellesi. Vastaat laitteen ja vietyjen varmuuskopioiden suojaamisesta.\nSynkronointi\nNykyinen versio ei synkronoi tietoja pilveen eikä lähetä varastoasi automaattisesti.\nVastuu tiedoista\nTarkista päiväykset, allergiat, elintarvikkeiden kunto ja turvallisuus ennen käyttöä tai valmistusta.\nImmateriaalioikeudet ja muutokset\nAlacenan brändi, ulkoasu ja ohjelmisto kuuluvat Innovatechille tai sen lisenssinantajille. Innovatech voi päivittää sovellusta ja näitä ehtoja.';

  @override
  String get aiDisclosureCopy =>
      'Alacena ei käytä tekoälymalleja eikä lähetä varastotietoja tekoälypalveluihin. Ruokaehdotukset lasketaan paikallisesti vertaamalla saatavilla olevia raaka-aineita vuorokaudenaikaan.\nKehityksen aikana tekoälytyökaluja hyödynnettiin ohjelmoinnin ja tekstintuoton tukena. Innovatech vastaa ohjelmiston ja julkaistun sisällön tarkastuksesta. Reseptit ovat ohjeellisia; tarkista raaka-aineet, allergiat, päiväykset ja elintarviketurvallisuus.';

  @override
  String externalLinkFailed(String url) {
    return 'Linkkiä ei voitu avata: $url';
  }

  @override
  String get notifications => 'Ilmoitukset';

  @override
  String get noPendingNotifications => 'Ei odottavia vanhenemismuistutuksia.';

  @override
  String expiredDate(String date) {
    return 'Vanhentui $date';
  }

  @override
  String get backupFrequency => 'Varmuusten tiheys';

  @override
  String get backupNever => 'Ei koskaan';

  @override
  String get backupDaily => 'Päivittäin';

  @override
  String get backupWeekly => 'Viikoittain';

  @override
  String get backupMonthly => 'Kuukausittain';

  @override
  String get backupEveryThreeMonths => '3 kuukauden välein';

  @override
  String backupEveryNDays(int days) {
    return 'Joka $days päivä';
  }

  @override
  String get backupCustomDays => 'Päivää varmuusten välillä';

  @override
  String get backupLast => 'Viimeinen varmuus';

  @override
  String get backupNext => 'Seuraava varmuus';

  @override
  String get retry => 'Yritä uudelleen';

  @override
  String get dishDescriptionTitle => 'Kuvaus';

  @override
  String get dishIngredientsTitle => 'Ainekset';

  @override
  String get dishRecipeTitle => 'Ruokarepti';

  @override
  String get locrioVariantsTitle => 'Locrio-muunnelmat';

  @override
  String get baseRecipeTitle => 'Perusresepti';

  @override
  String get relatedRecipesTitle => 'Aiheeseen liittyvät reseptit';

  @override
  String get variantLabel => 'Muunnelma';

  @override
  String get backupCustomRange => 'Anna arvo 1–365.';

  @override
  String get backupRetentionWarning =>
      'Kun raja täyttyy, vanhin automaattinen varmuuskopio poistetaan automaattisesti.';

  @override
  String backupRetentionDeleteConfirm(int count) {
    return 'Uuden rajan ylittäviä kelvollisia automaattisia varmuuskopioita on $count. Poistetaanko $count vanhinta? Manuaaliset viennit ja palautusta edeltävät turvakopiot säilyvät.';
  }

  @override
  String backupRetentionEvent(String date, int count) {
    return 'Päiväyksen $date varmuuskopio poistettiin $count kappaleen rajan vuoksi.';
  }

  @override
  String get shareRecipe => 'Jaa resepti';

  @override
  String get purchaseHistory => 'Ostohistoria';

  @override
  String get purchaseHistoryEmpty => 'Ostohistoriassa ei ole vielä ostoksia.';

  @override
  String get purchaseReversalPrompt =>
      'Kumotaanko tämä ostos ja palautetaanko tuote listallesi?';

  @override
  String get purchaseReversalConflict =>
      'Ostosta ei voi kumota, koska varastoa on muutettu sen jälkeen. Tietoja ei muutettu.';

  @override
  String get purchaseReversalSuccess =>
      'Ostos kumottiin ja tuote palautettiin listalle.';

  @override
  String get deletePurchasePrompt => 'Poistetaanko tämä ostotietue?';

  @override
  String get newRecipe => 'Uusi resepti';

  @override
  String get recipeNameSemantic => 'Reseptin nimi, pakollinen';

  @override
  String get recipeDescriptionLimit => 'Enintään 500 merkkiä';

  @override
  String get recipeMealTypes => 'Aterian ajankohta';

  @override
  String get recipeServings => 'Annokset';

  @override
  String get recipePrepTime => 'Valmistelu (min)';

  @override
  String get recipeCookTime => 'Kypsennys (min)';

  @override
  String get recipeDifficulty => 'Vaikeustaso';

  @override
  String get recipeEasy => 'Helppo';

  @override
  String get recipeMedium => 'Keskitaso';

  @override
  String get recipeHard => 'Vaikea';

  @override
  String get favoriteRecipe => 'Suosikki';

  @override
  String get recipeFindIngredient => 'Etsi ainesosa';

  @override
  String get recipeIngredientQuantity => 'Määrä';

  @override
  String get recipeAtTaste => 'Maun mukaan';

  @override
  String get recipeStepLimit => 'Kussakin vaiheessa on oltava 1–500 merkkiä.';

  @override
  String get recipeNoteLimit => 'Enintään 1000 merkkiä';

  @override
  String get recipeBreakfast => 'Aamiainen';

  @override
  String get recipeLunch => 'Lounas';

  @override
  String get recipeDinner => 'Illallinen';

  @override
  String get recipeAnytime => 'Milloin tahansa';

  @override
  String get recipeDraftQuestion =>
      'Tallennettu luonnos löytyi. Jatketaanko muokkausta?';

  @override
  String get recipeContinueDraft => 'Jatka muokkausta';

  @override
  String get recipeDiscardDraft => 'Hylkää luonnos';

  @override
  String get recipeDiscardChanges => 'Hylätäänkö muutokset?';

  @override
  String recipeSimilarPrompt(String name) {
    return 'Tarkoititko «$name»?';
  }

  @override
  String get recipeNameDuplicatePrompt =>
      'Samanniminen resepti on jo olemassa. Tallennetaanko silti?';

  @override
  String get recipeSaveFailed =>
      'Reseptiä ei voitu tallentaa. Yritä uudelleen.';

  @override
  String get recipeLoadFailed => 'Reseptiä ei voitu ladata.';

  @override
  String get recipeIngredientLimit => 'Enintään 60 ainesosaa.';

  @override
  String get moveUp => 'Siirrä ylös';

  @override
  String get moveDown => 'Siirrä alas';

  @override
  String get recipeAliases => 'Muut nimet pilkulla erotettuna';

  @override
  String get recipeSaved => 'Resepti tallennettu.';

  @override
  String get recipeDraftTitle => 'Reseptiluonnos';

  @override
  String get recipeCreateIngredient => 'Luo ainesosa';

  @override
  String get recipeDefaultUnit => 'Oletusyksikkö';

  @override
  String get recipeNameDuplicate => 'Reseptin nimi on jo olemassa';

  @override
  String get recipeAddIngredient => 'Lisää ainesosa';

  @override
  String get recipeAddStep => 'Lisää vaihe';

  @override
  String get recipeUnsavedQuestion =>
      'Muutoksesi tallennetaan paikallisena luonnoksena.';

  @override
  String get recipeEdit => 'Muokkaa reseptiä';

  @override
  String get favoritesOnly => 'Vain suosikit';

  @override
  String get noFavoriteDishes => 'Sinulla ei ole vielä suosikkiruokia.';

  @override
  String get allFilter => 'Kaikki';

  @override
  String get breakfastFilter => 'Aamiainen';

  @override
  String get lunchFilter => 'Lounas';

  @override
  String get snackFilter => 'Välipala';

  @override
  String get dinnerFilter => 'Illallinen';

  @override
  String get drinksFilter => 'Juomat';

  @override
  String get dessertsFilter => 'Jälkiruoat';

  @override
  String get snacksFilter => 'Pikkupurtavat';

  @override
  String get close => 'Sulje';

  @override
  String get edit => 'Muokkaa';

  @override
  String get expirationLabel => 'Viimeinen käyttöpäivä';

  @override
  String get pantrySingleProduct => '1 tallennettu tuote';

  @override
  String pantryMultipleProducts(int count) {
    return '$count tallennettua tuotetta';
  }

  @override
  String pantryFilteredCount(int shown, int total) {
    return 'Näytetään $shown / $total';
  }

  @override
  String get pantrySearchHint =>
      'Hae nimellä, kategorialla, sijainnilla tai muistiinpanolla';

  @override
  String get clearSearch => 'Tyhjennä haku';

  @override
  String get filtersLabel => 'Suodattimet';

  @override
  String get clearFilters => 'Tyhjennä suodattimet';

  @override
  String get filterExpired => 'Vanhentuneet';

  @override
  String get filterExpiringSoon => 'Vanhenee pian';

  @override
  String get filterNoExpiration => 'Ei parasta ennen';

  @override
  String get quantityAvailable => 'Saatavilla (> 1)';

  @override
  String get quantityLow => 'Vähän jäljellä (≤ 1)';

  @override
  String get quantityOut => 'Loppu';

  @override
  String get noFilterResults =>
      'Nykyisillä hakuehdoilla tai suodattimilla ei löytynyt tuotteita.';

  @override
  String get viewPhoto => 'Näytä kuva';

  @override
  String get zoomReset => 'Palauta zoomaus';

  @override
  String get imageLoadFailed => 'Kuvaa ei voitu ladata.';

  @override
  String get recommendedDrinkTitle => 'Suositeltu juoma';

  @override
  String get recommendedDishTitle => 'Suositeltu ruoka';

  @override
  String get pairingReasonCitrusSavory =>
      'Raikas sitrushapokkuus tasapainottaa täyteläisiä ja paistettuja ruokia.';

  @override
  String get pairingReasonCitrusSeafood =>
      'Raikkaat sitrusvivahteet korostavat kalan ja merenelävien makua.';

  @override
  String get pairingReasonWarmBreakfast =>
      'Lämpimät paahdetut aromit sopivat erinomaisesti aamiaiselle ja välipaloille.';

  @override
  String get pairingReasonWarmDessert =>
      'Lämmin ja kermainen runko sointuu perinteisiin jälkiruokiin.';

  @override
  String get pairingReasonHerbalLight =>
      'Yrttiset ja rauhoittavat sävyt sopivat kevyille aterioille ja keitoille.';

  @override
  String get pairingReasonSmoothieSavory =>
      'Kermainen hedelmäisyys luo miellyttävän kontrastin suolaisille herkuille.';

  @override
  String get pairingReasonEarthyBalanced =>
      'Tuo luonnollista raikkautta ja pehmeää tasapainoa arkiruokiin.';

  @override
  String get pairingReasonFestiveRoast =>
      'Mausteiset sävyt täydentävät perinteisiä jälkiruokia ja paistettuja lihoja.';

  @override
  String get pairingReasonGeneral =>
      'Virkistävä ja tasapainoinen makupari tälle ruoalle.';

  @override
  String recipeMinutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get idealDish => 'Ihanteellinen ruoka';

  @override
  String get idealDishSubtitle => 'Paras osuma ruokakomeroosi';

  @override
  String get randomDishTitle => 'Satunnainen ruoka';

  @override
  String get randomDishSubtitle => 'Anna satunnaisen valinnan yllättää sinut';

  @override
  String get toastMarkedBought => 'Tuote merkitty ostetuksi';

  @override
  String get toastShoppingDeleted => 'Tuote poistettu';

  @override
  String get toastPantryAdded => 'Tuote lisätty ruokakomeroon';

  @override
  String get toastPantryDeleted => 'Tuote poistettu ruokakomerosta';

  @override
  String get toastChangesSaved => 'Muutokset tallennettu';

  @override
  String get toastShoppingAdded => 'Tuote lisätty ostoslistaan';

  @override
  String get toastIngredientsAdded => 'Ainekset lisätty ostoslistaan';

  @override
  String get toastMarkedOutOfStock => 'Tuote merkitty loppuneeksi';

  @override
  String get toastRecipeDeleted => 'Resepti poistettu';

  @override
  String get toastActionFailed => 'Toimintoa ei voitu suorittaa';

  @override
  String get contextViewDetails => 'Näytä tiedot';

  @override
  String get contextEditInfo => 'Muokkaa tietoja';

  @override
  String get contextEditQuantity => 'Muokkaa määrää';

  @override
  String get contextUpdateInfo => 'Päivitä tiedot';

  @override
  String get contextMarkOutOfStock => 'Merkitse loppuneeksi';

  @override
  String get contextMarkBought => 'Merkitse ostetuksi';

  @override
  String get contextAddToShopping => 'Lisää ostoslistaan';

  @override
  String get contextAddToPantry => 'Lisää ruokakomeroon';

  @override
  String get contextViewRecipe => 'Näytä koko resepti';

  @override
  String get contextAddFavorite => 'Lisää suosikkeihin';

  @override
  String get contextRemoveFavorite => 'Poista suosikeista';

  @override
  String get contextAddIngredientsToShopping => 'Lisää ainekset ostoslistaan';

  @override
  String get contextShare => 'Jaa';

  @override
  String get contextViewInfo => 'Näytä lisätiedot';

  @override
  String get variantsTitle => 'Muunnelmat';

  @override
  String get shoppingSearchHint =>
      'Hae nimellä, kategorialla, yksiköllä tai muistiinpanolla';

  @override
  String get filterPending => 'Odottavat';

  @override
  String get filterBought => 'Ostetut';

  @override
  String get filterToday => 'Tänään';

  @override
  String get filterLast7Days => 'Viimeiset 7 päivää';

  @override
  String get filterOlder => 'Vanhemmat';

  @override
  String get noShoppingFilterResults =>
      'Hakuun tai suodattimiin ei täsmää yhtään tuotetta.';

  @override
  String get shoppingSingleItem => '1 tuote listalla';

  @override
  String shoppingMultipleItems(int count) {
    return '$count tuotetta listalla';
  }

  @override
  String get generalSettings => 'Yleiset asetukset';

  @override
  String get legalAndSupport => 'Oikeudelliset tiedot ja tuki';

  @override
  String get appliancesTitle => 'Keittiölaitteet';

  @override
  String get appliancesDescription =>
      'Hallitse keittiölaitteitasi ja saa räätälöityjä resepti-ideoita.';

  @override
  String get soundsTitle => 'Äänet';

  @override
  String get creditsTitle => 'Tekijät ja lähteet';

  @override
  String get legalHubTitle => 'Lakikeskus ja lähteet';

  @override
  String get openSourceLicensesTitle => 'Avoimen lähdekoodin lisenssit';

  @override
  String get usageGuideTitle => 'Käyttöopas';

  @override
  String get contactSupportTitle => 'Yhteys ja tuki';

  @override
  String get backupsTitle => 'Varmuuskopiot';

  @override
  String get innovatechTermsTitle => 'Innovatech ehdot';

  @override
  String get innovatechPrivacyTitle => 'Innovatech tietosuoja';

  @override
  String get deviceDataPrivacyNote =>
      'Tietosi pysyvät laitteella. Voit viedä tietokannan ja siihen liittyvät kuvat.';

  @override
  String get searchFoodHint => 'Hae elintarviketta...';

  @override
  String get withPhotoFilter => 'Kuvan kanssa';

  @override
  String get missingFirstSort => 'Puuttuvat ensin';

  @override
  String get noResultsLabel => 'Ei tuloksia';

  @override
  String get selectOptionLabel => 'Valitse vaihtoehto';

  @override
  String get searchOptionHint => 'Hae vaihtoehtoa...';
}
