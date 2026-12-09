// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Alacena';

  @override
  String get home => 'Accueil';

  @override
  String get pantry => 'Garde-manger';

  @override
  String get shopping => 'Courses';

  @override
  String get dishes => 'Plats';

  @override
  String get settings => 'Paramètres';

  @override
  String get addItem => 'Ajouter un article';

  @override
  String get emptyPantry => 'Votre garde-manger est vide.';

  @override
  String get randomDish => 'Plat au hasard';

  @override
  String get available => 'Disponible';

  @override
  String get missing => 'Manquant';

  @override
  String get addMissing => 'Ajouter les ingrédients manquants à ma liste';

  @override
  String get theme => 'Thème';

  @override
  String get language => 'Langue';

  @override
  String get system => 'Système';

  @override
  String get light => 'Clair';

  @override
  String get dark => 'Sombre';

  @override
  String get save => 'Enregistrer';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get undo => 'Annuler';

  @override
  String get shareDiagnosticLog => 'Partager le journal d’erreurs';

  @override
  String get bought => 'Acheté';

  @override
  String get itemName => 'Nom';

  @override
  String get inputNameRequired => 'Saisissez un nom.';

  @override
  String inputNameMin(int min) {
    return 'Le nom doit contenir au moins $min caractères.';
  }

  @override
  String inputNameMax(int max) {
    return 'Le nom ne peut pas dépasser $max caractères.';
  }

  @override
  String get inputNameNeedsLetter =>
      'Saisissez un nom valide avec au moins une lettre.';

  @override
  String get inputQuantityRequired => 'Saisissez une quantité.';

  @override
  String get inputQuantityInvalid =>
      'Saisissez un nombre valide, par exemple 2 ou 2,5.';

  @override
  String get inputQuantityPositive => 'La quantité doit être supérieure à 0.';

  @override
  String inputQuantityMax(int max) {
    return 'La quantité ne peut pas dépasser $max.';
  }

  @override
  String inputQuantityPrecision(int n) {
    return 'Cette unité accepte au maximum $n décimales.';
  }

  @override
  String get inputUnitRequired => 'Choisissez une unité.';

  @override
  String inputUnitUnsupported(String unit) {
    return 'L’unité $unit n’est pas compatible avec ce produit.';
  }

  @override
  String get inputDateTooFar => 'La date ne peut pas dépasser 10 ans.';

  @override
  String get inputExpiredWarning => 'Ce produit est déjà périmé.';

  @override
  String inputIntegerRange(int min, int max) {
    return 'Saisissez un nombre entre $min et $max.';
  }

  @override
  String get inputPhotoUnsupported =>
      'Format non pris en charge. Utilisez JPG, PNG ou WebP.';

  @override
  String inputPhotoTooLarge(int max) {
    return 'L’image dépasse la taille maximale de $max Mo.';
  }

  @override
  String get inputPhotoUnreadable =>
      'Impossible de lire l’image. Choisissez-en une autre.';

  @override
  String get inputReviewFields => 'Vérifiez les champs signalés.';

  @override
  String get duplicateTitle =>
      'Un produit avec la même présentation existe déjà.';

  @override
  String get duplicateSum => 'Ajouter à l’existant';

  @override
  String get duplicateSeparate => 'Créer séparément';

  @override
  String get openSettings => 'Ouvrir les paramètres';

  @override
  String get inputPhotoPermission =>
      'L’autorisation est désactivée. Ouvrez les paramètres pour autoriser l’accès.';

  @override
  String get category => 'Catégorie';

  @override
  String get quantity => 'Quantité';

  @override
  String get location => 'Emplacement';

  @override
  String get faq => 'Questions fréquentes';

  @override
  String get terms => 'Conditions générales';

  @override
  String get privacy => 'Politique de confidentialité';

  @override
  String get aboutAlacena => 'À propos d’Alacena';

  @override
  String get aboutInnovatech => 'À propos d’Innovatech';

  @override
  String get noRecipes => 'Aucun plat pour cette heure de la journée.';

  @override
  String get freeOffline => 'Gratuit, sans publicité et fonctionne hors ligne.';

  @override
  String homeSummary(String count) {
    return 'Votre cuisine, organisée à votre façon. $count articles chez vous.';
  }

  @override
  String get pantryDescription => 'Consultez et organisez vos aliments.';

  @override
  String get shoppingDescription =>
      'Notez ce dont vous avez besoin et ajoutez-le au garde-manger.';

  @override
  String get dishIdeasDescription =>
      'Des idées dominicaines avec ce que vous avez chez vous.';

  @override
  String get informationDescription => 'Informations, aide et conditions.';

  @override
  String get quickRegistration => 'Saisie rapide';

  @override
  String get unitOptional => 'Unité';

  @override
  String get chooseGallery => 'Choisir dans la galerie';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get addPhoto => 'Ajouter une photo';

  @override
  String get addPhotoOptional => 'Ajouter une photo (facultatif)';

  @override
  String get photoSelected => 'Photo sélectionnée';

  @override
  String expirationDate(String date) {
    return 'Expire le $date';
  }

  @override
  String get addExpirationOptional =>
      'Ajouter une date d\'expiration (facultatif)';

  @override
  String get emptyShopping => 'Votre liste de courses est vide.';

  @override
  String get assumedBasicsTitle => 'Produits de base supposés';

  @override
  String get assumedBasicsDescription =>
      'Les ingrédients activés sont considérés comme disponibles dans les suggestions, même s\'ils ne figurent pas dans le garde-manger.';

  @override
  String get dishTimeDescription =>
      'Selon vos ingrédients et le moment de la journée';

  @override
  String get onlyOneMissing => 'Il ne manque qu\'un seul ingrédient';

  @override
  String matchPercentage(int percent) {
    return '$percent % de compatibilité';
  }

  @override
  String get optionalIngredient => 'Optionnel';

  @override
  String get expirationNotificationTitle => 'Alacena : vérifiez vos aliments';

  @override
  String expirationNotificationBody(String name) {
    return '$name expire aujourd\'hui.';
  }

  @override
  String get expirationChannelName => 'Rappels d\'expiration';

  @override
  String get expirationChannelDescription =>
      'Rappels locaux sur les dates d\'expiration.';

  @override
  String loadingFailed(String error) {
    String _temp0 = intl.Intl.selectLogic(error, {'other': ''});
    return '${_temp0}Impossible de charger ces informations. Réessayez.';
  }

  @override
  String get categoryGroceries => 'Épicerie';

  @override
  String get categoryMeat => 'Viandes';

  @override
  String get categoryDairy => 'Produits laitiers';

  @override
  String get categoryGrains => 'Céréales';

  @override
  String get categorySpices => 'Épices';

  @override
  String get categoryCondiments => 'Condiments';

  @override
  String get categoryBeverages => 'Boissons';

  @override
  String get categoryCleaning => 'Produits ménagers';

  @override
  String get categoryOther => 'Autres';

  @override
  String get backupCopy =>
      'Restaurer la sauvegarde\nDate : [%date%] - Schéma : [%schema%] - [%photoSummary%] Cela remplacera les données actuelles d\'Alacena. En cas d\'échec de la validation finale, la base précédente sera restaurée si possible.\nPhotos incluses : [%count%].\nCette ancienne sauvegarde ne contient pas de photos.\nSauvegardes\nLes sauvegardes sont créées et stockées localement. La sauvegarde automatique est conservée dans le stockage privé de l\'application ; exportez-la pour la conserver hors de l\'appareil. Android gère l\'exécution des tâches automatiques.\nSauvegarde automatique\nDernière sauvegarde automatique\nErreur : [%error%]\nAucune sauvegarde automatique n\'a encore été effectuée.\nFréquence\nQuotidienne\nHebdomadaire\nSauvegardes automatiques à conserver\nCréer et exporter une sauvegarde\nRestaurer une sauvegarde\nLes sauvegardes incluent la base de données et les photos enregistrées dans l\'app. Les sauvegardes automatiques sont conservées selon la limite choisie, avec jusqu\'à cinq exports manuels. La désinstallation peut supprimer toutes les sauvegardes locales.\nLe fichier est invalide ou dépasse 64 Mo.\nImpossible d\'ouvrir le sélecteur de fichiers : [%error%]\nImpossible de lire le fichier : [%error%]\nLa sauvegarde est invalide : [%error%]\nImpossible de restaurer la sauvegarde : [%error%]\nSauvegarde restaurée avec succès.\nImpossible de créer la sauvegarde : [%error%]\nSauvegarde créée. Conservez-la en lieu sûr.\nImpossible de mettre à jour la planification automatique : [%error%]\nRestaurer\nSauvegarde Alacena';

  @override
  String get soundCopy =>
      'Impossible de charger les paramètres audio.\nEffets sonores\nImpossible d\'enregistrer : [%error%]\nVolume des effets';

  @override
  String get infoCopy =>
      'Développée par Innovatech\nLogo officiel d\'Alacena\nInformations légales\nUsage de l\'intelligence artificielle\nCrédits\nLicences open source\nVoir les licences incluses\nConsultez les licences de Flutter, Dart et des dépendances incluses dans Alacena.\nAfficher les licences\nVersion 1.0.0 - Développée par Innovatech\nEn cas de divergence, la version espagnole prévaut.\nLire la version complète sur le web\nCrédits et attributions';

  @override
  String get aboutAlacenaCopy =>
      'Qu\'est-ce qu\'Alacena\nAlacena est une application gratuite, sans publicité et hors ligne pour organiser votre garde-manger, vos courses et vos plats dominicains depuis votre appareil.\nObjectif\nAider les familles à suivre leurs stocks, réduire le gaspillage et planifier facilement courses et repas.\nFonctionnalités principales\nInventaire du garde-manger, liste de courses, historique, recettes/plats, notifications locales, sauvegardes locales et paramètres de langue, d\'apparence et de son.\nAvantages\nVos données restent sur l\'appareil, l\'app fonctionne sans internet et vous aide à décider rapidement quoi acheter ou cuisiner.\nVersion\nVersion 1.0.0 - Développée par Innovatech';

  @override
  String get aboutInnovatechCopy =>
      'Qui nous sommes\nInnovatech développe des applications, des plateformes et des solutions numériques depuis Baní, Peravia, République dominicaine.\nMission\nCréer des solutions numériques utiles, accessibles et fiables qui simplifient les tâches du quotidien.\nVision\nRapprocher la technologie d\'un plus grand nombre de personnes grâce à des produits simples centrés sur leurs besoins.\nServices\nDéveloppement logiciel, applications mobiles, plateformes web et solutions numériques.\nContact\nE-mail : innovatech.1801@gmail.com | Site : https://innovatech1801.netlify.app/\nVersions et assistance\nConsultez le site officiel pour les versions, l\'assistance et les canaux de contact. La licence commerciale liée est une identification commerciale informelle et ne constitue pas une licence gouvernementale ni un registre du commerce.';

  @override
  String get innovatechLinkLabels =>
      'Site officiel\nPolitique de confidentialité\nConditions\nMentions légales\nLicence commerciale (identification informelle)';

  @override
  String get noteLabel => 'Note';

  @override
  String get noteOptional => 'Facultatif';

  @override
  String get noteSemanticLabel => 'Note, facultatif';

  @override
  String noteCounter(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String noteTooLong(int max) {
    return 'La note ne peut pas dépasser $max caractères.';
  }

  @override
  String get editItem => 'Modifier l’article';

  @override
  String get shareShoppingList => 'Partager la liste de courses';

  @override
  String get quickAddWithNote => 'Ajouter avec une note';

  @override
  String get addNote => 'Ajouter une note';

  @override
  String get faqCopy =>
      'Comment ajouter des produits ?\nDans Garde-manger, appuyez sur Ajouter puis renseignez nom, catégorie, quantité et unité.\nComment enregistrer des achats ?\nDans Courses, cochez les articles achetés ou consultez l\'historique des achats enregistrés.\nComment créer des catégories ?\nLors de la création ou modification d\'un produit, choisissez la catégorie la plus adaptée.\nComment déplacer des produits ?\nModifiez le produit et mettez à jour son emplacement/sa quantité, ou consultez Mouvements dans Garde-manger.\nComment restaurer des données ?\nAllez dans Paramètres > Sauvegardes puis utilisez Restaurer la sauvegarde pour importer un fichier .alacena.';

  @override
  String get privacyCopy =>
      'Gestion d\'inventaire\nAlacena conserve votre inventaire, vos courses et vos notes localement pour gérer votre garde-manger.\nDonnées stockées\nL\'application peut enregistrer noms de produits, quantités, catégories, photos, notes et préférences sur l\'appareil.\nSauvegardes\nVous pouvez créer des sauvegardes locales .alacena. Elles ne quittent l\'appareil que si vous choisissez de les exporter.\nSynchronisation\nAucune synchronisation automatique ni transmission de données vers les serveurs d\'Innovatech dans cette version.\nSite et assistance Innovatech\nSi vous contactez Innovatech par le web ou par e-mail, la politique de confidentialité du canal utilisé s\'applique.';

  @override
  String get termsCopy =>
      'Utilisation de l\'application\nAlacena est fournie pour un usage personnel et local afin de gérer inventaire, courses et recettes de manière légale et responsable.\nStockage local\nLes données sont stockées localement sur votre appareil. Vous êtes responsable de sa protection et de vos sauvegardes exportées.\nSynchronisation\nCette version ne synchronise aucune donnée dans le nuage et ne transmet pas votre inventaire.\nResponsabilité des données\nVérifiez les dates d\'expiration, allergies, état des aliments et mesures d\'hygiène avant de consommer ou préparer.\nPropriété intellectuelle et modifications\nLa marque, le design et le logiciel d\'Alacena appartiennent à Innovatech ou à ses concédants. Innovatech peut mettre à jour l\'app et ces conditions.';

  @override
  String get aiDisclosureCopy =>
      'Alacena n\'exécute aucun modèle d\'intelligence artificielle et n\'envoie pas les données d\'inventaire à des services d\'IA. Les suggestions de plats sont calculées localement en comparant les ingrédients disponibles et l\'heure de la journée.\nDes outils d\'IA ont été utilisés pendant le développement pour aider à la programmation et à la rédaction. Innovatech reste responsable de la révision du logiciel et du contenu publié. Les recettes sont informatives ; vérifiez ingrédients, allergies, dates d\'expiration et bonnes pratiques de préparation.';

  @override
  String externalLinkFailed(String url) {
    return 'Impossible d\'ouvrir le lien : $url';
  }

  @override
  String get notifications => 'Notifications';

  @override
  String get noPendingNotifications => 'Aucun rappel d\'expiration en attente.';

  @override
  String expiredDate(String date) {
    return 'Expiré le $date';
  }

  @override
  String get backupFrequency => 'Fréquence des sauvegardes automatiques';

  @override
  String get backupNever => 'Jamais';

  @override
  String get backupDaily => 'Quotidien';

  @override
  String get backupWeekly => 'Hebdomadaire';

  @override
  String get backupMonthly => 'Mensuel';

  @override
  String get backupEveryThreeMonths => 'Tous les 3 mois';

  @override
  String backupEveryNDays(int days) {
    return 'Tous les $days jours';
  }

  @override
  String get backupCustomDays => 'Nombre de jours entre sauvegardes';

  @override
  String get backupLast => 'Dernière sauvegarde';

  @override
  String get backupNext => 'Prochaine sauvegarde';

  @override
  String get retry => 'Réessayer';

  @override
  String get dishDescriptionTitle => 'Présentation';

  @override
  String get dishIngredientsTitle => 'Ingrédients';

  @override
  String get dishRecipeTitle => 'Recette';

  @override
  String get locrioVariantsTitle => 'Variantes de Locrio';

  @override
  String get baseRecipeTitle => 'Recette de base';

  @override
  String get relatedRecipesTitle => 'Recettes associées';

  @override
  String get variantLabel => 'Variante';

  @override
  String get backupCustomRange => 'Saisissez un nombre de 1 à 365.';

  @override
  String get backupRetentionWarning =>
      'Lorsque la limite est atteinte, la sauvegarde automatique la plus ancienne est supprimée automatiquement.';

  @override
  String backupRetentionDeleteConfirm(int count) {
    return 'Il existe $count sauvegardes automatiques valides au-delà de la nouvelle limite. Supprimer les $count plus anciennes ? Les exports manuels et sauvegardes pré-restauration restent intacts.';
  }

  @override
  String backupRetentionEvent(String date, int count) {
    return 'La sauvegarde du $date a été supprimée en raison de la limite de $count.';
  }

  @override
  String get shareRecipe => 'Partager la recette';

  @override
  String get purchaseHistory => 'Historique des achats';

  @override
  String get purchaseHistoryEmpty =>
      'Aucun achat dans l’historique pour le moment.';

  @override
  String get purchaseReversalPrompt =>
      'Annuler cet achat et remettre l’article dans votre liste ?';

  @override
  String get purchaseReversalConflict =>
      'Impossible d’annuler cet achat : le stock a changé depuis. Aucune donnée n’a été modifiée.';

  @override
  String get purchaseReversalSuccess =>
      'Achat annulé ; l’article a été remis dans votre liste.';

  @override
  String get deletePurchasePrompt => 'Supprimer cet achat de l’historique ?';

  @override
  String get newRecipe => 'Nouvelle recette';

  @override
  String get recipeNameSemantic => 'Nom de la recette, obligatoire';

  @override
  String get recipeDescriptionLimit => '500 caractères maximum';

  @override
  String get recipeMealTypes => 'Moment du repas';

  @override
  String get recipeServings => 'Portions';

  @override
  String get recipePrepTime => 'Préparation (min)';

  @override
  String get recipeCookTime => 'Cuisson (min)';

  @override
  String get recipeDifficulty => 'Difficulté';

  @override
  String get recipeEasy => 'Facile';

  @override
  String get recipeMedium => 'Moyenne';

  @override
  String get recipeHard => 'Difficile';

  @override
  String get favoriteRecipe => 'Favori';

  @override
  String get recipeFindIngredient => 'Rechercher un ingrédient';

  @override
  String get recipeIngredientQuantity => 'Quantité';

  @override
  String get recipeAtTaste => 'À convenance';

  @override
  String get recipeStepLimit =>
      'Chaque étape doit contenir de 1 à 500 caractères.';

  @override
  String get recipeNoteLimit => '1000 caractères maximum';

  @override
  String get recipeBreakfast => 'Petit-déjeuner';

  @override
  String get recipeLunch => 'Déjeuner';

  @override
  String get recipeDinner => 'Dîner';

  @override
  String get recipeAnytime => 'À tout moment';

  @override
  String get recipeDraftQuestion =>
      'Un brouillon enregistré a été trouvé. Continuer l\'édition ?';

  @override
  String get recipeContinueDraft => 'Continuer l\'édition';

  @override
  String get recipeDiscardDraft => 'Supprimer le brouillon';

  @override
  String get recipeDiscardChanges => 'Ignorer les modifications ?';

  @override
  String recipeSimilarPrompt(String name) {
    return 'Vouliez-vous dire « $name » ?';
  }

  @override
  String get recipeNameDuplicatePrompt =>
      'Vous avez déjà une recette portant ce nom. Enregistrer quand même ?';

  @override
  String get recipeSaveFailed =>
      'Impossible d\'enregistrer la recette. Réessayez.';

  @override
  String get recipeLoadFailed => 'Impossible de charger la recette.';

  @override
  String get recipeIngredientLimit => 'Maximum 60 ingrédients.';

  @override
  String get moveUp => 'Monter';

  @override
  String get moveDown => 'Descendre';

  @override
  String get recipeAliases => 'Alias, séparés par des virgules';

  @override
  String get recipeSaved => 'Recette enregistrée.';

  @override
  String get recipeDraftTitle => 'Brouillon de recette';

  @override
  String get recipeCreateIngredient => 'Créer un ingrédient';

  @override
  String get recipeDefaultUnit => 'Unité par défaut';

  @override
  String get recipeNameDuplicate => 'Ce nom de recette existe déjà';

  @override
  String get recipeAddIngredient => 'Ajouter un ingrédient';

  @override
  String get recipeAddStep => 'Ajouter une étape';

  @override
  String get recipeUnsavedQuestion =>
      'Vos modifications seront enregistrées en brouillon local.';

  @override
  String get recipeEdit => 'Modifier la recette';

  @override
  String get favoritesOnly => 'Favoris uniquement';

  @override
  String get noFavoriteDishes => 'Vous n\'avez pas encore de plats favoris.';

  @override
  String get allFilter => 'Tous';

  @override
  String get breakfastFilter => 'Petit-déjeuner';

  @override
  String get lunchFilter => 'Déjeuner';

  @override
  String get snackFilter => 'Collation';

  @override
  String get dinnerFilter => 'Dîner';

  @override
  String get drinksFilter => 'Boissons';

  @override
  String get dessertsFilter => 'Desserts';

  @override
  String get snacksFilter => 'En-cas';

  @override
  String get close => 'Fermer';

  @override
  String get edit => 'Modifier';

  @override
  String get expirationLabel => 'Date d’expiration';

  @override
  String get pantrySingleProduct => '1 produit enregistré';

  @override
  String pantryMultipleProducts(int count) {
    return '$count produits enregistrés';
  }

  @override
  String pantryFilteredCount(int shown, int total) {
    return 'Affichage de $shown sur $total';
  }

  @override
  String get pantrySearchHint => 'Rechercher par nom, catégorie, lieu ou note';

  @override
  String get clearSearch => 'Effacer la recherche';

  @override
  String get filtersLabel => 'Filtres';

  @override
  String get clearFilters => 'Effacer les filtres';

  @override
  String get filterExpired => 'Expirés';

  @override
  String get filterExpiringSoon => 'Expire bientôt';

  @override
  String get filterNoExpiration => 'Sans date d\'expiration';

  @override
  String get quantityAvailable => 'Disponible (> 1)';

  @override
  String get quantityLow => 'Stock faible (≤ 1)';

  @override
  String get quantityOut => 'Épuisé';

  @override
  String get noFilterResults =>
      'Aucun produit ne correspond aux critères actuels.';

  @override
  String get viewPhoto => 'Voir la photo';

  @override
  String get zoomReset => 'Réinitialiser le zoom';

  @override
  String get imageLoadFailed => 'Impossible de charger l\'image.';

  @override
  String get recommendedDrinkTitle => 'Boisson recommandée';

  @override
  String get recommendedDishTitle => 'Plat recommandé';

  @override
  String get pairingReasonCitrusSavory =>
      'Son acidité d\'agrumes et sa fraîcheur équilibrent les plats riches ou frits.';

  @override
  String get pairingReasonCitrusSeafood =>
      'Les notes d\'agrumes subliment la fraîcheur des poissons et fruits de mer.';

  @override
  String get pairingReasonWarmBreakfast =>
      'Ses notes chaudes et grillées accompagnent idéalement petits-déjeuners et en-cas.';

  @override
  String get pairingReasonWarmDessert =>
      'Son corps chaud et crémeux s\'harmonise avec les desserts traditionnels.';

  @override
  String get pairingReasonHerbalLight =>
      'Ses notes herbacées et digestives complètent les plats légers et les soupes.';

  @override
  String get pairingReasonSmoothieSavory =>
      'Sa texture onctueuse et sa douceur fruitée contrastent avec les mets salés.';

  @override
  String get pairingReasonEarthyBalanced =>
      'Apporte une fraîcheur naturelle et un contraste doux aux repas équilibrés.';

  @override
  String get pairingReasonFestiveRoast =>
      'Ses notes épicées rehaussent les desserts traditionnels et les viandes rôties.';

  @override
  String get pairingReasonGeneral =>
      'Un accord rafraîchissant et équilibré pour accompagner ce plat.';

  @override
  String recipeMinutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get idealDish => 'Plat idéal';

  @override
  String get idealDishSubtitle =>
      'Meilleure correspondance avec votre garde-manger';

  @override
  String get randomDishTitle => 'Plat aléatoire';

  @override
  String get randomDishSubtitle =>
      'Laissez-vous surprendre par un choix aléatoire';

  @override
  String get toastMarkedBought => 'Article marqué comme acheté';

  @override
  String get toastShoppingDeleted => 'Article supprimé';

  @override
  String get toastPantryAdded => 'Article ajouté au garde-manger';

  @override
  String get toastPantryDeleted => 'Article retiré du garde-manger';

  @override
  String get toastChangesSaved => 'Modifications enregistrées';

  @override
  String get toastShoppingAdded => 'Article ajouté à la liste de courses';

  @override
  String get toastIngredientsAdded =>
      'Ingrédients ajoutés à la liste de courses';

  @override
  String get toastMarkedOutOfStock => 'Article marqué en rupture';

  @override
  String get toastRecipeDeleted => 'Recette supprimée';

  @override
  String get toastActionFailed => 'Impossible d\'effectuer l\'action';

  @override
  String get contextViewDetails => 'Voir les détails';

  @override
  String get contextEditInfo => 'Modifier les informations';

  @override
  String get contextEditQuantity => 'Modifier la quantité';

  @override
  String get contextUpdateInfo => 'Mettre à jour les informations';

  @override
  String get contextMarkOutOfStock => 'Marquer en rupture';

  @override
  String get contextMarkBought => 'Marquer comme acheté';

  @override
  String get contextAddToShopping => 'Ajouter à la liste de courses';

  @override
  String get contextAddToPantry => 'Ajouter au garde-manger';

  @override
  String get contextViewRecipe => 'Voir la recette complète';

  @override
  String get contextAddFavorite => 'Ajouter aux favoris';

  @override
  String get contextRemoveFavorite => 'Retirer des favoris';

  @override
  String get contextAddIngredientsToShopping =>
      'Ajouter les ingrédients à la liste';

  @override
  String get contextShare => 'Partager';

  @override
  String get contextViewInfo => 'Voir les informations';

  @override
  String get variantsTitle => 'Variantes';

  @override
  String get shoppingSearchHint =>
      'Rechercher par nom, catégorie, unité ou note';

  @override
  String get filterPending => 'En attente';

  @override
  String get filterBought => 'Achetés';

  @override
  String get filterToday => 'Aujourd\'hui';

  @override
  String get filterLast7Days => '7 derniers jours';

  @override
  String get filterOlder => 'Plus anciens';

  @override
  String get noShoppingFilterResults =>
      'Aucun article ne correspond à la recherche ou aux filtres.';

  @override
  String get shoppingSingleItem => '1 article sur la liste';

  @override
  String shoppingMultipleItems(int count) {
    return '$count articles sur la liste';
  }

  @override
  String get generalSettings => 'Paramètres généraux';

  @override
  String get legalAndSupport => 'Informations légales et assistance';

  @override
  String get appliancesTitle => 'Appareils de cuisine';

  @override
  String get appliancesDescription =>
      'Gérez vos équipements et recevez des recommandations adaptées.';

  @override
  String get soundsTitle => 'Sons';

  @override
  String get creditsTitle => 'Crédits';

  @override
  String get legalHubTitle => 'Centre légal et crédits';

  @override
  String get openSourceLicensesTitle => 'Licences open source';

  @override
  String get usageGuideTitle => 'Guide d\'utilisation';

  @override
  String get contactSupportTitle => 'Contact et assistance';

  @override
  String get backupsTitle => 'Sauvegardes';

  @override
  String get innovatechTermsTitle => 'Conditions Innovatech';

  @override
  String get innovatechPrivacyTitle => 'Confidentialité Innovatech';

  @override
  String get deviceDataPrivacyNote =>
      'Vos données restent sur l\'appareil. Vous pouvez exporter la base de données et les photos associées.';

  @override
  String get searchFoodHint => 'Rechercher un aliment...';

  @override
  String get withPhotoFilter => 'Avec photo';

  @override
  String get missingFirstSort => 'Manquants d\'abord';

  @override
  String get noResultsLabel => 'Aucun résultat';

  @override
  String get selectOptionLabel => 'Sélectionner une option';

  @override
  String get searchOptionHint => 'Rechercher une option...';
}
