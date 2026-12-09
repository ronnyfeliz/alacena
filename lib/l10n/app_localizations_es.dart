// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Alacena';

  @override
  String get home => 'Inicio';

  @override
  String get pantry => 'Despensa';

  @override
  String get shopping => 'Compras';

  @override
  String get dishes => 'Platillos';

  @override
  String get settings => 'Ajustes';

  @override
  String get addItem => 'Agregar artículo';

  @override
  String get emptyPantry => 'Tu despensa está vacía.';

  @override
  String get randomDish => 'Sugerencia aleatoria';

  @override
  String get available => 'Tengo';

  @override
  String get missing => 'Me falta';

  @override
  String get addMissing => 'Agregar faltantes a mi lista';

  @override
  String get theme => 'Tema';

  @override
  String get language => 'Idioma';

  @override
  String get system => 'Sistema';

  @override
  String get light => 'Claro';

  @override
  String get dark => 'Oscuro';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get undo => 'Deshacer';

  @override
  String get shareDiagnosticLog => 'Compartir registro de errores';

  @override
  String get bought => 'Comprado';

  @override
  String get itemName => 'Nombre';

  @override
  String get inputNameRequired => 'Escribe un nombre.';

  @override
  String inputNameMin(int min) {
    return 'El nombre debe tener al menos $min caracteres.';
  }

  @override
  String inputNameMax(int max) {
    return 'El nombre no puede superar $max caracteres.';
  }

  @override
  String get inputNameNeedsLetter =>
      'Escribe un nombre válido con al menos una letra.';

  @override
  String get inputQuantityRequired => 'Ingresa una cantidad.';

  @override
  String get inputQuantityInvalid =>
      'Ingresa un número válido, por ejemplo 2 o 2,5.';

  @override
  String get inputQuantityPositive => 'La cantidad debe ser mayor que 0.';

  @override
  String inputQuantityMax(int max) {
    return 'La cantidad no puede superar $max.';
  }

  @override
  String inputQuantityPrecision(int n) {
    return 'Esta unidad no admite más de $n decimales.';
  }

  @override
  String get inputUnitRequired => 'Elige una unidad.';

  @override
  String inputUnitUnsupported(String unit) {
    return 'La unidad $unit no es compatible con este producto.';
  }

  @override
  String get inputDateTooFar => 'La fecha no puede superar los 10 años.';

  @override
  String get inputExpiredWarning => 'Este producto ya está vencido.';

  @override
  String inputIntegerRange(int min, int max) {
    return 'Ingresa un número entre $min y $max.';
  }

  @override
  String get inputPhotoUnsupported =>
      'Formato no admitido. Usa JPG, PNG o WebP.';

  @override
  String inputPhotoTooLarge(int max) {
    return 'La imagen supera el tamaño máximo de $max MB.';
  }

  @override
  String get inputPhotoUnreadable => 'No se pudo leer la imagen. Elige otra.';

  @override
  String get inputReviewFields => 'Revisa los campos marcados.';

  @override
  String get duplicateTitle =>
      'Ya existe un producto con la misma presentación.';

  @override
  String get duplicateSum => 'Sumar a existente';

  @override
  String get duplicateSeparate => 'Crear aparte';

  @override
  String get openSettings => 'Abrir ajustes';

  @override
  String get inputPhotoPermission =>
      'El permiso está desactivado. Abre Ajustes para permitir el acceso.';

  @override
  String get category => 'Categoría';

  @override
  String get quantity => 'Cantidad';

  @override
  String get location => 'Ubicación';

  @override
  String get faq => 'Preguntas frecuentes';

  @override
  String get terms => 'Términos y condiciones';

  @override
  String get privacy => 'Política de privacidad';

  @override
  String get aboutAlacena => 'Acerca de Alacena';

  @override
  String get aboutInnovatech => 'Acerca de Innovatech';

  @override
  String get noRecipes => 'No hay recomendaciones para este momento.';

  @override
  String get freeOffline => 'Gratis, sin anuncios y funciona sin conexión.';

  @override
  String homeSummary(String count) {
    return 'Tu cocina organizada, a tu manera. $count artículos en casa.';
  }

  @override
  String get pantryDescription => 'Consulta y organiza tus alimentos.';

  @override
  String get shoppingDescription =>
      'Anota lo que necesitas y pásalo a la despensa.';

  @override
  String get dishIdeasDescription =>
      'Ideas dominicanas con lo que tienes en casa.';

  @override
  String get informationDescription => 'Información, ayuda y condiciones.';

  @override
  String get quickRegistration => 'Registro rápido';

  @override
  String get unitOptional => 'Unidad';

  @override
  String get chooseGallery => 'Elegir de galería';

  @override
  String get takePhoto => 'Tomar foto';

  @override
  String get addPhoto => 'Agregar foto';

  @override
  String get addPhotoOptional => 'Agregar foto (opcional)';

  @override
  String get photoSelected => 'Foto seleccionada';

  @override
  String expirationDate(String date) {
    return 'Vence $date';
  }

  @override
  String get addExpirationOptional => 'Añadir vencimiento (opcional)';

  @override
  String get emptyShopping => 'Tu lista de compras está vacía.';

  @override
  String get assumedBasicsTitle => 'Básicos asumidos';

  @override
  String get assumedBasicsDescription =>
      'Los ingredientes activados se consideran disponibles al sugerir platillos, aunque no estén registrados en la despensa.';

  @override
  String get dishTimeDescription =>
      'Según tus ingredientes y el momento del día';

  @override
  String get onlyOneMissing => 'Me falta solo 1 ingrediente';

  @override
  String matchPercentage(int percent) {
    return '$percent% de coincidencia';
  }

  @override
  String get optionalIngredient => 'Opcional';

  @override
  String get expirationNotificationTitle => 'Alacena: revisa tus alimentos';

  @override
  String expirationNotificationBody(String name) {
    return '$name vence hoy.';
  }

  @override
  String get expirationChannelName => 'Vencimientos';

  @override
  String get expirationChannelDescription =>
      'Avisos locales sobre fechas de vencimiento.';

  @override
  String loadingFailed(String error) {
    String _temp0 = intl.Intl.selectLogic(error, {'other': ''});
    return '${_temp0}No fue posible cargar esta información. Inténtalo de nuevo.';
  }

  @override
  String get categoryGroceries => 'Víveres';

  @override
  String get categoryMeat => 'Carnes';

  @override
  String get categoryDairy => 'Lácteos';

  @override
  String get categoryGrains => 'Granos';

  @override
  String get categorySpices => 'Especias';

  @override
  String get categoryCondiments => 'Condimentos';

  @override
  String get categoryBeverages => 'Bebidas';

  @override
  String get categoryCleaning => 'Limpieza';

  @override
  String get categoryOther => 'Otros';

  @override
  String get backupCopy =>
      'Restaurar copia\nFecha: [%date%] - Esquema: [%schema%] - [%photoSummary%] Esto reemplazará los datos actuales de Alacena. Si la validación final falla, se intentará recuperar la base de datos anterior.\nFotografías incluidas: [%count%].\nEsta copia antigua no contiene fotografías.\nCopias de respaldo\nLas copias se crean y guardan localmente. La copia automática se conserva en el almacenamiento privado de la app; expórtala para guardarla fuera del dispositivo. Android decide cuándo ejecutar las tareas automáticas.\nCopia automática\nÚltima copia automática\nError: [%error%]\nTodavía no se ha completado una copia automática.\nFrecuencia\nDiaria\nSemanal\nCopias automáticas conservadas\nCrear y exportar copia\nRestaurar una copia\nLas copias incluyen la base de datos y las fotografías guardadas en la app. Se conservan las copias automáticas según el límite elegido y hasta cinco exportaciones manuales. Desinstalarla puede borrar todas las copias locales.\nEl archivo no es válido o supera 64 MB.\nNo se pudo abrir el selector de archivos: [%error%]\nNo se pudo leer el archivo: [%error%]\nLa copia no es válida: [%error%]\nNo se pudo restaurar la copia: [%error%]\nCopia restaurada correctamente.\nNo se pudo crear la copia: [%error%]\nCopia creada. Guárdala en un lugar seguro.\nNo se pudo actualizar la programación automática: [%error%]\nRestaurar\nCopia de respaldo de Alacena';

  @override
  String get soundCopy =>
      'No se pudieron cargar los ajustes de sonido.\nEfectos de sonido\nNo se pudo guardar: [%error%]\nVolumen de efectos';

  @override
  String get infoCopy =>
      'Desarrollada por Innovatech\nLogo oficial de Alacena\nInformación legal\nUso de inteligencia artificial\nCréditos\nLicencias de código abierto\nVer licencias incluidas\nConsulta las licencias de Flutter, Dart y las dependencias incluidas en Alacena.\nMostrar licencias\nVersión 1.0.0 - Desarrollada por Innovatech\nEn caso de discrepancia prevalece la versión en español.\nLeer la versión completa en la web\nCréditos y atribuciones';

  @override
  String get aboutAlacenaCopy =>
      'Qué es Alacena\nAlacena es una app gratuita, sin anuncios y offline para organizar la despensa, compras y platillos dominicanos desde tu dispositivo.\nObjetivo\nAyudar a las familias a controlar lo que tienen, reducir desperdicios y planificar compras y comidas con facilidad.\nFuncionalidades principales\nInventario de despensa, lista de compras, historial, recetas/platillos, notificaciones locales, respaldos locales y configuración de idioma, apariencia y sonidos.\nBeneficios\nTus datos permanecen en el dispositivo, funciona sin internet y te ayuda a tomar decisiones rápidas sobre qué comprar o cocinar.\nVersión\nVersión 1.0.0 - Desarrollada por Innovatech';

  @override
  String get aboutInnovatechCopy =>
      'Quiénes somos\nInnovatech desarrolla aplicaciones, plataformas y soluciones digitales desde Baní, Peravia, República Dominicana.\nMisión\nCrear soluciones digitales útiles, accesibles y confiables que faciliten las tareas cotidianas.\nVisión\nAcercar la tecnología a más personas mediante productos sencillos y centrados en sus necesidades.\nServicios\nDesarrollo de software, aplicaciones móviles, plataformas web y soluciones digitales.\nContacto\nCorreo: innovatech.1801@gmail.com | Sitio: https://innovatech1801.netlify.app/\nVersiones y soporte\nConsulta el sitio oficial para versiones, soporte y canales de contacto. El business license enlazado es una identificación comercial informal y no constituye una licencia gubernamental ni un registro mercantil.';

  @override
  String get innovatechLinkLabels =>
      'Sitio oficial\nPolítica de privacidad\nTérminos\nAviso legal\nBusiness license (identificación informal)';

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
    return 'La nota no puede superar $max caracteres.';
  }

  @override
  String get editItem => 'Editar artículo';

  @override
  String get shareShoppingList => 'Compartir lista de compras';

  @override
  String get quickAddWithNote => 'Agregar con nota';

  @override
  String get addNote => 'Agregar nota';

  @override
  String get faqCopy =>
      '¿Cómo agregar productos?\nDesde Despensa, toca Agregar y completa nombre, categoría, cantidad y unidad.\n¿Cómo registrar compras?\nDesde Compras, marca los artículos comprados o usa el historial para revisar compras registradas.\n¿Cómo crear categorías?\nAl crear o editar un producto, selecciona la categoría disponible que mejor describa el artículo.\n¿Cómo mover productos?\nEdita el producto y actualiza su ubicación/cantidad, o usa Movimientos en Despensa para revisar cambios.\n¿Cómo restaurar datos?\nVe a Ajustes > Copias de respaldo y usa Restaurar copia para importar un archivo .alacena.';

  @override
  String get privacyCopy =>
      'Gestión de inventario\nAlacena guarda tu inventario, compras y notas localmente para que puedas administrar tu despensa.\nInformación almacenada\nLa app puede almacenar nombres de productos, cantidades, categorías, fotos, notas y preferencias de configuración en el dispositivo.\nCopias de seguridad\nPuedes crear copias .alacena localmente. Solo se comparten fuera del dispositivo cuando tú eliges exportarlas.\nSincronización\nNo hay sincronización automática ni transmisión de datos a servidores de Innovatech en esta versión.\nSitio web y soporte Innovatech\nSi contactas a Innovatech por web/correo, se aplicará la política de privacidad del canal de contacto correspondiente.';

  @override
  String get termsCopy =>
      'Uso de la aplicación\nAlacena se proporciona para uso personal/local para gestionar inventario, compras y recetas. Debes usarla de forma legal y responsable.\nAlmacenamiento local\nLos datos se guardan localmente en tu dispositivo. Eres responsable de proteger el dispositivo y tus copias exportadas.\nSincronización\nLa versión actual no sincroniza datos en la nube ni transmite tu inventario automáticamente.\nResponsabilidad de datos\nDebes verificar vencimientos, alergias, estado de alimentos y seguridad antes de consumir o preparar productos.\nPropiedad intelectual y cambios\nLa marca, diseño y software de Alacena pertenecen a Innovatech o sus licenciantes, salvo indicación contraria. Innovatech puede actualizar la app y estos términos; los cambios relevantes se comunicarán en la app o documentación oficial.';

  @override
  String get aiDisclosureCopy =>
      'Alacena no ejecuta modelos de inteligencia artificial ni envía datos del inventario a servicios de IA. Las sugerencias de platillos se calculan localmente comparando los ingredientes disponibles y la hora del día.\nDurante el desarrollo se utilizaron herramientas de IA como apoyo de programación y redacción. Innovatech mantiene la responsabilidad de revisar el software y el contenido publicado. Las recetas son informativas; verifica ingredientes, alergias, vencimientos y prácticas seguras de preparación.';

  @override
  String externalLinkFailed(String url) {
    return 'No se pudo abrir el enlace: $url';
  }

  @override
  String get notifications => 'Notificaciones';

  @override
  String get noPendingNotifications =>
      'No tienes avisos de vencimiento pendientes.';

  @override
  String expiredDate(String date) {
    return 'Venció $date';
  }

  @override
  String get backupFrequency => 'Frecuencia de copias automáticas';

  @override
  String get backupNever => 'Nunca';

  @override
  String get backupDaily => 'Diario';

  @override
  String get backupWeekly => 'Semanal';

  @override
  String get backupMonthly => 'Mensual';

  @override
  String get backupEveryThreeMonths => 'Cada 3 meses';

  @override
  String backupEveryNDays(int days) {
    return 'Cada $days días';
  }

  @override
  String get backupCustomDays => 'Días entre copias';

  @override
  String get backupLast => 'Última copia';

  @override
  String get backupNext => 'Próxima copia';

  @override
  String get retry => 'Reintentar';

  @override
  String get dishDescriptionTitle => 'Descripción';

  @override
  String get dishIngredientsTitle => 'Ingredientes';

  @override
  String get dishRecipeTitle => 'Receta';

  @override
  String get locrioVariantsTitle => 'Variantes del Locrio';

  @override
  String get baseRecipeTitle => 'Receta base';

  @override
  String get relatedRecipesTitle => 'Recetas relacionadas';

  @override
  String get variantLabel => 'Variante';

  @override
  String get backupCustomRange => 'Ingresa un número del 1 al 365.';

  @override
  String get backupRetentionWarning =>
      'Al llegar al límite se eliminará automáticamente la copia automática más antigua.';

  @override
  String backupRetentionDeleteConfirm(int count) {
    return 'Hay $count copias automáticas válidas por encima del nuevo límite. ¿Eliminar las $count más antiguas? Las exportaciones manuales y las copias de seguridad previas a una restauración no se verán afectadas.';
  }

  @override
  String backupRetentionEvent(String date, int count) {
    return 'Se eliminó la copia del $date por el límite de $count.';
  }

  @override
  String get shareRecipe => 'Compartir receta';

  @override
  String get purchaseHistory => 'Historial de compras';

  @override
  String get purchaseHistoryEmpty => 'Aún no hay compras en el historial.';

  @override
  String get purchaseReversalPrompt =>
      '¿Quieres deshacer esta compra y devolver el artículo a tu lista?';

  @override
  String get purchaseReversalConflict =>
      'No se puede deshacer: la despensa cambió después de esta compra. No se modificaron datos.';

  @override
  String get purchaseReversalSuccess =>
      'Compra deshecha; el artículo volvió a tu lista.';

  @override
  String get deletePurchasePrompt =>
      '¿Quieres eliminar este registro de compra?';

  @override
  String get newRecipe => 'Nueva receta';

  @override
  String get recipeNameSemantic => 'Nombre de receta, obligatorio';

  @override
  String get recipeDescriptionLimit => 'Máximo 500 caracteres';

  @override
  String get recipeMealTypes => 'Momento del día';

  @override
  String get recipeServings => 'Porciones';

  @override
  String get recipePrepTime => 'Preparación (min)';

  @override
  String get recipeCookTime => 'Cocción (min)';

  @override
  String get recipeDifficulty => 'Dificultad';

  @override
  String get recipeEasy => 'Fácil';

  @override
  String get recipeMedium => 'Media';

  @override
  String get recipeHard => 'Difícil';

  @override
  String get favoriteRecipe => 'Favorita';

  @override
  String get recipeFindIngredient => 'Buscar ingrediente';

  @override
  String get recipeIngredientQuantity => 'Cantidad';

  @override
  String get recipeAtTaste => 'Al gusto';

  @override
  String get recipeStepLimit =>
      'Cada paso debe tener entre 1 y 500 caracteres.';

  @override
  String get recipeNoteLimit => 'Máximo 1000 caracteres';

  @override
  String get recipeBreakfast => 'Desayuno';

  @override
  String get recipeLunch => 'Almuerzo';

  @override
  String get recipeDinner => 'Cena';

  @override
  String get recipeAnytime => 'Cualquier hora';

  @override
  String get recipeDraftQuestion =>
      'Hay un borrador guardado. ¿Quieres continuar editándolo?';

  @override
  String get recipeContinueDraft => 'Continuar editando';

  @override
  String get recipeDiscardDraft => 'Descartar borrador';

  @override
  String get recipeDiscardChanges => '¿Descartar los cambios?';

  @override
  String recipeSimilarPrompt(String name) {
    return '¿Quisiste decir «$name»?';
  }

  @override
  String get recipeNameDuplicatePrompt =>
      'Ya tienes una receta con este nombre. ¿Guardar de todos modos?';

  @override
  String get recipeSaveFailed =>
      'No se pudo guardar la receta. Inténtalo de nuevo.';

  @override
  String get recipeLoadFailed => 'No se pudo cargar la receta.';

  @override
  String get recipeIngredientLimit => 'Máximo 60 ingredientes.';

  @override
  String get moveUp => 'Mover arriba';

  @override
  String get moveDown => 'Mover abajo';

  @override
  String get recipeAliases => 'Alias, separados por comas';

  @override
  String get recipeSaved => 'Receta guardada.';

  @override
  String get recipeDraftTitle => 'Borrador de receta';

  @override
  String get recipeCreateIngredient => 'Crear ingrediente';

  @override
  String get recipeDefaultUnit => 'Unidad predeterminada';

  @override
  String get recipeNameDuplicate => 'El nombre de la receta ya existe';

  @override
  String get recipeAddIngredient => 'Agregar ingrediente';

  @override
  String get recipeAddStep => 'Agregar paso';

  @override
  String get recipeUnsavedQuestion =>
      'Los cambios se guardarán como borrador local.';

  @override
  String get recipeEdit => 'Editar receta';

  @override
  String get favoritesOnly => 'Solo favoritos';

  @override
  String get noFavoriteDishes => 'No tienes platillos favoritos todavía.';

  @override
  String get allFilter => 'Todos';

  @override
  String get breakfastFilter => 'Desayuno';

  @override
  String get lunchFilter => 'Almuerzo/Comida';

  @override
  String get snackFilter => 'Merienda';

  @override
  String get dinnerFilter => 'Cena';

  @override
  String get drinksFilter => 'Bebidas';

  @override
  String get dessertsFilter => 'Postres';

  @override
  String get snacksFilter => 'Bocadillos';

  @override
  String get close => 'Cerrar';

  @override
  String get edit => 'Editar';

  @override
  String get expirationLabel => 'Vencimiento';

  @override
  String get pantrySingleProduct => '1 producto registrado';

  @override
  String pantryMultipleProducts(int count) {
    return '$count productos registrados';
  }

  @override
  String pantryFilteredCount(int shown, int total) {
    return 'Mostrando $shown de $total';
  }

  @override
  String get pantrySearchHint =>
      'Buscar por nombre, categoría, ubicación o nota';

  @override
  String get clearSearch => 'Limpiar búsqueda';

  @override
  String get filtersLabel => 'Filtros';

  @override
  String get clearFilters => 'Limpiar filtros';

  @override
  String get filterExpired => 'Vencidos';

  @override
  String get filterExpiringSoon => 'Próximos a vencer';

  @override
  String get filterNoExpiration => 'Sin vencimiento';

  @override
  String get quantityAvailable => 'Disponible (> 1)';

  @override
  String get quantityLow => 'Existencia baja (≤ 1)';

  @override
  String get quantityOut => 'Agotado';

  @override
  String get noFilterResults =>
      'No se encontraron productos con los criterios actuales.';

  @override
  String get viewPhoto => 'Ver fotografía';

  @override
  String get zoomReset => 'Restablecer zoom';

  @override
  String get imageLoadFailed => 'No se pudo cargar la imagen.';

  @override
  String get recommendedDrinkTitle => 'Bebida recomendada';

  @override
  String get recommendedDishTitle => 'Platillo recomendado';

  @override
  String get pairingReasonCitrusSavory =>
      'Su acidez cítrica y frescura equilibran sabores intensos y frituras.';

  @override
  String get pairingReasonCitrusSeafood =>
      'Las notas cítricas realzan la frescura de pescados y mariscos.';

  @override
  String get pairingReasonWarmBreakfast =>
      'Sus notas cálidas y tostadas acompañan muy bien desayunos y bocadillos.';

  @override
  String get pairingReasonWarmDessert =>
      'Su cuerpo cálido y cremoso armoniza con postres tradicionales.';

  @override
  String get pairingReasonHerbalLight =>
      'Sus notas herbales y digestivas complementan platos ligeros y caldos.';

  @override
  String get pairingReasonSmoothieSavory =>
      'Su textura cremosa y dulzor frutal contrastan con preparaciones saladas.';

  @override
  String get pairingReasonEarthyBalanced =>
      'Aporta frescura natural y un contraste suave para platos balanceados.';

  @override
  String get pairingReasonFestiveRoast =>
      'Sus notas especiadas realzan postres tradicionales y carnes horneadas.';

  @override
  String get pairingReasonGeneral =>
      'Combinación refrescante y equilibrada para acompañar esta preparación.';

  @override
  String recipeMinutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get idealDish => 'Platillo ideal';

  @override
  String get idealDishSubtitle => 'Mejor coincidencia con tu despensa';

  @override
  String get randomDishTitle => 'Platillo aleatorio';

  @override
  String get randomDishSubtitle => 'Sorpréndete con una opción al azar';

  @override
  String get toastMarkedBought => 'Artículo marcado como comprado';

  @override
  String get toastShoppingDeleted => 'Artículo eliminado';

  @override
  String get toastPantryAdded => 'Artículo agregado a la despensa';

  @override
  String get toastPantryDeleted => 'Artículo eliminado de la despensa';

  @override
  String get toastChangesSaved => 'Cambios guardados';

  @override
  String get toastShoppingAdded => 'Artículo agregado a la lista de compras';

  @override
  String get toastIngredientsAdded =>
      'Ingredientes agregados a la lista de compras';

  @override
  String get toastMarkedOutOfStock => 'Artículo marcado como agotado';

  @override
  String get toastRecipeDeleted => 'Receta eliminada';

  @override
  String get toastActionFailed => 'No se pudo completar la acción';

  @override
  String get contextViewDetails => 'Ver detalles';

  @override
  String get contextEditInfo => 'Editar información';

  @override
  String get contextEditQuantity => 'Editar cantidad';

  @override
  String get contextUpdateInfo => 'Actualizar información';

  @override
  String get contextMarkOutOfStock => 'Marcar como agotado';

  @override
  String get contextMarkBought => 'Marcar como comprado';

  @override
  String get contextAddToShopping => 'Agregar a la lista de compras';

  @override
  String get contextAddToPantry => 'Agregar a la despensa';

  @override
  String get contextViewRecipe => 'Ver receta completa';

  @override
  String get contextAddFavorite => 'Agregar a favoritos';

  @override
  String get contextRemoveFavorite => 'Quitar de favoritos';

  @override
  String get contextAddIngredientsToShopping =>
      'Agregar ingredientes a la lista';

  @override
  String get contextShare => 'Compartir';

  @override
  String get contextViewInfo => 'Ver información';

  @override
  String get variantsTitle => 'Variantes';

  @override
  String get shoppingSearchHint =>
      'Buscar por nombre, categoría, unidad o nota';

  @override
  String get filterPending => 'Pendientes';

  @override
  String get filterBought => 'Comprados';

  @override
  String get filterToday => 'Hoy';

  @override
  String get filterLast7Days => 'Últimos 7 días';

  @override
  String get filterOlder => 'Anteriores';

  @override
  String get noShoppingFilterResults =>
      'Ningún artículo coincide con la búsqueda o filtros activos.';

  @override
  String get shoppingSingleItem => '1 artículo en la lista';

  @override
  String shoppingMultipleItems(int count) {
    return '$count artículos en la lista';
  }

  @override
  String get generalSettings => 'Configuración general';

  @override
  String get legalAndSupport => 'Información legal y soporte';

  @override
  String get appliancesTitle => 'Electrodomésticos';

  @override
  String get appliancesDescription =>
      'Administra tus equipos y recibe recomendaciones a medida.';

  @override
  String get soundsTitle => 'Sonidos';

  @override
  String get creditsTitle => 'Créditos';

  @override
  String get legalHubTitle => 'Centro legal y créditos';

  @override
  String get openSourceLicensesTitle => 'Licencias de código abierto';

  @override
  String get usageGuideTitle => 'Guía de uso';

  @override
  String get contactSupportTitle => 'Contacto y soporte';

  @override
  String get backupsTitle => 'Copias de respaldo';

  @override
  String get innovatechTermsTitle => 'Términos de Innovatech';

  @override
  String get innovatechPrivacyTitle => 'Privacidad de Innovatech';

  @override
  String get deviceDataPrivacyNote =>
      'Tus datos permanecen en el dispositivo. Puedes exportar la base de datos y las fotografías asociadas.';

  @override
  String get searchFoodHint => 'Buscar alimento...';

  @override
  String get withPhotoFilter => 'Con foto';

  @override
  String get missingFirstSort => 'Faltantes primero';

  @override
  String get noResultsLabel => 'Sin resultados';

  @override
  String get selectOptionLabel => 'Seleccionar opción';

  @override
  String get searchOptionHint => 'Buscar opción...';
}
