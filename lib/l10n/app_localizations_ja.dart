// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'Alacena';

  @override
  String get home => 'ホーム';

  @override
  String get pantry => '食料庫';

  @override
  String get shopping => '買い物';

  @override
  String get dishes => '料理';

  @override
  String get settings => '設定';

  @override
  String get addItem => 'アイテムを追加';

  @override
  String get emptyPantry => '食料庫は空です。';

  @override
  String get randomDish => 'ランダム料理';

  @override
  String get available => 'ある';

  @override
  String get missing => '不足';

  @override
  String get addMissing => '不足している材料を買い物リストに追加';

  @override
  String get theme => 'テーマ';

  @override
  String get language => '言語';

  @override
  String get system => 'システム';

  @override
  String get light => 'ライト';

  @override
  String get dark => 'ダーク';

  @override
  String get save => '保存';

  @override
  String get cancel => 'キャンセル';

  @override
  String get delete => '削除';

  @override
  String get undo => '元に戻す';

  @override
  String get shareDiagnosticLog => 'エラーログを共有';

  @override
  String get bought => '購入済み';

  @override
  String get itemName => '名前';

  @override
  String get inputNameRequired => '名前を入力してください。';

  @override
  String inputNameMin(int min) {
    return '名前は$min文字以上で入力してください。';
  }

  @override
  String inputNameMax(int max) {
    return '名前は$max文字以内で入力してください。';
  }

  @override
  String get inputNameNeedsLetter => '少なくとも1文字を含む有効な名前を入力してください。';

  @override
  String get inputQuantityRequired => '数量を入力してください。';

  @override
  String get inputQuantityInvalid => '2 または 2.5 のような有効な数値を入力してください。';

  @override
  String get inputQuantityPositive => '数量は0より大きくしてください。';

  @override
  String inputQuantityMax(int max) {
    return '数量は$max以下にしてください。';
  }

  @override
  String inputQuantityPrecision(int n) {
    return 'この単位で使用できる小数点以下の桁数は$n桁までです。';
  }

  @override
  String get inputUnitRequired => '単位を選択してください。';

  @override
  String inputUnitUnsupported(String unit) {
    return '単位 $unit はこの商品に使用できません。';
  }

  @override
  String get inputDateTooFar => '日付は10年先まで選択できます。';

  @override
  String get inputExpiredWarning => 'この商品は期限切れです。';

  @override
  String inputIntegerRange(int min, int max) {
    return '$minから$maxまでの数値を入力してください。';
  }

  @override
  String get inputPhotoUnsupported => '対応していない形式です。JPG、PNG、WebPを使用してください。';

  @override
  String inputPhotoTooLarge(int max) {
    return '画像サイズが上限の$max MBを超えています。';
  }

  @override
  String get inputPhotoUnreadable => '画像を読み込めませんでした。別の画像を選んでください。';

  @override
  String get inputReviewFields => '強調表示された項目を確認してください。';

  @override
  String get duplicateTitle => '同じ規格の商品がすでにあります。';

  @override
  String get duplicateSum => '既存の商品に加算';

  @override
  String get duplicateSeparate => '別の商品として作成';

  @override
  String get openSettings => '設定を開く';

  @override
  String get inputPhotoPermission => '権限が無効です。設定を開いてアクセスを許可してください。';

  @override
  String get category => 'カテゴリ';

  @override
  String get quantity => '数量';

  @override
  String get location => '保管場所';

  @override
  String get faq => 'よくある質問';

  @override
  String get terms => '利用規約';

  @override
  String get privacy => 'プライバシーポリシー';

  @override
  String get aboutAlacena => 'Alacenaについて';

  @override
  String get aboutInnovatech => 'Innovatechについて';

  @override
  String get noRecipes => 'この時間帯の料理はありません。';

  @override
  String get freeOffline => '無料、広告なし、オフラインで動作します。';

  @override
  String homeSummary(String count) {
    return '自分らしくキッチンを整理。自宅に$count件あります。';
  }

  @override
  String get pantryDescription => '食品を確認して整理できます。';

  @override
  String get shoppingDescription => '必要なものを記録してパントリーに追加します。';

  @override
  String get dishIdeasDescription => '家にある食材で作れるドミニカ料理のアイデア。';

  @override
  String get informationDescription => '情報、ヘルプ、利用条件。';

  @override
  String get quickRegistration => 'クイック登録';

  @override
  String get unitOptional => '単位（任意）';

  @override
  String get chooseGallery => 'ギャラリーから選択';

  @override
  String get takePhoto => '写真を撮る';

  @override
  String get addPhoto => '写真を追加';

  @override
  String get addPhotoOptional => '写真を追加（任意）';

  @override
  String get photoSelected => '写真を選択しました';

  @override
  String expirationDate(String date) {
    return '期限：$date';
  }

  @override
  String get addExpirationOptional => '期限を追加（任意）';

  @override
  String get emptyShopping => '買い物リストは空です。';

  @override
  String get assumedBasicsTitle => '基本食材として扱う項目';

  @override
  String get assumedBasicsDescription =>
      '有効にした食材は、パントリーに登録されていなくても料理の提案で利用可能として扱われます。';

  @override
  String get dishTimeDescription => '食材と時間帯に基づく提案';

  @override
  String get onlyOneMissing => '不足している食材はあと1つ';

  @override
  String matchPercentage(int percent) {
    return '一致率 $percent%';
  }

  @override
  String get optionalIngredient => '任意';

  @override
  String get expirationNotificationTitle => 'Alacena：食品を確認してください';

  @override
  String expirationNotificationBody(String name) {
    return '$nameは今日が期限です。';
  }

  @override
  String get expirationChannelName => '期限のお知らせ';

  @override
  String get expirationChannelDescription => '食品の期限に関する端末内のお知らせ。';

  @override
  String loadingFailed(String error) {
    String _temp0 = intl.Intl.selectLogic(error, {'other': ''});
    return '$_temp0情報を読み込めませんでした。もう一度お試しください。';
  }

  @override
  String get categoryGroceries => '食品';

  @override
  String get categoryMeat => '肉類';

  @override
  String get categoryDairy => '乳製品';

  @override
  String get categoryGrains => '穀物';

  @override
  String get categorySpices => '香辛料';

  @override
  String get categoryCondiments => '調味料';

  @override
  String get categoryBeverages => '飲み物';

  @override
  String get categoryCleaning => '掃除用品';

  @override
  String get categoryOther => 'その他';

  @override
  String get backupCopy =>
      'バックアップを復元\n日時: [%date%] - スキーマ: [%schema%] - [%photoSummary%] 現在のAlacenaデータは置き換えられます。最終検証に失敗した場合は、可能であれば以前のデータベースが復元されます。\n含まれる写真: [%count%]枚。\nこの古いバックアップには写真が含まれていません。\nバックアップ\nバックアップは端末内に作成・保存されます。自動バックアップはアプリの専用領域に保存されるため、外部保管するにはエクスポートしてください。自動実行のタイミングはAndroidが決定します。\n自動バックアップ\n最新の自動バックアップ\nエラー: [%error%]\n自動バックアップはまだ完了していません。\n頻度\n毎日\n毎週\n保持する自動バックアップ数\nバックアップを作成してエクスポート\nバックアップを復元\nバックアップにはデータベースと保存された写真が含まれます。自動バックアップは設定上限まで、手動エクスポートは最大5件まで保持されます。アプリを削除するとローカルバックアップも消去される場合があります。\nファイルが無効か、64 MBを超えています。\nファイル選択を開けませんでした: [%error%]\nファイルを読み込めませんでした: [%error%]\nバックアップが無効です: [%error%]\nバックアップを復元できませんでした: [%error%]\nバックアップを復元しました。\nバックアップを作成できませんでした: [%error%]\nバックアップを作成しました。安全な場所に保管してください。\n自動スケジュールを更新できませんでした: [%error%]\n復元\nAlacenaバックアップ';

  @override
  String get soundCopy =>
      'サウンド設定を読み込めませんでした。\n効果音\n保存できませんでした: [%error%]\n効果音の音量';

  @override
  String get infoCopy =>
      'Innovatech開発\nAlacena公式ロゴ\n法的情報\n人工知能の利用について\nクレジット\nオープンソースライセンス\n含まれるライセンスを見る\nFlutter、Dart、およびAlacenaに含まれる依存ライブラリのライセンスを確認できます。\nライセンスを表示\nバージョン 1.0.0 - Innovatech開発\n相違がある場合はスペイン語版が優先されます。\nWebで全文を読む\nクレジットと出典';

  @override
  String get aboutAlacenaCopy =>
      'Alacenaとは\nAlacenaは、パントリーの在庫、買い物リスト、ドミニカ料理のレシピをお手元の端末で管理できる無料・広告なしのオフラインアプリです。\n目的\nご家庭の食材在庫を把握し、食品ロスを減らし、買い物や食事の計画を簡単に立てられるようにすること。\n主な機能\nパントリー在庫管理、買い物リスト、購入履歴、レシピ・料理、ローカル通知、ローカルバックアップ、言語・外観・サウンド設定。\nメリット\nデータは端末内に保存され、インターネットなしでも動作し、何を買うか・作るかを素早く決められます。\nバージョン\nバージョン 1.0.0 - Innovatech開発';

  @override
  String get aboutInnovatechCopy =>
      '私たちについて\nInnovatechはドミニカ共和国ペラビア州バニを拠点にアプリ、プラットフォーム、デジタルソリューションを開発しています。\nミッション\n日々の作業を楽にする、実用的で使いやすく信頼できるデジタルソリューションを作ること。\nビジョン\nニーズに寄り添ったシンプルな製品を通じて、より多くの人々にテクノロジーを届けること。\nサービス\nソフトウェア開発、モバイルアプリ、Webプラットフォーム、デジタルソリューション。\nお問い合わせ\nメール: innovatech.1801@gmail.com | Webサイト: https://innovatech1801.netlify.app/\nバージョンとサポート\nバージョン情報、サポート、連絡先は公式Webサイトをご確認ください。記載の営業許可リンクは非公式な事業識別であり、公的許可や商業登記ではありません。';

  @override
  String get innovatechLinkLabels =>
      '公式Webサイト\nプライバシーポリシー\n利用規約\n法的通知\n営業許可情報（非公式識別）';

  @override
  String get noteLabel => 'メモ';

  @override
  String get noteOptional => '任意';

  @override
  String get noteSemanticLabel => 'メモ、任意';

  @override
  String noteCounter(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String noteTooLong(int max) {
    return 'メモは$max文字以内で入力してください。';
  }

  @override
  String get editItem => '項目を編集';

  @override
  String get shareShoppingList => '買い物リストを共有';

  @override
  String get quickAddWithNote => 'メモ付きで追加';

  @override
  String get addNote => 'メモを追加';

  @override
  String get faqCopy =>
      '食品を追加するには？\nパントリー画面で追加をタップし、名前・カテゴリ・数量・単位を入力してください。\n購入を記録するには？\n買い物画面で購入済みの品目にチェックを入れるか、履歴から記録を確認できます。\nカテゴリを作成するには？\n商品の作成または編集時に、最も適したカテゴリを選択してください。\n食品を移動するには？\n商品を編集して保管場所や数量を更新するか、パントリーの履歴をご確認ください。\nデータを復元するには？\n設定 > バックアップを開き、「バックアップを復元」から.alacenaファイルを読み込んでください。';

  @override
  String get privacyCopy =>
      '在庫管理\nAlacenaはパントリー管理のため、在庫・買い物・メモを端末内に保存します。\n保存される情報\nアプリは商品名、数量、カテゴリ、写真、メモ、各種設定を端末に保存できます。\nバックアップ\nローカルに.alacenaバックアップを作成できます。エクスポートを選択しない限り端末外へは送信されません。\n同期\nこのバージョンでは自動クラウド同期やInnovatechサーバーへのデータ送信はありません。\nInnovatech Webサイト・サポート\nWebやメールでInnovatechへお問い合わせの場合、その連絡経路のプライバシーポリシーが適用されます。';

  @override
  String get termsCopy =>
      'アプリの利用\nAlacenaは在庫・買い物・レシピ管理のための個人・ローカル利用向けアプリとして提供されます。法令とマナーを守ってご利用ください。\nローカル保存\nデータはお使いの端末に保存されます。端末およびエクスポートしたバックアップの管理はお客様の責任となります。\n同期\n現行バージョンではクラウド同期や在庫データの自動送信は行いません。\nデータに関する責任\n調理や飲食の前に、消費期限、アレルギー、食品の状態および安全性を必ずご確認ください。\n知的財産権と変更\nAlacenaのブランド・デザイン・ソフトウェアはInnovatechまたはライセンサーに帰属します。Innovatechはアプリおよび本規約を更新することがあります。';

  @override
  String get aiDisclosureCopy =>
      'AlacenaはAIモデルを実行せず、在庫データをAIサービスへ送信することもありません。料理の提案は利用可能な食材と時間帯を端末内で比較して計算されます。\n開発過程ではプログラミングや文章作成の補助としてAIツールを利用しました。ソフトウェアと公開コンテンツの確認責任はInnovatechが負います。レシピは参考情報ですので、食材、アレルギー、消費期限、安全な調理方法をご自身でご確認ください。';

  @override
  String externalLinkFailed(String url) {
    return 'リンクを開けませんでした: $url';
  }

  @override
  String get notifications => '通知';

  @override
  String get noPendingNotifications => '保留中の消費期限通知はありません。';

  @override
  String expiredDate(String date) {
    return '$dateに期限切れ';
  }

  @override
  String get backupFrequency => '自動バックアップの頻度';

  @override
  String get backupNever => 'しない';

  @override
  String get backupDaily => '毎日';

  @override
  String get backupWeekly => '毎週';

  @override
  String get backupMonthly => '毎月';

  @override
  String get backupEveryThreeMonths => '3か月ごと';

  @override
  String backupEveryNDays(int days) {
    return '毎 $days 日';
  }

  @override
  String get backupCustomDays => 'バックアップ間隔日数';

  @override
  String get backupLast => '前回のバックアップ';

  @override
  String get backupNext => '次回のバックアップ';

  @override
  String get retry => '再試行';

  @override
  String get dishDescriptionTitle => '説明';

  @override
  String get dishIngredientsTitle => '材料';

  @override
  String get dishRecipeTitle => 'レシピ';

  @override
  String get locrioVariantsTitle => 'ロクリオのバリエーション';

  @override
  String get baseRecipeTitle => '基本レシピ';

  @override
  String get relatedRecipesTitle => '関連レシピ';

  @override
  String get variantLabel => 'バリエーション';

  @override
  String get backupCustomRange => '1〜365の数値を入力してください。';

  @override
  String get backupRetentionWarning => '上限に達すると、最も古い自動バックアップが自動的に削除されます。';

  @override
  String backupRetentionDeleteConfirm(int count) {
    return '新しい上限を超える有効な自動バックアップが$count件あります。最も古い$count件を削除しますか？手動エクスポートや復元前の保護コピーは影響を受けません。';
  }

  @override
  String backupRetentionEvent(String date, int count) {
    return '$count件の上限により、$dateのバックアップが削除されました。';
  }

  @override
  String get shareRecipe => 'レシピを共有';

  @override
  String get purchaseHistory => '購入履歴';

  @override
  String get purchaseHistoryEmpty => '購入履歴はまだありません。';

  @override
  String get purchaseReversalPrompt => 'この購入を取り消して、商品をリストに戻しますか？';

  @override
  String get purchaseReversalConflict => '購入後に在庫が変更されたため取り消せません。データは変更されていません。';

  @override
  String get purchaseReversalSuccess => '購入を取り消し、商品をリストに戻しました。';

  @override
  String get deletePurchasePrompt => 'この購入履歴を削除しますか？';

  @override
  String get newRecipe => '新しいレシピ';

  @override
  String get recipeNameSemantic => 'レシピ名（必須）';

  @override
  String get recipeDescriptionLimit => '最大500文字';

  @override
  String get recipeMealTypes => '食事の時間帯';

  @override
  String get recipeServings => '人前';

  @override
  String get recipePrepTime => '下ごしらえ（分）';

  @override
  String get recipeCookTime => '調理時間（分）';

  @override
  String get recipeDifficulty => '難易度';

  @override
  String get recipeEasy => '簡単';

  @override
  String get recipeMedium => '普通';

  @override
  String get recipeHard => '難しい';

  @override
  String get favoriteRecipe => 'お気に入り';

  @override
  String get recipeFindIngredient => '材料を探す';

  @override
  String get recipeIngredientQuantity => '分量';

  @override
  String get recipeAtTaste => '適量';

  @override
  String get recipeStepLimit => '各手順は1〜500文字で入力してください。';

  @override
  String get recipeNoteLimit => '最大1000文字';

  @override
  String get recipeBreakfast => '朝食';

  @override
  String get recipeLunch => '昼食';

  @override
  String get recipeDinner => '夕食';

  @override
  String get recipeAnytime => 'いつでも';

  @override
  String get recipeDraftQuestion => '保存された下書きがあります。編集を続けますか？';

  @override
  String get recipeContinueDraft => '編集を続ける';

  @override
  String get recipeDiscardDraft => '下書きを破棄';

  @override
  String get recipeDiscardChanges => '変更を破棄しますか？';

  @override
  String recipeSimilarPrompt(String name) {
    return '「$name」のことですか？';
  }

  @override
  String get recipeNameDuplicatePrompt => '同じ名前のレシピがすでにあります。このまま保存しますか？';

  @override
  String get recipeSaveFailed => 'レシピを保存できませんでした。もう一度お試しください。';

  @override
  String get recipeLoadFailed => 'レシピを読み込めませんでした。';

  @override
  String get recipeIngredientLimit => '材料は最大60件までです。';

  @override
  String get moveUp => '上へ移動';

  @override
  String get moveDown => '下へ移動';

  @override
  String get recipeAliases => '別名（カンマ区切り）';

  @override
  String get recipeSaved => 'レシピを保存しました。';

  @override
  String get recipeDraftTitle => 'レシピの下書き';

  @override
  String get recipeCreateIngredient => '材料を作成';

  @override
  String get recipeDefaultUnit => '既定の単位';

  @override
  String get recipeNameDuplicate => 'このレシピ名はすでに存在します';

  @override
  String get recipeAddIngredient => '材料を追加';

  @override
  String get recipeAddStep => '手順を追加';

  @override
  String get recipeUnsavedQuestion => '変更内容はローカルの下書きとして保存されます。';

  @override
  String get recipeEdit => 'レシピを編集';

  @override
  String get favoritesOnly => 'お気に入りのみ';

  @override
  String get noFavoriteDishes => 'お気に入りの料理はまだありません。';

  @override
  String get allFilter => 'すべて';

  @override
  String get breakfastFilter => '朝食';

  @override
  String get lunchFilter => '昼食';

  @override
  String get snackFilter => '軽食';

  @override
  String get dinnerFilter => '夕食';

  @override
  String get drinksFilter => 'ドリンク';

  @override
  String get dessertsFilter => 'デザート';

  @override
  String get snacksFilter => 'おつまみ・軽食';

  @override
  String get close => '閉じる';

  @override
  String get edit => '編集';

  @override
  String get expirationLabel => '消費期限';

  @override
  String get pantrySingleProduct => '登録済み商品 1件';

  @override
  String pantryMultipleProducts(int count) {
    return '登録済み商品 $count件';
  }

  @override
  String pantryFilteredCount(int shown, int total) {
    return '$total件中 $shown件を表示';
  }

  @override
  String get pantrySearchHint => '名前・カテゴリ・保管場所・メモで検索';

  @override
  String get clearSearch => '検索をクリア';

  @override
  String get filtersLabel => 'フィルター';

  @override
  String get clearFilters => 'フィルターをクリア';

  @override
  String get filterExpired => '期限切れ';

  @override
  String get filterExpiringSoon => 'まもなく期限';

  @override
  String get filterNoExpiration => '期限なし';

  @override
  String get quantityAvailable => '在庫あり (> 1)';

  @override
  String get quantityLow => '残りわずか (≤ 1)';

  @override
  String get quantityOut => '在庫切れ';

  @override
  String get noFilterResults => '現在の条件に一致する商品がありません。';

  @override
  String get viewPhoto => '写真を見る';

  @override
  String get zoomReset => 'ズームをリセット';

  @override
  String get imageLoadFailed => '画像を読み込めませんでした。';

  @override
  String get recommendedDrinkTitle => 'おすすめのドリンク';

  @override
  String get recommendedDishTitle => 'おすすめの料理';

  @override
  String get pairingReasonCitrusSavory => '爽やかな柑橘の酸味が、コクのある料理や揚げ物をさっぱりさせます。';

  @override
  String get pairingReasonCitrusSeafood => '柑橘の爽やかな香りが魚介類の鮮度を引き立てます。';

  @override
  String get pairingReasonWarmBreakfast => '温かく香ばしい味わいが朝食や軽食にぴったりです。';

  @override
  String get pairingReasonWarmDessert => '温かくまろやかなコクが伝統的なデザートと調和します。';

  @override
  String get pairingReasonHerbalLight => 'やさしいハーブの風味が軽い料理や温かいスープによく合います。';

  @override
  String get pairingReasonSmoothieSavory => 'クリーミーな果実の甘みが塩気のある軽食と心地よく調和します。';

  @override
  String get pairingReasonEarthyBalanced => '自然な清涼感と穏やかな調和を日々の食卓に加えます。';

  @override
  String get pairingReasonFestiveRoast => 'スパイシーな風味が伝統的なデザートやロースト肉を引き立てます。';

  @override
  String get pairingReasonGeneral => 'この料理によく合う爽やかでバランスの取れた組み合わせです。';

  @override
  String recipeMinutesShort(int minutes) {
    return '$minutes分';
  }

  @override
  String get idealDish => '最適な料理';

  @override
  String get idealDishSubtitle => 'パントリーの在庫に最も合う料理';

  @override
  String get randomDishTitle => 'おまかせ料理';

  @override
  String get randomDishSubtitle => 'ランダムな一品で新しい発見を';

  @override
  String get toastMarkedBought => '購入済みにしました';

  @override
  String get toastShoppingDeleted => '項目を削除しました';

  @override
  String get toastPantryAdded => 'パントリーに追加しました';

  @override
  String get toastPantryDeleted => 'パントリーから削除しました';

  @override
  String get toastChangesSaved => '変更を保存しました';

  @override
  String get toastShoppingAdded => '買い物リストに追加しました';

  @override
  String get toastIngredientsAdded => '材料を買い物リストに追加しました';

  @override
  String get toastMarkedOutOfStock => '在庫切れにしました';

  @override
  String get toastRecipeDeleted => 'レシピを削除しました';

  @override
  String get toastActionFailed => '操作を完了できませんでした';

  @override
  String get contextViewDetails => '詳細を見る';

  @override
  String get contextEditInfo => '情報を編集';

  @override
  String get contextEditQuantity => '数量を編集';

  @override
  String get contextUpdateInfo => '情報を更新';

  @override
  String get contextMarkOutOfStock => '在庫切れにする';

  @override
  String get contextMarkBought => '購入済みにする';

  @override
  String get contextAddToShopping => '買い物リストに追加';

  @override
  String get contextAddToPantry => 'パントリーに追加';

  @override
  String get contextViewRecipe => 'レシピ全体を見る';

  @override
  String get contextAddFavorite => 'お気に入りに追加';

  @override
  String get contextRemoveFavorite => 'お気に入りから削除';

  @override
  String get contextAddIngredientsToShopping => '材料を買い物リストに追加';

  @override
  String get contextShare => '共有';

  @override
  String get contextViewInfo => '情報を見る';

  @override
  String get variantsTitle => 'バリエーション';

  @override
  String get shoppingSearchHint => '名前・カテゴリ・単位・メモで検索';

  @override
  String get filterPending => '未購入';

  @override
  String get filterBought => '購入済み';

  @override
  String get filterToday => '今日';

  @override
  String get filterLast7Days => '過去7日間';

  @override
  String get filterOlder => 'それ以前';

  @override
  String get noShoppingFilterResults => '検索やフィルターに一致する項目がありません。';

  @override
  String get shoppingSingleItem => 'リストに 1件';

  @override
  String shoppingMultipleItems(int count) {
    return 'リストに $count件';
  }

  @override
  String get generalSettings => '一般設定';

  @override
  String get legalAndSupport => '法的情報とサポート';

  @override
  String get appliancesTitle => 'キッチン家電';

  @override
  String get appliancesDescription => 'キッチン家電を登録して、ぴったりのレシピ提案を受け取りましょう。';

  @override
  String get soundsTitle => 'サウンド';

  @override
  String get creditsTitle => 'クレジット';

  @override
  String get legalHubTitle => '法務・クレジット情報';

  @override
  String get openSourceLicensesTitle => 'オープンソースライセンス';

  @override
  String get usageGuideTitle => '使い方ガイド';

  @override
  String get contactSupportTitle => 'お問い合わせ・サポート';

  @override
  String get backupsTitle => 'バックアップ';

  @override
  String get innovatechTermsTitle => 'Innovatech 利用規約';

  @override
  String get innovatechPrivacyTitle => 'Innovatech プライバシー';

  @override
  String get deviceDataPrivacyNote => 'データは端末内に保持されます。データベースや関連写真をエクスポートできます。';

  @override
  String get searchFoodHint => '食材を検索...';

  @override
  String get withPhotoFilter => '写真あり';

  @override
  String get missingFirstSort => '不足分を優先';

  @override
  String get noResultsLabel => '結果がありません';

  @override
  String get selectOptionLabel => 'オプションを選択';

  @override
  String get searchOptionHint => '選択肢を検索...';
}
