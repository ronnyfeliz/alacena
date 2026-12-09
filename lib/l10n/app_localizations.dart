import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_cs.dart';
import 'app_localizations_da.dart';
import 'app_localizations_de.dart';
import 'app_localizations_el.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fi.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_nb.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ro.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sk.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_th.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('cs'),
    Locale('da'),
    Locale('de'),
    Locale('el'),
    Locale('en'),
    Locale('es'),
    Locale('fi'),
    Locale('fr'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('nb'),
    Locale('pl'),
    Locale('pt'),
    Locale('ro'),
    Locale('ru'),
    Locale('sk'),
    Locale('sv'),
    Locale('th'),
    Locale('zh'),
    Locale('zh', 'TW'),
  ];

  /// No description provided for @appName.
  ///
  /// In es, this message translates to:
  /// **'Alacena'**
  String get appName;

  /// No description provided for @home.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get home;

  /// No description provided for @pantry.
  ///
  /// In es, this message translates to:
  /// **'Despensa'**
  String get pantry;

  /// No description provided for @shopping.
  ///
  /// In es, this message translates to:
  /// **'Compras'**
  String get shopping;

  /// No description provided for @dishes.
  ///
  /// In es, this message translates to:
  /// **'Platillos'**
  String get dishes;

  /// No description provided for @settings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settings;

  /// No description provided for @addItem.
  ///
  /// In es, this message translates to:
  /// **'Agregar artículo'**
  String get addItem;

  /// No description provided for @emptyPantry.
  ///
  /// In es, this message translates to:
  /// **'Tu despensa está vacía.'**
  String get emptyPantry;

  /// No description provided for @randomDish.
  ///
  /// In es, this message translates to:
  /// **'Sugerencia aleatoria'**
  String get randomDish;

  /// No description provided for @available.
  ///
  /// In es, this message translates to:
  /// **'Tengo'**
  String get available;

  /// No description provided for @missing.
  ///
  /// In es, this message translates to:
  /// **'Me falta'**
  String get missing;

  /// No description provided for @addMissing.
  ///
  /// In es, this message translates to:
  /// **'Agregar faltantes a mi lista'**
  String get addMissing;

  /// No description provided for @theme.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get theme;

  /// No description provided for @language.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get language;

  /// No description provided for @system.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get system;

  /// No description provided for @light.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get dark;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @undo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get undo;

  /// No description provided for @shareDiagnosticLog.
  ///
  /// In es, this message translates to:
  /// **'Compartir registro de errores'**
  String get shareDiagnosticLog;

  /// No description provided for @bought.
  ///
  /// In es, this message translates to:
  /// **'Comprado'**
  String get bought;

  /// No description provided for @itemName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get itemName;

  /// No description provided for @inputNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre.'**
  String get inputNameRequired;

  /// No description provided for @inputNameMin.
  ///
  /// In es, this message translates to:
  /// **'El nombre debe tener al menos {min} caracteres.'**
  String inputNameMin(int min);

  /// No description provided for @inputNameMax.
  ///
  /// In es, this message translates to:
  /// **'El nombre no puede superar {max} caracteres.'**
  String inputNameMax(int max);

  /// No description provided for @inputNameNeedsLetter.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre válido con al menos una letra.'**
  String get inputNameNeedsLetter;

  /// No description provided for @inputQuantityRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa una cantidad.'**
  String get inputQuantityRequired;

  /// No description provided for @inputQuantityInvalid.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un número válido, por ejemplo 2 o 2,5.'**
  String get inputQuantityInvalid;

  /// No description provided for @inputQuantityPositive.
  ///
  /// In es, this message translates to:
  /// **'La cantidad debe ser mayor que 0.'**
  String get inputQuantityPositive;

  /// No description provided for @inputQuantityMax.
  ///
  /// In es, this message translates to:
  /// **'La cantidad no puede superar {max}.'**
  String inputQuantityMax(int max);

  /// No description provided for @inputQuantityPrecision.
  ///
  /// In es, this message translates to:
  /// **'Esta unidad no admite más de {n} decimales.'**
  String inputQuantityPrecision(int n);

  /// No description provided for @inputUnitRequired.
  ///
  /// In es, this message translates to:
  /// **'Elige una unidad.'**
  String get inputUnitRequired;

  /// No description provided for @inputUnitUnsupported.
  ///
  /// In es, this message translates to:
  /// **'La unidad {unit} no es compatible con este producto.'**
  String inputUnitUnsupported(String unit);

  /// No description provided for @inputDateTooFar.
  ///
  /// In es, this message translates to:
  /// **'La fecha no puede superar los 10 años.'**
  String get inputDateTooFar;

  /// No description provided for @inputExpiredWarning.
  ///
  /// In es, this message translates to:
  /// **'Este producto ya está vencido.'**
  String get inputExpiredWarning;

  /// No description provided for @inputIntegerRange.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un número entre {min} y {max}.'**
  String inputIntegerRange(int min, int max);

  /// No description provided for @inputPhotoUnsupported.
  ///
  /// In es, this message translates to:
  /// **'Formato no admitido. Usa JPG, PNG o WebP.'**
  String get inputPhotoUnsupported;

  /// No description provided for @inputPhotoTooLarge.
  ///
  /// In es, this message translates to:
  /// **'La imagen supera el tamaño máximo de {max} MB.'**
  String inputPhotoTooLarge(int max);

  /// No description provided for @inputPhotoUnreadable.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer la imagen. Elige otra.'**
  String get inputPhotoUnreadable;

  /// No description provided for @inputReviewFields.
  ///
  /// In es, this message translates to:
  /// **'Revisa los campos marcados.'**
  String get inputReviewFields;

  /// No description provided for @duplicateTitle.
  ///
  /// In es, this message translates to:
  /// **'Ya existe un producto con la misma presentación.'**
  String get duplicateTitle;

  /// No description provided for @duplicateSum.
  ///
  /// In es, this message translates to:
  /// **'Sumar a existente'**
  String get duplicateSum;

  /// No description provided for @duplicateSeparate.
  ///
  /// In es, this message translates to:
  /// **'Crear aparte'**
  String get duplicateSeparate;

  /// No description provided for @openSettings.
  ///
  /// In es, this message translates to:
  /// **'Abrir ajustes'**
  String get openSettings;

  /// No description provided for @inputPhotoPermission.
  ///
  /// In es, this message translates to:
  /// **'El permiso está desactivado. Abre Ajustes para permitir el acceso.'**
  String get inputPhotoPermission;

  /// No description provided for @category.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get category;

  /// No description provided for @quantity.
  ///
  /// In es, this message translates to:
  /// **'Cantidad'**
  String get quantity;

  /// No description provided for @location.
  ///
  /// In es, this message translates to:
  /// **'Ubicación'**
  String get location;

  /// No description provided for @faq.
  ///
  /// In es, this message translates to:
  /// **'Preguntas frecuentes'**
  String get faq;

  /// No description provided for @terms.
  ///
  /// In es, this message translates to:
  /// **'Términos y condiciones'**
  String get terms;

  /// No description provided for @privacy.
  ///
  /// In es, this message translates to:
  /// **'Política de privacidad'**
  String get privacy;

  /// No description provided for @aboutAlacena.
  ///
  /// In es, this message translates to:
  /// **'Acerca de Alacena'**
  String get aboutAlacena;

  /// No description provided for @aboutInnovatech.
  ///
  /// In es, this message translates to:
  /// **'Acerca de Innovatech'**
  String get aboutInnovatech;

  /// No description provided for @noRecipes.
  ///
  /// In es, this message translates to:
  /// **'No hay recomendaciones para este momento.'**
  String get noRecipes;

  /// No description provided for @freeOffline.
  ///
  /// In es, this message translates to:
  /// **'Gratis, sin anuncios y funciona sin conexión.'**
  String get freeOffline;

  /// No description provided for @homeSummary.
  ///
  /// In es, this message translates to:
  /// **'Tu cocina organizada, a tu manera. {count} artículos en casa.'**
  String homeSummary(String count);

  /// No description provided for @pantryDescription.
  ///
  /// In es, this message translates to:
  /// **'Consulta y organiza tus alimentos.'**
  String get pantryDescription;

  /// No description provided for @shoppingDescription.
  ///
  /// In es, this message translates to:
  /// **'Anota lo que necesitas y pásalo a la despensa.'**
  String get shoppingDescription;

  /// No description provided for @dishIdeasDescription.
  ///
  /// In es, this message translates to:
  /// **'Ideas dominicanas con lo que tienes en casa.'**
  String get dishIdeasDescription;

  /// No description provided for @informationDescription.
  ///
  /// In es, this message translates to:
  /// **'Información, ayuda y condiciones.'**
  String get informationDescription;

  /// No description provided for @quickRegistration.
  ///
  /// In es, this message translates to:
  /// **'Registro rápido'**
  String get quickRegistration;

  /// No description provided for @unitOptional.
  ///
  /// In es, this message translates to:
  /// **'Unidad'**
  String get unitOptional;

  /// No description provided for @chooseGallery.
  ///
  /// In es, this message translates to:
  /// **'Elegir de galería'**
  String get chooseGallery;

  /// No description provided for @takePhoto.
  ///
  /// In es, this message translates to:
  /// **'Tomar foto'**
  String get takePhoto;

  /// No description provided for @addPhoto.
  ///
  /// In es, this message translates to:
  /// **'Agregar foto'**
  String get addPhoto;

  /// No description provided for @addPhotoOptional.
  ///
  /// In es, this message translates to:
  /// **'Agregar foto (opcional)'**
  String get addPhotoOptional;

  /// No description provided for @photoSelected.
  ///
  /// In es, this message translates to:
  /// **'Foto seleccionada'**
  String get photoSelected;

  /// No description provided for @expirationDate.
  ///
  /// In es, this message translates to:
  /// **'Vence {date}'**
  String expirationDate(String date);

  /// No description provided for @addExpirationOptional.
  ///
  /// In es, this message translates to:
  /// **'Añadir vencimiento (opcional)'**
  String get addExpirationOptional;

  /// No description provided for @emptyShopping.
  ///
  /// In es, this message translates to:
  /// **'Tu lista de compras está vacía.'**
  String get emptyShopping;

  /// No description provided for @assumedBasicsTitle.
  ///
  /// In es, this message translates to:
  /// **'Básicos asumidos'**
  String get assumedBasicsTitle;

  /// No description provided for @assumedBasicsDescription.
  ///
  /// In es, this message translates to:
  /// **'Los ingredientes activados se consideran disponibles al sugerir platillos, aunque no estén registrados en la despensa.'**
  String get assumedBasicsDescription;

  /// No description provided for @dishTimeDescription.
  ///
  /// In es, this message translates to:
  /// **'Según tus ingredientes y el momento del día'**
  String get dishTimeDescription;

  /// No description provided for @onlyOneMissing.
  ///
  /// In es, this message translates to:
  /// **'Me falta solo 1 ingrediente'**
  String get onlyOneMissing;

  /// No description provided for @matchPercentage.
  ///
  /// In es, this message translates to:
  /// **'{percent}% de coincidencia'**
  String matchPercentage(int percent);

  /// No description provided for @optionalIngredient.
  ///
  /// In es, this message translates to:
  /// **'Opcional'**
  String get optionalIngredient;

  /// No description provided for @expirationNotificationTitle.
  ///
  /// In es, this message translates to:
  /// **'Alacena: revisa tus alimentos'**
  String get expirationNotificationTitle;

  /// No description provided for @expirationNotificationBody.
  ///
  /// In es, this message translates to:
  /// **'{name} vence hoy.'**
  String expirationNotificationBody(String name);

  /// No description provided for @expirationChannelName.
  ///
  /// In es, this message translates to:
  /// **'Vencimientos'**
  String get expirationChannelName;

  /// No description provided for @expirationChannelDescription.
  ///
  /// In es, this message translates to:
  /// **'Avisos locales sobre fechas de vencimiento.'**
  String get expirationChannelDescription;

  /// No description provided for @loadingFailed.
  ///
  /// In es, this message translates to:
  /// **'{error, select, other{}}No fue posible cargar esta información. Inténtalo de nuevo.'**
  String loadingFailed(String error);

  /// No description provided for @categoryGroceries.
  ///
  /// In es, this message translates to:
  /// **'Víveres'**
  String get categoryGroceries;

  /// No description provided for @categoryMeat.
  ///
  /// In es, this message translates to:
  /// **'Carnes'**
  String get categoryMeat;

  /// No description provided for @categoryDairy.
  ///
  /// In es, this message translates to:
  /// **'Lácteos'**
  String get categoryDairy;

  /// No description provided for @categoryGrains.
  ///
  /// In es, this message translates to:
  /// **'Granos'**
  String get categoryGrains;

  /// No description provided for @categorySpices.
  ///
  /// In es, this message translates to:
  /// **'Especias'**
  String get categorySpices;

  /// No description provided for @categoryCondiments.
  ///
  /// In es, this message translates to:
  /// **'Condimentos'**
  String get categoryCondiments;

  /// No description provided for @categoryBeverages.
  ///
  /// In es, this message translates to:
  /// **'Bebidas'**
  String get categoryBeverages;

  /// No description provided for @categoryCleaning.
  ///
  /// In es, this message translates to:
  /// **'Limpieza'**
  String get categoryCleaning;

  /// No description provided for @categoryOther.
  ///
  /// In es, this message translates to:
  /// **'Otros'**
  String get categoryOther;

  /// Each newline-delimited line is a translated UI string in a stable order; placeholders must be preserved. The final line is the short restore dialog action. The final line is the share-sheet subject.
  ///
  /// In es, this message translates to:
  /// **'Restaurar copia\nFecha: [%date%] - Esquema: [%schema%] - [%photoSummary%] Esto reemplazará los datos actuales de Alacena. Si la validación final falla, se intentará recuperar la base de datos anterior.\nFotografías incluidas: [%count%].\nEsta copia antigua no contiene fotografías.\nCopias de respaldo\nLas copias se crean y guardan localmente. La copia automática se conserva en el almacenamiento privado de la app; expórtala para guardarla fuera del dispositivo. Android decide cuándo ejecutar las tareas automáticas.\nCopia automática\nÚltima copia automática\nError: [%error%]\nTodavía no se ha completado una copia automática.\nFrecuencia\nDiaria\nSemanal\nCopias automáticas conservadas\nCrear y exportar copia\nRestaurar una copia\nLas copias incluyen la base de datos y las fotografías guardadas en la app. Se conservan las copias automáticas según el límite elegido y hasta cinco exportaciones manuales. Desinstalarla puede borrar todas las copias locales.\nEl archivo no es válido o supera 64 MB.\nNo se pudo abrir el selector de archivos: [%error%]\nNo se pudo leer el archivo: [%error%]\nLa copia no es válida: [%error%]\nNo se pudo restaurar la copia: [%error%]\nCopia restaurada correctamente.\nNo se pudo crear la copia: [%error%]\nCopia creada. Guárdala en un lugar seguro.\nNo se pudo actualizar la programación automática: [%error%]\nRestaurar\nCopia de respaldo de Alacena'**
  String get backupCopy;

  /// Each newline-delimited line is a translated UI string in a stable order; placeholders must be preserved.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los ajustes de sonido.\nEfectos de sonido\nNo se pudo guardar: [%error%]\nVolumen de efectos'**
  String get soundCopy;

  /// Each newline-delimited line is a translated UI string in a stable order. The final line is the audio credits navigation label.
  ///
  /// In es, this message translates to:
  /// **'Desarrollada por Innovatech\nLogo oficial de Alacena\nInformación legal\nUso de inteligencia artificial\nCréditos\nLicencias de código abierto\nVer licencias incluidas\nConsulta las licencias de Flutter, Dart y las dependencias incluidas en Alacena.\nMostrar licencias\nVersión 1.0.0 - Desarrollada por Innovatech\nEn caso de discrepancia prevalece la versión en español.\nLeer la versión completa en la web\nCréditos y atribuciones'**
  String get infoCopy;

  /// Each newline-delimited line is a translated paragraph in a stable order.
  ///
  /// In es, this message translates to:
  /// **'Qué es Alacena\nAlacena es una app gratuita, sin anuncios y offline para organizar la despensa, compras y platillos dominicanos desde tu dispositivo.\nObjetivo\nAyudar a las familias a controlar lo que tienen, reducir desperdicios y planificar compras y comidas con facilidad.\nFuncionalidades principales\nInventario de despensa, lista de compras, historial, recetas/platillos, notificaciones locales, respaldos locales y configuración de idioma, apariencia y sonidos.\nBeneficios\nTus datos permanecen en el dispositivo, funciona sin internet y te ayuda a tomar decisiones rápidas sobre qué comprar o cocinar.\nVersión\nVersión 1.0.0 - Desarrollada por Innovatech'**
  String get aboutAlacenaCopy;

  /// Each newline-delimited line is a translated paragraph in a stable order.
  ///
  /// In es, this message translates to:
  /// **'Quiénes somos\nInnovatech desarrolla aplicaciones, plataformas y soluciones digitales desde Baní, Peravia, República Dominicana.\nMisión\nCrear soluciones digitales útiles, accesibles y confiables que faciliten las tareas cotidianas.\nVisión\nAcercar la tecnología a más personas mediante productos sencillos y centrados en sus necesidades.\nServicios\nDesarrollo de software, aplicaciones móviles, plataformas web y soluciones digitales.\nContacto\nCorreo: innovatech.1801@gmail.com | Sitio: https://innovatech1801.netlify.app/\nVersiones y soporte\nConsulta el sitio oficial para versiones, soporte y canales de contacto. El business license enlazado es una identificación comercial informal y no constituye una licencia gubernamental ni un registro mercantil.'**
  String get aboutInnovatechCopy;

  /// Link labels, one per line, in the same order as the links.
  ///
  /// In es, this message translates to:
  /// **'Sitio oficial\nPolítica de privacidad\nTérminos\nAviso legal\nBusiness license (identificación informal)'**
  String get innovatechLinkLabels;

  /// No description provided for @noteLabel.
  ///
  /// In es, this message translates to:
  /// **'Nota'**
  String get noteLabel;

  /// No description provided for @noteOptional.
  ///
  /// In es, this message translates to:
  /// **'Opcional'**
  String get noteOptional;

  /// No description provided for @noteSemanticLabel.
  ///
  /// In es, this message translates to:
  /// **'Nota, opcional'**
  String get noteSemanticLabel;

  /// No description provided for @noteCounter.
  ///
  /// In es, this message translates to:
  /// **'{count}/{limit}'**
  String noteCounter(int count, int limit);

  /// No description provided for @noteTooLong.
  ///
  /// In es, this message translates to:
  /// **'La nota no puede superar {max} caracteres.'**
  String noteTooLong(int max);

  /// No description provided for @editItem.
  ///
  /// In es, this message translates to:
  /// **'Editar artículo'**
  String get editItem;

  /// No description provided for @shareShoppingList.
  ///
  /// In es, this message translates to:
  /// **'Compartir lista de compras'**
  String get shareShoppingList;

  /// No description provided for @quickAddWithNote.
  ///
  /// In es, this message translates to:
  /// **'Agregar con nota'**
  String get quickAddWithNote;

  /// No description provided for @addNote.
  ///
  /// In es, this message translates to:
  /// **'Agregar nota'**
  String get addNote;

  /// Twelve FAQ entries, alternating question and answer, one per line.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo agregar productos?\nDesde Despensa, toca Agregar y completa nombre, categoría, cantidad y unidad.\n¿Cómo registrar compras?\nDesde Compras, marca los artículos comprados o usa el historial para revisar compras registradas.\n¿Cómo crear categorías?\nAl crear o editar un producto, selecciona la categoría disponible que mejor describa el artículo.\n¿Cómo mover productos?\nEdita el producto y actualiza su ubicación/cantidad, o usa Movimientos en Despensa para revisar cambios.\n¿Cómo restaurar datos?\nVe a Ajustes > Copias de respaldo y usa Restaurar copia para importar un archivo .alacena.'**
  String get faqCopy;

  /// Privacy policy paragraphs, one per line.
  ///
  /// In es, this message translates to:
  /// **'Gestión de inventario\nAlacena guarda tu inventario, compras y notas localmente para que puedas administrar tu despensa.\nInformación almacenada\nLa app puede almacenar nombres de productos, cantidades, categorías, fotos, notas y preferencias de configuración en el dispositivo.\nCopias de seguridad\nPuedes crear copias .alacena localmente. Solo se comparten fuera del dispositivo cuando tú eliges exportarlas.\nSincronización\nNo hay sincronización automática ni transmisión de datos a servidores de Innovatech en esta versión.\nSitio web y soporte Innovatech\nSi contactas a Innovatech por web/correo, se aplicará la política de privacidad del canal de contacto correspondiente.'**
  String get privacyCopy;

  /// Terms paragraphs, one per line.
  ///
  /// In es, this message translates to:
  /// **'Uso de la aplicación\nAlacena se proporciona para uso personal/local para gestionar inventario, compras y recetas. Debes usarla de forma legal y responsable.\nAlmacenamiento local\nLos datos se guardan localmente en tu dispositivo. Eres responsable de proteger el dispositivo y tus copias exportadas.\nSincronización\nLa versión actual no sincroniza datos en la nube ni transmite tu inventario automáticamente.\nResponsabilidad de datos\nDebes verificar vencimientos, alergias, estado de alimentos y seguridad antes de consumir o preparar productos.\nPropiedad intelectual y cambios\nLa marca, diseño y software de Alacena pertenecen a Innovatech o sus licenciantes, salvo indicación contraria. Innovatech puede actualizar la app y estos términos; los cambios relevantes se comunicarán en la app o documentación oficial.'**
  String get termsCopy;

  /// AI disclosure paragraphs, one per line.
  ///
  /// In es, this message translates to:
  /// **'Alacena no ejecuta modelos de inteligencia artificial ni envía datos del inventario a servicios de IA. Las sugerencias de platillos se calculan localmente comparando los ingredientes disponibles y la hora del día.\nDurante el desarrollo se utilizaron herramientas de IA como apoyo de programación y redacción. Innovatech mantiene la responsabilidad de revisar el software y el contenido publicado. Las recetas son informativas; verifica ingredientes, alergias, vencimientos y prácticas seguras de preparación.'**
  String get aiDisclosureCopy;

  /// Shown if an external website cannot be opened.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el enlace: {url}'**
  String externalLinkFailed(String url);

  /// No description provided for @notifications.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones'**
  String get notifications;

  /// No description provided for @noPendingNotifications.
  ///
  /// In es, this message translates to:
  /// **'No tienes avisos de vencimiento pendientes.'**
  String get noPendingNotifications;

  /// Expiration date shown for an item that has already expired.
  ///
  /// In es, this message translates to:
  /// **'Venció {date}'**
  String expiredDate(String date);

  /// No description provided for @backupFrequency.
  ///
  /// In es, this message translates to:
  /// **'Frecuencia de copias automáticas'**
  String get backupFrequency;

  /// No description provided for @backupNever.
  ///
  /// In es, this message translates to:
  /// **'Nunca'**
  String get backupNever;

  /// No description provided for @backupDaily.
  ///
  /// In es, this message translates to:
  /// **'Diario'**
  String get backupDaily;

  /// No description provided for @backupWeekly.
  ///
  /// In es, this message translates to:
  /// **'Semanal'**
  String get backupWeekly;

  /// No description provided for @backupMonthly.
  ///
  /// In es, this message translates to:
  /// **'Mensual'**
  String get backupMonthly;

  /// No description provided for @backupEveryThreeMonths.
  ///
  /// In es, this message translates to:
  /// **'Cada 3 meses'**
  String get backupEveryThreeMonths;

  /// Selected backup interval measured in calendar days.
  ///
  /// In es, this message translates to:
  /// **'Cada {days} días'**
  String backupEveryNDays(int days);

  /// No description provided for @backupCustomDays.
  ///
  /// In es, this message translates to:
  /// **'Días entre copias'**
  String get backupCustomDays;

  /// No description provided for @backupLast.
  ///
  /// In es, this message translates to:
  /// **'Última copia'**
  String get backupLast;

  /// No description provided for @backupNext.
  ///
  /// In es, this message translates to:
  /// **'Próxima copia'**
  String get backupNext;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @dishDescriptionTitle.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get dishDescriptionTitle;

  /// No description provided for @dishIngredientsTitle.
  ///
  /// In es, this message translates to:
  /// **'Ingredientes'**
  String get dishIngredientsTitle;

  /// No description provided for @dishRecipeTitle.
  ///
  /// In es, this message translates to:
  /// **'Receta'**
  String get dishRecipeTitle;

  /// No description provided for @locrioVariantsTitle.
  ///
  /// In es, this message translates to:
  /// **'Variantes del Locrio'**
  String get locrioVariantsTitle;

  /// No description provided for @baseRecipeTitle.
  ///
  /// In es, this message translates to:
  /// **'Receta base'**
  String get baseRecipeTitle;

  /// No description provided for @relatedRecipesTitle.
  ///
  /// In es, this message translates to:
  /// **'Recetas relacionadas'**
  String get relatedRecipesTitle;

  /// No description provided for @variantLabel.
  ///
  /// In es, this message translates to:
  /// **'Variante'**
  String get variantLabel;

  /// No description provided for @backupCustomRange.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un número del 1 al 365.'**
  String get backupCustomRange;

  /// No description provided for @backupRetentionWarning.
  ///
  /// In es, this message translates to:
  /// **'Al llegar al límite se eliminará automáticamente la copia automática más antigua.'**
  String get backupRetentionWarning;

  /// Confirmation message before lowering the automatic backup retention limit.
  ///
  /// In es, this message translates to:
  /// **'Hay {count} copias automáticas válidas por encima del nuevo límite. ¿Eliminar las {count} más antiguas? Las exportaciones manuales y las copias de seguridad previas a una restauración no se verán afectadas.'**
  String backupRetentionDeleteConfirm(int count);

  /// Local notification for an automatic backup deleted by retention.
  ///
  /// In es, this message translates to:
  /// **'Se eliminó la copia del {date} por el límite de {count}.'**
  String backupRetentionEvent(String date, int count);

  /// No description provided for @shareRecipe.
  ///
  /// In es, this message translates to:
  /// **'Compartir receta'**
  String get shareRecipe;

  /// No description provided for @purchaseHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial de compras'**
  String get purchaseHistory;

  /// No description provided for @purchaseHistoryEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay compras en el historial.'**
  String get purchaseHistoryEmpty;

  /// No description provided for @purchaseReversalPrompt.
  ///
  /// In es, this message translates to:
  /// **'¿Quieres deshacer esta compra y devolver el artículo a tu lista?'**
  String get purchaseReversalPrompt;

  /// No description provided for @purchaseReversalConflict.
  ///
  /// In es, this message translates to:
  /// **'No se puede deshacer: la despensa cambió después de esta compra. No se modificaron datos.'**
  String get purchaseReversalConflict;

  /// No description provided for @purchaseReversalSuccess.
  ///
  /// In es, this message translates to:
  /// **'Compra deshecha; el artículo volvió a tu lista.'**
  String get purchaseReversalSuccess;

  /// No description provided for @deletePurchasePrompt.
  ///
  /// In es, this message translates to:
  /// **'¿Quieres eliminar este registro de compra?'**
  String get deletePurchasePrompt;

  /// No description provided for @newRecipe.
  ///
  /// In es, this message translates to:
  /// **'Nueva receta'**
  String get newRecipe;

  /// No description provided for @recipeNameSemantic.
  ///
  /// In es, this message translates to:
  /// **'Nombre de receta, obligatorio'**
  String get recipeNameSemantic;

  /// No description provided for @recipeDescriptionLimit.
  ///
  /// In es, this message translates to:
  /// **'Máximo 500 caracteres'**
  String get recipeDescriptionLimit;

  /// No description provided for @recipeMealTypes.
  ///
  /// In es, this message translates to:
  /// **'Momento del día'**
  String get recipeMealTypes;

  /// No description provided for @recipeServings.
  ///
  /// In es, this message translates to:
  /// **'Porciones'**
  String get recipeServings;

  /// No description provided for @recipePrepTime.
  ///
  /// In es, this message translates to:
  /// **'Preparación (min)'**
  String get recipePrepTime;

  /// No description provided for @recipeCookTime.
  ///
  /// In es, this message translates to:
  /// **'Cocción (min)'**
  String get recipeCookTime;

  /// No description provided for @recipeDifficulty.
  ///
  /// In es, this message translates to:
  /// **'Dificultad'**
  String get recipeDifficulty;

  /// No description provided for @recipeEasy.
  ///
  /// In es, this message translates to:
  /// **'Fácil'**
  String get recipeEasy;

  /// No description provided for @recipeMedium.
  ///
  /// In es, this message translates to:
  /// **'Media'**
  String get recipeMedium;

  /// No description provided for @recipeHard.
  ///
  /// In es, this message translates to:
  /// **'Difícil'**
  String get recipeHard;

  /// No description provided for @favoriteRecipe.
  ///
  /// In es, this message translates to:
  /// **'Favorita'**
  String get favoriteRecipe;

  /// No description provided for @recipeFindIngredient.
  ///
  /// In es, this message translates to:
  /// **'Buscar ingrediente'**
  String get recipeFindIngredient;

  /// No description provided for @recipeIngredientQuantity.
  ///
  /// In es, this message translates to:
  /// **'Cantidad'**
  String get recipeIngredientQuantity;

  /// No description provided for @recipeAtTaste.
  ///
  /// In es, this message translates to:
  /// **'Al gusto'**
  String get recipeAtTaste;

  /// No description provided for @recipeStepLimit.
  ///
  /// In es, this message translates to:
  /// **'Cada paso debe tener entre 1 y 500 caracteres.'**
  String get recipeStepLimit;

  /// No description provided for @recipeNoteLimit.
  ///
  /// In es, this message translates to:
  /// **'Máximo 1000 caracteres'**
  String get recipeNoteLimit;

  /// No description provided for @recipeBreakfast.
  ///
  /// In es, this message translates to:
  /// **'Desayuno'**
  String get recipeBreakfast;

  /// No description provided for @recipeLunch.
  ///
  /// In es, this message translates to:
  /// **'Almuerzo'**
  String get recipeLunch;

  /// No description provided for @recipeDinner.
  ///
  /// In es, this message translates to:
  /// **'Cena'**
  String get recipeDinner;

  /// No description provided for @recipeAnytime.
  ///
  /// In es, this message translates to:
  /// **'Cualquier hora'**
  String get recipeAnytime;

  /// No description provided for @recipeDraftQuestion.
  ///
  /// In es, this message translates to:
  /// **'Hay un borrador guardado. ¿Quieres continuar editándolo?'**
  String get recipeDraftQuestion;

  /// No description provided for @recipeContinueDraft.
  ///
  /// In es, this message translates to:
  /// **'Continuar editando'**
  String get recipeContinueDraft;

  /// No description provided for @recipeDiscardDraft.
  ///
  /// In es, this message translates to:
  /// **'Descartar borrador'**
  String get recipeDiscardDraft;

  /// No description provided for @recipeDiscardChanges.
  ///
  /// In es, this message translates to:
  /// **'¿Descartar los cambios?'**
  String get recipeDiscardChanges;

  /// No description provided for @recipeSimilarPrompt.
  ///
  /// In es, this message translates to:
  /// **'¿Quisiste decir «{name}»?'**
  String recipeSimilarPrompt(String name);

  /// No description provided for @recipeNameDuplicatePrompt.
  ///
  /// In es, this message translates to:
  /// **'Ya tienes una receta con este nombre. ¿Guardar de todos modos?'**
  String get recipeNameDuplicatePrompt;

  /// No description provided for @recipeSaveFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar la receta. Inténtalo de nuevo.'**
  String get recipeSaveFailed;

  /// No description provided for @recipeLoadFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la receta.'**
  String get recipeLoadFailed;

  /// No description provided for @recipeIngredientLimit.
  ///
  /// In es, this message translates to:
  /// **'Máximo 60 ingredientes.'**
  String get recipeIngredientLimit;

  /// No description provided for @moveUp.
  ///
  /// In es, this message translates to:
  /// **'Mover arriba'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In es, this message translates to:
  /// **'Mover abajo'**
  String get moveDown;

  /// No description provided for @recipeAliases.
  ///
  /// In es, this message translates to:
  /// **'Alias, separados por comas'**
  String get recipeAliases;

  /// No description provided for @recipeSaved.
  ///
  /// In es, this message translates to:
  /// **'Receta guardada.'**
  String get recipeSaved;

  /// No description provided for @recipeDraftTitle.
  ///
  /// In es, this message translates to:
  /// **'Borrador de receta'**
  String get recipeDraftTitle;

  /// No description provided for @recipeCreateIngredient.
  ///
  /// In es, this message translates to:
  /// **'Crear ingrediente'**
  String get recipeCreateIngredient;

  /// No description provided for @recipeDefaultUnit.
  ///
  /// In es, this message translates to:
  /// **'Unidad predeterminada'**
  String get recipeDefaultUnit;

  /// No description provided for @recipeNameDuplicate.
  ///
  /// In es, this message translates to:
  /// **'El nombre de la receta ya existe'**
  String get recipeNameDuplicate;

  /// No description provided for @recipeAddIngredient.
  ///
  /// In es, this message translates to:
  /// **'Agregar ingrediente'**
  String get recipeAddIngredient;

  /// No description provided for @recipeAddStep.
  ///
  /// In es, this message translates to:
  /// **'Agregar paso'**
  String get recipeAddStep;

  /// No description provided for @recipeUnsavedQuestion.
  ///
  /// In es, this message translates to:
  /// **'Los cambios se guardarán como borrador local.'**
  String get recipeUnsavedQuestion;

  /// No description provided for @recipeEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar receta'**
  String get recipeEdit;

  /// No description provided for @favoritesOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo favoritos'**
  String get favoritesOnly;

  /// No description provided for @noFavoriteDishes.
  ///
  /// In es, this message translates to:
  /// **'No tienes platillos favoritos todavía.'**
  String get noFavoriteDishes;

  /// No description provided for @allFilter.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get allFilter;

  /// No description provided for @breakfastFilter.
  ///
  /// In es, this message translates to:
  /// **'Desayuno'**
  String get breakfastFilter;

  /// No description provided for @lunchFilter.
  ///
  /// In es, this message translates to:
  /// **'Almuerzo/Comida'**
  String get lunchFilter;

  /// No description provided for @snackFilter.
  ///
  /// In es, this message translates to:
  /// **'Merienda'**
  String get snackFilter;

  /// No description provided for @dinnerFilter.
  ///
  /// In es, this message translates to:
  /// **'Cena'**
  String get dinnerFilter;

  /// No description provided for @drinksFilter.
  ///
  /// In es, this message translates to:
  /// **'Bebidas'**
  String get drinksFilter;

  /// No description provided for @dessertsFilter.
  ///
  /// In es, this message translates to:
  /// **'Postres'**
  String get dessertsFilter;

  /// No description provided for @snacksFilter.
  ///
  /// In es, this message translates to:
  /// **'Bocadillos'**
  String get snacksFilter;

  /// No description provided for @close.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get close;

  /// No description provided for @edit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @expirationLabel.
  ///
  /// In es, this message translates to:
  /// **'Vencimiento'**
  String get expirationLabel;

  /// No description provided for @pantrySingleProduct.
  ///
  /// In es, this message translates to:
  /// **'1 producto registrado'**
  String get pantrySingleProduct;

  /// No description provided for @pantryMultipleProducts.
  ///
  /// In es, this message translates to:
  /// **'{count} productos registrados'**
  String pantryMultipleProducts(int count);

  /// No description provided for @pantryFilteredCount.
  ///
  /// In es, this message translates to:
  /// **'Mostrando {shown} de {total}'**
  String pantryFilteredCount(int shown, int total);

  /// No description provided for @pantrySearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre, categoría, ubicación o nota'**
  String get pantrySearchHint;

  /// No description provided for @clearSearch.
  ///
  /// In es, this message translates to:
  /// **'Limpiar búsqueda'**
  String get clearSearch;

  /// No description provided for @filtersLabel.
  ///
  /// In es, this message translates to:
  /// **'Filtros'**
  String get filtersLabel;

  /// No description provided for @clearFilters.
  ///
  /// In es, this message translates to:
  /// **'Limpiar filtros'**
  String get clearFilters;

  /// No description provided for @filterExpired.
  ///
  /// In es, this message translates to:
  /// **'Vencidos'**
  String get filterExpired;

  /// No description provided for @filterExpiringSoon.
  ///
  /// In es, this message translates to:
  /// **'Próximos a vencer'**
  String get filterExpiringSoon;

  /// No description provided for @filterNoExpiration.
  ///
  /// In es, this message translates to:
  /// **'Sin vencimiento'**
  String get filterNoExpiration;

  /// No description provided for @quantityAvailable.
  ///
  /// In es, this message translates to:
  /// **'Disponible (> 1)'**
  String get quantityAvailable;

  /// No description provided for @quantityLow.
  ///
  /// In es, this message translates to:
  /// **'Existencia baja (≤ 1)'**
  String get quantityLow;

  /// No description provided for @quantityOut.
  ///
  /// In es, this message translates to:
  /// **'Agotado'**
  String get quantityOut;

  /// No description provided for @noFilterResults.
  ///
  /// In es, this message translates to:
  /// **'No se encontraron productos con los criterios actuales.'**
  String get noFilterResults;

  /// No description provided for @viewPhoto.
  ///
  /// In es, this message translates to:
  /// **'Ver fotografía'**
  String get viewPhoto;

  /// No description provided for @zoomReset.
  ///
  /// In es, this message translates to:
  /// **'Restablecer zoom'**
  String get zoomReset;

  /// No description provided for @imageLoadFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la imagen.'**
  String get imageLoadFailed;

  /// No description provided for @recommendedDrinkTitle.
  ///
  /// In es, this message translates to:
  /// **'Bebida recomendada'**
  String get recommendedDrinkTitle;

  /// No description provided for @recommendedDishTitle.
  ///
  /// In es, this message translates to:
  /// **'Platillo recomendado'**
  String get recommendedDishTitle;

  /// No description provided for @pairingReasonCitrusSavory.
  ///
  /// In es, this message translates to:
  /// **'Su acidez cítrica y frescura equilibran sabores intensos y frituras.'**
  String get pairingReasonCitrusSavory;

  /// No description provided for @pairingReasonCitrusSeafood.
  ///
  /// In es, this message translates to:
  /// **'Las notas cítricas realzan la frescura de pescados y mariscos.'**
  String get pairingReasonCitrusSeafood;

  /// No description provided for @pairingReasonWarmBreakfast.
  ///
  /// In es, this message translates to:
  /// **'Sus notas cálidas y tostadas acompañan muy bien desayunos y bocadillos.'**
  String get pairingReasonWarmBreakfast;

  /// No description provided for @pairingReasonWarmDessert.
  ///
  /// In es, this message translates to:
  /// **'Su cuerpo cálido y cremoso armoniza con postres tradicionales.'**
  String get pairingReasonWarmDessert;

  /// No description provided for @pairingReasonHerbalLight.
  ///
  /// In es, this message translates to:
  /// **'Sus notas herbales y digestivas complementan platos ligeros y caldos.'**
  String get pairingReasonHerbalLight;

  /// No description provided for @pairingReasonSmoothieSavory.
  ///
  /// In es, this message translates to:
  /// **'Su textura cremosa y dulzor frutal contrastan con preparaciones saladas.'**
  String get pairingReasonSmoothieSavory;

  /// No description provided for @pairingReasonEarthyBalanced.
  ///
  /// In es, this message translates to:
  /// **'Aporta frescura natural y un contraste suave para platos balanceados.'**
  String get pairingReasonEarthyBalanced;

  /// No description provided for @pairingReasonFestiveRoast.
  ///
  /// In es, this message translates to:
  /// **'Sus notas especiadas realzan postres tradicionales y carnes horneadas.'**
  String get pairingReasonFestiveRoast;

  /// No description provided for @pairingReasonGeneral.
  ///
  /// In es, this message translates to:
  /// **'Combinación refrescante y equilibrada para acompañar esta preparación.'**
  String get pairingReasonGeneral;

  /// No description provided for @recipeMinutesShort.
  ///
  /// In es, this message translates to:
  /// **'{minutes} min'**
  String recipeMinutesShort(int minutes);

  /// No description provided for @idealDish.
  ///
  /// In es, this message translates to:
  /// **'Platillo ideal'**
  String get idealDish;

  /// No description provided for @idealDishSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Mejor coincidencia con tu despensa'**
  String get idealDishSubtitle;

  /// No description provided for @randomDishTitle.
  ///
  /// In es, this message translates to:
  /// **'Platillo aleatorio'**
  String get randomDishTitle;

  /// No description provided for @randomDishSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Sorpréndete con una opción al azar'**
  String get randomDishSubtitle;

  /// No description provided for @toastMarkedBought.
  ///
  /// In es, this message translates to:
  /// **'Artículo marcado como comprado'**
  String get toastMarkedBought;

  /// No description provided for @toastShoppingDeleted.
  ///
  /// In es, this message translates to:
  /// **'Artículo eliminado'**
  String get toastShoppingDeleted;

  /// No description provided for @toastPantryAdded.
  ///
  /// In es, this message translates to:
  /// **'Artículo agregado a la despensa'**
  String get toastPantryAdded;

  /// No description provided for @toastPantryDeleted.
  ///
  /// In es, this message translates to:
  /// **'Artículo eliminado de la despensa'**
  String get toastPantryDeleted;

  /// No description provided for @toastChangesSaved.
  ///
  /// In es, this message translates to:
  /// **'Cambios guardados'**
  String get toastChangesSaved;

  /// No description provided for @toastShoppingAdded.
  ///
  /// In es, this message translates to:
  /// **'Artículo agregado a la lista de compras'**
  String get toastShoppingAdded;

  /// No description provided for @toastIngredientsAdded.
  ///
  /// In es, this message translates to:
  /// **'Ingredientes agregados a la lista de compras'**
  String get toastIngredientsAdded;

  /// No description provided for @toastMarkedOutOfStock.
  ///
  /// In es, this message translates to:
  /// **'Artículo marcado como agotado'**
  String get toastMarkedOutOfStock;

  /// No description provided for @toastRecipeDeleted.
  ///
  /// In es, this message translates to:
  /// **'Receta eliminada'**
  String get toastRecipeDeleted;

  /// No description provided for @toastActionFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar la acción'**
  String get toastActionFailed;

  /// No description provided for @contextViewDetails.
  ///
  /// In es, this message translates to:
  /// **'Ver detalles'**
  String get contextViewDetails;

  /// No description provided for @contextEditInfo.
  ///
  /// In es, this message translates to:
  /// **'Editar información'**
  String get contextEditInfo;

  /// No description provided for @contextEditQuantity.
  ///
  /// In es, this message translates to:
  /// **'Editar cantidad'**
  String get contextEditQuantity;

  /// No description provided for @contextUpdateInfo.
  ///
  /// In es, this message translates to:
  /// **'Actualizar información'**
  String get contextUpdateInfo;

  /// No description provided for @contextMarkOutOfStock.
  ///
  /// In es, this message translates to:
  /// **'Marcar como agotado'**
  String get contextMarkOutOfStock;

  /// No description provided for @contextMarkBought.
  ///
  /// In es, this message translates to:
  /// **'Marcar como comprado'**
  String get contextMarkBought;

  /// No description provided for @contextAddToShopping.
  ///
  /// In es, this message translates to:
  /// **'Agregar a la lista de compras'**
  String get contextAddToShopping;

  /// No description provided for @contextAddToPantry.
  ///
  /// In es, this message translates to:
  /// **'Agregar a la despensa'**
  String get contextAddToPantry;

  /// No description provided for @contextViewRecipe.
  ///
  /// In es, this message translates to:
  /// **'Ver receta completa'**
  String get contextViewRecipe;

  /// No description provided for @contextAddFavorite.
  ///
  /// In es, this message translates to:
  /// **'Agregar a favoritos'**
  String get contextAddFavorite;

  /// No description provided for @contextRemoveFavorite.
  ///
  /// In es, this message translates to:
  /// **'Quitar de favoritos'**
  String get contextRemoveFavorite;

  /// No description provided for @contextAddIngredientsToShopping.
  ///
  /// In es, this message translates to:
  /// **'Agregar ingredientes a la lista'**
  String get contextAddIngredientsToShopping;

  /// No description provided for @contextShare.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get contextShare;

  /// No description provided for @contextViewInfo.
  ///
  /// In es, this message translates to:
  /// **'Ver información'**
  String get contextViewInfo;

  /// No description provided for @variantsTitle.
  ///
  /// In es, this message translates to:
  /// **'Variantes'**
  String get variantsTitle;

  /// No description provided for @shoppingSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre, categoría, unidad o nota'**
  String get shoppingSearchHint;

  /// No description provided for @filterPending.
  ///
  /// In es, this message translates to:
  /// **'Pendientes'**
  String get filterPending;

  /// No description provided for @filterBought.
  ///
  /// In es, this message translates to:
  /// **'Comprados'**
  String get filterBought;

  /// No description provided for @filterToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get filterToday;

  /// No description provided for @filterLast7Days.
  ///
  /// In es, this message translates to:
  /// **'Últimos 7 días'**
  String get filterLast7Days;

  /// No description provided for @filterOlder.
  ///
  /// In es, this message translates to:
  /// **'Anteriores'**
  String get filterOlder;

  /// No description provided for @noShoppingFilterResults.
  ///
  /// In es, this message translates to:
  /// **'Ningún artículo coincide con la búsqueda o filtros activos.'**
  String get noShoppingFilterResults;

  /// No description provided for @shoppingSingleItem.
  ///
  /// In es, this message translates to:
  /// **'1 artículo en la lista'**
  String get shoppingSingleItem;

  /// No description provided for @shoppingMultipleItems.
  ///
  /// In es, this message translates to:
  /// **'{count} artículos en la lista'**
  String shoppingMultipleItems(int count);

  /// No description provided for @generalSettings.
  ///
  /// In es, this message translates to:
  /// **'Configuración general'**
  String get generalSettings;

  /// No description provided for @legalAndSupport.
  ///
  /// In es, this message translates to:
  /// **'Información legal y soporte'**
  String get legalAndSupport;

  /// No description provided for @appliancesTitle.
  ///
  /// In es, this message translates to:
  /// **'Electrodomésticos'**
  String get appliancesTitle;

  /// No description provided for @appliancesDescription.
  ///
  /// In es, this message translates to:
  /// **'Administra tus equipos y recibe recomendaciones a medida.'**
  String get appliancesDescription;

  /// No description provided for @soundsTitle.
  ///
  /// In es, this message translates to:
  /// **'Sonidos'**
  String get soundsTitle;

  /// No description provided for @creditsTitle.
  ///
  /// In es, this message translates to:
  /// **'Créditos'**
  String get creditsTitle;

  /// No description provided for @legalHubTitle.
  ///
  /// In es, this message translates to:
  /// **'Centro legal y créditos'**
  String get legalHubTitle;

  /// No description provided for @openSourceLicensesTitle.
  ///
  /// In es, this message translates to:
  /// **'Licencias de código abierto'**
  String get openSourceLicensesTitle;

  /// No description provided for @usageGuideTitle.
  ///
  /// In es, this message translates to:
  /// **'Guía de uso'**
  String get usageGuideTitle;

  /// No description provided for @contactSupportTitle.
  ///
  /// In es, this message translates to:
  /// **'Contacto y soporte'**
  String get contactSupportTitle;

  /// No description provided for @backupsTitle.
  ///
  /// In es, this message translates to:
  /// **'Copias de respaldo'**
  String get backupsTitle;

  /// No description provided for @innovatechTermsTitle.
  ///
  /// In es, this message translates to:
  /// **'Términos de Innovatech'**
  String get innovatechTermsTitle;

  /// No description provided for @innovatechPrivacyTitle.
  ///
  /// In es, this message translates to:
  /// **'Privacidad de Innovatech'**
  String get innovatechPrivacyTitle;

  /// No description provided for @deviceDataPrivacyNote.
  ///
  /// In es, this message translates to:
  /// **'Tus datos permanecen en el dispositivo. Puedes exportar la base de datos y las fotografías asociadas.'**
  String get deviceDataPrivacyNote;

  /// No description provided for @searchFoodHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar alimento...'**
  String get searchFoodHint;

  /// No description provided for @withPhotoFilter.
  ///
  /// In es, this message translates to:
  /// **'Con foto'**
  String get withPhotoFilter;

  /// No description provided for @missingFirstSort.
  ///
  /// In es, this message translates to:
  /// **'Faltantes primero'**
  String get missingFirstSort;

  /// No description provided for @noResultsLabel.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados'**
  String get noResultsLabel;

  /// No description provided for @selectOptionLabel.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar opción'**
  String get selectOptionLabel;

  /// No description provided for @searchOptionHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar opción...'**
  String get searchOptionHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'cs',
    'da',
    'de',
    'el',
    'en',
    'es',
    'fi',
    'fr',
    'it',
    'ja',
    'ko',
    'nb',
    'pl',
    'pt',
    'ro',
    'ru',
    'sk',
    'sv',
    'th',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'TW':
            return AppLocalizationsZhTw();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'cs':
      return AppLocalizationsCs();
    case 'da':
      return AppLocalizationsDa();
    case 'de':
      return AppLocalizationsDe();
    case 'el':
      return AppLocalizationsEl();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fi':
      return AppLocalizationsFi();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'nb':
      return AppLocalizationsNb();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ro':
      return AppLocalizationsRo();
    case 'ru':
      return AppLocalizationsRu();
    case 'sk':
      return AppLocalizationsSk();
    case 'sv':
      return AppLocalizationsSv();
    case 'th':
      return AppLocalizationsTh();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
