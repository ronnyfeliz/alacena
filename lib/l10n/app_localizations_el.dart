// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Modern Greek (`el`).
class AppLocalizationsEl extends AppLocalizations {
  AppLocalizationsEl([String locale = 'el']) : super(locale);

  @override
  String get appName => 'Alacena';

  @override
  String get home => 'Αρχική';

  @override
  String get pantry => 'Τροφοθήκη';

  @override
  String get shopping => 'Αγορές';

  @override
  String get dishes => 'Πιάτα';

  @override
  String get settings => 'Ρυθμίσεις';

  @override
  String get addItem => 'Προσθήκη είδους';

  @override
  String get emptyPantry => 'Η τροφοθήκη σας είναι άδεια.';

  @override
  String get randomDish => 'Τυχαίο πιάτο';

  @override
  String get available => 'Υπάρχει';

  @override
  String get missing => 'Λείπει';

  @override
  String get addMissing => 'Προσθήκη ελλειπόντων υλικών στη λίστα';

  @override
  String get theme => 'Θέμα';

  @override
  String get language => 'Γλώσσα';

  @override
  String get system => 'Σύστημα';

  @override
  String get light => 'Φωτεινό';

  @override
  String get dark => 'Σκούρο';

  @override
  String get save => 'Αποθήκευση';

  @override
  String get cancel => 'Ακύρωση';

  @override
  String get delete => 'Διαγραφή';

  @override
  String get undo => 'Αναίρεση';

  @override
  String get shareDiagnosticLog => 'Κοινοποίηση αρχείου καταγραφής σφαλμάτων';

  @override
  String get bought => 'Αγοράστηκε';

  @override
  String get itemName => 'Όνομα';

  @override
  String get inputNameRequired => 'Εισαγάγετε ένα όνομα.';

  @override
  String inputNameMin(int min) {
    return 'Το όνομα πρέπει να έχει τουλάχιστον $min χαρακτήρες.';
  }

  @override
  String inputNameMax(int max) {
    return 'Το όνομα δεν μπορεί να υπερβαίνει τους $max χαρακτήρες.';
  }

  @override
  String get inputNameNeedsLetter =>
      'Εισαγάγετε έγκυρο όνομα με τουλάχιστον ένα γράμμα.';

  @override
  String get inputQuantityRequired => 'Εισαγάγετε ποσότητα.';

  @override
  String get inputQuantityInvalid => 'Εισαγάγετε έγκυρο αριθμό, π.χ. 2 ή 2,5.';

  @override
  String get inputQuantityPositive =>
      'Η ποσότητα πρέπει να είναι μεγαλύτερη από 0.';

  @override
  String inputQuantityMax(int max) {
    return 'Η ποσότητα δεν μπορεί να υπερβαίνει το $max.';
  }

  @override
  String inputQuantityPrecision(int n) {
    return 'Αυτή η μονάδα επιτρέπει έως $n δεκαδικά ψηφία.';
  }

  @override
  String get inputUnitRequired => 'Επιλέξτε μονάδα.';

  @override
  String inputUnitUnsupported(String unit) {
    return 'Η μονάδα $unit δεν είναι συμβατή με αυτό το προϊόν.';
  }

  @override
  String get inputDateTooFar =>
      'Η ημερομηνία δεν μπορεί να είναι πέρα από 10 χρόνια.';

  @override
  String get inputExpiredWarning => 'Αυτό το προϊόν έχει ήδη λήξει.';

  @override
  String inputIntegerRange(int min, int max) {
    return 'Εισαγάγετε αριθμό από $min έως $max.';
  }

  @override
  String get inputPhotoUnsupported =>
      'Μη υποστηριζόμενη μορφή. Χρησιμοποιήστε JPG, PNG ή WebP.';

  @override
  String inputPhotoTooLarge(int max) {
    return 'Η εικόνα υπερβαίνει το μέγιστο μέγεθος των $max MB.';
  }

  @override
  String get inputPhotoUnreadable =>
      'Δεν ήταν δυνατή η ανάγνωση της εικόνας. Επιλέξτε άλλη.';

  @override
  String get inputReviewFields => 'Ελέγξτε τα επισημασμένα πεδία.';

  @override
  String get duplicateTitle => 'Υπάρχει ήδη προϊόν με την ίδια συσκευασία.';

  @override
  String get duplicateSum => 'Προσθήκη στο υπάρχον';

  @override
  String get duplicateSeparate => 'Δημιουργία ξεχωριστά';

  @override
  String get openSettings => 'Άνοιγμα ρυθμίσεων';

  @override
  String get inputPhotoPermission =>
      'Η άδεια είναι απενεργοποιημένη. Επιτρέψτε την πρόσβαση από τις ρυθμίσεις.';

  @override
  String get category => 'Κατηγορία';

  @override
  String get quantity => 'Ποσότητα';

  @override
  String get location => 'Τοποθεσία';

  @override
  String get faq => 'Συχνές ερωτήσεις';

  @override
  String get terms => 'Όροι και προϋποθέσεις';

  @override
  String get privacy => 'Πολιτική απορρήτου';

  @override
  String get aboutAlacena => 'Σχετικά με το Alacena';

  @override
  String get aboutInnovatech => 'Σχετικά με την Innovatech';

  @override
  String get noRecipes => 'Δεν υπάρχουν πιάτα για αυτή την ώρα.';

  @override
  String get freeOffline =>
      'Δωρεάν, χωρίς διαφημίσεις και λειτουργεί εκτός σύνδεσης.';

  @override
  String homeSummary(String count) {
    return 'Η κουζίνα σου, οργανωμένη όπως θέλεις. $count είδη στο σπίτι.';
  }

  @override
  String get pantryDescription => 'Δες και οργάνωσε τα τρόφιμά σου.';

  @override
  String get shoppingDescription =>
      'Σημείωσε όσα χρειάζεσαι και πρόσθεσέ τα στο ντουλάπι.';

  @override
  String get dishIdeasDescription =>
      'Δομινικανές ιδέες με όσα έχεις στο σπίτι.';

  @override
  String get informationDescription => 'Πληροφορίες, βοήθεια και όροι.';

  @override
  String get quickRegistration => 'Γρήγορη καταχώριση';

  @override
  String get unitOptional => 'Μονάδα';

  @override
  String get chooseGallery => 'Επιλογή από τη συλλογή';

  @override
  String get takePhoto => 'Λήψη φωτογραφίας';

  @override
  String get addPhoto => 'Προσθήκη φωτογραφίας';

  @override
  String get addPhotoOptional => 'Προσθήκη φωτογραφίας (προαιρετικό)';

  @override
  String get photoSelected => 'Επιλέχθηκε φωτογραφία';

  @override
  String expirationDate(String date) {
    return 'Λήγει στις $date';
  }

  @override
  String get addExpirationOptional =>
      'Προσθήκη ημερομηνίας λήξης (προαιρετικό)';

  @override
  String get emptyShopping => 'Η λίστα αγορών είναι κενή.';

  @override
  String get assumedBasicsTitle => 'Βασικά υλικά που θεωρούνται διαθέσιμα';

  @override
  String get assumedBasicsDescription =>
      'Τα ενεργοποιημένα υλικά θεωρούνται διαθέσιμα στις προτάσεις, ακόμη κι αν δεν έχουν καταχωριστεί στο ντουλάπι.';

  @override
  String get dishTimeDescription => 'Με βάση τα υλικά και την ώρα της ημέρας';

  @override
  String get onlyOneMissing => 'Λείπει μόνο 1 υλικό';

  @override
  String matchPercentage(int percent) {
    return '$percent% αντιστοιχία';
  }

  @override
  String get optionalIngredient => 'Προαιρετικό';

  @override
  String get expirationNotificationTitle => 'Alacena: έλεγξε τα τρόφιμά σου';

  @override
  String expirationNotificationBody(String name) {
    return 'Το $name λήγει σήμερα.';
  }

  @override
  String get expirationChannelName => 'Υπενθυμίσεις λήξης';

  @override
  String get expirationChannelDescription =>
      'Τοπικές υπενθυμίσεις για ημερομηνίες λήξης τροφίμων.';

  @override
  String loadingFailed(String error) {
    String _temp0 = intl.Intl.selectLogic(error, {'other': ''});
    return '$_temp0Δεν ήταν δυνατή η φόρτωση αυτών των πληροφοριών. Δοκιμάστε ξανά.';
  }

  @override
  String get categoryGroceries => 'Τρόφιμα';

  @override
  String get categoryMeat => 'Κρέας';

  @override
  String get categoryDairy => 'Γαλακτοκομικά';

  @override
  String get categoryGrains => 'Δημητριακά';

  @override
  String get categorySpices => 'Μπαχαρικά';

  @override
  String get categoryCondiments => 'Καρυκεύματα';

  @override
  String get categoryBeverages => 'Ποτά';

  @override
  String get categoryCleaning => 'Καθαριστικά';

  @override
  String get categoryOther => 'Άλλα';

  @override
  String get backupCopy =>
      'Επαναφορά αντιγράφου\nΗμερομηνία: [%date%] - Σχήμα: [%schema%] - [%photoSummary%] Αυτό θα αντικαταστήσει τα τρέχοντα δεδομένα της Alacena. Αν αποτύχει ο τελικός έλεγχος, θα επαναφερθεί η προηγούμενη βάση δεδομένων αν είναι δυνατόν.\nΦωτογραφίες που περιλαμβάνονται: [%count%].\nΑυτό το παλαιότερο αντίγραφο δεν περιέχει φωτογραφίες.\nΑντίγραφα ασφαλείας\nΤα αντίγραφα δημιουργούνται και αποθηκεύονται τοπικά. Το αυτόματο αντίγραφο διατηρείται στον ιδιωτικό χώρο της εφαρμογής· εξαγάγετέ το για αποθήκευση εκτός συσκευής. Το Android αποφασίζει πότε εκτελούνται οι αυτόματες εργασίες.\nΑυτόματο αντίγραφο\nΤελευταίο αυτόματο αντίγραφο\nΣφάλμα: [%error%]\nΔεν έχει ολοκληρωθεί ακόμα αυτόματο αντίγραφο ασφαλείας.\nΣυχνότητα\nΚαθημερινά\nΕβδομαδιαία\nΑυτόματα αντίγραφα προς διατήρηση\nΔημιουργία και εξαγωγή αντιγράφου\nΕπαναφορά αντιγράφου\nΤα αντίγραφα περιλαμβάνουν τη βάση δεδομένων και τις αποθηκευμένες φωτογραφίες. Διατηρούνται αυτόματα αντίγραφα έως το επιλεγμένο όριο, μαζί με έως πέντε χειροκίνητες εξαγωγές. Η απεγκατάσταση ενδέχεται να διαγράψει όλα τα τοπικά αντίγραφα.\nΤο αρχείο δεν είναι έγκυρο ή υπερβαίνει τα 64 MB.\nΔεν ήταν δυνατό το άνοιγμα του επιλογέα αρχείων: [%error%]\nΔεν ήταν δυνατή η ανάγνωση του αρχείου: [%error%]\nΤο αντίγραφο ασφαλείας δεν είναι έγκυρο: [%error%]\nΔεν ήταν δυνατή η επαναφορά του αντιγράφου: [%error%]\nΤο αντίγραφο ασφαλείας επαναφέρθηκε επιτυχώς.\nΔεν ήταν δυνατή η δημιουργία αντιγράφου: [%error%]\nΤο αντίγραφο δημιουργήθηκε. Φυλάξτε το σε ασφαλές μέρος.\nΔεν ήταν δυνατή η ενημέρωση του αυτόματου προγράμματος: [%error%]\nΕπαναφορά\nΑντίγραφο Alacena';

  @override
  String get soundCopy =>
      'Δεν ήταν δυνατή η φόρτωση ρυθμίσεων ήχου.\nΗχητικά εφέ\nΑποτυχία αποθήκευσης: [%error%]\nΈνταση εφέ';

  @override
  String get infoCopy =>
      'Αναπτύχθηκε από την Innovatech\nΕπίσημο λογότυπο Alacena\nΝομικές πληροφορίες\nΧρήση τεχνητής νοημοσύνης\nΣυντελεστές\nΆδειες ανοιχτού κώδικα\nΠροβολή περιλαμβανόμενων αδειών\nΔείτε τις άδειες των Flutter, Dart και των εξαρτήσεων της Alacena.\nΕμφάνιση αδειών\nΈκδοση 1.0.0 - Αναπτύχθηκε από την Innovatech\nΣε περίπτωση ασυμφωνίας υπερισχύει η ισπανική έκδοση.\nΔιαβάστε την πλήρη έκδοση στον ιστό\nΕυχαριστίες και πηγές';

  @override
  String get aboutAlacenaCopy =>
      'Τι είναι η Alacena\nΗ Alacena είναι μια δωρεάν εφαρμογή εκτός σύνδεσης, χωρίς διαφημίσεις, για την οργάνωση του ντουλαπιού, των αγορών και των δομινικανών πιάτων από τη συσκευή σας.\nΣτόχος\nΝα βοηθά τις οικογένειες να παρακολουθούν τι διαθέτουν, να μειώνουν τη σπατάλη και να προγραμματίζουν εύκολα αγορές και γεύματα.\nΚύριες λειτουργίες\nΑπόθεμα ντουλαπιού, λίστα αγορών, ιστορικό, συνταγές/πιάτα, τοπικές ειδοποιήσεις, τοπικά αντίγραφα ασφαλείας και ρυθμίσεις γλώσσας, εμφάνισης και ήχων.\nΟφέλη\nΤα δεδομένα σας παραμένουν στη συσκευή, λειτουργεί χωρίς διαδίκτυο και σας βοηθά να αποφασίζετε γρήγορα τι να αγοράσετε ή να μαγειρέψετε.\nΈκδοση\nΈκδοση 1.0.0 - Αναπτύχθηκε από την Innovatech';

  @override
  String get aboutInnovatechCopy =>
      'Ποιοι είμαστε\nΗ Innovatech αναπτύσσει εφαρμογές, πλατφόρμες και ψηφιακές λύσεις από το Baní, Peravia, Δομινικανή Δημοκρατία.\nΑποστολή\nΝα δημιουργούμε χρήσιμες, προσβάσιμες και αξιόπιστες ψηφιακές λύσεις που διευκολύνουν τις καθημερινές εργασίες.\nΌραμα\nΝα φέρουμε την τεχνολογία πιο κοντά σε περισσότερους ανθρώπους μέσα από απλά προϊόντα προσαρμοσμένα στις ανάγκες τους.\nΥπηρεσίες\nΑνάπτυξη λογισμικού, εφαρμογές κινητών, διαδικτυακές πλατφόρμες και ψηφιακές λύσεις.\nΕπικοινωνία\nEmail: innovatech.1801@gmail.com | Ιστότοπος: https://innovatech1801.netlify.app/\nΕκδόσεις και υποστήριξη\nΕπισκεφθείτε τον επίσημο ιστότοπο για εκδόσεις, υποστήριξη και κανάλια επικοινωνίας. Η συνδεδεμένη εμπορική άδεια αποτελεί άτυπη εμπορική αναγνώριση και δεν συνιστά κρατική άδεια ούτε εμπορικό μητρώο.';

  @override
  String get innovatechLinkLabels =>
      'Επίσημος ιστότοπος\nΠολιτική απορρήτου\nΌροι χρήσης\nΝομική σημείωση\nΕμπορική άδεια (άτυπη ταυτοποίηση)';

  @override
  String get noteLabel => 'Σημείωση';

  @override
  String get noteOptional => 'Προαιρετικό';

  @override
  String get noteSemanticLabel => 'Σημείωση, προαιρετικό';

  @override
  String noteCounter(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String noteTooLong(int max) {
    return 'Η σημείωση δεν μπορεί να υπερβαίνει τους $max χαρακτήρες.';
  }

  @override
  String get editItem => 'Επεξεργασία στοιχείου';

  @override
  String get shareShoppingList => 'Κοινοποίηση λίστας αγορών';

  @override
  String get quickAddWithNote => 'Προσθήκη με σημείωση';

  @override
  String get addNote => 'Προσθήκη σημείωσης';

  @override
  String get faqCopy =>
      'Πώς προσθέτω προϊόντα;\nΑπό το Ντουλάπι πατήστε Προσθήκη και συμπληρώστε όνομα, κατηγορία, ποσότητα και μονάδα.\nΠώς καταχωρώ αγορές;\nΑπό τις Αγορές σημειώστε τα αγορασμένα είδη ή χρησιμοποιήστε το ιστορικό αγορών.\nΠώς δημιουργώ κατηγορίες;\nΚατά τη δημιουργία ή επεξεργασία προϊόντος επιλέξτε τη διαθέσιμη κατηγορία που ταιριάζει καλύτερα.\nΠώς μετακινώ προϊόντα;\nΕπεξεργαστείτε το προϊόν και ενημερώστε τοποθεσία/ποσότητα ή δείτε τις Κινήσεις στο Ντουλάπι.\nΠώς επαναφέρω δεδομένα;\nΜεταβείτε στις Ρυθμίσεις > Αντίγραφα ασφαλείας και επιλέξτε Επαναφορά αντιγράφου για αρχείο .alacena.';

  @override
  String get privacyCopy =>
      'Διαχείριση αποθέματος\nΗ Alacena αποθηκεύει το απόθεμα, τις αγορές και τις σημειώσεις σας τοπικά για τη διαχείριση του ντουλαπιού.\nΑποθηκευμένα δεδομένα\nΗ εφαρμογή μπορεί να αποθηκεύει στη συσκευή ονόματα προϊόντων, ποσότητες, κατηγορίες, φωτογραφίες, σημειώσεις και ρυθμίσεις.\nΑντίγραφα ασφαλείας\nΜπορείτε να δημιουργείτε τοπικά αντίγραφα .alacena. Αποστέλλονται εκτός συσκευής μόνο αν επιλέξετε εξαγωγή.\nΣυγχρονισμός\nΔεν υπάρχει αυτόματος συγχρονισμός ή αποστολή δεδομένων σε διακομιστές της Innovatech σε αυτή την έκδοση.\nΙστότοπος & υποστήριξη Innovatech\nΑν επικοινωνήσετε με την Innovatech μέσω ιστού/email, ισχύει η πολιτική απορρήτου του αντίστοιχου καναλιού.';

  @override
  String get termsCopy =>
      'Χρήση εφαρμογής\nΗ Alacena παρέχεται για προσωπική/τοπική διαχείριση αποθέματος, αγορών και συνταγών με νόμιμο και υπεύθυνο τρόπο.\nΤοπική αποθήκευση\nΤα δεδομένα αποθηκεύονται τοπικά στη συσκευή σας. Είστε υπεύθυνοι για την προστασία της συσκευής και των εξαγόμενων αντιγράφων.\nΣυγχρονισμός\nΗ τρέχουσα έκδοση δεν συγχρονίζει δεδομένα στο cloud ούτε μεταδίδει αυτόματα το απόθεμά σας.\nΕυθύνη δεδομένων\nΕλέγχετε πάντα ημερομηνίες λήξης, αλλεργίες, κατάσταση τροφίμων και ασφάλεια πριν την κατανάλωση ή παρασκευή.\nΠνευματική ιδιοκτησία και αλλαγές\nΤο εμπορικό σήμα, ο σχεδιασμός και το λογισμικό Alacena ανήκουν στην Innovatech ή στους δικαιοπαρόχους της. Η Innovatech μπορεί να ενημερώνει την εφαρμογή και αυτούς τους όρους.';

  @override
  String get aiDisclosureCopy =>
      'Η Alacena δεν εκτελεί μοντέλα τεχνητής νοημοσύνης ούτε αποστέλλει δεδομένα αποθέματος σε υπηρεσίες AI. Οι προτάσεις πιάτων υπολογίζονται τοπικά συγκρίνοντας τα διαθέσιμα υλικά με την ώρα της ημέρας.\nΚατά την ανάπτυξη χρησιμοποιήθηκαν εργαλεία AI για υποστήριξη προγραμματισμού και συγγραφής. Η Innovatech παραμένει υπεύθυνη για τον έλεγχο του λογισμικού και του δημοσιευμένου περιεχομένου. Οι συνταγές είναι ενημερωτικές· ελέγχετε υλικά, αλλεργίες, ημερομηνίες λήξης και ασφαλή προετοιμασία.';

  @override
  String externalLinkFailed(String url) {
    return 'Δεν ήταν δυνατό το άνοιγμα του συνδέσμου: $url';
  }

  @override
  String get notifications => 'Ειδοποιήσεις';

  @override
  String get noPendingNotifications =>
      'Δεν υπάρχουν εκκρεμείς ειδοποιήσεις λήξης.';

  @override
  String expiredDate(String date) {
    return 'Έληξε $date';
  }

  @override
  String get backupFrequency => 'Συχνότητα αυτόματων αντιγράφων';

  @override
  String get backupNever => 'Ποτέ';

  @override
  String get backupDaily => 'Καθημερινά';

  @override
  String get backupWeekly => 'Εβδομαδιαία';

  @override
  String get backupMonthly => 'Μηνιαία';

  @override
  String get backupEveryThreeMonths => 'Κάθε 3 μήνες';

  @override
  String backupEveryNDays(int days) {
    return 'Κάθε $days ημέρες';
  }

  @override
  String get backupCustomDays => 'Ημέρες μεταξύ αντιγράφων';

  @override
  String get backupLast => 'Τελευταίο αντίγραφο';

  @override
  String get backupNext => 'Επόμενο αντίγραφο';

  @override
  String get retry => 'Δοκιμή ξανά';

  @override
  String get dishDescriptionTitle => 'Περιγραφή';

  @override
  String get dishIngredientsTitle => 'Υλικά';

  @override
  String get dishRecipeTitle => 'Συνταγή';

  @override
  String get locrioVariantsTitle => 'Παραλλαγές Locrio';

  @override
  String get baseRecipeTitle => 'Βασική συνταγή';

  @override
  String get relatedRecipesTitle => 'Σχετικές συνταγές';

  @override
  String get variantLabel => 'Παραλλαγή';

  @override
  String get backupCustomRange => 'Εισάγετε αριθμό από 1 έως 365.';

  @override
  String get backupRetentionWarning =>
      'Όταν συμπληρωθεί το όριο, το παλαιότερο αυτόματο αντίγραφο θα διαγράφεται αυτόματα.';

  @override
  String backupRetentionDeleteConfirm(int count) {
    return 'Υπάρχουν $count έγκυρα αυτόματα αντίγραφα πάνω από το νέο όριο. Διαγραφή των $count παλαιότερων; Οι χειροκίνητες εξαγωγές και τα αντίγραφα ασφαλείας πριν από επαναφορά δεν επηρεάζονται.';
  }

  @override
  String backupRetentionEvent(String date, int count) {
    return 'Το αντίγραφο από $date διαγράφηκε λόγω του ορίου των $count.';
  }

  @override
  String get shareRecipe => 'Κοινοποίηση συνταγής';

  @override
  String get purchaseHistory => 'Ιστορικό αγορών';

  @override
  String get purchaseHistoryEmpty => 'Δεν υπάρχουν ακόμη αγορές στο ιστορικό.';

  @override
  String get purchaseReversalPrompt =>
      'Θέλετε να αναιρέσετε αυτή την αγορά και να προσθέσετε ξανά το προϊόν στη λίστα;';

  @override
  String get purchaseReversalConflict =>
      'Δεν είναι δυνατή η αναίρεση: το απόθεμα άλλαξε μετά την αγορά. Δεν άλλαξαν δεδομένα.';

  @override
  String get purchaseReversalSuccess =>
      'Η αγορά αναιρέθηκε και το προϊόν επέστρεψε στη λίστα.';

  @override
  String get deletePurchasePrompt =>
      'Θέλετε να διαγράψετε αυτή την καταχώριση αγοράς;';

  @override
  String get newRecipe => 'Νέα συνταγή';

  @override
  String get recipeNameSemantic => 'Όνομα συνταγής, υποχρεωτικό';

  @override
  String get recipeDescriptionLimit => 'Έως 500 χαρακτήρες';

  @override
  String get recipeMealTypes => 'Ώρα γεύματος';

  @override
  String get recipeServings => 'Μερίδες';

  @override
  String get recipePrepTime => 'Προετοιμασία (λεπτά)';

  @override
  String get recipeCookTime => 'Μαγείρεμα (λεπτά)';

  @override
  String get recipeDifficulty => 'Δυσκολία';

  @override
  String get recipeEasy => 'Εύκολη';

  @override
  String get recipeMedium => 'Μέτρια';

  @override
  String get recipeHard => 'Δύσκολη';

  @override
  String get favoriteRecipe => 'Αγαπημένη';

  @override
  String get recipeFindIngredient => 'Εύρεση υλικού';

  @override
  String get recipeIngredientQuantity => 'Ποσότητα';

  @override
  String get recipeAtTaste => 'Κατά βούληση';

  @override
  String get recipeStepLimit => 'Κάθε βήμα πρέπει να έχει 1–500 χαρακτήρες.';

  @override
  String get recipeNoteLimit => 'Έως 1000 χαρακτήρες';

  @override
  String get recipeBreakfast => 'Πρωινό';

  @override
  String get recipeLunch => 'Μεσημεριανό';

  @override
  String get recipeDinner => 'Δείπνο';

  @override
  String get recipeAnytime => 'Οποιαδήποτε ώρα';

  @override
  String get recipeDraftQuestion =>
      'Βρέθηκε αποθηκευμένο πρόχειρο. Συνέχιση επεξεργασίας;';

  @override
  String get recipeContinueDraft => 'Συνέχιση επεξεργασίας';

  @override
  String get recipeDiscardDraft => 'Απόρριψη πρόχειρου';

  @override
  String get recipeDiscardChanges => 'Απόρριψη αλλαγών;';

  @override
  String recipeSimilarPrompt(String name) {
    return 'Μήπως εννοούσατε «$name»;';
  }

  @override
  String get recipeNameDuplicatePrompt =>
      'Έχετε ήδη συνταγή με αυτό το όνομα. Αποθήκευση ούτως ή άλλως;';

  @override
  String get recipeSaveFailed =>
      'Δεν ήταν δυνατή η αποθήκευση της συνταγής. Δοκιμάστε ξανά.';

  @override
  String get recipeLoadFailed => 'Δεν ήταν δυνατή η φόρτωση της συνταγής.';

  @override
  String get recipeIngredientLimit => 'Μέγιστο 60 υλικά.';

  @override
  String get moveUp => 'Μετακίνηση πάνω';

  @override
  String get moveDown => 'Μετακίνηση κάτω';

  @override
  String get recipeAliases => 'Εναλλακτικές ονομασίες, χωρισμένες με κόμμα';

  @override
  String get recipeSaved => 'Η συνταγή αποθηκεύτηκε.';

  @override
  String get recipeDraftTitle => 'Πρόχειρο συνταγής';

  @override
  String get recipeCreateIngredient => 'Δημιουργία υλικού';

  @override
  String get recipeDefaultUnit => 'Προεπιλεγμένη μονάδα';

  @override
  String get recipeNameDuplicate => 'Αυτό το όνομα συνταγής υπάρχει ήδη';

  @override
  String get recipeAddIngredient => 'Προσθήκη υλικού';

  @override
  String get recipeAddStep => 'Προσθήκη βήματος';

  @override
  String get recipeUnsavedQuestion =>
      'Οι αλλαγές σας θα αποθηκευτούν ως τοπικό πρόχειρο.';

  @override
  String get recipeEdit => 'Επεξεργασία συνταγής';

  @override
  String get favoritesOnly => 'Μόνο αγαπημένα';

  @override
  String get noFavoriteDishes => 'Δεν έχετε ακόμα αγαπημένα πιάτα.';

  @override
  String get allFilter => 'Όλα';

  @override
  String get breakfastFilter => 'Πρωινό';

  @override
  String get lunchFilter => 'Μεσημεριανό';

  @override
  String get snackFilter => 'Σνακ';

  @override
  String get dinnerFilter => 'Δείπνο';

  @override
  String get drinksFilter => 'Ποτά';

  @override
  String get dessertsFilter => 'Επιδόρπια';

  @override
  String get snacksFilter => 'Ορεκτικά';

  @override
  String get close => 'Κλείσιμο';

  @override
  String get edit => 'Επεξεργασία';

  @override
  String get expirationLabel => 'Ημερομηνία λήξης';

  @override
  String get pantrySingleProduct => '1 καταχωρημένο προϊόν';

  @override
  String pantryMultipleProducts(int count) {
    return '$count καταχωρημένα προϊόντα';
  }

  @override
  String pantryFilteredCount(int shown, int total) {
    return 'Εμφάνιση $shown από $total';
  }

  @override
  String get pantrySearchHint =>
      'Αναζήτηση ανά όνομα, κατηγορία, θέση ή σημείωση';

  @override
  String get clearSearch => 'Εκκαθάριση αναζήτησης';

  @override
  String get filtersLabel => 'Φίλτρα';

  @override
  String get clearFilters => 'Εκκαθάριση φίλτρων';

  @override
  String get filterExpired => 'Ληγμένα';

  @override
  String get filterExpiringSoon => 'Λήγουν σύντομα';

  @override
  String get filterNoExpiration => 'Χωρίς λήξη';

  @override
  String get quantityAvailable => 'Διαθέσιμο (> 1)';

  @override
  String get quantityLow => 'Χαμηλό απόθεμα (≤ 1)';

  @override
  String get quantityOut => 'Εξαντλημένο';

  @override
  String get noFilterResults =>
      'Κανένα προϊόν δεν ταιριάζει με τα τρέχοντα φίλτρα.';

  @override
  String get viewPhoto => 'Προβολή φωτογραφίας';

  @override
  String get zoomReset => 'Επαναφορά ζουμ';

  @override
  String get imageLoadFailed => 'Δεν ήταν δυνατή η φόρτωση της εικόνας.';

  @override
  String get recommendedDrinkTitle => 'Προτεινόμενο ποτό';

  @override
  String get recommendedDishTitle => 'Προτεινόμενο πιάτο';

  @override
  String get pairingReasonCitrusSavory =>
      'Η δροσερή οξύτητα εσπεριδοειδών ισορροπεί πλούσια και τηγανητά πιάτα.';

  @override
  String get pairingReasonCitrusSeafood =>
      'Οι νότες εσπεριδοειδών αναδεικνύουν τη φρεσκάδα ψαριών και θαλασσινών.';

  @override
  String get pairingReasonWarmBreakfast =>
      'Οι ζεστές καβουρδισμένες νότες ταιριάζουν φυσικά με πρωινό και σνακ.';

  @override
  String get pairingReasonWarmDessert =>
      'Η ζεστή και κρεμώδης υφή δένει αρμονικά με παραδοσιακά επιδόρπια.';

  @override
  String get pairingReasonHerbalLight =>
      'Οι βοτανικές και ελαφριές νότες συνοδεύουν όμορφα ελαφριά γεύματα και σούπες.';

  @override
  String get pairingReasonSmoothieSavory =>
      'Η κρεμώδης φρουτώδης γλύκα κάνει ευχάριστη αντίθεση με αλμυρά σνακ.';

  @override
  String get pairingReasonEarthyBalanced =>
      'Προσφέρει φυσική φρεσκάδα και απαλή ισορροπία σε καθημερινά γεύματα.';

  @override
  String get pairingReasonFestiveRoast =>
      'Οι πικάντικες νότες απογειώνουν παραδοσιακά γλυκά και ψητά κρέατα.';

  @override
  String get pairingReasonGeneral =>
      'Δροσιστικός και ισορροπημένος συνδυασμός για αυτό το πιάτο.';

  @override
  String recipeMinutesShort(int minutes) {
    return '$minutes λεπτά';
  }

  @override
  String get idealDish => 'Ιδανικό πιάτο';

  @override
  String get idealDishSubtitle => 'Καλύτερη αντιστοιχία με το ντουλάπι σας';

  @override
  String get randomDishTitle => 'Τυχαίο πιάτο';

  @override
  String get randomDishSubtitle => 'Αφήστε μια τυχαία επιλογή να σας εκπλήξει';

  @override
  String get toastMarkedBought => 'Σημειώθηκε ως αγορασμένο';

  @override
  String get toastShoppingDeleted => 'Το είδος διαγράφηκε';

  @override
  String get toastPantryAdded => 'Προστέθηκε στο ντουλάπι';

  @override
  String get toastPantryDeleted => 'Αφαιρέθηκε από το ντουλάπι';

  @override
  String get toastChangesSaved => 'Οι αλλαγές αποθηκεύτηκαν';

  @override
  String get toastShoppingAdded => 'Προστέθηκε στη λίστα αγορών';

  @override
  String get toastIngredientsAdded => 'Τα υλικά προστέθηκαν στη λίστα αγορών';

  @override
  String get toastMarkedOutOfStock => 'Σημειώθηκε ως εξαντλημένο';

  @override
  String get toastRecipeDeleted => 'Η συνταγή διαγράφηκε';

  @override
  String get toastActionFailed => 'Δεν ήταν δυνατή η ολοκλήρωση της ενέργειας';

  @override
  String get contextViewDetails => 'Προβολή λεπτομερειών';

  @override
  String get contextEditInfo => 'Επεξεργασία πληροφοριών';

  @override
  String get contextEditQuantity => 'Επεξεργασία ποσότητας';

  @override
  String get contextUpdateInfo => 'Ενημέρωση πληροφοριών';

  @override
  String get contextMarkOutOfStock => 'Σήμανση ως εξαντλημένο';

  @override
  String get contextMarkBought => 'Σήμανση ως αγορασμένο';

  @override
  String get contextAddToShopping => 'Προσθήκη στη λίστα αγορών';

  @override
  String get contextAddToPantry => 'Προσθήκη στο ντουλάπι';

  @override
  String get contextViewRecipe => 'Προβολή πλήρους συνταγής';

  @override
  String get contextAddFavorite => 'Προσθήκη στα αγαπημένα';

  @override
  String get contextRemoveFavorite => 'Αφαίρεση από αγαπημένα';

  @override
  String get contextAddIngredientsToShopping => 'Προσθήκη υλικών στη λίστα';

  @override
  String get contextShare => 'Κοινοποίηση';

  @override
  String get contextViewInfo => 'Προβολή πληροφοριών';

  @override
  String get variantsTitle => 'Παραλλαγές';

  @override
  String get shoppingSearchHint =>
      'Αναζήτηση ανά όνομα, κατηγορία, μονάδα ή σημείωση';

  @override
  String get filterPending => 'Εκκρεμή';

  @override
  String get filterBought => 'Αγορασμένα';

  @override
  String get filterToday => 'Σήμερα';

  @override
  String get filterLast7Days => 'Τελευταίες 7 ημέρες';

  @override
  String get filterOlder => 'Παλαιότερα';

  @override
  String get noShoppingFilterResults =>
      'Κανένα είδος δεν ταιριάζει με την αναζήτηση ή τα φίλτρα.';

  @override
  String get shoppingSingleItem => '1 είδος στη λίστα';

  @override
  String shoppingMultipleItems(int count) {
    return '$count είδη στη λίστα';
  }

  @override
  String get generalSettings => 'Γενικές ρυθμίσεις';

  @override
  String get legalAndSupport => 'Νομικά & υποστήριξη';

  @override
  String get appliancesTitle => 'Συσκευές κουζίνας';

  @override
  String get appliancesDescription =>
      'Διαχειριστείτε τις συσκευές κουζίνας σας για εξατομικευμένες ιδέες συνταγών.';

  @override
  String get soundsTitle => 'Ήχοι';

  @override
  String get creditsTitle => 'Συντελεστές';

  @override
  String get legalHubTitle => 'Νομικό κέντρο και συντελεστές';

  @override
  String get openSourceLicensesTitle => 'Άδειες ανοιχτού κώδικα';

  @override
  String get usageGuideTitle => 'Οδηγός χρήσης';

  @override
  String get contactSupportTitle => 'Επικοινωνία και υποστήριξη';

  @override
  String get backupsTitle => 'Αντίγραφα ασφαλείας';

  @override
  String get innovatechTermsTitle => 'Όροι Innovatech';

  @override
  String get innovatechPrivacyTitle => 'Απόρρητο Innovatech';

  @override
  String get deviceDataPrivacyNote =>
      'Τα δεδομένα σας παραμένουν στη συσκευή. Μπορείτε να εξαγάγετε τη βάση δεδομένων και τις συσχετισμένες φωτογραφίες.';

  @override
  String get searchFoodHint => 'Αναζήτηση τροφίμου...';

  @override
  String get withPhotoFilter => 'Με φωτογραφία';

  @override
  String get missingFirstSort => 'Πρώτα όσα λείπουν';

  @override
  String get noResultsLabel => 'Χωρίς αποτελέσματα';

  @override
  String get selectOptionLabel => 'Επιλογή στοιχείου';

  @override
  String get searchOptionHint => 'Αναζήτηση επιλογής...';
}
