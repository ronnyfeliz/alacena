// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Alacena';

  @override
  String get home => 'Início';

  @override
  String get pantry => 'Despensa';

  @override
  String get shopping => 'Compras';

  @override
  String get dishes => 'Pratos';

  @override
  String get settings => 'Configurações';

  @override
  String get addItem => 'Adicionar item';

  @override
  String get emptyPantry => 'Sua despensa está vazia.';

  @override
  String get randomDish => 'Prato aleatório';

  @override
  String get available => 'Tenho';

  @override
  String get missing => 'Falta';

  @override
  String get addMissing => 'Adicionar ingredientes faltantes à lista';

  @override
  String get theme => 'Tema';

  @override
  String get language => 'Idioma';

  @override
  String get system => 'Sistema';

  @override
  String get light => 'Claro';

  @override
  String get dark => 'Escuro';

  @override
  String get save => 'Salvar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Excluir';

  @override
  String get undo => 'Desfazer';

  @override
  String get shareDiagnosticLog => 'Compartilhar registro de erros';

  @override
  String get bought => 'Comprado';

  @override
  String get itemName => 'Nome';

  @override
  String get inputNameRequired => 'Digite um nome.';

  @override
  String inputNameMin(int min) {
    return 'O nome deve ter pelo menos $min caracteres.';
  }

  @override
  String inputNameMax(int max) {
    return 'O nome não pode exceder $max caracteres.';
  }

  @override
  String get inputNameNeedsLetter =>
      'Digite um nome válido com pelo menos uma letra.';

  @override
  String get inputQuantityRequired => 'Informe uma quantidade.';

  @override
  String get inputQuantityInvalid =>
      'Digite um número válido, por exemplo 2 ou 2,5.';

  @override
  String get inputQuantityPositive => 'A quantidade deve ser maior que 0.';

  @override
  String inputQuantityMax(int max) {
    return 'A quantidade não pode exceder $max.';
  }

  @override
  String inputQuantityPrecision(int n) {
    return 'Esta unidade permite no máximo $n casas decimais.';
  }

  @override
  String get inputUnitRequired => 'Escolha uma unidade.';

  @override
  String inputUnitUnsupported(String unit) {
    return 'A unidade $unit não é compatível com este produto.';
  }

  @override
  String get inputDateTooFar => 'A data não pode ultrapassar 10 anos.';

  @override
  String get inputExpiredWarning => 'Este produto já venceu.';

  @override
  String inputIntegerRange(int min, int max) {
    return 'Digite um número entre $min e $max.';
  }

  @override
  String get inputPhotoUnsupported =>
      'Formato não aceito. Use JPG, PNG ou WebP.';

  @override
  String inputPhotoTooLarge(int max) {
    return 'A imagem excede o tamanho máximo de $max MB.';
  }

  @override
  String get inputPhotoUnreadable =>
      'Não foi possível ler a imagem. Escolha outra.';

  @override
  String get inputReviewFields => 'Revise os campos destacados.';

  @override
  String get duplicateTitle => 'Já existe um produto com a mesma apresentação.';

  @override
  String get duplicateSum => 'Somar ao existente';

  @override
  String get duplicateSeparate => 'Criar separadamente';

  @override
  String get openSettings => 'Abrir configurações';

  @override
  String get inputPhotoPermission =>
      'A permissão está desativada. Abra as configurações para permitir o acesso.';

  @override
  String get category => 'Categoria';

  @override
  String get quantity => 'Quantidade';

  @override
  String get location => 'Localização';

  @override
  String get faq => 'Perguntas frequentes';

  @override
  String get terms => 'Termos e condições';

  @override
  String get privacy => 'Política de privacidade';

  @override
  String get aboutAlacena => 'Sobre Alacena';

  @override
  String get aboutInnovatech => 'Sobre a Innovatech';

  @override
  String get noRecipes => 'Não há pratos para este horário.';

  @override
  String get freeOffline => 'Grátis, sem anúncios e funciona offline.';

  @override
  String homeSummary(String count) {
    return 'Sua cozinha organizada do seu jeito. $count itens em casa.';
  }

  @override
  String get pantryDescription => 'Consulte e organize seus alimentos.';

  @override
  String get shoppingDescription =>
      'Anote o que precisa e passe para a despensa.';

  @override
  String get dishIdeasDescription =>
      'Ideias dominicanas com o que você tem em casa.';

  @override
  String get informationDescription => 'Informações, ajuda e condições.';

  @override
  String get quickRegistration => 'Cadastro rápido';

  @override
  String get unitOptional => 'Unidade';

  @override
  String get chooseGallery => 'Escolher da galeria';

  @override
  String get takePhoto => 'Tirar foto';

  @override
  String get addPhoto => 'Adicionar foto';

  @override
  String get addPhotoOptional => 'Adicionar foto (opcional)';

  @override
  String get photoSelected => 'Foto selecionada';

  @override
  String expirationDate(String date) {
    return 'Vence em $date';
  }

  @override
  String get addExpirationOptional => 'Adicionar validade (opcional)';

  @override
  String get emptyShopping => 'Sua lista de compras está vazia.';

  @override
  String get assumedBasicsTitle => 'Itens básicos presumidos';

  @override
  String get assumedBasicsDescription =>
      'Os ingredientes ativados são considerados disponíveis nas sugestões de pratos, mesmo que não estejam cadastrados na despensa.';

  @override
  String get dishTimeDescription =>
      'Com base nos ingredientes e no horário do dia';

  @override
  String get onlyOneMissing => 'Falta apenas 1 ingrediente';

  @override
  String matchPercentage(int percent) {
    return '$percent% de compatibilidade';
  }

  @override
  String get optionalIngredient => 'Opcional';

  @override
  String get expirationNotificationTitle => 'Alacena: confira seus alimentos';

  @override
  String expirationNotificationBody(String name) {
    return '$name vence hoje.';
  }

  @override
  String get expirationChannelName => 'Avisos de validade';

  @override
  String get expirationChannelDescription =>
      'Avisos locais sobre datas de validade.';

  @override
  String loadingFailed(String error) {
    String _temp0 = intl.Intl.selectLogic(error, {'other': ''});
    return '${_temp0}Não foi possível carregar estas informações. Tente novamente.';
  }

  @override
  String get categoryGroceries => 'Mantimentos';

  @override
  String get categoryMeat => 'Carnes';

  @override
  String get categoryDairy => 'Laticínios';

  @override
  String get categoryGrains => 'Grãos';

  @override
  String get categorySpices => 'Especiarias';

  @override
  String get categoryCondiments => 'Condimentos';

  @override
  String get categoryBeverages => 'Bebidas';

  @override
  String get categoryCleaning => 'Limpeza';

  @override
  String get categoryOther => 'Outros';

  @override
  String get backupCopy =>
      'Restaurar cópia\nData: [%date%] - Esquema: [%schema%] - [%photoSummary%] Isso substituirá os dados atuais do Alacena. Se a validação final falhar, tentaremos restaurar o banco de dados anterior.\nFotos incluídas: [%count%].\nEsta cópia antiga não contém fotos.\nCópias de segurança\nAs cópias são criadas e armazenadas localmente. A cópia automática é mantida no armazenamento privado do app; exporte-a para guardá-la fora do dispositivo. O Android decide quando executar as tarefas automáticas.\nCópia automática\nÚltima cópia automática\nErro: [%error%]\nNenhuma cópia automática foi concluída ainda.\nFrequência\nDiária\nSemanal\nCópias automáticas mantidas\nCriar e exportar cópia\nRestaurar uma cópia\nAs cópias incluem o banco de dados e as fotos salvas no app. As cópias automáticas são mantidas conforme o limite escolhido, além de até cinco exportações manuais. Desinstalar o app pode apagar todas as cópias locais.\nO arquivo é inválido ou excede 64 MB.\nNão foi possível abrir o seletor de arquivos: [%error%]\nNão foi possível ler o arquivo: [%error%]\nA cópia é inválida: [%error%]\nNão foi possível restaurar a cópia: [%error%]\nCópia restaurada com sucesso.\nNão foi possível criar a cópia: [%error%]\nCópia criada. Guarde-a em um lugar seguro.\nNão foi possível atualizar o agendamento automático: [%error%]\nRestaurar\nCópia de segurança do Alacena';

  @override
  String get soundCopy =>
      'Não foi possível carregar as configurações de som.\nEfeitos sonoros\nNão foi possível salvar: [%error%]\nVolume dos efeitos';

  @override
  String get infoCopy =>
      'Desenvolvido pela Innovatech\nLogotipo oficial do Alacena\nInformações legais\nUso de inteligência artificial\nCréditos\nLicenças de código aberto\nVer licenças incluídas\nConsulte as licenças do Flutter, Dart e das dependências incluídas no Alacena.\nMostrar licenças\nVersão 1.0.0 - Desenvolvido pela Innovatech\nEm caso de divergência, prevalece a versão em espanhol.\nLer a versão completa na web\nCréditos e atribuições';

  @override
  String get aboutAlacenaCopy =>
      'O que é Alacena\nAlacena é um app gratuito, sem anúncios e offline para organizar a despensa, compras e pratos dominicanos no seu dispositivo.\nObjetivo\nAjudar as famílias a controlar o que têm, reduzir o desperdício e planejar compras e refeições com facilidade.\nFuncionalidades principais\nInventário da despensa, lista de compras, histórico, receitas/pratos, notificações locais, cópias de segurança locais e configurações de idioma, aparência e sons.\nBenefícios\nSeus dados permanecem no dispositivo, funciona sem internet e ajuda você a decidir rapidamente o que comprar ou cozinhar.\nVersão\nVersão 1.0.0 - Desenvolvido pela Innovatech';

  @override
  String get aboutInnovatechCopy =>
      'Quem somos\nA Innovatech desenvolve aplicativos, plataformas e soluções digitais a partir de Baní, Peravia, República Dominicana.\nMissão\nCriar soluções digitais úteis, acessíveis e confiáveis que facilitem as tarefas do dia a dia.\nVisão\nAproximar a tecnologia de mais pessoas por meio de produtos simples e centrados em suas necessidades.\nServiços\nDesenvolvimento de software, aplicativos móveis, plataformas web e soluções digitais.\nContato\nE-mail: innovatech.1801@gmail.com | Site: https://innovatech1801.netlify.app/\nVersões e suporte\nConsulte o site oficial para versões, suporte e canais de contato. O alvará comercial vinculado é uma identificação comercial informal e não constitui licença governamental nem registro mercantil.';

  @override
  String get innovatechLinkLabels =>
      'Site oficial\nPolítica de privacidade\nTermos\nAviso legal\nAlvará comercial (identificação informal)';

  @override
  String get noteLabel => 'Nota';

  @override
  String get noteOptional => 'Opcional';

  @override
  String get noteSemanticLabel => 'Nota, opcional';

  @override
  String noteCounter(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String noteTooLong(int max) {
    return 'A nota não pode exceder $max caracteres.';
  }

  @override
  String get editItem => 'Editar item';

  @override
  String get shareShoppingList => 'Compartilhar lista de compras';

  @override
  String get quickAddWithNote => 'Adicionar com nota';

  @override
  String get addNote => 'Adicionar nota';

  @override
  String get faqCopy =>
      'Como adicionar produtos?\nEm Despensa, toque em Adicionar e preencha nome, categoria, quantidade e unidade.\nComo registrar compras?\nEm Compras, marque os itens comprados ou use o histórico para consultar compras registradas.\nComo criar categorias?\nAo criar ou editar um produto, selecione a categoria disponível que melhor o descreve.\nComo mover produtos?\nEdite o produto e atualize sua localização/quantidade, ou use Movimentos em Despensa para ver alterações.\nComo restaurar dados?\nVá em Ajustes > Cópias de segurança e use Restaurar cópia para importar um arquivo .alacena.';

  @override
  String get privacyCopy =>
      'Gestão de inventário\nO Alacena guarda seu inventário, compras e notas localmente para que você gerencie sua despensa.\nInformações armazenadas\nO app pode armazenar nomes de produtos, quantidades, categorias, fotos, notas e preferências no dispositivo.\nCópias de segurança\nVocê pode criar cópias .alacena localmente. Elas só saem do dispositivo quando você decide exportá-las.\nSincronização\nNão há sincronização automática nem transmissão de dados para servidores da Innovatech nesta versão.\nSite e suporte Innovatech\nSe você entrar em contato com a Innovatech por web/e-mail, aplica-se a política de privacidade desse canal.';

  @override
  String get termsCopy =>
      'Uso do aplicativo\nO Alacena é fornecido para uso pessoal/local para gerenciar inventário, compras e receitas. Use-o de forma legal e responsável.\nArmazenamento local\nOs dados são armazenados localmente no dispositivo. Você é responsável por proteger seu aparelho e as cópias exportadas.\nSincronização\nA versão atual não sincroniza dados na nuvem nem transmite seu inventário automaticamente.\nResponsabilidade pelos dados\nVocê deve verificar validades, alergias, condições dos alimentos e segurança antes de consumir ou preparar produtos.\nPropriedade intelectual e alterações\nA marca, o design e o software do Alacena pertencem à Innovatech ou a seus licenciadores, salvo indicação em contrário. A Innovatech pode atualizar o app e estes termos.';

  @override
  String get aiDisclosureCopy =>
      'O Alacena não executa modelos de inteligência artificial nem envia dados do inventário para serviços de IA. As sugestões de pratos são calculadas localmente comparando os ingredientes disponíveis e a hora do dia.\nDurante o desenvolvimento foram usadas ferramentas de IA como apoio à programação e redação. A Innovatech mantém a responsabilidade de revisar o software e o conteúdo publicado. As receitas são informativas; verifique ingredientes, alergias, validades e práticas seguras de preparo.';

  @override
  String externalLinkFailed(String url) {
    return 'Não foi possível abrir o link: $url';
  }

  @override
  String get notifications => 'Notificações';

  @override
  String get noPendingNotifications => 'Nenhum aviso de validade pendente.';

  @override
  String expiredDate(String date) {
    return 'Venceu em $date';
  }

  @override
  String get backupFrequency => 'Frequência de cópias automáticas';

  @override
  String get backupNever => 'Nunca';

  @override
  String get backupDaily => 'Diário';

  @override
  String get backupWeekly => 'Semanal';

  @override
  String get backupMonthly => 'Mensal';

  @override
  String get backupEveryThreeMonths => 'A cada 3 meses';

  @override
  String backupEveryNDays(int days) {
    return 'A cada $days dias';
  }

  @override
  String get backupCustomDays => 'Dias entre cópias';

  @override
  String get backupLast => 'Última cópia';

  @override
  String get backupNext => 'Próxima cópia';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get dishDescriptionTitle => 'Descrição';

  @override
  String get dishIngredientsTitle => 'Ingredientes';

  @override
  String get dishRecipeTitle => 'Receita';

  @override
  String get locrioVariantsTitle => 'Variações de Locrio';

  @override
  String get baseRecipeTitle => 'Receita base';

  @override
  String get relatedRecipesTitle => 'Receitas relacionadas';

  @override
  String get variantLabel => 'Variante';

  @override
  String get backupCustomRange => 'Insira um número de 1 a 365.';

  @override
  String get backupRetentionWarning =>
      'Ao atingir o limite, a cópia automática mais antiga será excluída automaticamente.';

  @override
  String backupRetentionDeleteConfirm(int count) {
    return 'Há $count cópias automáticas válidas acima do novo limite. Excluir as $count mais antigas? Exportações manuais e cópias de segurança anteriores à restauração não serão afetadas.';
  }

  @override
  String backupRetentionEvent(String date, int count) {
    return 'A cópia de $date foi excluída devido ao limite de $count.';
  }

  @override
  String get shareRecipe => 'Compartilhar receita';

  @override
  String get purchaseHistory => 'Histórico de compras';

  @override
  String get purchaseHistoryEmpty => 'Ainda não há compras no histórico.';

  @override
  String get purchaseReversalPrompt =>
      'Desfazer esta compra e devolver o item à sua lista?';

  @override
  String get purchaseReversalConflict =>
      'Não é possível desfazer: o estoque mudou desde a compra. Nenhum dado foi alterado.';

  @override
  String get purchaseReversalSuccess =>
      'Compra desfeita; o item voltou para sua lista.';

  @override
  String get deletePurchasePrompt => 'Deseja excluir este registro de compra?';

  @override
  String get newRecipe => 'Nova receita';

  @override
  String get recipeNameSemantic => 'Nome da receita, obrigatório';

  @override
  String get recipeDescriptionLimit => 'Máximo de 500 caracteres';

  @override
  String get recipeMealTypes => 'Momento do dia';

  @override
  String get recipeServings => 'Porções';

  @override
  String get recipePrepTime => 'Preparo (min)';

  @override
  String get recipeCookTime => 'Cozimento (min)';

  @override
  String get recipeDifficulty => 'Dificuldade';

  @override
  String get recipeEasy => 'Fácil';

  @override
  String get recipeMedium => 'Média';

  @override
  String get recipeHard => 'Difícil';

  @override
  String get favoriteRecipe => 'Favorita';

  @override
  String get recipeFindIngredient => 'Buscar ingrediente';

  @override
  String get recipeIngredientQuantity => 'Quantidade';

  @override
  String get recipeAtTaste => 'A gosto';

  @override
  String get recipeStepLimit => 'Cada passo deve ter entre 1 e 500 caracteres.';

  @override
  String get recipeNoteLimit => 'Máximo de 1000 caracteres';

  @override
  String get recipeBreakfast => 'Café da manhã';

  @override
  String get recipeLunch => 'Almoço';

  @override
  String get recipeDinner => 'Jantar';

  @override
  String get recipeAnytime => 'Qualquer momento';

  @override
  String get recipeDraftQuestion =>
      'Um rascunho salvo foi encontrado. Continuar editando?';

  @override
  String get recipeContinueDraft => 'Continuar editando';

  @override
  String get recipeDiscardDraft => 'Descartar rascunho';

  @override
  String get recipeDiscardChanges => 'Descartar alterações?';

  @override
  String recipeSimilarPrompt(String name) {
    return 'Você quis dizer «$name»?';
  }

  @override
  String get recipeNameDuplicatePrompt =>
      'Você já tem uma receita com esse nome. Salvar mesmo assim?';

  @override
  String get recipeSaveFailed =>
      'Não foi possível salvar a receita. Tente novamente.';

  @override
  String get recipeLoadFailed => 'Não foi possível carregar a receita.';

  @override
  String get recipeIngredientLimit => 'Máximo de 60 ingredientes.';

  @override
  String get moveUp => 'Mover para cima';

  @override
  String get moveDown => 'Mover para baixo';

  @override
  String get recipeAliases => 'Apelidos, separados por vírgulas';

  @override
  String get recipeSaved => 'Receita salva.';

  @override
  String get recipeDraftTitle => 'Rascunho de receita';

  @override
  String get recipeCreateIngredient => 'Criar ingrediente';

  @override
  String get recipeDefaultUnit => 'Unidade padrão';

  @override
  String get recipeNameDuplicate => 'Este nome de receita já existe';

  @override
  String get recipeAddIngredient => 'Adicionar ingrediente';

  @override
  String get recipeAddStep => 'Adicionar passo';

  @override
  String get recipeUnsavedQuestion =>
      'Suas alterações serão salvas como rascunho local.';

  @override
  String get recipeEdit => 'Editar receita';

  @override
  String get favoritesOnly => 'Somente favoritos';

  @override
  String get noFavoriteDishes => 'Você ainda não tem pratos favoritos.';

  @override
  String get allFilter => 'Todos';

  @override
  String get breakfastFilter => 'Café da manhã';

  @override
  String get lunchFilter => 'Almoço';

  @override
  String get snackFilter => 'Lanche';

  @override
  String get dinnerFilter => 'Jantar';

  @override
  String get drinksFilter => 'Bebidas';

  @override
  String get dessertsFilter => 'Sobremesas';

  @override
  String get snacksFilter => 'Petiscos';

  @override
  String get close => 'Fechar';

  @override
  String get edit => 'Editar';

  @override
  String get expirationLabel => 'Validade';

  @override
  String get pantrySingleProduct => '1 produto cadastrado';

  @override
  String pantryMultipleProducts(int count) {
    return '$count produtos cadastrados';
  }

  @override
  String pantryFilteredCount(int shown, int total) {
    return 'Mostrando $shown de $total';
  }

  @override
  String get pantrySearchHint => 'Buscar por nome, categoria, local ou nota';

  @override
  String get clearSearch => 'Limpar busca';

  @override
  String get filtersLabel => 'Filtros';

  @override
  String get clearFilters => 'Limpar filtros';

  @override
  String get filterExpired => 'Vencidos';

  @override
  String get filterExpiringSoon => 'Prestes a vencer';

  @override
  String get filterNoExpiration => 'Sem validade';

  @override
  String get quantityAvailable => 'Disponível (> 1)';

  @override
  String get quantityLow => 'Estoque baixo (≤ 1)';

  @override
  String get quantityOut => 'Esgotado';

  @override
  String get noFilterResults =>
      'Nenhum produto corresponde à busca ou filtros atuais.';

  @override
  String get viewPhoto => 'Ver foto';

  @override
  String get zoomReset => 'Redefinir zoom';

  @override
  String get imageLoadFailed => 'Não foi possível carregar a imagem.';

  @override
  String get recommendedDrinkTitle => 'Bebida recomendada';

  @override
  String get recommendedDishTitle => 'Prato recomendado';

  @override
  String get pairingReasonCitrusSavory =>
      'Sua acidez cítrica e frescor equilibram sabores intensos e frituras.';

  @override
  String get pairingReasonCitrusSeafood =>
      'As notas cítricas realçam o frescor de peixes e frutos do mar.';

  @override
  String get pairingReasonWarmBreakfast =>
      'Suas notas quentes e tostadas combinam muito bem com cafés da manhã e lanches.';

  @override
  String get pairingReasonWarmDessert =>
      'Seu corpo quente e cremoso harmoniza com sobremesas tradicionais.';

  @override
  String get pairingReasonHerbalLight =>
      'Suas notas herbais e digestivas complementam pratos leves e sopas.';

  @override
  String get pairingReasonSmoothieSavory =>
      'Sua textura cremosa e doçura frutada contrastam bem com salgados e cafés da manhã.';

  @override
  String get pairingReasonEarthyBalanced =>
      'Traz frescor natural e contraste suave para refeições equilibradas.';

  @override
  String get pairingReasonFestiveRoast =>
      'Suas notas especiadas elevam sobremesas tradicionais e carnes assadas.';

  @override
  String get pairingReasonGeneral =>
      'Combinação refrescante e equilibrada para acompanhar este prato.';

  @override
  String recipeMinutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get idealDish => 'Prato ideal';

  @override
  String get idealDishSubtitle => 'Melhor combinação com sua despensa';

  @override
  String get randomDishTitle => 'Prato aleatório';

  @override
  String get randomDishSubtitle => 'Surpreenda-se com uma opção aleatória';

  @override
  String get toastMarkedBought => 'Item marcado como comprado';

  @override
  String get toastShoppingDeleted => 'Item excluído';

  @override
  String get toastPantryAdded => 'Item adicionado à despensa';

  @override
  String get toastPantryDeleted => 'Item removido da despensa';

  @override
  String get toastChangesSaved => 'Alterações salvas';

  @override
  String get toastShoppingAdded => 'Item adicionado à lista de compras';

  @override
  String get toastIngredientsAdded =>
      'Ingredientes adicionados à lista de compras';

  @override
  String get toastMarkedOutOfStock => 'Item marcado como esgotado';

  @override
  String get toastRecipeDeleted => 'Receita excluída';

  @override
  String get toastActionFailed => 'Não foi possível concluir a ação';

  @override
  String get contextViewDetails => 'Ver detalhes';

  @override
  String get contextEditInfo => 'Editar informações';

  @override
  String get contextEditQuantity => 'Editar quantidade';

  @override
  String get contextUpdateInfo => 'Atualizar informações';

  @override
  String get contextMarkOutOfStock => 'Marcar como esgotado';

  @override
  String get contextMarkBought => 'Marcar como comprado';

  @override
  String get contextAddToShopping => 'Adicionar à lista de compras';

  @override
  String get contextAddToPantry => 'Adicionar à despensa';

  @override
  String get contextViewRecipe => 'Ver receita completa';

  @override
  String get contextAddFavorite => 'Adicionar aos favoritos';

  @override
  String get contextRemoveFavorite => 'Remover dos favoritos';

  @override
  String get contextAddIngredientsToShopping =>
      'Adicionar ingredientes à lista';

  @override
  String get contextShare => 'Compartilhar';

  @override
  String get contextViewInfo => 'Ver informações';

  @override
  String get variantsTitle => 'Variações';

  @override
  String get shoppingSearchHint =>
      'Buscar por nome, categoria, unidade ou nota';

  @override
  String get filterPending => 'Pendentes';

  @override
  String get filterBought => 'Comprados';

  @override
  String get filterToday => 'Hoje';

  @override
  String get filterLast7Days => 'Últimos 7 dias';

  @override
  String get filterOlder => 'Mais antigos';

  @override
  String get noShoppingFilterResults =>
      'Nenhum item corresponde à busca ou filtros ativos.';

  @override
  String get shoppingSingleItem => '1 item na lista';

  @override
  String shoppingMultipleItems(int count) {
    return '$count itens na lista';
  }

  @override
  String get generalSettings => 'Configurações gerais';

  @override
  String get legalAndSupport => 'Informações legais e suporte';

  @override
  String get appliancesTitle => 'Eletrodomésticos';

  @override
  String get appliancesDescription =>
      'Gerencie seus equipamentos e receba recomendações personalizadas.';

  @override
  String get soundsTitle => 'Sons';

  @override
  String get creditsTitle => 'Créditos';

  @override
  String get legalHubTitle => 'Central legal e créditos';

  @override
  String get openSourceLicensesTitle => 'Licenças de código aberto';

  @override
  String get usageGuideTitle => 'Guia de uso';

  @override
  String get contactSupportTitle => 'Contato e suporte';

  @override
  String get backupsTitle => 'Cópias de segurança';

  @override
  String get innovatechTermsTitle => 'Termos da Innovatech';

  @override
  String get innovatechPrivacyTitle => 'Privacidade da Innovatech';

  @override
  String get deviceDataPrivacyNote =>
      'Seus dados permanecem no dispositivo. Você pode exportar o banco de dados e as fotos associadas.';

  @override
  String get searchFoodHint => 'Buscar alimento...';

  @override
  String get withPhotoFilter => 'Com foto';

  @override
  String get missingFirstSort => 'Faltantes primeiro';

  @override
  String get noResultsLabel => 'Sem resultados';

  @override
  String get selectOptionLabel => 'Selecionar opção';

  @override
  String get searchOptionHint => 'Buscar opção...';
}
