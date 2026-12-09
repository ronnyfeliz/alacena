// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Alacena';

  @override
  String get home => 'الرئيسية';

  @override
  String get pantry => 'المخزن';

  @override
  String get shopping => 'التسوق';

  @override
  String get dishes => 'الأطباق';

  @override
  String get settings => 'الإعدادات';

  @override
  String get addItem => 'إضافة عنصر';

  @override
  String get emptyPantry => 'مخزنك فارغ.';

  @override
  String get randomDish => 'طبق عشوائي';

  @override
  String get available => 'متوفر';

  @override
  String get missing => 'ناقص';

  @override
  String get addMissing => 'أضف المكونات الناقصة إلى قائمتي';

  @override
  String get theme => 'المظهر';

  @override
  String get language => 'اللغة';

  @override
  String get system => 'النظام';

  @override
  String get light => 'فاتح';

  @override
  String get dark => 'داكن';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get undo => 'تراجع';

  @override
  String get shareDiagnosticLog => 'مشاركة سجل الأخطاء';

  @override
  String get bought => 'تم الشراء';

  @override
  String get itemName => 'الاسم';

  @override
  String get inputNameRequired => 'أدخل اسمًا.';

  @override
  String inputNameMin(int min) {
    return 'يجب ألا يقل الاسم عن $min أحرف.';
  }

  @override
  String inputNameMax(int max) {
    return 'يجب ألا يزيد الاسم عن $max حرفًا.';
  }

  @override
  String get inputNameNeedsLetter =>
      'أدخل اسمًا صالحًا يحتوي على حرف واحد على الأقل.';

  @override
  String get inputQuantityRequired => 'أدخل الكمية.';

  @override
  String get inputQuantityInvalid => 'أدخل رقمًا صالحًا، مثل 2 أو 2.5.';

  @override
  String get inputQuantityPositive => 'يجب أن تكون الكمية أكبر من 0.';

  @override
  String inputQuantityMax(int max) {
    return 'يجب ألا تتجاوز الكمية $max.';
  }

  @override
  String inputQuantityPrecision(int n) {
    return 'تسمح هذه الوحدة بما يصل إلى $n منازل عشرية.';
  }

  @override
  String get inputUnitRequired => 'اختر وحدة.';

  @override
  String inputUnitUnsupported(String unit) {
    return 'الوحدة $unit غير متوافقة مع هذا المنتج.';
  }

  @override
  String get inputDateTooFar => 'لا يمكن أن يتجاوز التاريخ 10 سنوات من الآن.';

  @override
  String get inputExpiredWarning => 'انتهت صلاحية هذا المنتج.';

  @override
  String inputIntegerRange(int min, int max) {
    return 'أدخل رقمًا بين $min و$max.';
  }

  @override
  String get inputPhotoUnsupported =>
      'تنسيق غير مدعوم. استخدم JPG أو PNG أو WebP.';

  @override
  String inputPhotoTooLarge(int max) {
    return 'يتجاوز حجم الصورة الحد الأقصى وهو $max ميغابايت.';
  }

  @override
  String get inputPhotoUnreadable => 'تعذرت قراءة الصورة. اختر صورة أخرى.';

  @override
  String get inputReviewFields => 'راجع الحقول المحددة.';

  @override
  String get duplicateTitle => 'يوجد منتج بالعبوة نفسها بالفعل.';

  @override
  String get duplicateSum => 'أضف إلى الموجود';

  @override
  String get duplicateSeparate => 'أنشئ عنصرًا منفصلًا';

  @override
  String get openSettings => 'افتح الإعدادات';

  @override
  String get inputPhotoPermission =>
      'الإذن معطّل. افتح الإعدادات للسماح بالوصول.';

  @override
  String get category => 'الفئة';

  @override
  String get quantity => 'الكمية';

  @override
  String get location => 'الموقع';

  @override
  String get faq => 'الأسئلة الشائعة';

  @override
  String get terms => 'الشروط والأحكام';

  @override
  String get privacy => 'سياسة الخصوصية';

  @override
  String get aboutAlacena => 'حول Alacena';

  @override
  String get aboutInnovatech => 'حول Innovatech';

  @override
  String get noRecipes => 'لا توجد أطباق لهذا الوقت من اليوم.';

  @override
  String get freeOffline => 'مجاني، بلا إعلانات، ويعمل دون اتصال.';

  @override
  String homeSummary(String count) {
    return 'مطبخك منظم بطريقتك. لديك $count عناصر في المنزل.';
  }

  @override
  String get pantryDescription => 'تصفّح أطعمتك ونظّمها.';

  @override
  String get shoppingDescription => 'دوّن ما تحتاج إليه وأضفه إلى المخزن.';

  @override
  String get dishIdeasDescription =>
      'أفكار لأطباق دومينيكانية مما لديك في المنزل.';

  @override
  String get informationDescription => 'معلومات ومساعدة وشروط.';

  @override
  String get quickRegistration => 'إدخال سريع';

  @override
  String get unitOptional => 'الوحدة';

  @override
  String get chooseGallery => 'الاختيار من المعرض';

  @override
  String get takePhoto => 'التقاط صورة';

  @override
  String get addPhoto => 'إضافة صورة';

  @override
  String get addPhotoOptional => 'إضافة صورة (اختياري)';

  @override
  String get photoSelected => 'تم اختيار الصورة';

  @override
  String expirationDate(String date) {
    return 'تنتهي الصلاحية في $date';
  }

  @override
  String get addExpirationOptional => 'إضافة تاريخ انتهاء الصلاحية (اختياري)';

  @override
  String get emptyShopping => 'قائمة التسوق فارغة.';

  @override
  String get assumedBasicsTitle => 'أساسيات مفترضة';

  @override
  String get assumedBasicsDescription =>
      'تُعد المكونات المفعّلة متوفرة في اقتراحات الأطباق حتى إن لم تكن مسجلة في المخزن.';

  @override
  String get dishTimeDescription => 'حسب المكونات ووقت اليوم';

  @override
  String get onlyOneMissing => 'ينقص مكوّن واحد فقط';

  @override
  String matchPercentage(int percent) {
    return 'تطابق $percent%';
  }

  @override
  String get optionalIngredient => 'اختياري';

  @override
  String get expirationNotificationTitle => 'Alacena: تحقّق من أطعمتك';

  @override
  String expirationNotificationBody(String name) {
    return 'تنتهي صلاحية $name اليوم.';
  }

  @override
  String get expirationChannelName => 'تذكيرات انتهاء الصلاحية';

  @override
  String get expirationChannelDescription =>
      'تذكيرات محلية بمواعيد انتهاء صلاحية الطعام.';

  @override
  String loadingFailed(String error) {
    String _temp0 = intl.Intl.selectLogic(error, {'other': ''});
    return '$_temp0تعذر تحميل هذه المعلومات. يُرجى المحاولة مرة أخرى.';
  }

  @override
  String get categoryGroceries => 'مواد غذائية';

  @override
  String get categoryMeat => 'لحوم';

  @override
  String get categoryDairy => 'ألبان';

  @override
  String get categoryGrains => 'حبوب';

  @override
  String get categorySpices => 'توابل';

  @override
  String get categoryCondiments => 'منكّهات';

  @override
  String get categoryBeverages => 'مشروبات';

  @override
  String get categoryCleaning => 'مواد تنظيف';

  @override
  String get categoryOther => 'أخرى';

  @override
  String get backupCopy =>
      'استعادة نسخة احتياطية\nالتاريخ: [%date%] - المخطط: [%schema%] - [%photoSummary%] سيؤدي هذا إلى استبدال بيانات Alacena الحالية. إذا فشل التحقق النهائي، فستُستعاد قاعدة البيانات السابقة إن أمكن.\nالصور المضمنة: [%count%].\nهذه النسخة الأقدم لا تحتوي على صور.\nالنسخ الاحتياطية\nتُنشأ النسخ وتحفظ محلياً. تبقى النسخة التلقائية في التخزين الخاص للتطبيق؛ صدّر نسخة لحفظها خارج الجهاز. يحدد نظام Android وقت تشغيل المهام التلقائية.\nنسخ احتياطي تلقائي\nآخر نسخة تلقائية\nخطأ: [%error%]\nلم تكتمل أي نسخة احتياطية تلقائية بعد.\nالتكرار\nيومياً\nأسبوعياً\nالنسخ التلقائية المحفوظة\nإنشاء وتصدير نسخة\nاستعادة نسخة\nتشمل النسخ قاعدة البيانات والصور المحفوظة بالتطبيق. تُحفظ النسخ التلقائية وفق الحد المختار، إلى جانب ما يصل إلى خمس عمليات تصدير يدوية. قد يؤدي إلغاء التثبيت إلى حذف جميع النسخ المحلية.\nالملف غير صالح أو يتجاوز 64 ميجابايت.\nتعذر فتح منتقي الملفات: [%error%]\nتعذرت قراءة الملف: [%error%]\nالنسخة الاحتياطية غير صالحة: [%error%]\nتعذرت استعادة النسخة الاحتياطية: [%error%]\nتمت استعادة النسخة الاحتياطية بنجاح.\nتعذر إنشاء النسخة الاحتياطية: [%error%]\nتم إنشاء النسخة. احفظها في مكان آمن.\nتعذر تحديث الجدولة التلقائية: [%error%]\nاستعادة\nنسخة Alacena الاحتياطية';

  @override
  String get soundCopy =>
      'تعذر تحميل إعدادات الصوت.\nالمؤثرات الصوتية\nتعذر الحفظ: [%error%]\nمستوى صوت المؤثرات';

  @override
  String get infoCopy =>
      'تطوير Innovatech\nشعار Alacena الرسمي\nالمعلومات القانونية\nاستخدام الذكاء الاصطناعي\nالشكر والمصادر\nتراخيص المصادر المفتوحة\nعرض التراخيص المضمنة\nاطلع على تراخيص Flutter وDart والحزم المضمنة في Alacena.\nإظهار التراخيص\nالإصدار 1.0.0 - تطوير Innovatech\nفي حال وجود تعارض تسود النسخة الإسبانية.\nقراءة النسخة الكاملة على الويب\nالشكر والمصادر';

  @override
  String get aboutAlacenaCopy =>
      'ما هو تطبيق Alacena\nتطبيق Alacena هو تطبيق مجاني بدون إعلانات ويعمل دون اتصال لتنظيم مخزن المنزل وقائمة التسوق والأطباق الدومينيكية على جهازك.\nالهدف\nمساعدة العائلات على متابعة المتوفر لديها وتقليل الهدر وتخطيط التسوق والوجبات بسهولة.\nالميزات الرئيسية\nجرد المخزن، قائمة التسوق، السجل، الوصفات والأطباق، الإشعارات المحلية، النسخ الاحتياطي المحلي، وإعدادات اللغة والمظهر والأصوات.\nالمزايا\nتبقى بياناتك على جهازك، ويعمل التطبيق دون إنترنت، ويساعدك على اتخاذ قرار سريع بشأن ما تشتريه أو تطبخه.\nالإصدار\nالإصدار 1.0.0 - تطوير Innovatech';

  @override
  String get aboutInnovatechCopy =>
      'من نحن\nتطوّر شركة Innovatech تطبيقات ومنصات وحلولاً رقمية انطلاقاً من باني، بيرافيا، جمهورية الدومينيكان.\nالرسالة\nابتكار حلول رقمية مفيدة وسهلة الوصول وموثوقة تسهّل المهام اليومية.\nالرؤية\nتقريب التكنولوجيا من مزيد من الناس عبر منتجات بسيطة تركز على احتياجاتهم.\nالخدمات\nتطوير البرمجيات، تطبيقات الهواتف، منصات الويب والحلول الرقمية.\nالتواصل\nالبريد الإلكتروني: innovatech.1801@gmail.com | الموقع: https://innovatech1801.netlify.app/\nالإصدارات والدعم\nزر الموقع الرسمي للاطلاع على الإصدارات والدعم وقنوات التواصل. الرخصة التجارية المرتبطة هي تعريف تجاري غير رسمي ولا تُعد ترخيصاً حكومياً أو سجلاً تجارياً.';

  @override
  String get innovatechLinkLabels =>
      'الموقع الرسمي\nسياسة الخصوصية\nالشروط\nالإشعار القانوني\nالرخصة التجارية (تعريف غير رسمي)';

  @override
  String get noteLabel => 'ملاحظة';

  @override
  String get noteOptional => 'اختياري';

  @override
  String get noteSemanticLabel => 'ملاحظة، اختياري';

  @override
  String noteCounter(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String noteTooLong(int max) {
    return 'لا يمكن أن تتجاوز الملاحظة $max حرفًا.';
  }

  @override
  String get editItem => 'تحرير العنصر';

  @override
  String get shareShoppingList => 'مشاركة قائمة التسوق';

  @override
  String get quickAddWithNote => 'إضافة مع ملاحظة';

  @override
  String get addNote => 'إضافة ملاحظة';

  @override
  String get faqCopy =>
      'كيف أضيف منتجات؟\nمن المخزن اضغط إضافة وأدخل الاسم والفئة والكمية والوحدة.\nكيف أسجل المشتريات؟\nمن التسوق حدد العناصر المشتراة أو استخدم السجل لمراجعة مشترياتك.\nكيف أنشئ فئات؟\nعند إنشاء منتج أو تعديله، اختر الفئة المتاحة الأنسب لوصفه.\nكيف أنقل المنتجات؟\nعدّل المنتج وحدّث الموقع أو الكمية، أو راجع الحركات في المخزن.\nكيف أستعيد البيانات؟\nاذهب إلى الإعدادات > النسخ الاحتياطية واستخدم استعادة نسخة لاستيراد ملف .alacena.';

  @override
  String get privacyCopy =>
      'إدارة المخزون\nيحفظ Alacena مخزونك ومشترياتك وملاحظاتك محلياً لإدارة مطبخك.\nالبيانات المحفوظة\nقد يحفظ التطبيق على الجهاز أسماء المنتجات والكميات والفئات والصور والملاحظات والتفضيلات.\nالنسخ الاحتياطية\nيمكنك إنشاء نسخ .alacena محلياً، ولا تغادر الجهاز إلا عند تصديرها بنفسك.\nالمزامنة\nلا توجد مزامنة تلقائية أو إرسال بيانات إلى خوادم Innovatech في هذا الإصدار.\nموقع ودعم Innovatech\nعند التواصل مع Innovatech عبر الويب أو البريد الإلكتروني تنطبق سياسة خصوصية تلك القناة.';

  @override
  String get termsCopy =>
      'استخدام التطبيق\nيُوفّر تطبيق Alacena للاستخدام الشخصي والمحلي لإدارة المخزون والمشتريات والوصفات بشكل قانوني ومسؤول.\nالتخزين المحلي\nتُحفظ البيانات محلياً على جهازك، وأنت مسؤول عن حماية الجهاز والنسخ المُصدّرة.\nالمزامنة\nالإصدار الحالي لا يزامن البيانات سحابياً ولا يرسل مخزونك تلقائياً.\nمسؤولية البيانات\nتحقق دائماً من تواريخ الانتهاء والحساسية وسلامة الطعام وجودته قبل الاستهلاك أو الطهي.\nالملكية الفكرية والتغييرات\nتعود العلامة والتصميم وبرمجيات Alacena إلى Innovatech أو مرخصيها، ويمكن لـ Innovatech تحديث التطبيق وهذه الشروط.';

  @override
  String get aiDisclosureCopy =>
      'لا يشغّل تطبيق Alacena نماذج ذكاء اصطناعي ولا يرسل بيانات المخزون إلى خدمات ذكاء اصطناعي. تُحسب اقتراحات الأطباق محلياً بمقارنة المكونات المتوفرة بوقت اليوم.\nاستُخدمت أدوات ذكاء اصطناعي أثناء التطوير للمساعدة في البرمجة والصياغة. وتظل Innovatech مسؤولة عن مراجعة البرمجيات والمحتوى المنشور. الوصفات إرشادية؛ يُرجى التحقق من المكونات والحساسية وتواريخ الانتهاء وسلامة التحضير.';

  @override
  String externalLinkFailed(String url) {
    return 'تعذر فتح الرابط: $url';
  }

  @override
  String get notifications => 'الإشعارات';

  @override
  String get noPendingNotifications => 'لا توجد تنبيهات صلاحية معلقة.';

  @override
  String expiredDate(String date) {
    return 'انتهى في $date';
  }

  @override
  String get backupFrequency => 'تكرار النسخ الاحتياطية';

  @override
  String get backupNever => 'أبدًا';

  @override
  String get backupDaily => 'يوميًا';

  @override
  String get backupWeekly => 'أسبوعيًا';

  @override
  String get backupMonthly => 'شهريًا';

  @override
  String get backupEveryThreeMonths => 'كل 3 أشهر';

  @override
  String backupEveryNDays(int days) {
    return 'كل $days يوم';
  }

  @override
  String get backupCustomDays => 'الأيام بين النسخ';

  @override
  String get backupLast => 'آخر نسخة';

  @override
  String get backupNext => 'النسخة التالية';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get dishDescriptionTitle => 'الوصف';

  @override
  String get dishIngredientsTitle => 'المكونات';

  @override
  String get dishRecipeTitle => 'الوصفة';

  @override
  String get locrioVariantsTitle => 'أنواع اللوكريو';

  @override
  String get baseRecipeTitle => 'الوصفة الأساسية';

  @override
  String get relatedRecipesTitle => 'وصفات ذات صلة';

  @override
  String get variantLabel => 'نسخة';

  @override
  String get backupCustomRange => 'أدخل رقمًا من 1 إلى 365.';

  @override
  String get backupRetentionWarning =>
      'عند الوصول إلى الحد، سيتم حذف أقدم نسخة احتياطية تلقائية تلقائياً.';

  @override
  String backupRetentionDeleteConfirm(int count) {
    return 'توجد $count نسخ تلقائية صالحة تتجاوز الحد الجديد. هل تريد حذف أقدم $count؟ لن تتأثر التصدير اليدوية ونسخ الأمان السابقة للاستعادة.';
  }

  @override
  String backupRetentionEvent(String date, int count) {
    return 'تم حذف نسخة بتاريخ $date بسبب الحد البالغ $count.';
  }

  @override
  String get shareRecipe => 'مشاركة الوصفة';

  @override
  String get purchaseHistory => 'سجل المشتريات';

  @override
  String get purchaseHistoryEmpty => 'لا توجد مشتريات في السجل بعد.';

  @override
  String get purchaseReversalPrompt =>
      'هل تريد التراجع عن هذه العملية وإعادة المنتج إلى قائمتك؟';

  @override
  String get purchaseReversalConflict =>
      'تعذر التراجع: تغيّر المخزون بعد هذه العملية. لم يتم تغيير أي بيانات.';

  @override
  String get purchaseReversalSuccess =>
      'تم التراجع عن الشراء وأعيد المنتج إلى القائمة.';

  @override
  String get deletePurchasePrompt => 'هل تريد حذف سجل الشراء هذا؟';

  @override
  String get newRecipe => 'وصفة جديدة';

  @override
  String get recipeNameSemantic => 'اسم الوصفة، مطلوب';

  @override
  String get recipeDescriptionLimit => 'حتى 500 حرف';

  @override
  String get recipeMealTypes => 'وقت الوجبة';

  @override
  String get recipeServings => 'الحصص';

  @override
  String get recipePrepTime => 'التحضير (دقيقة)';

  @override
  String get recipeCookTime => 'الطهي (دقيقة)';

  @override
  String get recipeDifficulty => 'الصعوبة';

  @override
  String get recipeEasy => 'سهلة';

  @override
  String get recipeMedium => 'متوسطة';

  @override
  String get recipeHard => 'صعبة';

  @override
  String get favoriteRecipe => 'مفضلة';

  @override
  String get recipeFindIngredient => 'ابحث عن مكون';

  @override
  String get recipeIngredientQuantity => 'الكمية';

  @override
  String get recipeAtTaste => 'حسب الرغبة';

  @override
  String get recipeStepLimit => 'يجب أن تحتوي كل خطوة على 1 إلى 500 حرف.';

  @override
  String get recipeNoteLimit => 'حتى 1000 حرف';

  @override
  String get recipeBreakfast => 'فطور';

  @override
  String get recipeLunch => 'غداء';

  @override
  String get recipeDinner => 'عشاء';

  @override
  String get recipeAnytime => 'في أي وقت';

  @override
  String get recipeDraftQuestion =>
      'تم العثور على مسودة محفوظة. هل تريد متابعة تعديلها؟';

  @override
  String get recipeContinueDraft => 'متابعة التعديل';

  @override
  String get recipeDiscardDraft => 'حذف المسودة';

  @override
  String get recipeDiscardChanges => 'تجاهل التغييرات؟';

  @override
  String recipeSimilarPrompt(String name) {
    return 'هل تقصد «$name»؟';
  }

  @override
  String get recipeNameDuplicatePrompt =>
      'لديك بالفعل وصفة بهذا الاسم. حفظ على أي حال؟';

  @override
  String get recipeSaveFailed => 'تعذر حفظ الوصفة. حاول مرة أخرى.';

  @override
  String get recipeLoadFailed => 'تعذر تحميل الوصفة.';

  @override
  String get recipeIngredientLimit => 'الحد الأقصى 60 مكوناً.';

  @override
  String get moveUp => 'تحريك لأعلى';

  @override
  String get moveDown => 'تحريك لأسفل';

  @override
  String get recipeAliases => 'أسماء بديلة مفصولة بفواصل';

  @override
  String get recipeSaved => 'تم حفظ الوصفة.';

  @override
  String get recipeDraftTitle => 'مسودة وصفة';

  @override
  String get recipeCreateIngredient => 'إنشاء مكون';

  @override
  String get recipeDefaultUnit => 'الوحدة الافتراضية';

  @override
  String get recipeNameDuplicate => 'اسم الوصفة موجود بالفعل';

  @override
  String get recipeAddIngredient => 'إضافة مكون';

  @override
  String get recipeAddStep => 'إضافة خطوة';

  @override
  String get recipeUnsavedQuestion => 'سيتم حفظ تغييراتك كمسودة محلية.';

  @override
  String get recipeEdit => 'تعديل الوصفة';

  @override
  String get favoritesOnly => 'المفضلة فقط';

  @override
  String get noFavoriteDishes => 'ليس لديك أطباق مفضلة بعد.';

  @override
  String get allFilter => 'الكل';

  @override
  String get breakfastFilter => 'الفطور';

  @override
  String get lunchFilter => 'الغداء';

  @override
  String get snackFilter => 'وجبة خفيفة';

  @override
  String get dinnerFilter => 'العشاء';

  @override
  String get drinksFilter => 'المشروبات';

  @override
  String get dessertsFilter => 'الحلويات';

  @override
  String get snacksFilter => 'مقبلات خفيفة';

  @override
  String get close => 'إغلاق';

  @override
  String get edit => 'تعديل';

  @override
  String get expirationLabel => 'تاريخ الانتهاء';

  @override
  String get pantrySingleProduct => 'منتج واحد مسجل';

  @override
  String pantryMultipleProducts(int count) {
    return '$count منتجات مسجلة';
  }

  @override
  String pantryFilteredCount(int shown, int total) {
    return 'عرض $shown من $total';
  }

  @override
  String get pantrySearchHint => 'ابحث بالاسم أو الفئة أو الموقع أو الملاحظة';

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String get filtersLabel => 'الفلاتر';

  @override
  String get clearFilters => 'مسح الفلاتر';

  @override
  String get filterExpired => 'منتهي الصلاحية';

  @override
  String get filterExpiringSoon => 'ينتهي قريباً';

  @override
  String get filterNoExpiration => 'بدون تاريخ انتهاء';

  @override
  String get quantityAvailable => 'متوفر (> 1)';

  @override
  String get quantityLow => 'كمية منخفضة (≤ 1)';

  @override
  String get quantityOut => 'نفد';

  @override
  String get noFilterResults =>
      'لا توجد منتجات تطابق معايير البحث أو الفلاتر الحالية.';

  @override
  String get viewPhoto => 'عرض الصورة';

  @override
  String get zoomReset => 'إعادة ضبط التكبير';

  @override
  String get imageLoadFailed => 'تعذر تحميل الصورة.';

  @override
  String get recommendedDrinkTitle => 'مشروب موصى به';

  @override
  String get recommendedDishTitle => 'طبق موصى به';

  @override
  String get pairingReasonCitrusSavory =>
      'الحموضة الحمضية المنعشة توازن الأطباق الغنية والمقلية.';

  @override
  String get pairingReasonCitrusSeafood =>
      'النكهات الحمضية تبرز طزاجة الأسماك والمأكولات البحرية.';

  @override
  String get pairingReasonWarmBreakfast =>
      'النكهات الدافئة والمحمصة تناسب الفطور والوجبات الخفيفة.';

  @override
  String get pairingReasonWarmDessert =>
      'القوام الدافئ والكريمي ينسجم مع الحلويات التقليدية.';

  @override
  String get pairingReasonHerbalLight =>
      'النكهات العشبية اللطيفة تكمل الوجبات الخفيفة والحساء الدافئ.';

  @override
  String get pairingReasonSmoothieSavory =>
      'القوام الكريمي وحلاوة الفواكه يصنعان تبايناً لذيذاً مع الموالح.';

  @override
  String get pairingReasonEarthyBalanced =>
      'يمنح انتعاشاً طبيعياً وتوازناً لطيفاً للوجبات اليومية.';

  @override
  String get pairingReasonFestiveRoast =>
      'النكهات المتبلة تعزز الحلويات التقليدية واللحوم المشوية.';

  @override
  String get pairingReasonGeneral => 'توليفة منعشة ومتوازنة ترافق هذا الطبق.';

  @override
  String recipeMinutesShort(int minutes) {
    return '$minutes د';
  }

  @override
  String get idealDish => 'الطبق المثالي';

  @override
  String get idealDishSubtitle => 'أفضل تطابق مع مخزنك';

  @override
  String get randomDishTitle => 'طبق عشوائي';

  @override
  String get randomDishSubtitle => 'فاجئ نفسك باختيار عشوائي';

  @override
  String get toastMarkedBought => 'تم تحديد العنصر كمُشترى';

  @override
  String get toastShoppingDeleted => 'تم حذف العنصر';

  @override
  String get toastPantryAdded => 'تمت إضافة العنصر إلى المخزن';

  @override
  String get toastPantryDeleted => 'تمت إزالة العنصر من المخزن';

  @override
  String get toastChangesSaved => 'تم حفظ التغييرات';

  @override
  String get toastShoppingAdded => 'تمت إضافة العنصر إلى قائمة التسوق';

  @override
  String get toastIngredientsAdded => 'تمت إضافة المكونات إلى قائمة التسوق';

  @override
  String get toastMarkedOutOfStock => 'تم تحديد العنصر كنفد';

  @override
  String get toastRecipeDeleted => 'تم حذف الوصفة';

  @override
  String get toastActionFailed => 'تعذر إتمام الإجراء';

  @override
  String get contextViewDetails => 'عرض التفاصيل';

  @override
  String get contextEditInfo => 'تعديل المعلومات';

  @override
  String get contextEditQuantity => 'تعديل الكمية';

  @override
  String get contextUpdateInfo => 'تحديث المعلومات';

  @override
  String get contextMarkOutOfStock => 'تحديد كنفد';

  @override
  String get contextMarkBought => 'تحديد كمُشترى';

  @override
  String get contextAddToShopping => 'إضافة إلى قائمة التسوق';

  @override
  String get contextAddToPantry => 'إضافة إلى المخزن';

  @override
  String get contextViewRecipe => 'عرض الوصفة الكاملة';

  @override
  String get contextAddFavorite => 'إضافة إلى المفضلة';

  @override
  String get contextRemoveFavorite => 'إزالة من المفضلة';

  @override
  String get contextAddIngredientsToShopping => 'إضافة المكونات إلى القائمة';

  @override
  String get contextShare => 'مشاركة';

  @override
  String get contextViewInfo => 'عرض المعلومات';

  @override
  String get variantsTitle => 'الأنواع';

  @override
  String get shoppingSearchHint => 'ابحث بالاسم أو الفئة أو الوحدة أو الملاحظة';

  @override
  String get filterPending => 'المعلقة';

  @override
  String get filterBought => 'المشتراة';

  @override
  String get filterToday => 'اليوم';

  @override
  String get filterLast7Days => 'آخر 7 أيام';

  @override
  String get filterOlder => 'الأقدم';

  @override
  String get noShoppingFilterResults =>
      'لا توجد عناصر تطابق البحث أو الفلاتر النشطة.';

  @override
  String get shoppingSingleItem => 'عنصر واحد في القائمة';

  @override
  String shoppingMultipleItems(int count) {
    return '$count عناصر في القائمة';
  }

  @override
  String get generalSettings => 'الإعدادات العامة';

  @override
  String get legalAndSupport => 'المعلومات القانونية والدعم';

  @override
  String get appliancesTitle => 'أجهزة المطبخ';

  @override
  String get appliancesDescription =>
      'أدِر أجهزة مطبخك للحصول على اقتراحات وصفات مخصصة.';

  @override
  String get soundsTitle => 'الأصوات';

  @override
  String get creditsTitle => 'الشكر والمصادر';

  @override
  String get legalHubTitle => 'المركز القانوني والحقوق';

  @override
  String get openSourceLicensesTitle => 'تراخيص المصادر المفتوحة';

  @override
  String get usageGuideTitle => 'دليل الاستخدام';

  @override
  String get contactSupportTitle => 'التواصل والدعم';

  @override
  String get backupsTitle => 'النسخ الاحتياطية';

  @override
  String get innovatechTermsTitle => 'شروط Innovatech';

  @override
  String get innovatechPrivacyTitle => 'خصوصية Innovatech';

  @override
  String get deviceDataPrivacyNote =>
      'تبقى بياناتك على الجهاز. يمكنك تصدير قاعدة البيانات والصور المرتبطة بها.';

  @override
  String get searchFoodHint => 'ابحث عن طعام...';

  @override
  String get withPhotoFilter => 'بصورة';

  @override
  String get missingFirstSort => 'الناقص أولاً';

  @override
  String get noResultsLabel => 'لا توجد نتائج';

  @override
  String get selectOptionLabel => 'اختر خياراً';

  @override
  String get searchOptionHint => 'ابحث عن خيار...';
}
