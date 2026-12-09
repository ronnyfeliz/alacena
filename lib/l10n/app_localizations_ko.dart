// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appName => 'Alacena';

  @override
  String get home => '홈';

  @override
  String get pantry => '식료품 저장실';

  @override
  String get shopping => '장보기';

  @override
  String get dishes => '요리';

  @override
  String get settings => '설정';

  @override
  String get addItem => '항목 추가';

  @override
  String get emptyPantry => '저장실이 비어 있습니다.';

  @override
  String get randomDish => '무작위 요리';

  @override
  String get available => '있음';

  @override
  String get missing => '부족';

  @override
  String get addMissing => '부족한 재료를 목록에 추가';

  @override
  String get theme => '테마';

  @override
  String get language => '언어';

  @override
  String get system => '시스템';

  @override
  String get light => '라이트';

  @override
  String get dark => '다크';

  @override
  String get save => '저장';

  @override
  String get cancel => '취소';

  @override
  String get delete => '삭제';

  @override
  String get undo => '실행 취소';

  @override
  String get shareDiagnosticLog => '오류 로그 공유';

  @override
  String get bought => '구매함';

  @override
  String get itemName => '이름';

  @override
  String get inputNameRequired => '이름을 입력하세요.';

  @override
  String inputNameMin(int min) {
    return '이름은 최소 $min자여야 합니다.';
  }

  @override
  String inputNameMax(int max) {
    return '이름은 $max자를 초과할 수 없습니다.';
  }

  @override
  String get inputNameNeedsLetter => '문자가 하나 이상 포함된 올바른 이름을 입력하세요.';

  @override
  String get inputQuantityRequired => '수량을 입력하세요.';

  @override
  String get inputQuantityInvalid => '2 또는 2.5와 같은 올바른 숫자를 입력하세요.';

  @override
  String get inputQuantityPositive => '수량은 0보다 커야 합니다.';

  @override
  String inputQuantityMax(int max) {
    return '수량은 $max을(를) 초과할 수 없습니다.';
  }

  @override
  String inputQuantityPrecision(int n) {
    return '이 단위는 소수점 이하 $n자리까지만 허용합니다.';
  }

  @override
  String get inputUnitRequired => '단위를 선택하세요.';

  @override
  String inputUnitUnsupported(String unit) {
    return '단위 $unit은(는) 이 제품에 사용할 수 없습니다.';
  }

  @override
  String get inputDateTooFar => '날짜는 10년 이후로 설정할 수 없습니다.';

  @override
  String get inputExpiredWarning => '이 제품은 이미 유통기한이 지났습니다.';

  @override
  String inputIntegerRange(int min, int max) {
    return '$min에서 $max 사이의 숫자를 입력하세요.';
  }

  @override
  String get inputPhotoUnsupported => '지원하지 않는 형식입니다. JPG, PNG 또는 WebP를 사용하세요.';

  @override
  String inputPhotoTooLarge(int max) {
    return '이미지가 최대 크기 ${max}MB를 초과합니다.';
  }

  @override
  String get inputPhotoUnreadable => '이미지를 읽을 수 없습니다. 다른 이미지를 선택하세요.';

  @override
  String get inputReviewFields => '표시된 입력란을 확인하세요.';

  @override
  String get duplicateTitle => '같은 규격의 제품이 이미 있습니다.';

  @override
  String get duplicateSum => '기존 항목에 더하기';

  @override
  String get duplicateSeparate => '별도로 만들기';

  @override
  String get openSettings => '설정 열기';

  @override
  String get inputPhotoPermission => '권한이 꺼져 있습니다. 설정에서 접근을 허용하세요.';

  @override
  String get category => '분류';

  @override
  String get quantity => '수량';

  @override
  String get location => '위치';

  @override
  String get faq => '자주 묻는 질문';

  @override
  String get terms => '이용 약관';

  @override
  String get privacy => '개인정보 처리방침';

  @override
  String get aboutAlacena => 'Alacena 정보';

  @override
  String get aboutInnovatech => 'Innovatech 정보';

  @override
  String get noRecipes => '이 시간대에 맞는 요리가 없습니다.';

  @override
  String get freeOffline => '무료이며 광고가 없고 오프라인에서 작동합니다.';

  @override
  String homeSummary(String count) {
    return '원하는 방식으로 주방을 정리하세요. 집에 $count개가 있습니다.';
  }

  @override
  String get pantryDescription => '식품을 확인하고 정리하세요.';

  @override
  String get shoppingDescription => '필요한 항목을 적어 식료품 저장실에 추가하세요.';

  @override
  String get dishIdeasDescription => '집에 있는 재료로 만드는 도미니카 요리 아이디어.';

  @override
  String get informationDescription => '정보, 도움말 및 약관.';

  @override
  String get quickRegistration => '빠른 등록';

  @override
  String get unitOptional => '단위';

  @override
  String get chooseGallery => '갤러리에서 선택';

  @override
  String get takePhoto => '사진 촬영';

  @override
  String get addPhoto => '사진 추가';

  @override
  String get addPhotoOptional => '사진 추가(선택 사항)';

  @override
  String get photoSelected => '사진 선택됨';

  @override
  String expirationDate(String date) {
    return '만료일: $date';
  }

  @override
  String get addExpirationOptional => '만료일 추가(선택 사항)';

  @override
  String get emptyShopping => '장보기 목록이 비어 있습니다.';

  @override
  String get assumedBasicsTitle => '기본 재료로 간주';

  @override
  String get assumedBasicsDescription =>
      '사용 설정한 재료는 저장실에 등록하지 않아도 요리 추천에서 보유한 것으로 간주됩니다.';

  @override
  String get dishTimeDescription => '재료와 시간대에 따른 추천';

  @override
  String get onlyOneMissing => '재료가 하나만 부족합니다';

  @override
  String matchPercentage(int percent) {
    return '$percent% 일치';
  }

  @override
  String get optionalIngredient => '선택 사항';

  @override
  String get expirationNotificationTitle => 'Alacena: 식품을 확인하세요';

  @override
  String expirationNotificationBody(String name) {
    return '$name의 유통기한이 오늘 끝납니다.';
  }

  @override
  String get expirationChannelName => '유통기한 알림';

  @override
  String get expirationChannelDescription => '식품 유통기한에 대한 로컬 알림입니다.';

  @override
  String loadingFailed(String error) {
    String _temp0 = intl.Intl.selectLogic(error, {'other': ''});
    return '$_temp0정보를 불러올 수 없습니다. 다시 시도해 주세요.';
  }

  @override
  String get categoryGroceries => '식료품';

  @override
  String get categoryMeat => '육류';

  @override
  String get categoryDairy => '유제품';

  @override
  String get categoryGrains => '곡물';

  @override
  String get categorySpices => '향신료';

  @override
  String get categoryCondiments => '양념';

  @override
  String get categoryBeverages => '음료';

  @override
  String get categoryCleaning => '청소용품';

  @override
  String get categoryOther => '기타';

  @override
  String get backupCopy =>
      '백업 복원\n날짜: [%date%] - 스키마: [%schema%] - [%photoSummary%] 현재 Alacena 데이터가 대체됩니다. 최종 검증에 실패하면 가능한 경우 이전 데이터베이스가 복원됩니다.\n포함된 사진: [%count%]장.\n이 이전 백업에는 사진이 포함되어 있지 않습니다.\n백업\n백업은 로컬에 생성되어 저장됩니다. 자동 백업은 앱 내부 전용 저장소에 보관되므로 기기 외부에 보관하려면 내보내기를 사용하세요. 자동 작업 실행 시점은 Android가 결정합니다.\n자동 백업\n최근 자동 백업\n오류: [%error%]\n아직 완료된 자동 백업이 없습니다.\n주기\n매일\n매주\n보관할 자동 백업 수\n백업 생성 및 내보내기\n백업 복원하기\n백업에는 데이터베이스와 앱에 저장된 사진이 포함됩니다. 자동 백업은 선택한 한도까지, 수동 내보내기는 최대 5개까지 유지됩니다. 앱을 제거하면 모든 로컬 백업이 삭제될 수 있습니다.\n파일이 올바르지 않거나 64MB를 초과합니다.\n파일 선택기를 열 수 없습니다: [%error%]\n파일을 읽을 수 없습니다: [%error%]\n백업 파일이 유효하지 않습니다: [%error%]\n백업을 복원할 수 없습니다: [%error%]\n백업이 성공적으로 복원되었습니다.\n백업을 생성할 수 없습니다: [%error%]\n백업이 생성되었습니다. 안전한 곳에 보관하세요.\n자동 일정을 업데이트할 수 없습니다: [%error%]\n복원\nAlacena 백업';

  @override
  String get soundCopy =>
      '소리 설정을 불러올 수 없습니다.\n효과음\n저장할 수 없습니다: [%error%]\n효과음 음량';

  @override
  String get infoCopy =>
      'Innovatech 개발\nAlacena 공식 로고\n법적 정보\n인공지능 사용 안내\n크레딧\n오픈 소스 라이선스\n포함된 라이선스 보기\nFlutter, Dart 및 Alacena에 포함된 종속성 라이선스를 확인하세요.\n라이선스 표시\n버전 1.0.0 - Innovatech 개발\n내용 차이가 있을 경우 스페인어 버전이 우선합니다.\n웹에서 전체 버전 읽기\n크레딧 및 출처';

  @override
  String get aboutAlacenaCopy =>
      'Alacena 소개\nAlacena는 기기에서 식료품 저장고, 장보기 목록, 도미니카 요리를 오프라인으로 광고 없이 무료로 정리할 수 있는 앱입니다.\n목적\n가정에서 보유 식재료를 파악하고 음식 낭비를 줄이며 장보기와 식사를 손쉽게 계획하도록 돕는 것입니다.\n주요 기능\n식료품 재고, 장보기 목록, 구매 내역, 레시피/요리, 로컬 알림, 로컬 백업 및 언어·화면·소리 설정.\n장점\n모든 데이터는 기기에 안전하게 보관되며, 인터넷 없이도 작동하고, 무엇을 살지·요리할지 빠르게 결정할 수 있게 도와줍니다.\n버전\n버전 1.0.0 - Innovatech 개발';

  @override
  String get aboutInnovatechCopy =>
      '회사 소개\nInnovatech는 도미니카 공화국 페라비아주 바니에서 앱, 플랫폼 및 디지털 솔루션을 개발합니다.\n미션\n일상의 작업을 쉽게 만들어 주는 실용적이고 접근 가능하며 신뢰할 수 있는 디지털 솔루션을 제작합니다.\n비전\n사용자의 필요에 맞춘 단순한 제품을 통해 더 많은 사람들에게 기술을 가까이 전합니다.\n서비스\n소프트웨어 개발, 모바일 앱, 웹 플랫폼 및 디지털 솔루션.\n문의\n이메일: innovatech.1801@gmail.com | 웹사이트: https://innovatech1801.netlify.app/\n버전 및 지원\n버전 정보, 지원 및 문의 채널은 공식 웹사이트를 확인하세요. 연결된 사업자 라이선스는 비공식 상업 식별 표시이며 정부 허가나 상업 등기가 아닙니다.';

  @override
  String get innovatechLinkLabels =>
      '공식 웹사이트\n개인정보 처리방침\n이용약관\n법적 고지\n사업자 라이선스 (비공식 식별)';

  @override
  String get noteLabel => '메모';

  @override
  String get noteOptional => '선택 사항';

  @override
  String get noteSemanticLabel => '메모, 선택 사항';

  @override
  String noteCounter(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String noteTooLong(int max) {
    return '메모는 $max자를 초과할 수 없습니다.';
  }

  @override
  String get editItem => '항목 수정';

  @override
  String get shareShoppingList => '장보기 목록 공유';

  @override
  String get quickAddWithNote => '메모와 함께 추가';

  @override
  String get addNote => '메모 추가';

  @override
  String get faqCopy =>
      '제품을 어떻게 추가하나요?\n식료품에서 추가를 누르고 이름, 분류, 수량, 단위를 입력하세요.\n구매 내역은 어떻게 기록하나요?\n장보기에서 구매한 항목을 체크하거나 내역에서 기록된 구매를 확인하세요.\n분류는 어떻게 만드나요?\n제품을 만들거나 수정할 때 가장 잘 맞는 사용 가능한 분류를 선택하세요.\n제품은 어떻게 이동하나요?\n제품을 수정해 보관 위치나 수량을 바꾸거나 식료품의 입출고 기록을 확인하세요.\n데이터는 어떻게 복원하나요?\n설정 > 백업으로 이동해 백업 복원으로 .alacena 파일을 가져오세요.';

  @override
  String get privacyCopy =>
      '재고 관리\nAlacena는 식료품 관리를 위해 재고, 장보기, 메모를 기기에 로컬로 저장합니다.\n저장되는 정보\n앱은 기기에 제품명, 수량, 분류, 사진, 메모 및 설정 환경을 저장할 수 있습니다.\n백업\n로컬 .alacena 백업을 만들 수 있으며, 사용자가 직접 내보내기를 선택할 때만 기기 밖으로 공유됩니다.\n동기화\n이 버전에서는 클라우드 동기화나 Innovatech 서버로의 데이터 전송이 이루어지지 않습니다.\nInnovatech 웹사이트 및 지원\n웹이나 이메일로 Innovatech에 문의하는 경우 해당 문의 채널의 개인정보 처리방침이 적용됩니다.';

  @override
  String get termsCopy =>
      '앱 사용\nAlacena는 개인 및 로컬 환경에서 재고, 장보기, 레시피를 합법적이고 책임감 있게 관리하도록 제공됩니다.\n로컬 저장\n데이터는 기기에 로컬로 저장됩니다. 기기 보호와 내보낸 백업 관리 책임은 사용자에게 있습니다.\n동기화\n현재 버전은 클라우드 동기화를 지원하지 않으며 재고를 자동 전송하지 않습니다.\n데이터 책임\n섭취하거나 조리하기 전에 유통기한, 알레르기, 식품 상태 및 위생을 반드시 확인하세요.\n지식재산권 및 변경\nAlacena의 상표, 디자인 및 소프트웨어는 Innovatech 또는 라이선스 보유자에게 귀속됩니다. Innovatech는 앱과 약관을 업데이트할 수 있습니다.';

  @override
  String get aiDisclosureCopy =>
      'Alacena는 인공지능 모델을 실행하지 않으며 재고 데이터를 AI 서비스로 전송하지 않습니다. 요리 추천은 보유한 재료와 시간대를 기기 내에서 비교하여 계산합니다.\n개발 과정에서 프로그래밍과 문서 작성을 돕기 위해 AI 도구가 사용되었습니다. 소프트웨어와 게시된 콘텐츠의 검토 책임은 Innovatech에 있습니다. 레시피는 참고용이며 재료, 알레르기, 유통기한 및 안전한 조리법을 직접 확인하세요.';

  @override
  String externalLinkFailed(String url) {
    return '링크를 열 수 없습니다: $url';
  }

  @override
  String get notifications => '알림';

  @override
  String get noPendingNotifications => '대기 중인 유통기한 알림이 없습니다.';

  @override
  String expiredDate(String date) {
    return '$date 만료됨';
  }

  @override
  String get backupFrequency => '자동 백업 주기';

  @override
  String get backupNever => '안 함';

  @override
  String get backupDaily => '매일';

  @override
  String get backupWeekly => '매주';

  @override
  String get backupMonthly => '매월';

  @override
  String get backupEveryThreeMonths => '3개월마다';

  @override
  String backupEveryNDays(int days) {
    return '매 $days일';
  }

  @override
  String get backupCustomDays => '백업 간격 일수';

  @override
  String get backupLast => '마지막 백업';

  @override
  String get backupNext => '다음 백업';

  @override
  String get retry => '다시 시도';

  @override
  String get dishDescriptionTitle => '설명';

  @override
  String get dishIngredientsTitle => '재료';

  @override
  String get dishRecipeTitle => '레시피';

  @override
  String get locrioVariantsTitle => '로크리오 변형 요리';

  @override
  String get baseRecipeTitle => '기본 레시피';

  @override
  String get relatedRecipesTitle => '관련 레시피';

  @override
  String get variantLabel => '변형';

  @override
  String get backupCustomRange => '1에서 365 사이의 숫자를 입력하세요.';

  @override
  String get backupRetentionWarning => '한도에 도달하면 가장 오래된 자동 백업이 자동으로 삭제됩니다.';

  @override
  String backupRetentionDeleteConfirm(int count) {
    return '새 한도를 초과하는 유효한 자동 백업이 $count개 있습니다. 가장 오래된 $count개를 삭제할까요? 수동 내보내기와 복원 전 안전 백업은 영향을 받지 않습니다.';
  }

  @override
  String backupRetentionEvent(String date, int count) {
    return '$count개 한도로 인해 $date 백업이 삭제되었습니다.';
  }

  @override
  String get shareRecipe => '레시피 공유';

  @override
  String get purchaseHistory => '구매 내역';

  @override
  String get purchaseHistoryEmpty => '아직 구매 내역이 없습니다.';

  @override
  String get purchaseReversalPrompt => '이 구매를 취소하고 항목을 목록에 다시 추가할까요?';

  @override
  String get purchaseReversalConflict =>
      '구매 후 재고가 변경되어 취소할 수 없습니다. 데이터는 변경되지 않았습니다.';

  @override
  String get purchaseReversalSuccess => '구매를 취소하고 항목을 목록에 다시 추가했습니다.';

  @override
  String get deletePurchasePrompt => '이 구매 기록을 삭제할까요?';

  @override
  String get newRecipe => '새 레시피';

  @override
  String get recipeNameSemantic => '레시피 이름, 필수';

  @override
  String get recipeDescriptionLimit => '최대 500자';

  @override
  String get recipeMealTypes => '식사 시간';

  @override
  String get recipeServings => '인분';

  @override
  String get recipePrepTime => '준비 시간 (분)';

  @override
  String get recipeCookTime => '조리 시간 (분)';

  @override
  String get recipeDifficulty => '난이도';

  @override
  String get recipeEasy => '쉬움';

  @override
  String get recipeMedium => '보통';

  @override
  String get recipeHard => '어려움';

  @override
  String get favoriteRecipe => '즐겨찾기';

  @override
  String get recipeFindIngredient => '재료 찾기';

  @override
  String get recipeIngredientQuantity => '분량';

  @override
  String get recipeAtTaste => '기호에 맞게';

  @override
  String get recipeStepLimit => '각 단계는 1~500자여야 합니다.';

  @override
  String get recipeNoteLimit => '최대 1000자';

  @override
  String get recipeBreakfast => '아침';

  @override
  String get recipeLunch => '점심';

  @override
  String get recipeDinner => '저녁';

  @override
  String get recipeAnytime => '언제든지';

  @override
  String get recipeDraftQuestion => '저장된 임시 글이 있습니다. 계속 편집하시겠습니까?';

  @override
  String get recipeContinueDraft => '계속 편집';

  @override
  String get recipeDiscardDraft => '임시 저장 삭제';

  @override
  String get recipeDiscardChanges => '변경 사항을 버리시겠습니까?';

  @override
  String recipeSimilarPrompt(String name) {
    return '«$name»을(를) 찾으셨나요?';
  }

  @override
  String get recipeNameDuplicatePrompt => '같은 이름의 레시피가 이미 있습니다. 그래도 저장할까요?';

  @override
  String get recipeSaveFailed => '레시피를 저장할 수 없습니다. 다시 시도해 주세요.';

  @override
  String get recipeLoadFailed => '레시피를 불러올 수 없습니다.';

  @override
  String get recipeIngredientLimit => '최대 60개 재료까지 가능합니다.';

  @override
  String get moveUp => '위로 이동';

  @override
  String get moveDown => '아래로 이동';

  @override
  String get recipeAliases => '별칭 (쉼표로 구분)';

  @override
  String get recipeSaved => '레시피가 저장되었습니다.';

  @override
  String get recipeDraftTitle => '레시피 임시 저장';

  @override
  String get recipeCreateIngredient => '재료 만들기';

  @override
  String get recipeDefaultUnit => '기본 단위';

  @override
  String get recipeNameDuplicate => '이미 존재하는 레시피 이름입니다';

  @override
  String get recipeAddIngredient => '재료 추가';

  @override
  String get recipeAddStep => '단계 추가';

  @override
  String get recipeUnsavedQuestion => '변경 사항이 로컬 임시 저장으로 보관됩니다.';

  @override
  String get recipeEdit => '레시피 수정';

  @override
  String get favoritesOnly => '즐겨찾기만';

  @override
  String get noFavoriteDishes => '아직 즐겨찾는 요리가 없습니다.';

  @override
  String get allFilter => '전체';

  @override
  String get breakfastFilter => '아침';

  @override
  String get lunchFilter => '점심';

  @override
  String get snackFilter => '간식';

  @override
  String get dinnerFilter => '저녁';

  @override
  String get drinksFilter => '음료';

  @override
  String get dessertsFilter => '디저트';

  @override
  String get snacksFilter => '스낵';

  @override
  String get close => '닫기';

  @override
  String get edit => '편집';

  @override
  String get expirationLabel => '유통기한';

  @override
  String get pantrySingleProduct => '등록된 제품 1개';

  @override
  String pantryMultipleProducts(int count) {
    return '등록된 제품 $count개';
  }

  @override
  String pantryFilteredCount(int shown, int total) {
    return '$total개 중 $shown개 표시';
  }

  @override
  String get pantrySearchHint => '이름, 분류, 위치 또는 메모로 검색';

  @override
  String get clearSearch => '검색 지우기';

  @override
  String get filtersLabel => '필터';

  @override
  String get clearFilters => '필터 초기화';

  @override
  String get filterExpired => '유통기한 지남';

  @override
  String get filterExpiringSoon => '만료 임박';

  @override
  String get filterNoExpiration => '기한 없음';

  @override
  String get quantityAvailable => '보유 중 (> 1)';

  @override
  String get quantityLow => '재고 부족 (≤ 1)';

  @override
  String get quantityOut => '품절';

  @override
  String get noFilterResults => '현재 조건에 맞는 제품이 없습니다.';

  @override
  String get viewPhoto => '사진 보기';

  @override
  String get zoomReset => '확대/축소 초기화';

  @override
  String get imageLoadFailed => '이미지를 불러올 수 없습니다.';

  @override
  String get recommendedDrinkTitle => '추천 음료';

  @override
  String get recommendedDishTitle => '추천 요리';

  @override
  String get pairingReasonCitrusSavory =>
      '상큼한 감귤류의 산미가 진하고 튀긴 요리의 맛을 균형 있게 잡아줍니다.';

  @override
  String get pairingReasonCitrusSeafood => '상쾌한 시트러스 향이 생선과 해산물의 신선함을 살려줍니다.';

  @override
  String get pairingReasonWarmBreakfast =>
      '따뜻하고 구수한 풍미가 아침 식사와 간식에 자연스럽게 어울립니다.';

  @override
  String get pairingReasonWarmDessert => '따뜻하고 크리미한 풍미가 전통 디저트와 조화를 이룹니다.';

  @override
  String get pairingReasonHerbalLight => '은은한 허브 향이 가벼운 식사와 따뜻한 수프에 잘 어울립니다.';

  @override
  String get pairingReasonSmoothieSavory =>
      '부드러운 과일 단맛이 짭짤한 간식 및 아침 식사와 좋은 대비를 이룹니다.';

  @override
  String get pairingReasonEarthyBalanced => '일상적인 균형 잡힌 식사에 자연스러운 산뜻함을 더해줍니다.';

  @override
  String get pairingReasonFestiveRoast => '향신료 풍미가 전통 디저트와 구운 고기 요리를 돋보이게 합니다.';

  @override
  String get pairingReasonGeneral => '이 요리와 잘 어울리는 상쾌하고 조화로운 조합입니다.';

  @override
  String recipeMinutesShort(int minutes) {
    return '$minutes분';
  }

  @override
  String get idealDish => '최적 요리';

  @override
  String get idealDishSubtitle => '내 식료품과 가장 잘 맞는 요리';

  @override
  String get randomDishTitle => '랜덤 요리';

  @override
  String get randomDishSubtitle => '무작위 추천으로 새로운 요리를 만나보세요';

  @override
  String get toastMarkedBought => '구매 완료로 표시되었습니다';

  @override
  String get toastShoppingDeleted => '항목이 삭제되었습니다';

  @override
  String get toastPantryAdded => '식료품에 추가되었습니다';

  @override
  String get toastPantryDeleted => '식료품에서 제거되었습니다';

  @override
  String get toastChangesSaved => '변경 사항이 저장되었습니다';

  @override
  String get toastShoppingAdded => '장보기 목록에 추가되었습니다';

  @override
  String get toastIngredientsAdded => '재료가 장보기 목록에 추가되었습니다';

  @override
  String get toastMarkedOutOfStock => '품절로 표시되었습니다';

  @override
  String get toastRecipeDeleted => '레시피가 삭제되었습니다';

  @override
  String get toastActionFailed => '작업을 완료할 수 없습니다';

  @override
  String get contextViewDetails => '상세 보기';

  @override
  String get contextEditInfo => '정보 수정';

  @override
  String get contextEditQuantity => '수량 수정';

  @override
  String get contextUpdateInfo => '정보 업데이트';

  @override
  String get contextMarkOutOfStock => '품절로 표시';

  @override
  String get contextMarkBought => '구매 완료로 표시';

  @override
  String get contextAddToShopping => '장보기 목록에 추가';

  @override
  String get contextAddToPantry => '식료품에 추가';

  @override
  String get contextViewRecipe => '전체 레시피 보기';

  @override
  String get contextAddFavorite => '즐겨찾기에 추가';

  @override
  String get contextRemoveFavorite => '즐겨찾기에서 제거';

  @override
  String get contextAddIngredientsToShopping => '장보기 목록에 재료 추가';

  @override
  String get contextShare => '공유';

  @override
  String get contextViewInfo => '정보 보기';

  @override
  String get variantsTitle => '변형 요리';

  @override
  String get shoppingSearchHint => '이름, 분류, 단위 또는 메모로 검색';

  @override
  String get filterPending => '대기 중';

  @override
  String get filterBought => '구매 완료';

  @override
  String get filterToday => '오늘';

  @override
  String get filterLast7Days => '최근 7일';

  @override
  String get filterOlder => '이전';

  @override
  String get noShoppingFilterResults => '검색 또는 활성 필터와 일치하는 항목이 없습니다.';

  @override
  String get shoppingSingleItem => '목록에 1개 항목';

  @override
  String shoppingMultipleItems(int count) {
    return '목록에 $count개 항목';
  }

  @override
  String get generalSettings => '일반 설정';

  @override
  String get legalAndSupport => '법적 정보 및 지원';

  @override
  String get appliancesTitle => '주방 가전';

  @override
  String get appliancesDescription => '주방 가전을 등록해 맞춤 레시피 추천을 받아보세요.';

  @override
  String get soundsTitle => '소리';

  @override
  String get creditsTitle => '크레딧';

  @override
  String get legalHubTitle => '법적 정보 및 크레딧';

  @override
  String get openSourceLicensesTitle => '오픈 소스 라이선스';

  @override
  String get usageGuideTitle => '사용 안내';

  @override
  String get contactSupportTitle => '문의 및 지원';

  @override
  String get backupsTitle => '백업';

  @override
  String get innovatechTermsTitle => 'Innovatech 약관';

  @override
  String get innovatechPrivacyTitle => 'Innovatech 개인정보 보호';

  @override
  String get deviceDataPrivacyNote =>
      '데이터는 기기에 유지됩니다. 데이터베이스와 관련 사진을 내보낼 수 있습니다.';

  @override
  String get searchFoodHint => '식품 검색...';

  @override
  String get withPhotoFilter => '사진 있음';

  @override
  String get missingFirstSort => '부족한 항목 우선';

  @override
  String get noResultsLabel => '결과 없음';

  @override
  String get selectOptionLabel => '옵션 선택';

  @override
  String get searchOptionHint => '옵션 검색...';
}
