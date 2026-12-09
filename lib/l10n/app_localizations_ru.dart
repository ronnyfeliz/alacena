// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Alacena';

  @override
  String get home => 'Главная';

  @override
  String get pantry => 'Кладовая';

  @override
  String get shopping => 'Покупки';

  @override
  String get dishes => 'Блюда';

  @override
  String get settings => 'Настройки';

  @override
  String get addItem => 'Добавить продукт';

  @override
  String get emptyPantry => 'В кладовой пока пусто.';

  @override
  String get randomDish => 'Случайное блюдо';

  @override
  String get available => 'Есть';

  @override
  String get missing => 'Не хватает';

  @override
  String get addMissing => 'Добавить недостающие продукты в список';

  @override
  String get theme => 'Тема';

  @override
  String get language => 'Язык';

  @override
  String get system => 'Система';

  @override
  String get light => 'Светлая';

  @override
  String get dark => 'Тёмная';

  @override
  String get save => 'Сохранить';

  @override
  String get cancel => 'Отмена';

  @override
  String get delete => 'Удалить';

  @override
  String get undo => 'Отменить';

  @override
  String get shareDiagnosticLog => 'Поделиться журналом ошибок';

  @override
  String get bought => 'Куплено';

  @override
  String get itemName => 'Название';

  @override
  String get inputNameRequired => 'Введите название.';

  @override
  String inputNameMin(int min) {
    return 'Название должно содержать не менее $min символов.';
  }

  @override
  String inputNameMax(int max) {
    return 'Название не может быть длиннее $max символов.';
  }

  @override
  String get inputNameNeedsLetter =>
      'Введите допустимое название хотя бы с одной буквой.';

  @override
  String get inputQuantityRequired => 'Введите количество.';

  @override
  String get inputQuantityInvalid => 'Введите число, например 2 или 2,5.';

  @override
  String get inputQuantityPositive => 'Количество должно быть больше 0.';

  @override
  String inputQuantityMax(int max) {
    return 'Количество не может превышать $max.';
  }

  @override
  String inputQuantityPrecision(int n) {
    return 'Для этой единицы допускается не более $n знаков после запятой.';
  }

  @override
  String get inputUnitRequired => 'Выберите единицу измерения.';

  @override
  String inputUnitUnsupported(String unit) {
    return 'Единица $unit не подходит для этого продукта.';
  }

  @override
  String get inputDateTooFar => 'Дата не может быть позже чем через 10 лет.';

  @override
  String get inputExpiredWarning => 'Срок годности этого продукта уже истёк.';

  @override
  String inputIntegerRange(int min, int max) {
    return 'Введите число от $min до $max.';
  }

  @override
  String get inputPhotoUnsupported =>
      'Формат не поддерживается. Используйте JPG, PNG или WebP.';

  @override
  String inputPhotoTooLarge(int max) {
    return 'Размер изображения превышает $max МБ.';
  }

  @override
  String get inputPhotoUnreadable =>
      'Не удалось прочитать изображение. Выберите другое.';

  @override
  String get inputReviewFields => 'Проверьте выделенные поля.';

  @override
  String get duplicateTitle => 'Продукт в такой же упаковке уже есть.';

  @override
  String get duplicateSum => 'Добавить к существующему';

  @override
  String get duplicateSeparate => 'Создать отдельно';

  @override
  String get openSettings => 'Открыть настройки';

  @override
  String get inputPhotoPermission =>
      'Разрешение отключено. Откройте настройки, чтобы разрешить доступ.';

  @override
  String get category => 'Категория';

  @override
  String get quantity => 'Количество';

  @override
  String get location => 'Место хранения';

  @override
  String get faq => 'Частые вопросы';

  @override
  String get terms => 'Условия использования';

  @override
  String get privacy => 'Политика конфиденциальности';

  @override
  String get aboutAlacena => 'О приложении Alacena';

  @override
  String get aboutInnovatech => 'Об Innovatech';

  @override
  String get noRecipes => 'Нет блюд для этого времени суток.';

  @override
  String get freeOffline => 'Бесплатно, без рекламы и работает офлайн.';

  @override
  String homeSummary(String count) {
    return 'Порядок на кухне по-вашему. Дома: $count предметов.';
  }

  @override
  String get pantryDescription =>
      'Просматривайте продукты и упорядочивайте их.';

  @override
  String get shoppingDescription =>
      'Запишите, что нужно купить, и добавьте в кладовую.';

  @override
  String get dishIdeasDescription =>
      'Доминиканские блюда из того, что есть дома.';

  @override
  String get informationDescription => 'Информация, помощь и условия.';

  @override
  String get quickRegistration => 'Быстрое добавление';

  @override
  String get unitOptional => 'Единица измерения';

  @override
  String get chooseGallery => 'Выбрать из галереи';

  @override
  String get takePhoto => 'Сделать фото';

  @override
  String get addPhoto => 'Добавить фото';

  @override
  String get addPhotoOptional => 'Добавить фото (необязательно)';

  @override
  String get photoSelected => 'Фото выбрано';

  @override
  String expirationDate(String date) {
    return 'Срок истекает: $date';
  }

  @override
  String get addExpirationOptional => 'Добавить срок годности (необязательно)';

  @override
  String get emptyShopping => 'Список покупок пуст.';

  @override
  String get assumedBasicsTitle => 'Предполагаемые основные продукты';

  @override
  String get assumedBasicsDescription =>
      'Включённые ингредиенты считаются доступными для рекомендаций, даже если их нет в кладовой.';

  @override
  String get dishTimeDescription => 'С учётом ингредиентов и времени суток';

  @override
  String get onlyOneMissing => 'Не хватает только одного ингредиента';

  @override
  String matchPercentage(int percent) {
    return 'Совпадение: $percent%';
  }

  @override
  String get optionalIngredient => 'По желанию';

  @override
  String get expirationNotificationTitle => 'Alacena: проверьте продукты';

  @override
  String expirationNotificationBody(String name) {
    return 'Срок хранения «$name» истекает сегодня.';
  }

  @override
  String get expirationChannelName => 'Напоминания о сроке хранения';

  @override
  String get expirationChannelDescription =>
      'Локальные напоминания о сроках хранения продуктов.';

  @override
  String loadingFailed(String error) {
    String _temp0 = intl.Intl.selectLogic(error, {'other': ''});
    return '$_temp0Не удалось загрузить информацию. Попробуйте ещё раз.';
  }

  @override
  String get categoryGroceries => 'Продукты';

  @override
  String get categoryMeat => 'Мясо';

  @override
  String get categoryDairy => 'Молочные продукты';

  @override
  String get categoryGrains => 'Крупы';

  @override
  String get categorySpices => 'Специи';

  @override
  String get categoryCondiments => 'Приправы';

  @override
  String get categoryBeverages => 'Напитки';

  @override
  String get categoryCleaning => 'Уборка';

  @override
  String get categoryOther => 'Другое';

  @override
  String get backupCopy =>
      'Восстановить копию\nДата: [%date%] - Схема: [%schema%] - [%photoSummary%] Это заменит текущие данные Alacena. Если финальная проверка не удастся, предыдущая база данных будет по возможности восстановлена.\nВключено фото: [%count%].\nЭта старая копия не содержит фотографий.\nРезервные копии\nКопии создаются и хранятся локально. Автокопия сохраняется во внутреннем хранилище приложения; экспортируйте её для хранения вне устройства. Android сам определяет время выполнения фоновых задач.\nАвтоматическая копия\nПоследняя автокопия\nОшибка: [%error%]\nАвтоматическое копирование ещё не выполнялось.\nПериодичность\nЕжедневно\nЕженедельно\nСохраняемых автокопий\nСоздать и экспортировать копию\nВосстановить копию\nКопии включают базу данных и сохранённые фото. Автокопии хранятся до выбранного лимита, а также до пяти ручных экспортов. Удаление приложения может стереть все локальные копии.\nФайл повреждён или превышает 64 МБ.\nНе удалось открыть выбор файла: [%error%]\nНе удалось прочитать файл: [%error%]\nРезервная копия недействительна: [%error%]\nНе удалось восстановить копию: [%error%]\nРезервная копия успешно восстановлена.\nНе удалось создать копию: [%error%]\nКопия создана. Сохраните её в надёжном месте.\nНе удалось обновить расписание автокопий: [%error%]\nВосстановить\nРезервная копия Alacena';

  @override
  String get soundCopy =>
      'Не удалось загрузить настройки звука.\nЗвуковые эффекты\nНе удалось сохранить: [%error%]\nГромкость эффектов';

  @override
  String get infoCopy =>
      'Разработано Innovatech\nОфициальный логотип Alacena\nПравовая информация\nИспользование ИИ\nБлагодарности\nЛицензии открытого ПО\nПосмотреть лицензии\nОзнакомьтесь с лицензиями Flutter, Dart и библиотек, используемых в Alacena.\nПоказать лицензии\nВерсия 1.0.0 - Разработано Innovatech\nВ случае расхождений приоритет имеет испанская версия.\nЧитать полную версию в сети\nБлагодарности и источники';

  @override
  String get aboutAlacenaCopy =>
      'Что такое Alacena\nAlacena — это бесплатное офлайн-приложение без рекламы для организации кладовой, покупок и доминиканских блюд прямо на вашем устройстве.\nЦель\nПомочь семьям контролировать запасы, сокращать пищевые отходы и легко планировать покупки и питание.\nОсновные функции\nУчёт кладовой, список покупок, история, рецепты и блюда, локальные уведомления, локальные резервные копии и настройки языка, темы и звуков.\nПреимущества\nВаши данные остаются на устройстве, приложение работает без интернета и помогает быстро решить, что купить или приготовить.\nВерсия\nВерсия 1.0.0 - Разработано Innovatech';

  @override
  String get aboutInnovatechCopy =>
      'О нас\nInnovatech разрабатывает приложения, платформы и цифровые решения из Бани, Перавия, Доминиканская Республика.\nМиссия\nСоздавать полезные, доступные и надёжные цифровые решения, упрощающие повседневные задачи.\nВидение\nСделать технологии ближе к людям с помощью простых продуктов, ориентированных на их потребности.\nУслуги\nРазработка ПО, мобильных приложений, веб-платформ и цифровых решений.\nКонтакты\nЭл. почта: innovatech.1801@gmail.com | Сайт: https://innovatech1801.netlify.app/\nВерсии и поддержка\nПосетите официальный сайт для просмотра версий, поддержки и каналов связи. Привязанная коммерческая лицензия является неформальным деловым обозначением и не представляет государственную лицензию или торговый реестр.';

  @override
  String get innovatechLinkLabels =>
      'Официальный сайт\nПолитика конфиденциальности\nУсловия использования\nПравовое уведомление\nКоммерческая лицензия (неформальная идентификация)';

  @override
  String get noteLabel => 'Заметка';

  @override
  String get noteOptional => 'Необязательно';

  @override
  String get noteSemanticLabel => 'Заметка, необязательно';

  @override
  String noteCounter(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String noteTooLong(int max) {
    return 'Заметка не может превышать $max символов.';
  }

  @override
  String get editItem => 'Изменить товар';

  @override
  String get shareShoppingList => 'Поделиться списком покупок';

  @override
  String get quickAddWithNote => 'Добавить с заметкой';

  @override
  String get addNote => 'Добавить заметку';

  @override
  String get faqCopy =>
      'Как добавить продукты?\nВ Кладовой нажмите Добавить и укажите название, категорию, количество и единицу.\nКак отметить покупки?\nВ Покупках отметьте купленные товары или используйте историю покупок.\nКак создавать категории?\nПри создании или изменении продукта выберите подходящую доступную категорию.\nКак переместить продукты?\nИзмените продукт, обновив место или количество, или откройте Движения в Кладовой.\nКак восстановить данные?\nОткройте Настройки > Резервные копии и выберите Восстановить копию для файла .alacena.';

  @override
  String get privacyCopy =>
      'Управление запасами\nAlacena сохраняет запасы, покупки и заметки локально, чтобы вы могли управлять кладовой.\nХранимые данные\nПриложение может хранить на устройстве названия, количество, категории, фото, заметки и настройки.\nРезервные копии\nВы можете создавать локальные копии .alacena. Они покидают устройство только при ручном экспорте.\nСинхронизация\nВ этой версии нет облачной синхронизации или отправки данных на серверы Innovatech.\nСайт и поддержка Innovatech\nПри обращении в Innovatech через сайт или почту действует политика конфиденциальности выбранного канала.';

  @override
  String get termsCopy =>
      'Использование приложения\nAlacena предоставляется для личного локального управления запасами, покупками и рецептами законным и ответственным образом.\nЛокальное хранение\nДанные хранятся локально на вашем устройстве. Вы отвечаете за защиту устройства и экспортированных копий.\nСинхронизация\nТекущая версия не синхронизирует данные с облаком и не передаёт ваши запасы автоматически.\nОтветственность за данные\nВсегда проверяйте сроки годности, аллергены, свежесть и безопасность продуктов перед приготовлением.\nИнтеллектуальная собственность и изменения\nБренд, дизайн и ПО Alacena принадлежат Innovatech или её лицензиарам. Innovatech может обновлять приложение и настоящие условия.';

  @override
  String get aiDisclosureCopy =>
      'Alacena не запускает модели искусственного интеллекта и не отправляет данные об остатках в сервисы ИИ. Подбор блюд вычисляется локально путём сопоставления доступных продуктов со временем суток.\nПри разработке использовались инструменты ИИ для помощи в программировании и составлении текстов. Innovatech несёт ответственность за проверку ПО и публикуемых материалов. Рецепты носят информационный характер; проверяйте состав, аллергены, сроки годности и безопасность приготовления.';

  @override
  String externalLinkFailed(String url) {
    return 'Не удалось открыть ссылку: $url';
  }

  @override
  String get notifications => 'Уведомления';

  @override
  String get noPendingNotifications =>
      'Нет ожидающих напоминаний о сроке годности.';

  @override
  String expiredDate(String date) {
    return 'Истёк $date';
  }

  @override
  String get backupFrequency =>
      'Частота автоматического резервного копирования';

  @override
  String get backupNever => 'Никогда';

  @override
  String get backupDaily => 'Ежедневно';

  @override
  String get backupWeekly => 'Еженедельно';

  @override
  String get backupMonthly => 'Ежемесячно';

  @override
  String get backupEveryThreeMonths => 'Каждые 3 месяца';

  @override
  String backupEveryNDays(int days) {
    return 'Каждые $days дн.';
  }

  @override
  String get backupCustomDays => 'Дней между копиями';

  @override
  String get backupLast => 'Последняя копия';

  @override
  String get backupNext => 'Следующая копия';

  @override
  String get retry => 'Повторить';

  @override
  String get dishDescriptionTitle => 'Описание';

  @override
  String get dishIngredientsTitle => 'Ингредиенты';

  @override
  String get dishRecipeTitle => 'Рецепт';

  @override
  String get locrioVariantsTitle => 'Варианты локрио';

  @override
  String get baseRecipeTitle => 'Базовый рецепт';

  @override
  String get relatedRecipesTitle => 'Похожие рецепты';

  @override
  String get variantLabel => 'Вариант';

  @override
  String get backupCustomRange => 'Введите число от 1 до 365.';

  @override
  String get backupRetentionWarning =>
      'При достижении лимита самая старая автокопия будет удалена автоматически.';

  @override
  String backupRetentionDeleteConfirm(int count) {
    return 'Сверх нового лимита есть $count действительных автокопий. Удалить $count самых старых? Ручные экспорты и копии перед восстановлением затронуты не будут.';
  }

  @override
  String backupRetentionEvent(String date, int count) {
    return 'Копия от $date была удалена из-за лимита $count.';
  }

  @override
  String get shareRecipe => 'Поделиться рецептом';

  @override
  String get purchaseHistory => 'История покупок';

  @override
  String get purchaseHistoryEmpty => 'В истории пока нет покупок.';

  @override
  String get purchaseReversalPrompt =>
      'Отменить эту покупку и вернуть товар в список?';

  @override
  String get purchaseReversalConflict =>
      'Покупку нельзя отменить: после неё изменились запасы. Данные не изменены.';

  @override
  String get purchaseReversalSuccess =>
      'Покупка отменена, товар возвращён в список.';

  @override
  String get deletePurchasePrompt => 'Удалить эту запись о покупке?';

  @override
  String get newRecipe => 'Новый рецепт';

  @override
  String get recipeNameSemantic => 'Название рецепта, обязательно';

  @override
  String get recipeDescriptionLimit => 'До 500 символов';

  @override
  String get recipeMealTypes => 'Время приёма пищи';

  @override
  String get recipeServings => 'Порции';

  @override
  String get recipePrepTime => 'Подготовка (мин)';

  @override
  String get recipeCookTime => 'Готовка (мин)';

  @override
  String get recipeDifficulty => 'Сложность';

  @override
  String get recipeEasy => 'Лёгкая';

  @override
  String get recipeMedium => 'Средняя';

  @override
  String get recipeHard => 'Сложная';

  @override
  String get favoriteRecipe => 'Избранное';

  @override
  String get recipeFindIngredient => 'Найти ингредиент';

  @override
  String get recipeIngredientQuantity => 'Количество';

  @override
  String get recipeAtTaste => 'По вкусу';

  @override
  String get recipeStepLimit =>
      'Каждый шаг должен содержать от 1 до 500 символов.';

  @override
  String get recipeNoteLimit => 'До 1000 символов';

  @override
  String get recipeBreakfast => 'Завтрак';

  @override
  String get recipeLunch => 'Обед';

  @override
  String get recipeDinner => 'Ужин';

  @override
  String get recipeAnytime => 'В любое время';

  @override
  String get recipeDraftQuestion =>
      'Найден сохранённый черновик. Продолжить редактирование?';

  @override
  String get recipeContinueDraft => 'Продолжить редактирование';

  @override
  String get recipeDiscardDraft => 'Удалить черновик';

  @override
  String get recipeDiscardChanges => 'Отменить изменения?';

  @override
  String recipeSimilarPrompt(String name) {
    return 'Возможно, вы имели в виду «$name»?';
  }

  @override
  String get recipeNameDuplicatePrompt =>
      'У вас уже есть рецепт с таким названием. Сохранить всё равно?';

  @override
  String get recipeSaveFailed =>
      'Не удалось сохранить рецепт. Попробуйте снова.';

  @override
  String get recipeLoadFailed => 'Не удалось загрузить рецепт.';

  @override
  String get recipeIngredientLimit => 'Максимум 60 ингредиентов.';

  @override
  String get moveUp => 'Переместить вверх';

  @override
  String get moveDown => 'Переместить вниз';

  @override
  String get recipeAliases => 'Синонимы через запятую';

  @override
  String get recipeSaved => 'Рецепт сохранён.';

  @override
  String get recipeDraftTitle => 'Черновик рецепта';

  @override
  String get recipeCreateIngredient => 'Создать ингредиент';

  @override
  String get recipeDefaultUnit => 'Единица по умолчанию';

  @override
  String get recipeNameDuplicate => 'Такое название рецепта уже есть';

  @override
  String get recipeAddIngredient => 'Добавить ингредиент';

  @override
  String get recipeAddStep => 'Добавить шаг';

  @override
  String get recipeUnsavedQuestion =>
      'Изменения будут сохранены как локальный черновик.';

  @override
  String get recipeEdit => 'Редактировать рецепт';

  @override
  String get favoritesOnly => 'Только избранное';

  @override
  String get noFavoriteDishes => 'У вас пока нет избранных блюд.';

  @override
  String get allFilter => 'Все';

  @override
  String get breakfastFilter => 'Завтрак';

  @override
  String get lunchFilter => 'Обед';

  @override
  String get snackFilter => 'Перекус';

  @override
  String get dinnerFilter => 'Ужин';

  @override
  String get drinksFilter => 'Напитки';

  @override
  String get dessertsFilter => 'Десерты';

  @override
  String get snacksFilter => 'Закуски';

  @override
  String get close => 'Закрыть';

  @override
  String get edit => 'Редактировать';

  @override
  String get expirationLabel => 'Срок годности';

  @override
  String get pantrySingleProduct => '1 продукт зарегистрирован';

  @override
  String pantryMultipleProducts(int count) {
    return 'Зарегистрировано продуктов: $count';
  }

  @override
  String pantryFilteredCount(int shown, int total) {
    return 'Показано $shown из $total';
  }

  @override
  String get pantrySearchHint =>
      'Поиск по названию, категории, месту или заметке';

  @override
  String get clearSearch => 'Очистить поиск';

  @override
  String get filtersLabel => 'Фильтры';

  @override
  String get clearFilters => 'Сбросить фильтры';

  @override
  String get filterExpired => 'Просроченные';

  @override
  String get filterExpiringSoon => 'Скоро истечёт';

  @override
  String get filterNoExpiration => 'Без срока годности';

  @override
  String get quantityAvailable => 'В наличии (> 1)';

  @override
  String get quantityLow => 'Мало (≤ 1)';

  @override
  String get quantityOut => 'Нет в наличии';

  @override
  String get noFilterResults =>
      'Нет продуктов, подходящих под текущие фильтры.';

  @override
  String get viewPhoto => 'Открыть фото';

  @override
  String get zoomReset => 'Сбросить масштаб';

  @override
  String get imageLoadFailed => 'Не удалось загрузить изображение.';

  @override
  String get recommendedDrinkTitle => 'Рекомендуемый напиток';

  @override
  String get recommendedDishTitle => 'Рекомендуемое блюдо';

  @override
  String get pairingReasonCitrusSavory =>
      'Яркая цитрусовая кислинка освежает и уравновешивает насыщенные и жареные блюда.';

  @override
  String get pairingReasonCitrusSeafood =>
      'Свежие цитрусовые ноты подчёркивают вкус рыбы и морепродуктов.';

  @override
  String get pairingReasonWarmBreakfast =>
      'Тёплые обжаренные ноты гармонируют с завтраками и закусками.';

  @override
  String get pairingReasonWarmDessert =>
      'Тёплый сливочный вкус идеально подходит к традиционным десертам.';

  @override
  String get pairingReasonHerbalLight =>
      'Травяные мягкие ноты отлично дополняют лёгкие блюда и тёплые супы.';

  @override
  String get pairingReasonSmoothieSavory =>
      'Нежная фруктовая сладость приятно контрастирует с солёными закусками.';

  @override
  String get pairingReasonEarthyBalanced =>
      'Дарит естественную свежесть и мягкий баланс повседневным блюдам.';

  @override
  String get pairingReasonFestiveRoast =>
      'Пряные ноты прекрасно дополняют традиционные десерты и запечённое мясо.';

  @override
  String get pairingReasonGeneral =>
      'Освежающее и гармоничное сочетание для этого блюда.';

  @override
  String recipeMinutesShort(int minutes) {
    return '$minutes мин';
  }

  @override
  String get idealDish => 'Идеальное блюдо';

  @override
  String get idealDishSubtitle => 'Лучшее совпадение с вашей кладовой';

  @override
  String get randomDishTitle => 'Случайное блюдо';

  @override
  String get randomDishSubtitle => 'Удивите себя случайным выбором';

  @override
  String get toastMarkedBought => 'Отмечено как купленное';

  @override
  String get toastShoppingDeleted => 'Позиция удалена';

  @override
  String get toastPantryAdded => 'Добавлено в кладовую';

  @override
  String get toastPantryDeleted => 'Удалено из кладовой';

  @override
  String get toastChangesSaved => 'Изменения сохранены';

  @override
  String get toastShoppingAdded => 'Добавлено в список покупок';

  @override
  String get toastIngredientsAdded => 'Ингредиенты добавлены в список покупок';

  @override
  String get toastMarkedOutOfStock => 'Отмечено как закончилось';

  @override
  String get toastRecipeDeleted => 'Рецепт удалён';

  @override
  String get toastActionFailed => 'Не удалось выполнить действие';

  @override
  String get contextViewDetails => 'Подробнее';

  @override
  String get contextEditInfo => 'Редактировать данные';

  @override
  String get contextEditQuantity => 'Изменить количество';

  @override
  String get contextUpdateInfo => 'Обновить данные';

  @override
  String get contextMarkOutOfStock => 'Отметить как закончилось';

  @override
  String get contextMarkBought => 'Отметить как купленное';

  @override
  String get contextAddToShopping => 'Добавить в список покупок';

  @override
  String get contextAddToPantry => 'Добавить в кладовую';

  @override
  String get contextViewRecipe => 'Открыть полный рецепт';

  @override
  String get contextAddFavorite => 'Добавить в избранное';

  @override
  String get contextRemoveFavorite => 'Удалить из избранного';

  @override
  String get contextAddIngredientsToShopping => 'Добавить ингредиенты в список';

  @override
  String get contextShare => 'Поделиться';

  @override
  String get contextViewInfo => 'Показать информацию';

  @override
  String get variantsTitle => 'Варианты';

  @override
  String get shoppingSearchHint =>
      'Поиск по названию, категории, единице или заметке';

  @override
  String get filterPending => 'Ожидают';

  @override
  String get filterBought => 'Купленные';

  @override
  String get filterToday => 'Сегодня';

  @override
  String get filterLast7Days => 'За 7 дней';

  @override
  String get filterOlder => 'Ранее';

  @override
  String get noShoppingFilterResults =>
      'Нет товаров, соответствующих поиску или фильтрам.';

  @override
  String get shoppingSingleItem => '1 позиция в списке';

  @override
  String shoppingMultipleItems(int count) {
    return '$count поз. в списке';
  }

  @override
  String get generalSettings => 'Общие настройки';

  @override
  String get legalAndSupport => 'Правовая информация и поддержка';

  @override
  String get appliancesTitle => 'Кухонная техника';

  @override
  String get appliancesDescription =>
      'Управляйте кухонной техникой для персональных рекомендаций рецептов.';

  @override
  String get soundsTitle => 'Звуки';

  @override
  String get creditsTitle => 'Благодарности';

  @override
  String get legalHubTitle => 'Юридический центр и источники';

  @override
  String get openSourceLicensesTitle => 'Лицензии открытого ПО';

  @override
  String get usageGuideTitle => 'Руководство пользователя';

  @override
  String get contactSupportTitle => 'Контакты и поддержка';

  @override
  String get backupsTitle => 'Резервные копии';

  @override
  String get innovatechTermsTitle => 'Условия Innovatech';

  @override
  String get innovatechPrivacyTitle => 'Конфиденциальность Innovatech';

  @override
  String get deviceDataPrivacyNote =>
      'Ваши данные остаются на устройстве. Вы можете экспортировать базу данных и связанные фотографии.';

  @override
  String get searchFoodHint => 'Поиск продукта...';

  @override
  String get withPhotoFilter => 'С фото';

  @override
  String get missingFirstSort => 'Сначала недостающие';

  @override
  String get noResultsLabel => 'Нет результатов';

  @override
  String get selectOptionLabel => 'Выбрать вариант';

  @override
  String get searchOptionHint => 'Поиск варианта...';
}
