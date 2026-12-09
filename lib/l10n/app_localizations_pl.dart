// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appName => 'Alacena';

  @override
  String get home => 'Start';

  @override
  String get pantry => 'Spiżarnia';

  @override
  String get shopping => 'Zakupy';

  @override
  String get dishes => 'Potrawy';

  @override
  String get settings => 'Ustawienia';

  @override
  String get addItem => 'Dodaj produkt';

  @override
  String get emptyPantry => 'Twoja spiżarnia jest pusta.';

  @override
  String get randomDish => 'Losowe danie';

  @override
  String get available => 'Mam';

  @override
  String get missing => 'Brakuje';

  @override
  String get addMissing => 'Dodaj brakujące składniki do listy';

  @override
  String get theme => 'Motyw';

  @override
  String get language => 'Język';

  @override
  String get system => 'Systemowe';

  @override
  String get light => 'Jasny';

  @override
  String get dark => 'Ciemny';

  @override
  String get save => 'Zapisz';

  @override
  String get cancel => 'Anuluj';

  @override
  String get delete => 'Usuń';

  @override
  String get undo => 'Cofnij';

  @override
  String get shareDiagnosticLog => 'Udostępnij dziennik błędów';

  @override
  String get bought => 'Kupiono';

  @override
  String get itemName => 'Nazwa';

  @override
  String get inputNameRequired => 'Wpisz nazwę.';

  @override
  String inputNameMin(int min) {
    return 'Nazwa musi mieć co najmniej $min znaki.';
  }

  @override
  String inputNameMax(int max) {
    return 'Nazwa nie może przekraczać $max znaków.';
  }

  @override
  String get inputNameNeedsLetter =>
      'Wpisz prawidłową nazwę zawierającą co najmniej jedną literę.';

  @override
  String get inputQuantityRequired => 'Wpisz ilość.';

  @override
  String get inputQuantityInvalid =>
      'Wpisz prawidłową liczbę, na przykład 2 lub 2,5.';

  @override
  String get inputQuantityPositive => 'Ilość musi być większa niż 0.';

  @override
  String inputQuantityMax(int max) {
    return 'Ilość nie może przekraczać $max.';
  }

  @override
  String inputQuantityPrecision(int n) {
    return 'Ta jednostka pozwala na maksymalnie $n miejsc dziesiętnych.';
  }

  @override
  String get inputUnitRequired => 'Wybierz jednostkę.';

  @override
  String inputUnitUnsupported(String unit) {
    return 'Jednostka $unit nie pasuje do tego produktu.';
  }

  @override
  String get inputDateTooFar =>
      'Data nie może przekraczać 10 lat w przyszłość.';

  @override
  String get inputExpiredWarning => 'Ten produkt jest już przeterminowany.';

  @override
  String inputIntegerRange(int min, int max) {
    return 'Wpisz liczbę od $min do $max.';
  }

  @override
  String get inputPhotoUnsupported =>
      'Nieobsługiwany format. Użyj JPG, PNG lub WebP.';

  @override
  String inputPhotoTooLarge(int max) {
    return 'Obraz przekracza maksymalny rozmiar $max MB.';
  }

  @override
  String get inputPhotoUnreadable => 'Nie można odczytać obrazu. Wybierz inny.';

  @override
  String get inputReviewFields => 'Sprawdź wyróżnione pola.';

  @override
  String get duplicateTitle => 'Produkt o takim samym opakowaniu już istnieje.';

  @override
  String get duplicateSum => 'Dodaj do istniejącego';

  @override
  String get duplicateSeparate => 'Utwórz osobno';

  @override
  String get openSettings => 'Otwórz ustawienia';

  @override
  String get inputPhotoPermission =>
      'Uprawnienie jest wyłączone. Zezwól na dostęp w ustawieniach.';

  @override
  String get category => 'Kategoria';

  @override
  String get quantity => 'Ilość';

  @override
  String get location => 'Lokalizacja';

  @override
  String get faq => 'Często zadawane pytania';

  @override
  String get terms => 'Warunki korzystania';

  @override
  String get privacy => 'Polityka prywatności';

  @override
  String get aboutAlacena => 'Informacje o Alacena';

  @override
  String get aboutInnovatech => 'Informacje o Innovatech';

  @override
  String get noRecipes => 'Brak dań na tę porę dnia.';

  @override
  String get freeOffline => 'Bezpłatna, bez reklam i działa offline.';

  @override
  String homeSummary(String count) {
    return 'Kuchnia uporządkowana po Twojemu. W domu: $count produktów.';
  }

  @override
  String get pantryDescription => 'Przeglądaj i organizuj swoje produkty.';

  @override
  String get shoppingDescription =>
      'Zapisz, czego potrzebujesz, i dodaj to do spiżarni.';

  @override
  String get dishIdeasDescription =>
      'Dominikańskie pomysły z tego, co masz w domu.';

  @override
  String get informationDescription => 'Informacje, pomoc i warunki.';

  @override
  String get quickRegistration => 'Szybkie dodawanie';

  @override
  String get unitOptional => 'Jednostka';

  @override
  String get chooseGallery => 'Wybierz z galerii';

  @override
  String get takePhoto => 'Zrób zdjęcie';

  @override
  String get addPhoto => 'Dodaj zdjęcie';

  @override
  String get addPhotoOptional => 'Dodaj zdjęcie (opcjonalnie)';

  @override
  String get photoSelected => 'Wybrano zdjęcie';

  @override
  String expirationDate(String date) {
    return 'Termin ważności: $date';
  }

  @override
  String get addExpirationOptional => 'Dodaj termin ważności (opcjonalnie)';

  @override
  String get emptyShopping => 'Lista zakupów jest pusta.';

  @override
  String get assumedBasicsTitle => 'Podstawowe składniki uznawane za dostępne';

  @override
  String get assumedBasicsDescription =>
      'Włączone składniki są uznawane za dostępne w sugestiach dań, nawet jeśli nie ma ich w spiżarni.';

  @override
  String get dishTimeDescription => 'Na podstawie składników i pory dnia';

  @override
  String get onlyOneMissing => 'Brakuje tylko 1 składnika';

  @override
  String matchPercentage(int percent) {
    return '$percent% dopasowania';
  }

  @override
  String get optionalIngredient => 'Opcjonalnie';

  @override
  String get expirationNotificationTitle => 'Alacena: sprawdź swoje produkty';

  @override
  String expirationNotificationBody(String name) {
    return 'Termin ważności produktu $name upływa dziś.';
  }

  @override
  String get expirationChannelName => 'Przypomnienia o terminie ważności';

  @override
  String get expirationChannelDescription =>
      'Lokalne przypomnienia o terminach ważności produktów.';

  @override
  String loadingFailed(String error) {
    String _temp0 = intl.Intl.selectLogic(error, {'other': ''});
    return '${_temp0}Nie udało się wczytać tych informacji. Spróbuj ponownie.';
  }

  @override
  String get categoryGroceries => 'Artykuły spożywcze';

  @override
  String get categoryMeat => 'Mięso';

  @override
  String get categoryDairy => 'Nabiał';

  @override
  String get categoryGrains => 'Zboża';

  @override
  String get categorySpices => 'Przyprawy';

  @override
  String get categoryCondiments => 'Dodatki';

  @override
  String get categoryBeverages => 'Napoje';

  @override
  String get categoryCleaning => 'Środki czystości';

  @override
  String get categoryOther => 'Inne';

  @override
  String get backupCopy =>
      'Przywróć kopię\nData: [%date%] - Schemat: [%schema%] - [%photoSummary%] Zastąpi to bieżące dane Alacena. Jeśli końcowa weryfikacja się nie powiedzie, w miarę możliwości przywrócona zostanie poprzednia baza danych.\nDołączone zdjęcia: [%count%].\nTa starsza kopia nie zawiera zdjęć.\nKopie zapasowe\nKopie są tworzone i zapisywane lokalnie. Automatyczna kopia pozostaje w prywatnej pamięci aplikacji; wyeksportuj ją, aby zapisać poza urządzeniem. Android decyduje o czasie wykonywania zadań automatycznych.\nKopia automatyczna\nOstatnia kopia automatyczna\nBłąd: [%error%]\nNie ukończono jeszcze żadnej kopii automatycznej.\nCzęstotliwość\nCodziennie\nCo tydzień\nZachowywane kopie automatyczne\nUtwórz i eksportuj kopię\nPrzywróć kopię\nKopie obejmują bazę danych i zdjęcia zapisane w aplikacji. Kopie automatyczne są przechowywane do wybranego limitu, a ponadto do pięciu eksportów ręcznych. Odinstalowanie może usunąć wszystkie lokalne kopie.\nPlik jest nieprawidłowy lub większy niż 64 MB.\nNie udało się otworzyć wyboru pliku: [%error%]\nNie udało się odczytać pliku: [%error%]\nKopia zapasowa jest nieprawidłowa: [%error%]\nNie udało się przywrócić kopii: [%error%]\nKopia zapasowa została przywrócona.\nNie udało się utworzyć kopii: [%error%]\nUtworzono kopię. Zapisz ją w bezpiecznym miejscu.\nNie udało się zaktualizować harmonogramu kopii: [%error%]\nPrzywróć\nKopia zapasowa Alacena';

  @override
  String get soundCopy =>
      'Nie udało się wczytać ustawień dźwięku.\nEfekty dźwiękowe\nNie udało się zapisać: [%error%]\nGłośność efektów';

  @override
  String get infoCopy =>
      'Stworzona przez Innovatech\nOficjalne logo Alacena\nInformacje prawne\nWykorzystanie sztucznej inteligencji\nPodziękowania\nLicencje open source\nZobacz dołączone licencje\nSprawdź licencje Flutter, Dart oraz bibliotek użytych w aplikacji Alacena.\nPokaż licencje\nWersja 1.0.0 - Stworzona przez Innovatech\nW razie rozbieżności wiążąca jest wersja hiszpańska.\nPrzeczytaj pełną wersję w sieci\nPodziękowania i źródła';

  @override
  String get aboutAlacenaCopy =>
      'Czym jest Alacena\nAlacena to darmowa aplikacja offline bez reklam do porządkowania spiżarni, zakupów i dań dominikańskich bezpośrednio na urządzeniu.\nCel\nPomagać rodzinom kontrolować zapasy, ograniczać marnowanie żywności oraz łatwo planować zakupy i posiłki.\nGłówne funkcje\nInwentarz spiżarni, lista zakupów, historia, przepisy i dania, powiadomienia lokalne, lokalne kopie zapasowe oraz ustawienia języka, wyglądu i dźwięków.\nKorzyści\nTwoje dane pozostają na urządzeniu, aplikacja działa bez internetu i pomaga szybko zdecydować, co kupić lub ugotować.\nWersja\nWersja 1.0.0 - Stworzona przez Innovatech';

  @override
  String get aboutInnovatechCopy =>
      'Kim jesteśmy\nInnovatech tworzy aplikacje, platformy i rozwiązania cyfrowe w Baní, Peravia, Republika Dominikańska.\nMisja\nTworzenie przydatnych, dostępnych i niezawodnych rozwiązań cyfrowych ułatwiających codzienne zadania.\nWizja\nPrzybliżanie technologii większej liczbie osób dzięki prostym produktom dopasowanym do ich potrzeb.\nUsługi\nTworzenie oprogramowania, aplikacje mobilne, platformy webowe i rozwiązania cyfrowe.\nKontakt\nE-mail: innovatech.1801@gmail.com | Strona: https://innovatech1801.netlify.app/\nWersje i wsparcie\nOdwiedź oficjalną stronę, aby sprawdzić wersje, wsparcie i kanały kontaktu. Powiązana licencja handlowa jest nieformalną identyfikacją gospodarczą i nie stanowi licencji rządowej ani rejestru handlowego.';

  @override
  String get innovatechLinkLabels =>
      'Oficjalna strona\nPolityka prywatności\nWarunki\nNota prawna\nLicencja handlowa (identyfikacja nieformalna)';

  @override
  String get noteLabel => 'Notatka';

  @override
  String get noteOptional => 'Opcjonalnie';

  @override
  String get noteSemanticLabel => 'Notatka, opcjonalnie';

  @override
  String noteCounter(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String noteTooLong(int max) {
    return 'Notatka nie może przekraczać $max znaków.';
  }

  @override
  String get editItem => 'Edytuj produkt';

  @override
  String get shareShoppingList => 'Udostępnij listę zakupów';

  @override
  String get quickAddWithNote => 'Dodaj z notatką';

  @override
  String get addNote => 'Dodaj notatkę';

  @override
  String get faqCopy =>
      'Jak dodać produkty?\nW Spiżarni dotknij Dodaj i uzupełnij nazwę, kategorię, ilość oraz jednostkę.\nJak zapisać zakupy?\nW Zakupach zaznacz kupione artykuły lub użyj historii do sprawdzenia zapisanych zakupów.\nJak utworzyć kategorie?\nPodczas tworzenia lub edycji produktu wybierz dostępną kategorię najlepiej go opisującą.\nJak przenieść produkty?\nEdytuj produkt i zmień lokalizację lub ilość albo sprawdź Ruchy w Spiżarni.\nJak przywrócić dane?\nPrzejdź do Ustawienia > Kopie zapasowe i użyj Przywróć kopię dla pliku .alacena.';

  @override
  String get privacyCopy =>
      'Zarządzanie zapasami\nAlacena przechowuje zapasy, zakupy i notatki lokalnie, aby ułatwić zarządzanie spiżarnią.\nPrzechowywane dane\nAplikacja może zapisywać na urządzeniu nazwy produktów, ilości, kategorie, zdjęcia, notatki i ustawienia.\nKopie zapasowe\nMożesz tworzyć lokalne kopie .alacena. Opuszczają one urządzenie tylko wtedy, gdy zdecydujesz się je wyeksportować.\nSynchronizacja\nTa wersja nie synchronizuje danych w chmurze ani nie przesyła ich na serwery Innovatech.\nStrona i wsparcie Innovatech\nJeśli kontaktujesz się z Innovatech przez stronę lub e-mail, obowiązuje polityka prywatności tego kanału.';

  @override
  String get termsCopy =>
      'Korzystanie z aplikacji\nAlacena jest udostępniana do osobistego, lokalnego zarządzania zapasami, zakupami i przepisami w sposób zgodny z prawem i odpowiedzialny.\nPamięć lokalna\nDane są zapisywane lokalnie na urządzeniu. Użytkownik odpowiada za bezpieczeństwo urządzenia i wyeksportowanych kopii.\nSynchronizacja\nObecna wersja nie synchronizuje danych w chmurze ani nie wysyła automatycznie stanu spiżarni.\nOdpowiedzialność za dane\nPrzed przygotowaniem lub spożyciem zawsze sprawdzaj terminy ważności, alergeny i świeżość żywności.\nWłasność intelektualna i zmiany\nMarka, projekt i oprogramowanie Alacena należą do Innovatech lub licencjodawców. Innovatech może aktualizować aplikację oraz niniejsze warunki.';

  @override
  String get aiDisclosureCopy =>
      'Alacena nie uruchamia modeli sztucznej inteligencji ani nie wysyła danych zapasów do usług AI. Propozycje dań są obliczane lokalnie poprzez porównanie dostępnych składników z porą dnia.\nPodczas tworzenia aplikacji wykorzystano narzędzia AI do pomocy przy programowaniu i redagowaniu treści. Innovatech odpowiada za weryfikację oprogramowania i publikowanych treści. Przepisy mają charakter informacyjny; sprawdzaj składniki, alergeny, daty ważności i zasady bezpiecznego przygotowania.';

  @override
  String externalLinkFailed(String url) {
    return 'Nie udało się otworzyć linku: $url';
  }

  @override
  String get notifications => 'Powiadomienia';

  @override
  String get noPendingNotifications =>
      'Brak oczekujących przypomnień o ważności.';

  @override
  String expiredDate(String date) {
    return 'Wygasło $date';
  }

  @override
  String get backupFrequency => 'Częstotliwość automatycznych kopii';

  @override
  String get backupNever => 'Nigdy';

  @override
  String get backupDaily => 'Codziennie';

  @override
  String get backupWeekly => 'Co tydzień';

  @override
  String get backupMonthly => 'Co miesiąc';

  @override
  String get backupEveryThreeMonths => 'Co 3 miesiące';

  @override
  String backupEveryNDays(int days) {
    return 'Co $days dni';
  }

  @override
  String get backupCustomDays => 'Liczba dni między kopiami';

  @override
  String get backupLast => 'Ostatnia kopia';

  @override
  String get backupNext => 'Następna kopia';

  @override
  String get retry => 'Ponów próbę';

  @override
  String get dishDescriptionTitle => 'Opis';

  @override
  String get dishIngredientsTitle => 'Składniki';

  @override
  String get dishRecipeTitle => 'Przepis';

  @override
  String get locrioVariantsTitle => 'Warianty Locrio';

  @override
  String get baseRecipeTitle => 'Przepis bazowy';

  @override
  String get relatedRecipesTitle => 'Powiązane przepisy';

  @override
  String get variantLabel => 'Wariant';

  @override
  String get backupCustomRange => 'Podaj liczbę od 1 do 365.';

  @override
  String get backupRetentionWarning =>
      'Po osiągnięciu limitu najstarsza kopia automatyczna zostanie usunięta automatycznie.';

  @override
  String backupRetentionDeleteConfirm(int count) {
    return 'Powyżej nowego limitu jest $count prawidłowych kopii automatycznych. Usunąć $count najstarszych? Eksporty ręczne i kopie sprzed przywracania pozostaną nienaruszone.';
  }

  @override
  String backupRetentionEvent(String date, int count) {
    return 'Kopia z dnia $date została usunięta z powodu limitu $count.';
  }

  @override
  String get shareRecipe => 'Udostępnij przepis';

  @override
  String get purchaseHistory => 'Historia zakupów';

  @override
  String get purchaseHistoryEmpty => 'Brak zakupów w historii.';

  @override
  String get purchaseReversalPrompt =>
      'Cofnąć ten zakup i przywrócić produkt na listę?';

  @override
  String get purchaseReversalConflict =>
      'Nie można cofnąć zakupu, ponieważ stan zapasów uległ zmianie. Dane nie zostały zmienione.';

  @override
  String get purchaseReversalSuccess =>
      'Zakup cofnięto, a produkt wrócił na listę.';

  @override
  String get deletePurchasePrompt => 'Czy usunąć ten wpis zakupu?';

  @override
  String get newRecipe => 'Nowy przepis';

  @override
  String get recipeNameSemantic => 'Nazwa przepisu, wymagana';

  @override
  String get recipeDescriptionLimit => 'Maksymalnie 500 znaków';

  @override
  String get recipeMealTypes => 'Pora posiłku';

  @override
  String get recipeServings => 'Porcje';

  @override
  String get recipePrepTime => 'Przygotowanie (min)';

  @override
  String get recipeCookTime => 'Gotowanie (min)';

  @override
  String get recipeDifficulty => 'Poziom trudności';

  @override
  String get recipeEasy => 'Łatwy';

  @override
  String get recipeMedium => 'Średni';

  @override
  String get recipeHard => 'Trudny';

  @override
  String get favoriteRecipe => 'Ulubiony';

  @override
  String get recipeFindIngredient => 'Znajdź składnik';

  @override
  String get recipeIngredientQuantity => 'Ilość';

  @override
  String get recipeAtTaste => 'Do smaku';

  @override
  String get recipeStepLimit => 'Każdy krok musi mieć od 1 do 500 znaków.';

  @override
  String get recipeNoteLimit => 'Maksymalnie 1000 znaków';

  @override
  String get recipeBreakfast => 'Śniadanie';

  @override
  String get recipeLunch => 'Obiad';

  @override
  String get recipeDinner => 'Kolacja';

  @override
  String get recipeAnytime => 'Dowolna pora';

  @override
  String get recipeDraftQuestion =>
      'Znaleziono zapisany szkic. Kontynuować edycję?';

  @override
  String get recipeContinueDraft => 'Kontynuuj edycję';

  @override
  String get recipeDiscardDraft => 'Odrzuć szkic';

  @override
  String get recipeDiscardChanges => 'Odrzucić zmiany?';

  @override
  String recipeSimilarPrompt(String name) {
    return 'Czy chodziło o «$name»?';
  }

  @override
  String get recipeNameDuplicatePrompt =>
      'Masz już przepis o tej nazwie. Zapisać mimo to?';

  @override
  String get recipeSaveFailed =>
      'Nie udało się zapisać przepisu. Spróbuj ponownie.';

  @override
  String get recipeLoadFailed => 'Nie udało się wczytać przepisu.';

  @override
  String get recipeIngredientLimit => 'Maksymalnie 60 składników.';

  @override
  String get moveUp => 'Przesuń w górę';

  @override
  String get moveDown => 'Przesuń w dół';

  @override
  String get recipeAliases => 'Inne nazwy, rozdzielone przecinkami';

  @override
  String get recipeSaved => 'Przepis zapisany.';

  @override
  String get recipeDraftTitle => 'Szkic przepisu';

  @override
  String get recipeCreateIngredient => 'Utwórz składnik';

  @override
  String get recipeDefaultUnit => 'Domyślna jednostka';

  @override
  String get recipeNameDuplicate => 'Taka nazwa przepisu już istnieje';

  @override
  String get recipeAddIngredient => 'Dodaj składnik';

  @override
  String get recipeAddStep => 'Dodaj krok';

  @override
  String get recipeUnsavedQuestion =>
      'Zmiany zostaną zapisane jako lokalny szkic.';

  @override
  String get recipeEdit => 'Edytuj przepis';

  @override
  String get favoritesOnly => 'Tylko ulubione';

  @override
  String get noFavoriteDishes => 'Nie masz jeszcze ulubionych dań.';

  @override
  String get allFilter => 'Wszystkie';

  @override
  String get breakfastFilter => 'Śniadanie';

  @override
  String get lunchFilter => 'Obiad';

  @override
  String get snackFilter => 'Przekąska';

  @override
  String get dinnerFilter => 'Kolacja';

  @override
  String get drinksFilter => 'Napoje';

  @override
  String get dessertsFilter => 'Desery';

  @override
  String get snacksFilter => 'Przekąski';

  @override
  String get close => 'Zamknij';

  @override
  String get edit => 'Edytuj';

  @override
  String get expirationLabel => 'Termin ważności';

  @override
  String get pantrySingleProduct => '1 zapisany produkt';

  @override
  String pantryMultipleProducts(int count) {
    return 'Zapisane produkty: $count';
  }

  @override
  String pantryFilteredCount(int shown, int total) {
    return 'Wyświetlono $shown z $total';
  }

  @override
  String get pantrySearchHint =>
      'Szukaj po nazwie, kategorii, miejscu lub notatce';

  @override
  String get clearSearch => 'Wyczyść wyszukiwanie';

  @override
  String get filtersLabel => 'Filtry';

  @override
  String get clearFilters => 'Wyczyść filtry';

  @override
  String get filterExpired => 'Przeterminowane';

  @override
  String get filterExpiringSoon => 'Wkrótce wygasa';

  @override
  String get filterNoExpiration => 'Bez terminu ważności';

  @override
  String get quantityAvailable => 'Dostępne (> 1)';

  @override
  String get quantityLow => 'Niski stan (≤ 1)';

  @override
  String get quantityOut => 'Brak';

  @override
  String get noFilterResults =>
      'Żaden produkt nie spełnia bieżących kryteriów.';

  @override
  String get viewPhoto => 'Zobacz zdjęcie';

  @override
  String get zoomReset => 'Resetuj powiększenie';

  @override
  String get imageLoadFailed => 'Nie udało się wczytać obrazu.';

  @override
  String get recommendedDrinkTitle => 'Polecany napój';

  @override
  String get recommendedDishTitle => 'Polecane danie';

  @override
  String get pairingReasonCitrusSavory =>
      'Cytrusowa kwasowość i świeżość równoważą wyraziste i smażone dania.';

  @override
  String get pairingReasonCitrusSeafood =>
      'Cytrusowe nuty podkreślają świeżość ryb i owoców morza.';

  @override
  String get pairingReasonWarmBreakfast =>
      'Ciepłe, prażone nuty świetnie komponują się ze śniadaniem i przekąskami.';

  @override
  String get pairingReasonWarmDessert =>
      'Rozgrzewający, kremowy charakter harmonizuje z tradycyjnymi deserami.';

  @override
  String get pairingReasonHerbalLight =>
      'Ziołowe, łagodne nuty uzupełniają lekkie dania i ciepłe zupy.';

  @override
  String get pairingReasonSmoothieSavory =>
      'Kremowa słodycz owoców przyjemnie kontrastuje ze słonymi przekąskami.';

  @override
  String get pairingReasonEarthyBalanced =>
      'Wnosi naturalną świeżość i łagodny kontrast do zbilansowanych posiłków.';

  @override
  String get pairingReasonFestiveRoast =>
      'Korzenne nuty wzbogacają tradycyjne desery i pieczone mięsa.';

  @override
  String get pairingReasonGeneral =>
      'Orzeźwiające i wyważone połączenie do tego dania.';

  @override
  String recipeMinutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get idealDish => 'Idealne danie';

  @override
  String get idealDishSubtitle => 'Najlepsze dopasowanie do Twojej spiżarni';

  @override
  String get randomDishTitle => 'Losowe danie';

  @override
  String get randomDishSubtitle => 'Zaskocz się losową propozycją';

  @override
  String get toastMarkedBought => 'Oznaczono jako kupione';

  @override
  String get toastShoppingDeleted => 'Artykuł usunięty';

  @override
  String get toastPantryAdded => 'Dodano artykuł do spiżarni';

  @override
  String get toastPantryDeleted => 'Usunięto artykuł ze spiżarni';

  @override
  String get toastChangesSaved => 'Zmiany zapisane';

  @override
  String get toastShoppingAdded => 'Dodano artykuł do listy zakupów';

  @override
  String get toastIngredientsAdded => 'Składniki dodane do listy zakupów';

  @override
  String get toastMarkedOutOfStock => 'Oznaczono jako wyczerpane';

  @override
  String get toastRecipeDeleted => 'Przepis usunięty';

  @override
  String get toastActionFailed => 'Nie udało się ukończyć akcji';

  @override
  String get contextViewDetails => 'Zobacz szczegóły';

  @override
  String get contextEditInfo => 'Edytuj informacje';

  @override
  String get contextEditQuantity => 'Edytuj ilość';

  @override
  String get contextUpdateInfo => 'Aktualizuj informacje';

  @override
  String get contextMarkOutOfStock => 'Oznacz jako wyczerpane';

  @override
  String get contextMarkBought => 'Oznacz jako kupione';

  @override
  String get contextAddToShopping => 'Dodaj do listy zakupów';

  @override
  String get contextAddToPantry => 'Dodaj do spiżarni';

  @override
  String get contextViewRecipe => 'Zobacz pełny przepis';

  @override
  String get contextAddFavorite => 'Dodaj do ulubionych';

  @override
  String get contextRemoveFavorite => 'Usuń z ulubionych';

  @override
  String get contextAddIngredientsToShopping => 'Dodaj składniki do listy';

  @override
  String get contextShare => 'Udostępnij';

  @override
  String get contextViewInfo => 'Zobacz informacje';

  @override
  String get variantsTitle => 'Warianty';

  @override
  String get shoppingSearchHint =>
      'Szukaj po nazwie, kategorii, jednostce lub notatce';

  @override
  String get filterPending => 'Oczekujące';

  @override
  String get filterBought => 'Kupione';

  @override
  String get filterToday => 'Dzisiaj';

  @override
  String get filterLast7Days => 'Ostatnie 7 dni';

  @override
  String get filterOlder => 'Starsze';

  @override
  String get noShoppingFilterResults =>
      'Żaden artykuł nie pasuje do wyszukiwania ani filtrów.';

  @override
  String get shoppingSingleItem => '1 pozycja na liście';

  @override
  String shoppingMultipleItems(int count) {
    return '$count pozycji na liście';
  }

  @override
  String get generalSettings => 'Ustawienia ogólne';

  @override
  String get legalAndSupport => 'Informacje prawne i wsparcie';

  @override
  String get appliancesTitle => 'Sprzęt kuchenny';

  @override
  String get appliancesDescription =>
      'Zarządzaj sprzętem kuchennym i otrzymuj dopasowane propozycje przepisów.';

  @override
  String get soundsTitle => 'Dźwięki';

  @override
  String get creditsTitle => 'Podziękowania';

  @override
  String get legalHubTitle => 'Centrum prawne i podziękowania';

  @override
  String get openSourceLicensesTitle => 'Licencje open source';

  @override
  String get usageGuideTitle => 'Przewodnik użytkownika';

  @override
  String get contactSupportTitle => 'Kontakt i wsparcie';

  @override
  String get backupsTitle => 'Kopie zapasowe';

  @override
  String get innovatechTermsTitle => 'Warunki Innovatech';

  @override
  String get innovatechPrivacyTitle => 'Prywatność Innovatech';

  @override
  String get deviceDataPrivacyNote =>
      'Twoje dane pozostają na urządzeniu. Możesz wyeksportować bazę danych i powiązane zdjęcia.';

  @override
  String get searchFoodHint => 'Szukaj produktu...';

  @override
  String get withPhotoFilter => 'Ze zdjęciem';

  @override
  String get missingFirstSort => 'Brakujące najpierw';

  @override
  String get noResultsLabel => 'Brak wyników';

  @override
  String get selectOptionLabel => 'Wybierz opcję';

  @override
  String get searchOptionHint => 'Szukaj opcji...';
}
