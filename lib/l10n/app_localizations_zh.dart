// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'Alacena';

  @override
  String get home => '首页';

  @override
  String get pantry => '食品储藏室';

  @override
  String get shopping => '购物清单';

  @override
  String get dishes => '菜肴';

  @override
  String get settings => '设置';

  @override
  String get addItem => '添加项目';

  @override
  String get emptyPantry => '储藏室为空。';

  @override
  String get randomDish => '随机菜肴';

  @override
  String get available => '已有';

  @override
  String get missing => '缺少';

  @override
  String get addMissing => '将缺少的食材加入清单';

  @override
  String get theme => '主题';

  @override
  String get language => '语言';

  @override
  String get system => '系统';

  @override
  String get light => '浅色';

  @override
  String get dark => '深色';

  @override
  String get save => '保存';

  @override
  String get cancel => '取消';

  @override
  String get delete => '删除';

  @override
  String get undo => '撤销';

  @override
  String get shareDiagnosticLog => '分享错误日志';

  @override
  String get bought => '已购买';

  @override
  String get itemName => '名称';

  @override
  String get inputNameRequired => '请输入名称。';

  @override
  String inputNameMin(int min) {
    return '名称至少需要 $min 个字符。';
  }

  @override
  String inputNameMax(int max) {
    return '名称不能超过 $max 个字符。';
  }

  @override
  String get inputNameNeedsLetter => '请输入至少包含一个字母的有效名称。';

  @override
  String get inputQuantityRequired => '请输入数量。';

  @override
  String get inputQuantityInvalid => '请输入有效数字，例如 2 或 2.5。';

  @override
  String get inputQuantityPositive => '数量必须大于 0。';

  @override
  String inputQuantityMax(int max) {
    return '数量不能超过 $max。';
  }

  @override
  String inputQuantityPrecision(int n) {
    return '此单位最多允许 $n 位小数。';
  }

  @override
  String get inputUnitRequired => '请选择单位。';

  @override
  String inputUnitUnsupported(String unit) {
    return '单位 $unit 不适用于此商品。';
  }

  @override
  String get inputDateTooFar => '日期不能超过十年后。';

  @override
  String get inputExpiredWarning => '此商品已过期。';

  @override
  String inputIntegerRange(int min, int max) {
    return '请输入 $min 到 $max 之间的数字。';
  }

  @override
  String get inputPhotoUnsupported => '不支持此格式。请使用 JPG、PNG 或 WebP。';

  @override
  String inputPhotoTooLarge(int max) {
    return '图片超过最大大小 $max MB。';
  }

  @override
  String get inputPhotoUnreadable => '无法读取图片，请选择其他图片。';

  @override
  String get inputReviewFields => '请检查标记的字段。';

  @override
  String get duplicateTitle => '已存在相同规格的商品。';

  @override
  String get duplicateSum => '添加到现有商品';

  @override
  String get duplicateSeparate => '单独创建';

  @override
  String get openSettings => '打开设置';

  @override
  String get inputPhotoPermission => '权限已关闭。请打开设置以允许访问。';

  @override
  String get category => '类别';

  @override
  String get quantity => '数量';

  @override
  String get location => '位置';

  @override
  String get faq => '常见问题';

  @override
  String get terms => '条款和条件';

  @override
  String get privacy => '隐私政策';

  @override
  String get aboutAlacena => '关于 Alacena';

  @override
  String get aboutInnovatech => '关于 Innovatech';

  @override
  String get noRecipes => '此时段没有菜肴。';

  @override
  String get freeOffline => '免费、无广告，可离线使用。';

  @override
  String homeSummary(String count) {
    return '按自己的方式整理厨房。家中有 $count 件物品。';
  }

  @override
  String get pantryDescription => '查看并整理食品。';

  @override
  String get shoppingDescription => '记下需要购买的物品并添加到食品储藏室。';

  @override
  String get dishIdeasDescription => '用家中现有食材制作多米尼加菜肴的灵感。';

  @override
  String get informationDescription => '信息、帮助和条款。';

  @override
  String get quickRegistration => '快速录入';

  @override
  String get unitOptional => '单位（可选）';

  @override
  String get chooseGallery => '从图库选择';

  @override
  String get takePhoto => '拍照';

  @override
  String get addPhoto => '添加照片';

  @override
  String get addPhotoOptional => '添加照片（可选）';

  @override
  String get photoSelected => '已选择照片';

  @override
  String expirationDate(String date) {
    return '到期日期：$date';
  }

  @override
  String get addExpirationOptional => '添加到期日期（可选）';

  @override
  String get emptyShopping => '购物清单为空。';

  @override
  String get assumedBasicsTitle => '默认视为已有的基础食材';

  @override
  String get assumedBasicsDescription => '启用的食材会在菜肴建议中视为已有，即使没有登记在储藏室中。';

  @override
  String get dishTimeDescription => '根据现有食材和时段推荐';

  @override
  String get onlyOneMissing => '只缺少一种食材';

  @override
  String matchPercentage(int percent) {
    return '匹配度 $percent%';
  }

  @override
  String get optionalIngredient => '可选';

  @override
  String get expirationNotificationTitle => 'Alacena：检查食品';

  @override
  String expirationNotificationBody(String name) {
    return '$name今天到期。';
  }

  @override
  String get expirationChannelName => '到期提醒';

  @override
  String get expirationChannelDescription => '在本机提醒食品到期日期。';

  @override
  String loadingFailed(String error) {
    String _temp0 = intl.Intl.selectLogic(error, {'other': ''});
    return '$_temp0无法加载此信息，请重试。';
  }

  @override
  String get categoryGroceries => '食品杂货';

  @override
  String get categoryMeat => '肉类';

  @override
  String get categoryDairy => '乳制品';

  @override
  String get categoryGrains => '谷物';

  @override
  String get categorySpices => '香料';

  @override
  String get categoryCondiments => '调味品';

  @override
  String get categoryBeverages => '饮料';

  @override
  String get categoryCleaning => '清洁用品';

  @override
  String get categoryOther => '其他';

  @override
  String get backupCopy =>
      '恢复备份\n日期：[%date%] - 架构：[%schema%] - [%photoSummary%] 这将替换当前 Alacena 数据。若最终校验失败，将尽可能恢复原有数据库。\n包含照片：[%count%] 张。\n此旧版备份不包含照片。\n数据备份\n备份在本地创建并保存。自动备份保存在应用私有存储中；如需保存到设备外部请手动导出。自动任务执行时间由 Android 系统调度。\n自动备份\n上次自动备份\n错误：[%error%]\n尚未完成任何自动备份。\n频率\n每天\n每周\n保留的自动备份数量\n创建并导出备份\n恢复备份\n备份包含数据库和应用内保存的照片。系统按设定上限保留自动备份，并最多保留五个手动导出记录。卸载应用可能会清除所有本地备份。\n文件无效或超过 64 MB。\n无法打开文件选择器：[%error%]\n无法读取文件：[%error%]\n备份文件无效：[%error%]\n无法恢复备份：[%error%]\n备份恢复成功。\n无法创建备份：[%error%]\n备份已创建，请妥善保管。\n无法更新自动备份计划：[%error%]\n恢复\nAlacena 备份';

  @override
  String get soundCopy => '无法加载音效设置。\n声音效果\n无法保存：[%error%]\n音效音量';

  @override
  String get infoCopy =>
      '由 Innovatech 开发\nAlacena 官方标志\n法律信息\n人工智能使用说明\n鸣谢\n开源许可\n查看包含的许可\n查看 Flutter、Dart 及 Alacena 所用依赖库的开源许可协议。\n显示许可\n版本 1.0.0 - 由 Innovatech 开发\n如有歧义，以西班牙语版本为准。\n在网页上阅读完整版\n鸣谢与来源';

  @override
  String get aboutAlacenaCopy =>
      '关于 Alacena\nAlacena 是一款免费、无广告的离线应用，帮助您在设备上轻松管理食品储藏室、购物清单和多米尼加菜肴。\n目标\n帮助家庭掌握家中库存、减少食物浪费，并轻松规划日常采购和膳食。\n核心功能\n储藏室库存、购物清单、购买记录、食谱与菜肴、本地通知、本地备份，以及语言、外观与音效设置。\n优势\n数据保存在本地设备上，无需网络即可运行，帮您快速决定要买什么或做什么菜。\n版本\n版本 1.0.0 - 由 Innovatech 开发';

  @override
  String get aboutInnovatechCopy =>
      '关于我们\nInnovatech 立足多米尼加共和国佩拉维亚省巴尼市，专注开发应用、平台与数字解决方案。\n使命\n打造实用、易用且可靠的数字产品，让日常事务更加轻松。\n愿景\n通过简洁且贴近需求的产品，让科技走近更多人。\n服务\n软件开发、移动应用、网页平台与数字解决方案。\n联系方式\n邮箱：innovatech.1801@gmail.com | 官网：https://innovatech1801.netlify.app/\n版本与支持\n请访问官方网站获取版本信息、支持与联系渠道。所附商业许可仅为非正式商业标识，不构成政府许可或商业注册。';

  @override
  String get innovatechLinkLabels => '官方网站\n隐私政策\n服务条款\n法律声明\n商业许可（非正式标识）';

  @override
  String get noteLabel => '备注';

  @override
  String get noteOptional => '可选';

  @override
  String get noteSemanticLabel => '备注，可选';

  @override
  String noteCounter(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String noteTooLong(int max) {
    return '备注不能超过 $max 个字符。';
  }

  @override
  String get editItem => '编辑项目';

  @override
  String get shareShoppingList => '分享购物清单';

  @override
  String get quickAddWithNote => '添加备注';

  @override
  String get addNote => '添加备注';

  @override
  String get faqCopy =>
      '如何添加商品？\n在储藏室中点击添加，填写名称、类别、数量和单位。\n如何记录购买？\n在购物清单中勾选已购商品，或查看购买历史记录。\n如何分类？\n创建或编辑商品时，选择最符合该商品的可用分类。\n如何移动商品？\n编辑商品以更新存放位置或数量，或在储藏室查看库存变动。\n如何恢复数据？\n前往 设置 > 数据备份，使用恢复备份导入 .alacena 文件。';

  @override
  String get privacyCopy =>
      '库存管理\nAlacena 在本地保存您的库存、购物清单与备注，以便管理储藏室。\n存储信息\n应用可能在设备上保存商品名称、数量、类别、照片、备注及设置偏好。\n备份\n您可以创建本地 .alacena 备份，仅在您主动导出时才会离开设备。\n同步\n当前版本不提供云端同步，也不会向 Innovatech 服务器传输数据。\nInnovatech 网站与支持\n当您通过网站或邮件联系 Innovatech 时，将适用该联系渠道的隐私政策。';

  @override
  String get termsCopy =>
      '应用使用\nAlacena 仅供个人和本地用于合法、负责地管理库存、采购与食谱。\n本地存储\n数据保存在您的设备本地。您需自行妥善保护设备及导出的备份。\n同步\n当前版本不提供云同步，也不会自动上传您的库存数据。\n数据责任\n食用或烹饪前请务必自行核对保质期、过敏原、食物状态与卫生安全。\n知识产权与变更\nAlacena 的商标、设计与软件归 Innovatech 或其授权方所有。Innovatech 可更新应用及本条款。';

  @override
  String get aiDisclosureCopy =>
      'Alacena 不运行人工智能模型，也不会将库存数据发送至 AI 服务。菜肴推荐完全在本地通过比对现有食材与当前时段计算得出。\n在开发过程中曾使用 AI 工具辅助编程与文案编写。Innovatech 对软件与发布内容的审核负全责。食谱仅供参考，食用或烹饪前请核实食材、过敏原、保质期及食品安全。';

  @override
  String externalLinkFailed(String url) {
    return '无法打开链接：$url';
  }

  @override
  String get notifications => '通知';

  @override
  String get noPendingNotifications => '暂无待处理的到期提醒。';

  @override
  String expiredDate(String date) {
    return '已于 $date 过期';
  }

  @override
  String get backupFrequency => '自动备份频率';

  @override
  String get backupNever => '从不';

  @override
  String get backupDaily => '每天';

  @override
  String get backupWeekly => '每周';

  @override
  String get backupMonthly => '每月';

  @override
  String get backupEveryThreeMonths => '每 3 个月';

  @override
  String backupEveryNDays(int days) {
    return '每 $days 天';
  }

  @override
  String get backupCustomDays => '备份间隔天数';

  @override
  String get backupLast => '上次备份';

  @override
  String get backupNext => '下次备份';

  @override
  String get retry => '重试';

  @override
  String get dishDescriptionTitle => '描述';

  @override
  String get dishIngredientsTitle => '食材';

  @override
  String get dishRecipeTitle => '做法';

  @override
  String get locrioVariantsTitle => 'Locrio 变体';

  @override
  String get baseRecipeTitle => '基础食谱';

  @override
  String get relatedRecipesTitle => '相关食谱';

  @override
  String get variantLabel => '变体';

  @override
  String get backupCustomRange => '请输入 1 到 365 之间的数字。';

  @override
  String get backupRetentionWarning => '达到上限后，系统将自动删除最早的自动备份。';

  @override
  String backupRetentionDeleteConfirm(int count) {
    return '当前有 $count 个有效自动备份超出新上限。是否删除最早的 $count 个？手动导出与恢复前保护副本不受影响。';
  }

  @override
  String backupRetentionEvent(String date, int count) {
    return '因上限为 $count，已删除 $date 的备份。';
  }

  @override
  String get shareRecipe => '分享食谱';

  @override
  String get purchaseHistory => '购买历史';

  @override
  String get purchaseHistoryEmpty => '目前没有购买记录。';

  @override
  String get purchaseReversalPrompt => '要撤销此次购买并将商品放回清单吗？';

  @override
  String get purchaseReversalConflict => '无法撤销：购买后库存已更改。数据未被修改。';

  @override
  String get purchaseReversalSuccess => '已撤销购买，商品已放回清单。';

  @override
  String get deletePurchasePrompt => '要删除这条购买记录吗？';

  @override
  String get newRecipe => '新建食谱';

  @override
  String get recipeNameSemantic => '食谱名称，必填';

  @override
  String get recipeDescriptionLimit => '最多 500 个字符';

  @override
  String get recipeMealTypes => '用餐时段';

  @override
  String get recipeServings => '份数';

  @override
  String get recipePrepTime => '准备时间（分钟）';

  @override
  String get recipeCookTime => '烹饪时间（分钟）';

  @override
  String get recipeDifficulty => '难度';

  @override
  String get recipeEasy => '简单';

  @override
  String get recipeMedium => '中等';

  @override
  String get recipeHard => '困难';

  @override
  String get favoriteRecipe => '已收藏';

  @override
  String get recipeFindIngredient => '查找食材';

  @override
  String get recipeIngredientQuantity => '用量';

  @override
  String get recipeAtTaste => '适量';

  @override
  String get recipeStepLimit => '每个步骤需包含 1 至 500 个字符。';

  @override
  String get recipeNoteLimit => '最多 1000 个字符';

  @override
  String get recipeBreakfast => '早餐';

  @override
  String get recipeLunch => '午餐';

  @override
  String get recipeDinner => '晚餐';

  @override
  String get recipeAnytime => '任意时间';

  @override
  String get recipeDraftQuestion => '检测到已保存的草稿，是否继续编辑？';

  @override
  String get recipeContinueDraft => '继续编辑';

  @override
  String get recipeDiscardDraft => '丢弃草稿';

  @override
  String get recipeDiscardChanges => '放弃更改？';

  @override
  String recipeSimilarPrompt(String name) {
    return '您是指 «$name» 吗？';
  }

  @override
  String get recipeNameDuplicatePrompt => '您已拥有同名的食谱。仍要保存吗？';

  @override
  String get recipeSaveFailed => '无法保存食谱，请重试。';

  @override
  String get recipeLoadFailed => '无法加载食谱。';

  @override
  String get recipeIngredientLimit => '最多 60 种食材。';

  @override
  String get moveUp => '上移';

  @override
  String get moveDown => '下移';

  @override
  String get recipeAliases => '别名，用逗号分隔';

  @override
  String get recipeSaved => '食谱已保存。';

  @override
  String get recipeDraftTitle => '食谱草稿';

  @override
  String get recipeCreateIngredient => '创建食材';

  @override
  String get recipeDefaultUnit => '默认单位';

  @override
  String get recipeNameDuplicate => '该食谱名称已存在';

  @override
  String get recipeAddIngredient => '添加食材';

  @override
  String get recipeAddStep => '添加步骤';

  @override
  String get recipeUnsavedQuestion => '您的更改将保存为本地草稿。';

  @override
  String get recipeEdit => '编辑食谱';

  @override
  String get favoritesOnly => '仅看收藏';

  @override
  String get noFavoriteDishes => '您还没有收藏任何菜肴。';

  @override
  String get allFilter => '全部';

  @override
  String get breakfastFilter => '早餐';

  @override
  String get lunchFilter => '午餐';

  @override
  String get snackFilter => '加餐';

  @override
  String get dinnerFilter => '晚餐';

  @override
  String get drinksFilter => '饮品';

  @override
  String get dessertsFilter => '甜点';

  @override
  String get snacksFilter => '小食';

  @override
  String get close => '关闭';

  @override
  String get edit => '编辑';

  @override
  String get expirationLabel => '保质期';

  @override
  String get pantrySingleProduct => '已记录 1 件商品';

  @override
  String pantryMultipleProducts(int count) {
    return '已记录 $count 件商品';
  }

  @override
  String pantryFilteredCount(int shown, int total) {
    return '显示 $shown / $total';
  }

  @override
  String get pantrySearchHint => '按名称、分类、位置或备注搜索';

  @override
  String get clearSearch => '清除搜索';

  @override
  String get filtersLabel => '筛选';

  @override
  String get clearFilters => '清除筛选';

  @override
  String get filterExpired => '已过期';

  @override
  String get filterExpiringSoon => '即将过期';

  @override
  String get filterNoExpiration => '无保质期';

  @override
  String get quantityAvailable => '充足 (> 1)';

  @override
  String get quantityLow => '库存偏低 (≤ 1)';

  @override
  String get quantityOut => '已缺货';

  @override
  String get noFilterResults => '没有符合当前筛选条件的商品。';

  @override
  String get viewPhoto => '查看照片';

  @override
  String get zoomReset => '重置缩放';

  @override
  String get imageLoadFailed => '无法加载图片。';

  @override
  String get recommendedDrinkTitle => '推荐饮品';

  @override
  String get recommendedDishTitle => '推荐菜肴';

  @override
  String get pairingReasonCitrusSavory => '清新的柑橘酸度能有效解腻，平衡浓味与油炸菜肴。';

  @override
  String get pairingReasonCitrusSeafood => '清爽的柑橘风味更能突出鱼类和海鲜的鲜美。';

  @override
  String get pairingReasonWarmBreakfast => '温热烘焙的香气自然契合早餐与茶点。';

  @override
  String get pairingReasonWarmDessert => '温润醇厚的口感与传统甜点相得益彰。';

  @override
  String get pairingReasonHerbalLight => '草本舒缓的香气与清淡菜肴及热汤相得益彰。';

  @override
  String get pairingReasonSmoothieSavory => '绵密果香的甜味与咸香小吃及早餐形成愉悦对比。';

  @override
  String get pairingReasonEarthyBalanced => '为日常均衡膳食带来自然清新与柔和对比。';

  @override
  String get pairingReasonFestiveRoast => '辛香风味可提升传统甜点与烤肉的层次感。';

  @override
  String get pairingReasonGeneral => '与这道菜搭配清新协调、风味均衡。';

  @override
  String recipeMinutesShort(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String get idealDish => '理想菜肴';

  @override
  String get idealDishSubtitle => '与您储藏室最匹配';

  @override
  String get randomDishTitle => '随机菜肴';

  @override
  String get randomDishSubtitle => '随机挑一道惊喜美食';

  @override
  String get toastMarkedBought => '已标记为已购买';

  @override
  String get toastShoppingDeleted => '项目已删除';

  @override
  String get toastPantryAdded => '已添加到储藏室';

  @override
  String get toastPantryDeleted => '已从储藏室移除';

  @override
  String get toastChangesSaved => '更改已保存';

  @override
  String get toastShoppingAdded => '已添加到购物清单';

  @override
  String get toastIngredientsAdded => '食材已添加到购物清单';

  @override
  String get toastMarkedOutOfStock => '已标记为缺货';

  @override
  String get toastRecipeDeleted => '食谱已删除';

  @override
  String get toastActionFailed => '无法完成操作';

  @override
  String get contextViewDetails => '查看详情';

  @override
  String get contextEditInfo => '编辑信息';

  @override
  String get contextEditQuantity => '编辑数量';

  @override
  String get contextUpdateInfo => '更新信息';

  @override
  String get contextMarkOutOfStock => '标记为缺货';

  @override
  String get contextMarkBought => '标记为已购买';

  @override
  String get contextAddToShopping => '添加到购物清单';

  @override
  String get contextAddToPantry => '添加到储藏室';

  @override
  String get contextViewRecipe => '查看完整食谱';

  @override
  String get contextAddFavorite => '添加到收藏';

  @override
  String get contextRemoveFavorite => '取消收藏';

  @override
  String get contextAddIngredientsToShopping => '将食材加入购物清单';

  @override
  String get contextShare => '分享';

  @override
  String get contextViewInfo => '查看信息';

  @override
  String get variantsTitle => '风味变体';

  @override
  String get shoppingSearchHint => '按名称、分类、单位或备注搜索';

  @override
  String get filterPending => '待购';

  @override
  String get filterBought => '已购买';

  @override
  String get filterToday => '今天';

  @override
  String get filterLast7Days => '最近 7 天';

  @override
  String get filterOlder => '更早';

  @override
  String get noShoppingFilterResults => '没有符合搜索或筛选条件的项目。';

  @override
  String get shoppingSingleItem => '清单中有 1 项';

  @override
  String shoppingMultipleItems(int count) {
    return '清单中有 $count 项';
  }

  @override
  String get generalSettings => '常规设置';

  @override
  String get legalAndSupport => '法律信息与支持';

  @override
  String get appliancesTitle => '厨房电器';

  @override
  String get appliancesDescription => '管理厨房电器，获取量身定制的食谱推荐。';

  @override
  String get soundsTitle => '声音';

  @override
  String get creditsTitle => '鸣谢';

  @override
  String get legalHubTitle => '法律与鸣谢中心';

  @override
  String get openSourceLicensesTitle => '开源许可';

  @override
  String get usageGuideTitle => '使用指南';

  @override
  String get contactSupportTitle => '联系与支持';

  @override
  String get backupsTitle => '数据备份';

  @override
  String get innovatechTermsTitle => 'Innovatech 条款';

  @override
  String get innovatechPrivacyTitle => 'Innovatech 隐私政策';

  @override
  String get deviceDataPrivacyNote => '您的数据保留在设备上。您可以导出数据库及相关照片。';

  @override
  String get searchFoodHint => '搜索食物...';

  @override
  String get withPhotoFilter => '有照片';

  @override
  String get missingFirstSort => '缺货优先';

  @override
  String get noResultsLabel => '无结果';

  @override
  String get selectOptionLabel => '选择选项';

  @override
  String get searchOptionHint => '搜索选项...';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get appName => 'Alacena';

  @override
  String get home => '首頁';

  @override
  String get pantry => '食品儲藏室';

  @override
  String get shopping => '購物清單';

  @override
  String get dishes => '菜餚';

  @override
  String get settings => '設定';

  @override
  String get addItem => '新增項目';

  @override
  String get emptyPantry => '儲藏室是空的。';

  @override
  String get randomDish => '隨機菜餚';

  @override
  String get available => '已有';

  @override
  String get missing => '缺少';

  @override
  String get addMissing => '將缺少的食材加入清單';

  @override
  String get theme => '主題';

  @override
  String get language => '語言';

  @override
  String get system => '系統';

  @override
  String get light => '淺色';

  @override
  String get dark => '深色';

  @override
  String get save => '儲存';

  @override
  String get cancel => '取消';

  @override
  String get delete => '刪除';

  @override
  String get undo => '復原';

  @override
  String get shareDiagnosticLog => '分享錯誤記錄';

  @override
  String get bought => '已購買';

  @override
  String get itemName => '名稱';

  @override
  String get inputNameRequired => '請輸入名稱。';

  @override
  String inputNameMin(int min) {
    return '名稱至少需要 $min 個字元。';
  }

  @override
  String inputNameMax(int max) {
    return '名稱不可超過 $max 個字元。';
  }

  @override
  String get inputNameNeedsLetter => '請輸入至少包含一個字母的有效名稱。';

  @override
  String get inputQuantityRequired => '請輸入數量。';

  @override
  String get inputQuantityInvalid => '請輸入有效數字，例如 2 或 2.5。';

  @override
  String get inputQuantityPositive => '數量必須大於 0。';

  @override
  String inputQuantityMax(int max) {
    return '數量不可超過 $max。';
  }

  @override
  String inputQuantityPrecision(int n) {
    return '此單位最多允許 $n 位小數。';
  }

  @override
  String get inputUnitRequired => '請選擇單位。';

  @override
  String inputUnitUnsupported(String unit) {
    return '單位 $unit 不適用於此商品。';
  }

  @override
  String get inputDateTooFar => '日期不可超過十年後。';

  @override
  String get inputExpiredWarning => '此商品已過期。';

  @override
  String inputIntegerRange(int min, int max) {
    return '請輸入 $min 到 $max 之間的數字。';
  }

  @override
  String get inputPhotoUnsupported => '不支援此格式。請使用 JPG、PNG 或 WebP。';

  @override
  String inputPhotoTooLarge(int max) {
    return '圖片超過最大大小 $max MB。';
  }

  @override
  String get inputPhotoUnreadable => '無法讀取圖片，請選擇其他圖片。';

  @override
  String get inputReviewFields => '請檢查標示的欄位。';

  @override
  String get duplicateTitle => '已存在相同規格的商品。';

  @override
  String get duplicateSum => '加入現有商品';

  @override
  String get duplicateSeparate => '另外建立';

  @override
  String get openSettings => '開啟設定';

  @override
  String get inputPhotoPermission => '權限已關閉。請開啟設定以允許存取。';

  @override
  String get category => '類別';

  @override
  String get quantity => '數量';

  @override
  String get location => '位置';

  @override
  String get faq => '常見問題';

  @override
  String get terms => '條款與條件';

  @override
  String get privacy => '隱私權政策';

  @override
  String get aboutAlacena => '關於 Alacena';

  @override
  String get aboutInnovatech => '關於 Innovatech';

  @override
  String get noRecipes => '此時段沒有菜餚。';

  @override
  String get freeOffline => '免費、無廣告，可離線使用。';

  @override
  String homeSummary(String count) {
    return '依照你的方式整理廚房。家中有 $count 項物品。';
  }

  @override
  String get pantryDescription => '查看並整理食品。';

  @override
  String get shoppingDescription => '記下需要購買的物品並加入食品櫃。';

  @override
  String get dishIdeasDescription => '運用家中現有食材製作多明尼加料理的靈感。';

  @override
  String get informationDescription => '資訊、說明與條款。';

  @override
  String get quickRegistration => '快速登錄';

  @override
  String get unitOptional => '單位（選填）';

  @override
  String get chooseGallery => '從相簿選取';

  @override
  String get takePhoto => '拍照';

  @override
  String get addPhoto => '新增照片';

  @override
  String get addPhotoOptional => '新增照片（選填）';

  @override
  String get photoSelected => '已選取照片';

  @override
  String expirationDate(String date) {
    return '到期日：$date';
  }

  @override
  String get addExpirationOptional => '新增到期日（選填）';

  @override
  String get emptyShopping => '購物清單是空的。';

  @override
  String get assumedBasicsTitle => '預設視為已有的基本食材';

  @override
  String get assumedBasicsDescription => '啟用的食材會在料理建議中視為已有，即使尚未登錄於食品櫃。';

  @override
  String get dishTimeDescription => '依現有食材與時段推薦';

  @override
  String get onlyOneMissing => '只缺少一種食材';

  @override
  String matchPercentage(int percent) {
    return '$percent% 符合';
  }

  @override
  String get optionalIngredient => '選填';

  @override
  String get expirationNotificationTitle => 'Alacena：檢查你的食品';

  @override
  String expirationNotificationBody(String name) {
    return '$name 今天到期。';
  }

  @override
  String get expirationChannelName => '到期提醒';

  @override
  String get expirationChannelDescription => '在本機提醒食品到期日期。';

  @override
  String loadingFailed(String error) {
    String _temp0 = intl.Intl.selectLogic(error, {'other': ''});
    return '$_temp0無法載入此資訊，請再試一次。';
  }

  @override
  String get categoryGroceries => '食品雜貨';

  @override
  String get categoryMeat => '肉類';

  @override
  String get categoryDairy => '乳製品';

  @override
  String get categoryGrains => '穀物';

  @override
  String get categorySpices => '香料';

  @override
  String get categoryCondiments => '調味料';

  @override
  String get categoryBeverages => '飲料';

  @override
  String get categoryCleaning => '清潔用品';

  @override
  String get categoryOther => '其他';

  @override
  String get backupCopy =>
      '還原備份\n日期：[%date%] - 架構：[%schema%] - [%photoSummary%] 這將會取代目前的 Alacena 資料。若最終驗證失敗，系統將盡可能還原先前的資料庫。\n包含照片：[%count%] 張。\n此舊版備份不包含照片。\n資料備份\n備份會建立並儲存在本機。自動備份保存在應用程式私有空間；請匯出檔案以備份至裝置外。Android 會決定自動任務的執行時機。\n自動備份\n上次自動備份\n錯誤：[%error%]\n尚未完成任何自動備份。\n頻率\n每日\n每週\n保留的自動備份數量\n建立並匯出備份\n還原備份\n備份包含資料庫與應用程式內儲存的照片。系統依所選上限保留自動備份，並可保留最多五份手動匯出。解除安裝可能會清除所有本機備份。\n檔案無效或大於 64 MB。\n無法開啟檔案選擇器：[%error%]\n無法讀取檔案：[%error%]\n備份檔案無效：[%error%]\n無法還原備份：[%error%]\n備份還原成功。\n無法建立備份：[%error%]\n備份已建立，請妥善保存。\n無法更新自動備份排程：[%error%]\n還原\nAlacena 備份';

  @override
  String get soundCopy => '無法載入音效設定。\n聲音效果\n無法儲存：[%error%]\n音效音量';

  @override
  String get infoCopy =>
      '由 Innovatech 開發\nAlacena 官方標誌\n法律資訊\n人工智慧使用說明\n誌謝\n開放原始碼授權\n檢視包含的授權\n查看 Flutter、Dart 及 Alacena 所使用相依套件的授權條款。\n顯示授權\n版本 1.0.0 - 由 Innovatech 開發\n如有任何歧義，以西班牙文版本為準。\n於網頁閱讀完整版本\n誌謝與來源';

  @override
  String get aboutAlacenaCopy =>
      '關於 Alacena\nAlacena 是一款免費、無廣告的離線應用程式，協助您在裝置上輕鬆管理儲藏室、採購清單與多明尼加料理。\n目標\n協助家庭掌握庫存狀況、減少食物浪費，並輕鬆規劃採購與餐點。\n主要功能\n儲藏室庫存、購物清單、購買紀錄、食譜與料理、本機通知、本機備份，以及語言、外觀與音效設定。\n優點\n資料保留在您的裝置上，無需網路即可使用，幫助您快速決定要買或要煮什麼。\n版本\n版本 1.0.0 - 由 Innovatech 開發';

  @override
  String get aboutInnovatechCopy =>
      '關於我們\nInnovatech 立足多明尼加共和國佩拉維亞省巴尼市，開發應用程式、平台與數位解決方案。\n使命\n打造實用、易用且可靠的數位工具，簡化日常工作。\n願景\n透過簡潔且貼近需求的產品，讓科技走近更多人。\n服務項目\n軟體開發、行動應用程式、網頁平台與數位解決方案。\n聯絡我們\n電子郵件：innovatech.1801@gmail.com | 網站：https://innovatech1801.netlify.app/\n版本與支援\n請造訪官方網站了解版本、支援與聯絡管道。連結的商業許可屬於非正式商業識別，並不構成政府核准或商業登記。';

  @override
  String get innovatechLinkLabels => '官方網站\n隱私權政策\n條款\n法律聲明\n商業許可（非正式識別）';

  @override
  String get noteLabel => '備註';

  @override
  String get noteOptional => '選填';

  @override
  String get noteSemanticLabel => '備註，選填';

  @override
  String noteCounter(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String noteTooLong(int max) {
    return '備註不得超過 $max 個字元。';
  }

  @override
  String get editItem => '編輯項目';

  @override
  String get shareShoppingList => '分享購物清單';

  @override
  String get quickAddWithNote => '新增備註';

  @override
  String get addNote => '新增備註';

  @override
  String get faqCopy =>
      '如何新增產品？\n在儲藏室點擊新增，並填寫名稱、分類、數量與單位。\n如何記錄採購？\n在購物清單勾選已購品項，或利用紀錄功能檢視已購買清單。\n如何建立分類？\n新增或編輯產品時，請選擇最符合該品項的可用分類。\n如何移動產品？\n編輯產品並更新位置或數量，或在儲藏室檢視庫存異動。\n如何還原資料？\n前往 設定 > 資料備份，使用還原備份匯入 .alacena 檔案。';

  @override
  String get privacyCopy =>
      '庫存管理\nAlacena 會將您的庫存、購物清單與備註儲存在本機，方便管理儲藏室。\n儲存的資訊\n本應用程式可能在裝置上儲存產品名稱、數量、分類、照片、備註與偏好設定。\n備份\n您可在本機建立 .alacena 備份，僅在您選擇匯出時才會離開裝置。\n同步\n此版本不提供自動同步，也不會傳送資料至 Innovatech 伺服器。\nInnovatech 網站與支援\n若您透過網頁或電子郵件聯絡 Innovatech，將適用該聯絡管道的隱私權政策。';

  @override
  String get termsCopy =>
      '應用程式使用\nAlacena 僅供個人與本機依法並負責任地管理庫存、採購與食譜。\n本機儲存\n資料儲存在您的裝置本機。您須負責保護裝置與匯出的備份檔案。\n同步\n目前版本不會將資料同步至雲端，亦不會自動傳輸您的庫存。\n資料責任\n食用或烹調前請務必確認保存期限、過敏原、食物狀態與安全。\n智慧財產權與變更\nAlacena 的品牌、設計與軟體歸 Innovatech 或其授權人所有。Innovatech 得隨時更新本應用程式及條款。';

  @override
  String get aiDisclosureCopy =>
      'Alacena 不執行人工智慧模型，也不會將庫存資料傳送至 AI 服務。料理推薦皆於本機比對現有食材與當前時段計算產生。\n開發期間曾使用 AI 工具協助程式設計與文字撰寫。Innovatech 仍負責審查軟體與發布內容。食譜僅供參考，使用或烹調前請自行確認食材、過敏原、保存期限與食品安全。';

  @override
  String externalLinkFailed(String url) {
    return '無法開啟連結：$url';
  }

  @override
  String get notifications => '通知';

  @override
  String get noPendingNotifications => '目前沒有待處理的到期提醒。';

  @override
  String expiredDate(String date) {
    return '已於 $date 到期';
  }

  @override
  String get backupFrequency => '自動備份頻率';

  @override
  String get backupNever => '從不';

  @override
  String get backupDaily => '每天';

  @override
  String get backupWeekly => '每週';

  @override
  String get backupMonthly => '每月';

  @override
  String get backupEveryThreeMonths => '每 3 個月';

  @override
  String backupEveryNDays(int days) {
    return '每 $days 天';
  }

  @override
  String get backupCustomDays => '備份間隔天數';

  @override
  String get backupLast => '上次備份';

  @override
  String get backupNext => '下次備份';

  @override
  String get retry => '重試';

  @override
  String get dishDescriptionTitle => '說明';

  @override
  String get dishIngredientsTitle => '食材';

  @override
  String get dishRecipeTitle => '食譜';

  @override
  String get locrioVariantsTitle => 'Locrio 變化做法';

  @override
  String get baseRecipeTitle => '基礎食譜';

  @override
  String get relatedRecipesTitle => '相關食譜';

  @override
  String get variantLabel => '變化';

  @override
  String get backupCustomRange => '請輸入 1 到 365 之間的數字。';

  @override
  String get backupRetentionWarning => '達到上限時，最舊的自動備份將會自動刪除。';

  @override
  String backupRetentionDeleteConfirm(int count) {
    return '目前有 $count 份有效的自動備份超出新上限。要刪除最舊的 $count 份嗎？手動匯出與還原前保護備份不會受影響。';
  }

  @override
  String backupRetentionEvent(String date, int count) {
    return '因數量上限 $count，已刪除 $date 的備份。';
  }

  @override
  String get shareRecipe => '分享食譜';

  @override
  String get purchaseHistory => '購買紀錄';

  @override
  String get purchaseHistoryEmpty => '目前沒有購買紀錄。';

  @override
  String get purchaseReversalPrompt => '要還原此次購買並將商品放回清單嗎？';

  @override
  String get purchaseReversalConflict => '無法還原：購買後庫存已變更。資料未遭修改。';

  @override
  String get purchaseReversalSuccess => '已還原購買，商品已放回清單。';

  @override
  String get deletePurchasePrompt => '要刪除這筆購買紀錄嗎？';

  @override
  String get newRecipe => '新增食譜';

  @override
  String get recipeNameSemantic => '食譜名稱，必填';

  @override
  String get recipeDescriptionLimit => '最多 500 個字元';

  @override
  String get recipeMealTypes => '用餐時段';

  @override
  String get recipeServings => '份數';

  @override
  String get recipePrepTime => '備料時間（分）';

  @override
  String get recipeCookTime => '烹調時間（分）';

  @override
  String get recipeDifficulty => '難度';

  @override
  String get recipeEasy => '簡單';

  @override
  String get recipeMedium => '中等';

  @override
  String get recipeHard => '困難';

  @override
  String get favoriteRecipe => '最愛';

  @override
  String get recipeFindIngredient => '尋找食材';

  @override
  String get recipeIngredientQuantity => '數量';

  @override
  String get recipeAtTaste => '適量';

  @override
  String get recipeStepLimit => '每個步驟必須包含 1 至 500 個字元。';

  @override
  String get recipeNoteLimit => '最多 1000 個字元';

  @override
  String get recipeBreakfast => '早餐';

  @override
  String get recipeLunch => '午餐';

  @override
  String get recipeDinner => '晚餐';

  @override
  String get recipeAnytime => '任何時候';

  @override
  String get recipeDraftQuestion => '找到已儲存的草稿。要繼續編輯嗎？';

  @override
  String get recipeContinueDraft => '繼續編輯';

  @override
  String get recipeDiscardDraft => '捨棄草稿';

  @override
  String get recipeDiscardChanges => '放棄變更？';

  @override
  String recipeSimilarPrompt(String name) {
    return '您是指 «$name» 嗎？';
  }

  @override
  String get recipeNameDuplicatePrompt => '您已經有同名食譜了。仍要儲存嗎？';

  @override
  String get recipeSaveFailed => '無法儲存食譜，請再試一次。';

  @override
  String get recipeLoadFailed => '無法載入食譜。';

  @override
  String get recipeIngredientLimit => '最多 60 項食材。';

  @override
  String get moveUp => '上移';

  @override
  String get moveDown => '下移';

  @override
  String get recipeAliases => '別名，以逗號分隔';

  @override
  String get recipeSaved => '食譜已儲存。';

  @override
  String get recipeDraftTitle => '食譜草稿';

  @override
  String get recipeCreateIngredient => '建立食材';

  @override
  String get recipeDefaultUnit => '預設單位';

  @override
  String get recipeNameDuplicate => '食譜名稱已存在';

  @override
  String get recipeAddIngredient => '新增食材';

  @override
  String get recipeAddStep => '新增步驟';

  @override
  String get recipeUnsavedQuestion => '您的變更將會儲存為本機草稿。';

  @override
  String get recipeEdit => '編輯食譜';

  @override
  String get favoritesOnly => '僅顯示最愛';

  @override
  String get noFavoriteDishes => '您目前還沒有收藏任何料理。';

  @override
  String get allFilter => '全部';

  @override
  String get breakfastFilter => '早餐';

  @override
  String get lunchFilter => '午餐';

  @override
  String get snackFilter => '點心';

  @override
  String get dinnerFilter => '晚餐';

  @override
  String get drinksFilter => '飲品';

  @override
  String get dessertsFilter => '甜點';

  @override
  String get snacksFilter => '小點';

  @override
  String get close => '關閉';

  @override
  String get edit => '編輯';

  @override
  String get expirationLabel => '有效期限';

  @override
  String get pantrySingleProduct => '已登錄 1 項產品';

  @override
  String pantryMultipleProducts(int count) {
    return '已登錄 $count 項產品';
  }

  @override
  String pantryFilteredCount(int shown, int total) {
    return '顯示 $shown / $total';
  }

  @override
  String get pantrySearchHint => '依名稱、分類、位置或備註搜尋';

  @override
  String get clearSearch => '清除搜尋';

  @override
  String get filtersLabel => '篩選';

  @override
  String get clearFilters => '清除篩選';

  @override
  String get filterExpired => '已過期';

  @override
  String get filterExpiringSoon => '即將到期';

  @override
  String get filterNoExpiration => '無保存期限';

  @override
  String get quantityAvailable => '庫存充足 (> 1)';

  @override
  String get quantityLow => '庫存偏低 (≤ 1)';

  @override
  String get quantityOut => '缺貨';

  @override
  String get noFilterResults => '沒有符合目前條件的產品。';

  @override
  String get viewPhoto => '查看照片';

  @override
  String get zoomReset => '重設縮放';

  @override
  String get imageLoadFailed => '無法載入圖片。';

  @override
  String get recommendedDrinkTitle => '推薦飲品';

  @override
  String get recommendedDishTitle => '推薦料理';

  @override
  String get pairingReasonCitrusSavory => '清爽的柑橘酸度可平衡濃郁與油炸料理。';

  @override
  String get pairingReasonCitrusSeafood => '柑橘香氣能襯托魚類與海鮮的鮮甜滋味。';

  @override
  String get pairingReasonWarmBreakfast => '溫潤烘烤的香氣非常適合早餐與茶點。';

  @override
  String get pairingReasonWarmDessert => '溫熱濃郁的口感與傳統甜點相得益彰。';

  @override
  String get pairingReasonHerbalLight => '草本舒緩的風味適合搭配清爽料理與熱湯。';

  @override
  String get pairingReasonSmoothieSavory => '滑順果香的甜度與鹹香點心及早餐形成絕佳對比。';

  @override
  String get pairingReasonEarthyBalanced => '為日常均衡餐點帶來自然清新與柔和層次。';

  @override
  String get pairingReasonFestiveRoast => '香料氣息讓傳統甜點與烤肉風味更上一層樓。';

  @override
  String get pairingReasonGeneral => '清新且均衡的佐餐搭配。';

  @override
  String recipeMinutesShort(int minutes) {
    return '$minutes 分鐘';
  }

  @override
  String get idealDish => '理想料理';

  @override
  String get idealDishSubtitle => '與您儲藏室最相符';

  @override
  String get randomDishTitle => '隨機料理';

  @override
  String get randomDishSubtitle => '隨機挑選一道驚喜料理';

  @override
  String get toastMarkedBought => '品項已標記為購買';

  @override
  String get toastShoppingDeleted => '已刪除品項';

  @override
  String get toastPantryAdded => '已加入儲藏室';

  @override
  String get toastPantryDeleted => '已從儲藏室移除';

  @override
  String get toastChangesSaved => '已儲存變更';

  @override
  String get toastShoppingAdded => '已加入購物清單';

  @override
  String get toastIngredientsAdded => '已將食材加入購物清單';

  @override
  String get toastMarkedOutOfStock => '品項已標記為缺貨';

  @override
  String get toastRecipeDeleted => '已刪除食譜';

  @override
  String get toastActionFailed => '無法完成操作';

  @override
  String get contextViewDetails => '檢視詳細資訊';

  @override
  String get contextEditInfo => '編輯資訊';

  @override
  String get contextEditQuantity => '編輯數量';

  @override
  String get contextUpdateInfo => '更新資訊';

  @override
  String get contextMarkOutOfStock => '標記為缺貨';

  @override
  String get contextMarkBought => '標記為已購買';

  @override
  String get contextAddToShopping => '加入購物清單';

  @override
  String get contextAddToPantry => '加入儲藏室';

  @override
  String get contextViewRecipe => '查看完整食譜';

  @override
  String get contextAddFavorite => '加入最愛';

  @override
  String get contextRemoveFavorite => '從最愛移除';

  @override
  String get contextAddIngredientsToShopping => '將食材加入購物清單';

  @override
  String get contextShare => '分享';

  @override
  String get contextViewInfo => '檢視資訊';

  @override
  String get variantsTitle => '變化做法';

  @override
  String get shoppingSearchHint => '依名稱、分類、單位或備註搜尋';

  @override
  String get filterPending => '待處理';

  @override
  String get filterBought => '已購買';

  @override
  String get filterToday => '今天';

  @override
  String get filterLast7Days => '最近 7 天';

  @override
  String get filterOlder => '較早之前';

  @override
  String get noShoppingFilterResults => '沒有品項符合目前的搜尋或篩選。';

  @override
  String get shoppingSingleItem => '清單中有 1 個品項';

  @override
  String shoppingMultipleItems(int count) {
    return '清單中有 $count 個品項';
  }

  @override
  String get generalSettings => '一般設定';

  @override
  String get legalAndSupport => '法律資訊與支援';

  @override
  String get appliancesTitle => '廚房電器';

  @override
  String get appliancesDescription => '管理您的廚房電器，獲取專屬食譜推薦。';

  @override
  String get soundsTitle => '音效';

  @override
  String get creditsTitle => '誌謝';

  @override
  String get legalHubTitle => '法律與誌謝中心';

  @override
  String get openSourceLicensesTitle => '開放原始碼授權';

  @override
  String get usageGuideTitle => '使用指南';

  @override
  String get contactSupportTitle => '聯絡與支援';

  @override
  String get backupsTitle => '資料備份';

  @override
  String get innovatechTermsTitle => 'Innovatech 條款';

  @override
  String get innovatechPrivacyTitle => 'Innovatech 隱私權';

  @override
  String get deviceDataPrivacyNote => '您的資料保留在裝置上。您可以匯出資料庫及相關照片。';

  @override
  String get searchFoodHint => '搜尋食物...';

  @override
  String get withPhotoFilter => '有照片';

  @override
  String get missingFirstSort => '缺貨優先';

  @override
  String get noResultsLabel => '無結果';

  @override
  String get selectOptionLabel => '選擇選項';

  @override
  String get searchOptionHint => '搜尋選項...';
}
