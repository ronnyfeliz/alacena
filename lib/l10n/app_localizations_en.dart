// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Alacena';

  @override
  String get home => 'Home';

  @override
  String get pantry => 'Pantry';

  @override
  String get shopping => 'Shopping';

  @override
  String get dishes => 'Dishes';

  @override
  String get settings => 'Settings';

  @override
  String get addItem => 'Add item';

  @override
  String get emptyPantry => 'Your pantry is empty.';

  @override
  String get randomDish => 'Random suggestion';

  @override
  String get available => 'Have';

  @override
  String get missing => 'Missing';

  @override
  String get addMissing => 'Add missing ingredients to my list';

  @override
  String get theme => 'Theme';

  @override
  String get language => 'Language';

  @override
  String get system => 'System';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get undo => 'Undo';

  @override
  String get shareDiagnosticLog => 'Share error log';

  @override
  String get bought => 'Bought';

  @override
  String get itemName => 'Name';

  @override
  String get inputNameRequired => 'Enter a name.';

  @override
  String inputNameMin(int min) {
    return 'The name must have at least $min characters.';
  }

  @override
  String inputNameMax(int max) {
    return 'The name cannot exceed $max characters.';
  }

  @override
  String get inputNameNeedsLetter =>
      'Enter a valid name with at least one letter.';

  @override
  String get inputQuantityRequired => 'Enter a quantity.';

  @override
  String get inputQuantityInvalid =>
      'Enter a valid number, for example 2 or 2.5.';

  @override
  String get inputQuantityPositive => 'The quantity must be greater than 0.';

  @override
  String inputQuantityMax(int max) {
    return 'The quantity cannot exceed $max.';
  }

  @override
  String inputQuantityPrecision(int n) {
    return 'This unit allows no more than $n decimal places.';
  }

  @override
  String get inputUnitRequired => 'Choose a unit.';

  @override
  String inputUnitUnsupported(String unit) {
    return 'The unit $unit is not compatible with this product.';
  }

  @override
  String get inputDateTooFar => 'The date cannot be more than 10 years ahead.';

  @override
  String get inputExpiredWarning => 'This product has already expired.';

  @override
  String inputIntegerRange(int min, int max) {
    return 'Enter a number from $min to $max.';
  }

  @override
  String get inputPhotoUnsupported =>
      'Unsupported format. Use JPG, PNG, or WebP.';

  @override
  String inputPhotoTooLarge(int max) {
    return 'The image exceeds the maximum size of $max MB.';
  }

  @override
  String get inputPhotoUnreadable =>
      'The image could not be read. Choose another.';

  @override
  String get inputReviewFields => 'Review the highlighted fields.';

  @override
  String get duplicateTitle =>
      'A product with the same presentation already exists.';

  @override
  String get duplicateSum => 'Add to existing';

  @override
  String get duplicateSeparate => 'Create separately';

  @override
  String get openSettings => 'Open settings';

  @override
  String get inputPhotoPermission =>
      'Permission is disabled. Open Settings to allow access.';

  @override
  String get category => 'Category';

  @override
  String get quantity => 'Quantity';

  @override
  String get location => 'Location';

  @override
  String get faq => 'Frequently asked questions';

  @override
  String get terms => 'Terms and conditions';

  @override
  String get privacy => 'Privacy policy';

  @override
  String get aboutAlacena => 'About Alacena';

  @override
  String get aboutInnovatech => 'About Innovatech';

  @override
  String get noRecipes => 'There are no recommendations for this time.';

  @override
  String get freeOffline => 'Free, ad-free, and works offline.';

  @override
  String homeSummary(String count) {
    return 'Your kitchen, organized your way. $count items at home.';
  }

  @override
  String get pantryDescription => 'Browse and organize your food.';

  @override
  String get shoppingDescription =>
      'Write down what you need and move it to the pantry.';

  @override
  String get dishIdeasDescription =>
      'Dominican ideas with what you have at home.';

  @override
  String get informationDescription => 'Information, help, and terms.';

  @override
  String get quickRegistration => 'Quick entry';

  @override
  String get unitOptional => 'Unit';

  @override
  String get chooseGallery => 'Choose from gallery';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get addPhotoOptional => 'Add photo (optional)';

  @override
  String get photoSelected => 'Photo selected';

  @override
  String expirationDate(String date) {
    return 'Expires $date';
  }

  @override
  String get addExpirationOptional => 'Add expiration date (optional)';

  @override
  String get emptyShopping => 'Your shopping list is empty.';

  @override
  String get assumedBasicsTitle => 'Assumed basics';

  @override
  String get assumedBasicsDescription =>
      'Enabled ingredients are treated as available in dish suggestions, even when they are not listed in your pantry.';

  @override
  String get dishTimeDescription => 'Based on your ingredients and time of day';

  @override
  String get onlyOneMissing => 'I am missing only 1 ingredient';

  @override
  String matchPercentage(int percent) {
    return '$percent% match';
  }

  @override
  String get optionalIngredient => 'Optional';

  @override
  String get expirationNotificationTitle => 'Alacena: check your food';

  @override
  String expirationNotificationBody(String name) {
    return '$name expires today.';
  }

  @override
  String get expirationChannelName => 'Expiration reminders';

  @override
  String get expirationChannelDescription =>
      'Local reminders about expiration dates.';

  @override
  String loadingFailed(String error) {
    String _temp0 = intl.Intl.selectLogic(error, {'other': ''});
    return '${_temp0}This information could not be loaded. Please try again.';
  }

  @override
  String get categoryGroceries => 'Groceries';

  @override
  String get categoryMeat => 'Meat';

  @override
  String get categoryDairy => 'Dairy';

  @override
  String get categoryGrains => 'Grains';

  @override
  String get categorySpices => 'Spices';

  @override
  String get categoryCondiments => 'Seasonings';

  @override
  String get categoryBeverages => 'Drinks';

  @override
  String get categoryCleaning => 'Cleaning';

  @override
  String get categoryOther => 'Other';

  @override
  String get backupCopy =>
      'Restore backup\nDate: [%date%] - Schema: [%schema%] - [%photoSummary%] This will replace Alacena\'s current data. If final validation fails, the previous database will be restored if possible.\nPhotos included: [%count%].\nThis older backup does not contain photos.\nBackups\nBackups are created and stored locally. Automatic backups are kept in the app\'s private storage; export one to save it outside the device. Android decides when automatic tasks run.\nAutomatic backup\nLast automatic backup\nError: [%error%]\nNo automatic backup has been completed yet.\nFrequency\nDaily\nWeekly\nAutomatic backups to keep\nCreate and export backup\nRestore a backup\nBackups include the database and photos stored in the app. Automatic backups are kept up to the selected limit, along with up to five manual exports. Uninstalling the app may delete all local backups.\nThe file is invalid or larger than 64 MB.\nCould not open the file picker: [%error%]\nCould not read the file: [%error%]\nThe backup is invalid: [%error%]\nCould not restore the backup: [%error%]\nBackup restored successfully.\nCould not create the backup: [%error%]\nBackup created. Save it somewhere safe.\nCould not update the automatic backup schedule: [%error%]\nRestore\nAlacena backup';

  @override
  String get soundCopy =>
      'Could not load sound settings.\nSound effects\nCould not save: [%error%]\nEffects volume';

  @override
  String get infoCopy =>
      'Developed by Innovatech\nOfficial Alacena logo\nLegal information\nUse of artificial intelligence\nCredits\nOpen-source licenses\nView included licenses\nView the licenses for Flutter, Dart, and the dependencies included in Alacena.\nShow licenses\nVersion 1.0.0 - Developed by Innovatech\nIn case of discrepancy, the Spanish version prevails.\nRead the full version on the web\nCredits and attributions';

  @override
  String get aboutAlacenaCopy =>
      'What is Alacena\nAlacena is a free, ad-free, offline app for organizing pantry, shopping, and Dominican dishes from your device.\nObjective\nHelp families track what they have, reduce waste, and plan shopping and meals easily.\nMain features\nPantry inventory, shopping list, history, recipes/dishes, local notifications, local backups, and language/appearance/sound settings.\nBenefits\nYour data stays on device, it works without internet, and it helps you decide quickly what to buy or cook.\nVersion\nVersion 1.0.0 - Developed by Innovatech';

  @override
  String get aboutInnovatechCopy =>
      'Who we are\nInnovatech develops apps, platforms, and digital solutions from Baní, Peravia, Dominican Republic.\nMission\nBuild useful, accessible, and reliable digital solutions that make everyday tasks easier.\nVision\nBring technology closer to more people through simple, human-centered products.\nServices\nSoftware development, mobile apps, web platforms, and digital solutions.\nContact\nEmail: innovatech.1801@gmail.com | Website: https://innovatech1801.netlify.app/\nVersions and support\nCheck the official website for versions, support, and contact channels. The linked business license is an informal commercial identification and is not a government license or commercial registration.';

  @override
  String get innovatechLinkLabels =>
      'Official website\nPrivacy policy\nTerms\nLegal notice\nBusiness license (informal identification)';

  @override
  String get noteLabel => 'Note';

  @override
  String get noteOptional => 'Optional';

  @override
  String get noteSemanticLabel => 'Note, optional';

  @override
  String noteCounter(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String noteTooLong(int max) {
    return 'The note cannot exceed $max characters.';
  }

  @override
  String get editItem => 'Edit item';

  @override
  String get shareShoppingList => 'Share shopping list';

  @override
  String get quickAddWithNote => 'Add with note';

  @override
  String get addNote => 'Add note';

  @override
  String get faqCopy =>
      'How do I add products?\nFrom Pantry, tap Add and fill in name, category, quantity, and unit.\nHow do I record purchases?\nFrom Shopping, mark purchased items or use history to review recorded purchases.\nHow do I create categories?\nWhen creating or editing a product, select the available category that best describes it.\nHow do I move products?\nEdit the product and update its location/quantity, or use Movements in Pantry to review changes.\nHow do I restore data?\nGo to Settings > Backups and use Restore backup to import an .alacena file.';

  @override
  String get privacyCopy =>
      'Inventory management\nAlacena stores your inventory, shopping, and notes locally so you can manage your pantry.\nStored information\nThe app may store product names, quantities, categories, photos, notes, and settings preferences on device.\nBackups\nYou can create local .alacena backups. They only leave the device when you choose to export/share them.\nSynchronization\nThere is no automatic sync or data transmission to Innovatech servers in this version.\nInnovatech website and support\nIf you contact Innovatech via web/email, the privacy policy of that contact channel applies.';

  @override
  String get termsCopy =>
      'App usage\nAlacena is provided for personal/local use to manage inventory, shopping, and recipes. You must use it legally and responsibly.\nLocal storage\nData is stored locally on your device. You are responsible for protecting the device and exported backups.\nSynchronization\nThe current version does not sync data to cloud or automatically transmit your inventory.\nData responsibility\nYou must verify expirations, allergies, food condition, and safety before consuming or preparing products.\nIntellectual property and changes\nAlacena brand, design, and software belong to Innovatech or its licensors unless stated otherwise. Innovatech may update the app and these terms; relevant changes will be communicated in app or official documentation.';

  @override
  String get aiDisclosureCopy =>
      'Alacena does not run artificial intelligence models or send inventory data to AI services. Dish suggestions are calculated locally by comparing available ingredients with the time of day.\nAI tools were used during development to assist with programming and writing. Innovatech remains responsible for reviewing the software and published content. Recipes are informational; verify ingredients, allergies, expiration dates, and safe preparation practices.';

  @override
  String externalLinkFailed(String url) {
    return 'Could not open the link: $url';
  }

  @override
  String get notifications => 'Notifications';

  @override
  String get noPendingNotifications => 'No expiration reminders are pending.';

  @override
  String expiredDate(String date) {
    return 'Expired $date';
  }

  @override
  String get backupFrequency => 'Automatic backup frequency';

  @override
  String get backupNever => 'Never';

  @override
  String get backupDaily => 'Daily';

  @override
  String get backupWeekly => 'Weekly';

  @override
  String get backupMonthly => 'Monthly';

  @override
  String get backupEveryThreeMonths => 'Every 3 months';

  @override
  String backupEveryNDays(int days) {
    return 'Every $days days';
  }

  @override
  String get backupCustomDays => 'Days between backups';

  @override
  String get backupLast => 'Last backup';

  @override
  String get backupNext => 'Next backup';

  @override
  String get retry => 'Retry';

  @override
  String get dishDescriptionTitle => 'Description';

  @override
  String get dishIngredientsTitle => 'Ingredients';

  @override
  String get dishRecipeTitle => 'Recipe';

  @override
  String get locrioVariantsTitle => 'Locrio variations';

  @override
  String get baseRecipeTitle => 'Base recipe';

  @override
  String get relatedRecipesTitle => 'Related recipes';

  @override
  String get variantLabel => 'Variation';

  @override
  String get backupCustomRange => 'Enter a number from 1 to 365.';

  @override
  String get backupRetentionWarning =>
      'When the limit is reached, the oldest automatic backup will be deleted automatically.';

  @override
  String backupRetentionDeleteConfirm(int count) {
    return 'There are $count valid automatic backups above the new limit. Delete the $count oldest? Manual exports and pre-restore safety backups will not be affected.';
  }

  @override
  String backupRetentionEvent(String date, int count) {
    return 'The backup from $date was deleted because of the limit of $count.';
  }

  @override
  String get shareRecipe => 'Share recipe';

  @override
  String get purchaseHistory => 'Purchase history';

  @override
  String get purchaseHistoryEmpty =>
      'There are no purchases in the history yet.';

  @override
  String get purchaseReversalPrompt =>
      'Undo this purchase and return the item to your list?';

  @override
  String get purchaseReversalConflict =>
      'This purchase cannot be undone because inventory changed afterward. No data was changed.';

  @override
  String get purchaseReversalSuccess =>
      'Purchase undone; the item was returned to your list.';

  @override
  String get deletePurchasePrompt => 'Delete this purchase record?';

  @override
  String get newRecipe => 'New recipe';

  @override
  String get recipeNameSemantic => 'Recipe name, required';

  @override
  String get recipeDescriptionLimit => 'Up to 500 characters';

  @override
  String get recipeMealTypes => 'Meal times';

  @override
  String get recipeServings => 'Servings';

  @override
  String get recipePrepTime => 'Prep time (min)';

  @override
  String get recipeCookTime => 'Cook time (min)';

  @override
  String get recipeDifficulty => 'Difficulty';

  @override
  String get recipeEasy => 'Easy';

  @override
  String get recipeMedium => 'Medium';

  @override
  String get recipeHard => 'Hard';

  @override
  String get favoriteRecipe => 'Favorite';

  @override
  String get recipeFindIngredient => 'Find ingredient';

  @override
  String get recipeIngredientQuantity => 'Amount';

  @override
  String get recipeAtTaste => 'To taste';

  @override
  String get recipeStepLimit => 'Each step must contain 1–500 characters.';

  @override
  String get recipeNoteLimit => 'Up to 1000 characters';

  @override
  String get recipeBreakfast => 'Breakfast';

  @override
  String get recipeLunch => 'Lunch';

  @override
  String get recipeDinner => 'Dinner';

  @override
  String get recipeAnytime => 'Any time';

  @override
  String get recipeDraftQuestion =>
      'A saved draft was found. Continue editing it?';

  @override
  String get recipeContinueDraft => 'Continue editing';

  @override
  String get recipeDiscardDraft => 'Discard draft';

  @override
  String get recipeDiscardChanges => 'Discard your changes?';

  @override
  String recipeSimilarPrompt(String name) {
    return 'Did you mean \"$name\"?';
  }

  @override
  String get recipeNameDuplicatePrompt =>
      'You already have a recipe with this name. Save anyway?';

  @override
  String get recipeSaveFailed => 'Could not save the recipe. Please try again.';

  @override
  String get recipeLoadFailed => 'Could not load the recipe.';

  @override
  String get recipeIngredientLimit => 'Maximum 60 ingredients.';

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String get recipeAliases => 'Aliases, separated by commas';

  @override
  String get recipeSaved => 'Recipe saved.';

  @override
  String get recipeDraftTitle => 'Recipe draft';

  @override
  String get recipeCreateIngredient => 'Create ingredient';

  @override
  String get recipeDefaultUnit => 'Default unit';

  @override
  String get recipeNameDuplicate => 'Recipe name already exists';

  @override
  String get recipeAddIngredient => 'Add ingredient';

  @override
  String get recipeAddStep => 'Add step';

  @override
  String get recipeUnsavedQuestion =>
      'Your changes will be saved as a local draft.';

  @override
  String get recipeEdit => 'Edit recipe';

  @override
  String get favoritesOnly => 'Favorites only';

  @override
  String get noFavoriteDishes => 'You have no favorite dishes yet.';

  @override
  String get allFilter => 'All';

  @override
  String get breakfastFilter => 'Breakfast';

  @override
  String get lunchFilter => 'Lunch';

  @override
  String get snackFilter => 'Snack';

  @override
  String get dinnerFilter => 'Dinner';

  @override
  String get drinksFilter => 'Drinks';

  @override
  String get dessertsFilter => 'Desserts';

  @override
  String get snacksFilter => 'Snacks';

  @override
  String get close => 'Close';

  @override
  String get edit => 'Edit';

  @override
  String get expirationLabel => 'Expiration';

  @override
  String get pantrySingleProduct => '1 registered product';

  @override
  String pantryMultipleProducts(int count) {
    return '$count registered products';
  }

  @override
  String pantryFilteredCount(int shown, int total) {
    return 'Showing $shown of $total';
  }

  @override
  String get pantrySearchHint => 'Search by name, category, location, or note';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get filtersLabel => 'Filters';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get filterExpired => 'Expired';

  @override
  String get filterExpiringSoon => 'Expiring soon';

  @override
  String get filterNoExpiration => 'No expiration';

  @override
  String get quantityAvailable => 'Available (> 1)';

  @override
  String get quantityLow => 'Low stock (≤ 1)';

  @override
  String get quantityOut => 'Out of stock';

  @override
  String get noFilterResults =>
      'No products match the current search or filters.';

  @override
  String get viewPhoto => 'View photo';

  @override
  String get zoomReset => 'Reset zoom';

  @override
  String get imageLoadFailed => 'Could not load image.';

  @override
  String get recommendedDrinkTitle => 'Recommended drink';

  @override
  String get recommendedDishTitle => 'Recommended dish';

  @override
  String get pairingReasonCitrusSavory =>
      'Bright citrus acidity refreshes and balances rich or fried dishes.';

  @override
  String get pairingReasonCitrusSeafood =>
      'Crisp citrus notes enhance the fresh flavors of fish and seafood.';

  @override
  String get pairingReasonWarmBreakfast =>
      'Warm toasted notes pair naturally with hearty breakfasts and snacks.';

  @override
  String get pairingReasonWarmDessert =>
      'Its warm, creamy body complements traditional desserts.';

  @override
  String get pairingReasonHerbalLight =>
      'Herbal, soothing notes complement light meals and warm soups.';

  @override
  String get pairingReasonSmoothieSavory =>
      'Creamy fruity sweetness contrasts nicely with savory bites and breakfasts.';

  @override
  String get pairingReasonEarthyBalanced =>
      'Adds natural freshness and gentle balance to everyday meals.';

  @override
  String get pairingReasonFestiveRoast =>
      'Spiced festive notes elevate traditional desserts and roasted meats.';

  @override
  String get pairingReasonGeneral =>
      'A refreshing, well-balanced pairing for this dish.';

  @override
  String recipeMinutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get idealDish => 'Ideal dish';

  @override
  String get idealDishSubtitle => 'Best match with your pantry';

  @override
  String get randomDishTitle => 'Random dish';

  @override
  String get randomDishSubtitle => 'Surprise yourself with a random pick';

  @override
  String get toastMarkedBought => 'Item marked as bought';

  @override
  String get toastShoppingDeleted => 'Item deleted';

  @override
  String get toastPantryAdded => 'Item added to pantry';

  @override
  String get toastPantryDeleted => 'Item removed from pantry';

  @override
  String get toastChangesSaved => 'Changes saved';

  @override
  String get toastShoppingAdded => 'Item added to shopping list';

  @override
  String get toastIngredientsAdded => 'Ingredients added to shopping list';

  @override
  String get toastMarkedOutOfStock => 'Item marked as out of stock';

  @override
  String get toastRecipeDeleted => 'Recipe deleted';

  @override
  String get toastActionFailed => 'Could not complete the action';

  @override
  String get contextViewDetails => 'View details';

  @override
  String get contextEditInfo => 'Edit information';

  @override
  String get contextEditQuantity => 'Edit quantity';

  @override
  String get contextUpdateInfo => 'Update information';

  @override
  String get contextMarkOutOfStock => 'Mark as out of stock';

  @override
  String get contextMarkBought => 'Mark as bought';

  @override
  String get contextAddToShopping => 'Add to shopping list';

  @override
  String get contextAddToPantry => 'Add to pantry';

  @override
  String get contextViewRecipe => 'View full recipe';

  @override
  String get contextAddFavorite => 'Add to favorites';

  @override
  String get contextRemoveFavorite => 'Remove from favorites';

  @override
  String get contextAddIngredientsToShopping =>
      'Add ingredients to shopping list';

  @override
  String get contextShare => 'Share';

  @override
  String get contextViewInfo => 'View information';

  @override
  String get variantsTitle => 'Variants';

  @override
  String get shoppingSearchHint => 'Search by name, category, unit, or note';

  @override
  String get filterPending => 'Pending';

  @override
  String get filterBought => 'Bought';

  @override
  String get filterToday => 'Today';

  @override
  String get filterLast7Days => 'Last 7 days';

  @override
  String get filterOlder => 'Older';

  @override
  String get noShoppingFilterResults =>
      'No items match the current search or filters.';

  @override
  String get shoppingSingleItem => '1 item on the list';

  @override
  String shoppingMultipleItems(int count) {
    return '$count items on the list';
  }

  @override
  String get generalSettings => 'General settings';

  @override
  String get legalAndSupport => 'Legal and support';

  @override
  String get appliancesTitle => 'Kitchen Appliances';

  @override
  String get appliancesDescription =>
      'Manage your kitchen equipment for tailored recipe ideas.';

  @override
  String get soundsTitle => 'Sounds';

  @override
  String get creditsTitle => 'Credits';

  @override
  String get legalHubTitle => 'Legal and credits hub';

  @override
  String get openSourceLicensesTitle => 'Open source licenses';

  @override
  String get usageGuideTitle => 'Usage guide';

  @override
  String get contactSupportTitle => 'Contact & support';

  @override
  String get backupsTitle => 'Backups';

  @override
  String get innovatechTermsTitle => 'Innovatech terms';

  @override
  String get innovatechPrivacyTitle => 'Innovatech privacy';

  @override
  String get deviceDataPrivacyNote =>
      'Your data stays on the device. You can export the database and associated photos.';

  @override
  String get searchFoodHint => 'Search food...';

  @override
  String get withPhotoFilter => 'With photo';

  @override
  String get missingFirstSort => 'Missing first';

  @override
  String get noResultsLabel => 'No results';

  @override
  String get selectOptionLabel => 'Select option';

  @override
  String get searchOptionHint => 'Search option...';
}
