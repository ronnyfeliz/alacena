import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_theme.dart';
import '../../data/audio/sound_effects.dart';
import '../../data/media/photo_validator.dart';
import '../../domain/models.dart';
import '../../domain/validation/input_validation.dart';
import '../../domain/validation/recipe_validation.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/ext_localizations.dart';
import '../../presentation/providers/app_providers.dart';
import '../../presentation/widgets/app_dialogs.dart';
import '../../presentation/widgets/app_toast.dart';
import '../../presentation/widgets/image_viewer_dialog.dart';
import '../../presentation/widgets/input_formatters.dart';
import '../../presentation/widgets/validated_text_field.dart';

class RecipeEditorScreen extends ConsumerStatefulWidget {
  const RecipeEditorScreen({super.key, this.recipeId});

  final String? recipeId;

  @override
  ConsumerState<RecipeEditorScreen> createState() => _RecipeEditorScreenState();
}

class _RecipeEditorScreenState extends ConsumerState<RecipeEditorScreen>
    with WidgetsBindingObserver {
  static const _uuid = Uuid();
  static const _mealOptions = ['desayuno', 'almuerzo', 'cena', 'cualquier'];
  static const _categories = [
    'víveres',
    'carnes',
    'lácteos',
    'granos',
    'especias',
    'condimentos',
    'bebidas',
    'limpieza',
    'otros',
  ];

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _servingsController = TextEditingController();
  final _prepController = TextEditingController();
  final _cookController = TextEditingController();
  final _noteController = TextEditingController();
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final _picker = ImagePicker();
  final _nameFocusNode = FocusNode();
  final _nameFieldKey = GlobalKey<ValidatedTextFieldState>();
  final List<_IngredientEntry> _ingredients = [];
  final List<_StepEntry> _steps = [];
  final Set<String> _mealTypes = {'cualquier'};
  List<CatalogIngredient> _catalog = [];
  List<CatalogIngredient> _matches = [];
  Dish? _original;
  String? _photoPath;
  final Set<String> _sessionTempPhotos = {};
  Future<File?>? _photoPreviewFuture;
  String? _loadError;
  String? _fieldError;
  bool _loading = true;
  bool _saving = false;
  bool _favorite = false;
  String? _difficulty;
  String? _category;
  bool _dirty = false;
  Timer? _draftTimer;

  String get _draftKey => 'recipe_draft_${widget.recipeId ?? 'new'}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    for (final controller in [
      _nameController,
      _descriptionController,
      _servingsController,
      _prepController,
      _cookController,
      _noteController,
    ]) {
      controller.addListener(_onChanged);
    }
    _initialize();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _draftTimer?.cancel();
    for (final controller in [
      _nameController,
      _descriptionController,
      _servingsController,
      _prepController,
      _cookController,
      _noteController,
      _searchController,
    ]) {
      controller.dispose();
    }
    _searchFocusNode.dispose();
    _nameFocusNode.dispose();
    for (final entry in _ingredients) {
      entry.dispose();
    }
    for (final entry in _steps) {
      entry.dispose();
    }
    super.dispose();
  }

  Future<void> _initialize() async {
    try {
      final repository = ref.read(dishRepositoryProvider);
      final catalogFuture = ref.read(ingredientCatalogProvider.future);
      final draftFuture = SharedPreferences.getInstance();
      Dish? original;
      if (widget.recipeId != null) {
        final dishes = await repository.getAll();
        original = _firstWhereOrNull(
          dishes,
          (dish) => dish.id == widget.recipeId,
        );
        if (original == null || !original.isUserRecipe) {
          throw StateError('The requested recipe cannot be edited.');
        }
      }
      _catalog = await catalogFuture;
      if (original != null) {
        _original = original;
        _loadRecipe(original);
      } else {
        _steps.add(_StepEntry('')..addListener(_onChanged));
      }
      if (!mounted) return;
      setState(() => _loading = false);
      final preferences = await draftFuture;
      final draft = preferences.getString(_draftKey);
      if (draft != null) await _offerDraft(draft);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error.toString();
        _loading = false;
      });
    }
  }

  void _loadRecipe(Dish recipe) {
    _nameController.text = recipe.name;
    _descriptionController.text = recipe.description;
    _servingsController.text = recipe.servings?.toString() ?? '';
    _prepController.text = recipe.prepMinutes?.toString() ?? '';
    _cookController.text = recipe.cookMinutes?.toString() ?? '';
    _noteController.text = recipe.note ?? '';
    _mealTypes
      ..clear()
      ..addAll(recipe.mealTypes.isEmpty ? [recipe.meal] : recipe.mealTypes);
    _photoPath = recipe.photoPath;
    _updatePhotoPreview();
    _favorite = recipe.isFavorite;
    _difficulty = recipe.difficulty;
    _category = _categories.contains(recipe.category) ? recipe.category : null;
    for (final ingredient in recipe.ingredients) {
      final catalogItem = _firstWhereOrNull(
        _catalog,
        (item) => item.id == ingredient.ingredientId,
      );
      if (catalogItem == null) continue;
      final normalizedUnit = ingredient.unit == null
          ? null
          : normalizeUnit(ingredient.unit!);
      final unit =
          normalizedUnit != null && supportedUnits.contains(normalizedUnit)
          ? normalizedUnit
          : (supportedUnits.contains(catalogItem.defaultUnit)
                ? catalogItem.defaultUnit
                : 'unidad');
      _ingredients.add(
        _IngredientEntry(
          ingredient: catalogItem,
          amount: ingredient.amount?.toString() ?? '',
          unit: unit,
          optional: ingredient.optional,
          atTaste: ingredient.atTaste,
          note: ingredient.note ?? '',
        )..addListener(_onChanged),
      );
    }
    _steps.addAll(
      recipe.steps.map((step) => _StepEntry(step)..addListener(_onChanged)),
    );
  }

  Future<void> _offerDraft(String rawDraft) async {
    if (!mounted) return;
    final strings = AppLocalizations.of(context)!;
    final action = await showAppConfirmDialog(
      context,
      title: strings.recipeDraftTitle,
      message: strings.recipeDraftQuestion,
      confirmLabel: strings.recipeContinueDraft,
      cancelLabel: strings.recipeDiscardDraft,
      confirmIcon: Icons.edit_outlined,
      cancelIcon: Icons.delete_outline,
      variant: AppDialogVariant.info,
      barrierDismissible: false,
    );
    if (!mounted) return;
    if (!action) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_draftKey);
      return;
    }
    final data = jsonDecode(rawDraft) as Map<String, dynamic>;
    for (final entry in _ingredients) {
      entry.dispose();
    }
    _ingredients.clear();
    for (final entry in _steps) {
      entry.dispose();
    }
    _steps.clear();
    _nameController.text = data['name'] as String? ?? '';
    _descriptionController.text = data['description'] as String? ?? '';
    _servingsController.text = data['servings'] as String? ?? '';
    _prepController.text = data['prep'] as String? ?? '';
    _cookController.text = data['cook'] as String? ?? '';
    _noteController.text = data['note'] as String? ?? '';
    _photoPath = data['photoPath'] as String?;
    _updatePhotoPreview();
    _favorite = data['favorite'] as bool? ?? false;
    _difficulty = data['difficulty'] as String?;
    final draftCategory = data['category'] as String?;
    _category = _categories.contains(draftCategory) ? draftCategory : null;
    _mealTypes
      ..clear()
      ..addAll((data['mealTypes'] as List<Object?>?)?.cast<String>() ?? []);
    for (final raw in data['ingredients'] as List<Object?>? ?? const []) {
      final row = raw! as Map<String, dynamic>;
      final ingredient = _firstWhereOrNull(
        _catalog,
        (item) => item.id == row['id'],
      );
      if (ingredient == null) continue;
      _ingredients.add(
        _IngredientEntry(
          ingredient: ingredient,
          amount: row['amount'] as String? ?? '',
          unit: row['unit'] as String? ?? ingredient.defaultUnit,
          optional: row['optional'] as bool? ?? false,
          atTaste: row['atTaste'] as bool? ?? false,
          note: row['note'] as String? ?? '',
        )..addListener(_onChanged),
      );
    }
    for (final step in data['steps'] as List<Object?>? ?? const []) {
      _steps.add(_StepEntry(step! as String)..addListener(_onChanged));
    }
    if (mounted) setState(() => _dirty = true);
  }

  void _onChanged() {
    if (_loading) return;
    _dirty = true;
    _scheduleDraftSave();
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(_saveDraft());
    }
  }

  void _scheduleDraftSave() {
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 450), () {
      unawaited(_saveDraft());
    });
  }

  Future<void> _saveDraft() async {
    if (!_dirty) return;
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_draftKey, jsonEncode(_draftMap()));
    } on PlatformException {
      if (mounted) {
        AppToast.show(
          context,
          message: AppLocalizations.of(context)!.recipeSaveFailed,
          type: AppToastType.error,
        );
      }
    }
  }

  Map<String, Object?> _draftMap() => {
    'name': _nameController.text,
    'description': _descriptionController.text,
    'servings': _servingsController.text,
    'prep': _prepController.text,
    'cook': _cookController.text,
    'note': _noteController.text,
    'photoPath': _photoPath,
    'favorite': _favorite,
    'difficulty': _difficulty,
    'category': _category,
    'mealTypes': _mealTypes.toList(),
    'ingredients': _ingredients
        .map(
          (entry) => {
            'id': entry.ingredient.id,
            'amount': entry.amountController.text,
            'unit': entry.unit,
            'optional': entry.optional,
            'atTaste': entry.atTaste,
            'note': entry.noteController.text,
          },
        )
        .toList(),
    'steps': _steps.map((step) => step.controller.text).toList(),
  };

  Future<void> _searchIngredients(String value) async {
    final repository = ref.read(dishRepositoryProvider);
    final matches = await repository.findIngredientMatches(value);
    if (!mounted || _searchController.text != value) return;
    setState(() => _matches = matches);
  }

  Future<void> _addIngredient(CatalogIngredient ingredient) async {
    if (_ingredients.length >= 60) {
      unawaited(ref.read(soundEffectsProvider).play(AlacenaSound.error).catchError((_) {}));
      if (mounted) {
        AppToast.show(
          context,
          message: AppLocalizations.of(context)!.recipeIngredientLimit,
          type: AppToastType.error,
        );
      }
      return;
    }
    if (_ingredients.any((entry) => entry.ingredient.id == ingredient.id)) {
      _searchController.clear();
      setState(() => _matches = []);
      return;
    }
    unawaited(ref.read(soundEffectsProvider).play(AlacenaSound.click).catchError((_) {}));
    setState(() {
      _ingredients.add(
        _IngredientEntry(
          ingredient: ingredient,
          amount: '1',
          unit: ingredient.defaultUnit,
          note: '',
        )..addListener(_onChanged),
      );
      _matches = [];
      _searchController.clear();
      _dirty = true;
    });
    _scheduleDraftSave();
  }

  Future<void> _addUnknownIngredient() async {
    final name = sanitizeName(_searchController.text);
    if (name.isEmpty) return;
    final nameValidation = validateName(name);
    if (nameValidation.hasError) {
      unawaited(ref.read(soundEffectsProvider).play(AlacenaSound.error).catchError((_) {}));
      final strings = AppLocalizations.of(context)!;
      final message = switch (nameValidation.code) {
        InputValidationCode.nameRequired => strings.inputNameRequired,
        InputValidationCode.nameTooShort => strings.inputNameMin(2),
        InputValidationCode.nameTooLong => strings.inputNameMax(60),
        _ => strings.inputNameNeedsLetter,
      };
      AppToast.show(context, message: message, type: AppToastType.error);
      return;
    }
    final repository = ref.read(dishRepositoryProvider);
    final similar = await repository.findSimilarIngredients(name);
    if (similar.isNotEmpty && mounted) {
      final strings = AppLocalizations.of(context)!;
      final useExisting = await showAppConfirmDialog(
        context,
        title: strings.duplicateTitle,
        message: strings.recipeSimilarPrompt(similar.first.name),
        confirmLabel: similar.first.name,
        cancelLabel: strings.recipeCreateIngredient,
        confirmIcon: Icons.check_circle_outline,
        cancelIcon: Icons.add,
        variant: AppDialogVariant.info,
      );
      if (useExisting) {
        await _addIngredient(similar.first);
        return;
      }
    }
    if (!mounted) return;
    final strings = AppLocalizations.of(context)!;
    var category = _categories.last;
    var unit = 'unidad';
    var aliases = '';
    final created = await showDialog<CatalogIngredient?>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: appDialogShape(Theme.of(context)),
          icon: Center(
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.innovatechBlue.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.restaurant_outlined,
                color: AppTheme.innovatechBlue,
                size: 24,
              ),
            ),
          ),
          title: Text(
            strings.recipeCreateIngredient,
            textAlign: TextAlign.center,
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Chip(
                  avatar: const Icon(Icons.eco_outlined, size: 16),
                  label: Text(name),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: InputDecoration(
                    labelText: strings.category,
                    prefixIcon: const Icon(Icons.category_outlined),
                  ),
                  items: _categories
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: Text(_localizedCategory(strings, value)),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setDialogState(() => category = value);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: unit,
                  decoration: InputDecoration(
                    labelText: strings.recipeDefaultUnit,
                    prefixIcon: const Icon(Icons.straighten_outlined),
                  ),
                  items: supportedUnits
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: Text(
                            ExtL10n.of(strings.localeName).unitLabel(value),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setDialogState(() => unit = value);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: InputDecoration(
                    labelText: strings.recipeAliases,
                    prefixIcon: const Icon(Icons.label_outline),
                  ),
                  textCapitalization: TextCapitalization.words,
                  onChanged: (value) => aliases = value,
                ),
              ],
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close, size: 18),
              label: Text(strings.cancel),
            ),
            FilledButton.icon(
              onPressed: () async {
                final result = await repository.createUserIngredient(
                  name: name,
                  category: category,
                  defaultUnit: unit,
                  aliases: aliases
                      .split(',')
                      .map((alias) => alias.trim())
                      .where((alias) => alias.isNotEmpty)
                      .toList(),
                );
                if (context.mounted) Navigator.pop(context, result);
              },
              icon: const Icon(Icons.save_outlined, size: 18),
              label: Text(strings.save),
            ),
          ],
        ),
      ),
    );
    if (created != null && mounted) {
      _catalog = await repository.getIngredientCatalog();
      ref.invalidate(aliasesProvider);
      await _addIngredient(created);
    }
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final strings = AppLocalizations.of(context)!;
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );
    if (picked == null) return;
    final validation = await validatePhotoFile(File(picked.path));
    if (validation.hasError) {
      unawaited(ref.read(soundEffectsProvider).play(AlacenaSound.error).catchError((_) {}));
      if (!mounted) return;
      final message = switch (validation.code) {
        InputValidationCode.photoTooLarge => strings.inputPhotoTooLarge(
          validation.parameters['max']! as int,
        ),
        InputValidationCode.photoUnsupported => strings.inputPhotoUnsupported,
        _ => strings.inputPhotoUnreadable,
      };
      AppToast.show(context, message: message, type: AppToastType.error);
      return;
    }
    final directory = await getApplicationDocumentsDirectory();
    final folder = Directory(p.join(directory.path, 'recipe_photos'));
    await folder.create(recursive: true);
    final extension = p.extension(picked.path).isEmpty
        ? '.jpg'
        : p.extension(picked.path);
    final relativePath = p.join('recipe_photos', '${_uuid.v4()}$extension');
    await File(picked.path).copy(p.join(directory.path, relativePath));
    final previousPhoto = _photoPath;
    if (previousPhoto != null &&
        previousPhoto != _original?.photoPath &&
        _sessionTempPhotos.remove(previousPhoto)) {
      await _deleteStoredPhoto(previousPhoto);
    }
    _sessionTempPhotos.add(relativePath);
    if (!mounted) return;
    setState(() {
      _photoPath = relativePath;
      _updatePhotoPreview();
      _dirty = true;
    });
    _scheduleDraftSave();
    unawaited(ref.read(soundEffectsProvider).play(AlacenaSound.success).catchError((_) {}));
    AppToast.show(
      context,
      message: strings.photoSelected,
      type: AppToastType.success,
    );
  }

  Future<void> _deleteStoredPhoto(String? path) async {
    if (path == null || path.trim().isEmpty) return;
    try {
      final file = await resolveLocalImageFile(path);
      if (file != null && file.existsSync()) {
        await file.delete();
      }
    } catch (_) {}
  }

  Future<void> _choosePhoto() async {
    final strings = AppLocalizations.of(context)!;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(strings.chooseGallery),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text(strings.takePhoto),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source != null) await _pickPhoto(source);
  }

  void _updatePhotoPreview() {
    final path = _photoPath;
    _photoPreviewFuture = path == null ? null : resolveLocalImageFile(path);
  }

  Future<void> _save() async {
    final strings = AppLocalizations.of(context)!;
    final nameError = validateRecipeName(_nameController.text);
    final descriptionError = validateRecipeDescription(
      _descriptionController.text,
    );
    final noteError = validateRecipeNote(_noteController.text);
    final stepError =
        _steps.isEmpty ||
        _steps.any(
          (entry) => validateRecipeStep(entry.controller.text) != null,
        );
    if (nameError != null ||
        descriptionError != null ||
        noteError != null ||
        _ingredients.isEmpty ||
        stepError ||
        _mealTypes.isEmpty ||
        !_validOptionalInteger(_servingsController.text, 1, 100) ||
        !_validOptionalInteger(_prepController.text, 0, 1440) ||
        !_validOptionalInteger(_cookController.text, 0, 1440) ||
        !_validIngredientQuantities()) {
      unawaited(ref.read(soundEffectsProvider).play(AlacenaSound.error).catchError((_) {}));
      setState(() => _fieldError = strings.inputReviewFields);
      if (nameError != null) {
        _nameFieldKey.currentState?.validateAndFocus();
        final fieldContext = _nameFieldKey.currentContext;
        if (fieldContext != null) {
          unawaited(
            Scrollable.ensureVisible(
              fieldContext,
              duration: const Duration(milliseconds: 200),
              alignment: 0.18,
            ),
          );
        }
      }
      return;
    }
    bool hasDuplicate;
    try {
      hasDuplicate = await _hasNameDuplicate();
    } catch (_) {
      if (!mounted) return;
      AppToast.show(
        context,
        message: strings.recipeSaveFailed,
        type: AppToastType.error,
      );
      return;
    }
    if (hasDuplicate) {
      if (!mounted) return;
      final keep = await showAppConfirmDialog(
        context,
        title: strings.recipeNameDuplicate,
        message: strings.recipeNameDuplicatePrompt,
        confirmLabel: strings.save,
        cancelLabel: strings.cancel,
        confirmIcon: Icons.save_outlined,
        cancelIcon: Icons.close,
        variant: AppDialogVariant.warning,
      );
      if (keep != true) return;
    }
    setState(() {
      _saving = true;
      _fieldError = null;
    });
    try {
      final recipe = Dish(
        id: _original?.id ?? _uuid.v4(),
        source: 'user',
        name: sanitizeName(_nameController.text),
        meal: _mealTypes.first,
        mealTypes: _mealTypes.toList(),
        category: _category,
        description: sanitizeRecipeText(_descriptionController.text),
        photoPath: _photoPath,
        servings: _parseOptionalInt(_servingsController.text),
        prepMinutes: _parseOptionalInt(_prepController.text),
        cookMinutes: _parseOptionalInt(_cookController.text),
        difficulty: _difficulty,
        note: sanitizeRecipeText(_noteController.text),
        isFavorite: _favorite,
        ingredients: _ingredients.map(_toDishIngredient).toList(),
        steps: _steps
            .map((step) => sanitizeRecipeText(step.controller.text))
            .toList(),
      );
      await ref.read(dishRepositoryProvider).saveUserRecipe(recipe);
      final oldPhoto = _original?.photoPath;
      if (oldPhoto != null && oldPhoto != _photoPath) {
        await _deleteStoredPhoto(oldPhoto);
      }
      for (final temp in _sessionTempPhotos) {
        if (temp != _photoPath) {
          await _deleteStoredPhoto(temp);
        }
      }
      _sessionTempPhotos.clear();
      final preferences = await SharedPreferences.getInstance();
      _draftTimer?.cancel();
      await preferences.remove(_draftKey);
      if (!mounted) return;
      ref.invalidate(dishesProvider);
      ref.invalidate(suggestionInputsProvider);
      unawaited(ref.read(soundEffectsProvider).play(AlacenaSound.success).catchError((_) {}));
      AppToast.show(
        context,
        message: strings.recipeSaved,
        type: AppToastType.success,
      );
      Navigator.of(context).pop();
    } catch (_) {
      unawaited(ref.read(soundEffectsProvider).play(AlacenaSound.error).catchError((_) {}));
      if (!mounted) return;
      AppToast.show(
        context,
        message: strings.recipeSaveFailed,
        type: AppToastType.error,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<bool> _hasNameDuplicate() async {
    final normalized = _normalize(_nameController.text);
    final dishes = await ref.read(dishRepositoryProvider).getAll();
    return dishes.any(
      (dish) =>
          dish.isUserRecipe &&
          dish.id != _original?.id &&
          _normalize(dish.name) == normalized,
    );
  }

  bool _validIngredientQuantities() {
    for (final entry in _ingredients) {
      if (entry.atTaste) continue;
      if (validateQuantity(
        entry.amountController.text,
        unit: entry.unit,
      ).hasError) {
        return false;
      }
    }
    return true;
  }

  DishIngredient _toDishIngredient(_IngredientEntry entry) {
    final quantity = entry.atTaste
        ? null
        : double.parse(
            normalizeDecimalDigits(
              entry.amountController.text,
            ).trim().replaceAll(',', '.'),
          );
    final (baseAmount, baseUnit) = _baseQuantity(quantity, entry.unit);
    return DishIngredient(
      ingredientId: entry.ingredient.id,
      name: entry.ingredient.displayName(
        ref.read(preferencesProvider).locale.toString(),
      ),
      amount: quantity,
      unit: entry.unit,
      baseAmount: baseAmount,
      baseUnit: baseUnit,
      atTaste: entry.atTaste,
      optional: entry.optional,
      note: sanitizeRecipeText(entry.noteController.text),
    );
  }

  (double?, String?) _baseQuantity(double? amount, String unit) {
    if (amount == null) return (null, null);
    return switch (unit) {
      'kg' => (amount * 1000, 'g'),
      'l' => (amount * 1000, 'ml'),
      _ => (amount, unit),
    };
  }

  bool _validOptionalInteger(String value, int minimum, int maximum) =>
      value.trim().isEmpty ||
      validateIntegerRange(value, minimum, maximum).isValid;

  int? _parseOptionalInt(String value) => value.trim().isEmpty
      ? null
      : int.parse(normalizeDecimalDigits(value.trim()));

  String _normalize(String value) => value
      .toLowerCase()
      .trim()
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(RegExp(r'[áàä]'), 'a')
      .replaceAll(RegExp(r'[éèë]'), 'e')
      .replaceAll(RegExp(r'[íìï]'), 'i')
      .replaceAll(RegExp(r'[óòö]'), 'o')
      .replaceAll(RegExp(r'[úùü]'), 'u');

  Future<void> _leave() async {
    if (_dirty && mounted) {
      final strings = AppLocalizations.of(context)!;
      final discard = await showAppConfirmDialog(
        context,
        title: strings.recipeDiscardChanges,
        message: strings.recipeUnsavedQuestion,
        confirmLabel: strings.recipeDiscardChanges,
        cancelLabel: strings.cancel,
        confirmIcon: Icons.delete_outline,
        cancelIcon: Icons.close,
        variant: AppDialogVariant.destructive,
      );
      if (discard != true) return;
      for (final temp in _sessionTempPhotos) {
        if (temp != _original?.photoPath) {
          await _deleteStoredPhoto(temp);
        }
      }
      _sessionTempPhotos.clear();
      final preferences = await SharedPreferences.getInstance();
      _draftTimer?.cancel();
      await preferences.remove(_draftKey);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave());
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: strings.cancel,
            onPressed: _leave,
            icon: const Icon(Icons.arrow_back),
          ),
          title: Text(
            _original == null ? strings.newRecipe : strings.recipeEdit,
          ),
          actions: [
            IconButton(
              tooltip: strings.cancel,
              onPressed: _leave,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _loadError != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 40,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        strings.recipeLoadFailed,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            : SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 780),
                    child: SingleChildScrollView(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        16,
                        12,
                        16,
                        28,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _photoSection(strings),
                          const SizedBox(height: 16),
                          _basicFields(strings),
                          const SizedBox(height: 16),
                          _timingAndClassificationSection(strings),
                          const SizedBox(height: 16),
                          _ingredientSection(strings),
                          const SizedBox(height: 16),
                          _stepSection(strings),
                          const SizedBox(height: 16),
                          _noteField(strings),
                          if (_fieldError != null) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).colorScheme.errorContainer,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.error.withValues(alpha: 0.45),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.error_outline_rounded,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onErrorContainer,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      _fieldError!,
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onErrorContainer,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
        bottomNavigationBar: _loading || _loadError != null
            ? null
            : DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  border: Border(
                    top: BorderSide(
                      color: Theme.of(
                        context,
                      ).colorScheme.outlineVariant.withValues(alpha: 0.45),
                    ),
                  ),
                ),
                child: SafeArea(
                  minimum: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(strings.save),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _editorSectionCard({
    required IconData icon,
    required Color accent,
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: accent, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }

  Widget _photoSection(AppLocalizations strings) {
    final scheme = Theme.of(context).colorScheme;
    return _editorSectionCard(
      icon: Icons.photo_camera_outlined,
      accent: AppTheme.innovatechBlue,
      title: strings.addPhotoOptional,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FutureBuilder<File?>(
            future: _photoPreviewFuture,
            builder: (context, snapshot) {
              final file = snapshot.data;
              final hasValidPhoto =
                  _photoPath != null && file != null && file.existsSync();
              return Material(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: !hasValidPhoto
                      ? null
                      : () => showZoomableImageViewer(
                          context,
                          source: ImageViewerSource.file(file.path),
                          title: _nameController.text.trim().isEmpty
                              ? null
                              : _nameController.text.trim(),
                        ),
                  child: SizedBox(
                    height: 180,
                    width: double.infinity,
                    child: !hasValidPhoto
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.restaurant_menu_rounded,
                                size: 48,
                                color: scheme.primary.withValues(alpha: 0.72),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                strings.addPhotoOptional,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
                          )
                        : Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(file, fit: BoxFit.cover),
                              Positioned(
                                right: 10,
                                bottom: 10,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.56),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Padding(
                                    padding: EdgeInsets.all(6),
                                    child: Icon(
                                      Icons.zoom_in,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: _choosePhoto,
                icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                label: Text(strings.addPhoto),
              ),
              if (_photoPath != null)
                OutlinedButton.icon(
                  onPressed: () {
                    unawaited(ref.read(soundEffectsProvider).play(AlacenaSound.delete).catchError((_) {}));
                    final removed = _photoPath;
                    if (removed != null &&
                        removed != _original?.photoPath &&
                        _sessionTempPhotos.remove(removed)) {
                      unawaited(_deleteStoredPhoto(removed));
                    }
                    setState(() {
                      _photoPath = null;
                      _updatePhotoPreview();
                      _dirty = true;
                    });
                    _scheduleDraftSave();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: scheme.error,
                    side: BorderSide(color: scheme.error.withValues(alpha: 0.45)),
                  ),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: Text(strings.delete),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _basicFields(AppLocalizations strings) {
    final ext = ExtL10n.of(strings.localeName);
    return _editorSectionCard(
      icon: Icons.menu_book_outlined,
      accent: AppTheme.innovatechBlue,
      title: ext.tr('recipeBasicSectionTitle'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ValidatedTextField(
            key: _nameFieldKey,
            focusNode: _nameFocusNode,
            controller: _nameController,
            label: strings.itemName,
            semanticLabel: strings.recipeNameSemantic,
            textCapitalization: TextCapitalization.sentences,
            validator: (value) {
              final error = validateRecipeName(value);
              if (error == null) return ValidationResult.success;
              return switch (error.messageCode) {
                'required' => const ValidationResult.failure(
                  InputValidationCode.nameRequired,
                ),
                'tooShort' => const ValidationResult.failure(
                  InputValidationCode.nameTooShort,
                  parameters: {'min': 2},
                ),
                'tooLong' => const ValidationResult.failure(
                  InputValidationCode.nameTooLong,
                  parameters: {'max': 80},
                ),
                _ => const ValidationResult.failure(
                  InputValidationCode.nameNeedsLetter,
                ),
              };
            },
            errorText: (result) => switch (result.code) {
              InputValidationCode.nameRequired => strings.inputNameRequired,
              InputValidationCode.nameTooShort => strings.inputNameMin(
                result.parameters['min']! as int,
              ),
              InputValidationCode.nameTooLong => strings.inputNameMax(
                result.parameters['max']! as int,
              ),
              _ => strings.inputNameNeedsLetter,
            },
            counterLimit: 80,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descriptionController,
            minLines: 2,
            maxLines: 5,
            maxLength: 500,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: strings.dishDescriptionTitle,
              helperText: strings.recipeDescriptionLimit,
              prefixIcon: const Icon(Icons.notes_outlined),
              border: const OutlineInputBorder(),
              errorText:
                  validateRecipeDescription(_descriptionController.text) == null
                  ? null
                  : strings.recipeDescriptionLimit,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Text(
            strings.recipeMealTypes,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _mealOptions.map((meal) {
              final selected = _mealTypes.contains(meal);
              return FilterChip(
                label: Text(_localizedMeal(strings, meal)),
                selected: selected,
                onSelected: (value) {
                  setState(() {
                    if (value) {
                      if (meal == 'cualquier') _mealTypes.clear();
                      if (meal != 'cualquier') _mealTypes.remove('cualquier');
                      _mealTypes.add(meal);
                    } else {
                      _mealTypes.remove(meal);
                    }
                    _dirty = true;
                  });
                  _scheduleDraftSave();
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 4),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: Icon(
              _favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: _favorite ? Colors.redAccent : null,
            ),
            title: Text(strings.favoriteRecipe),
            value: _favorite,
            onChanged: (value) {
              setState(() {
                _favorite = value;
                _dirty = true;
              });
              _scheduleDraftSave();
            },
          ),
        ],
      ),
    );
  }

  Widget _timingAndClassificationSection(AppLocalizations strings) {
    final ext = ExtL10n.of(strings.localeName);
    return _editorSectionCard(
      icon: Icons.schedule_outlined,
      accent: const Color(0xFF00897B),
      title: ext.tr('recipeTimingSectionTitle'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _integerField(
                  controller: _servingsController,
                  label: strings.recipeServings,
                  icon: Icons.restaurant_outlined,
                  min: 1,
                  max: 100,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _integerField(
                  controller: _prepController,
                  label: strings.recipePrepTime,
                  icon: Icons.timer_outlined,
                  min: 0,
                  max: 1440,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _integerField(
            controller: _cookController,
            label: strings.recipeCookTime,
            icon: Icons.local_fire_department_outlined,
            min: 0,
            max: 1440,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String?>(
            initialValue: _category,
            decoration: InputDecoration(
              labelText: strings.category,
              prefixIcon: const Icon(Icons.category_outlined),
              border: const OutlineInputBorder(),
            ),
            items: [
              DropdownMenuItem<String?>(
                value: null,
                child: Text(strings.optionalIngredient),
              ),
              for (final category in _categories)
                DropdownMenuItem<String?>(
                  value: category,
                  child: Text(_localizedCategory(strings, category)),
                ),
            ],
            onChanged: (value) {
              setState(() {
                _category = value;
                _dirty = true;
              });
              _scheduleDraftSave();
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String?>(
            initialValue: _difficulty,
            decoration: InputDecoration(
              labelText: strings.recipeDifficulty,
              prefixIcon: const Icon(Icons.speed_outlined),
              border: const OutlineInputBorder(),
            ),
            items: [
              DropdownMenuItem<String?>(
                value: null,
                child: Text(strings.unitOptional),
              ),
              DropdownMenuItem<String?>(
                value: 'fácil',
                child: Text(strings.recipeEasy),
              ),
              DropdownMenuItem<String?>(
                value: 'media',
                child: Text(strings.recipeMedium),
              ),
              DropdownMenuItem<String?>(
                value: 'difícil',
                child: Text(strings.recipeHard),
              ),
            ],
            onChanged: (value) {
              setState(() {
                _difficulty = value;
                _dirty = true;
              });
              _scheduleDraftSave();
            },
          ),
        ],
      ),
    );
  }

  Widget _integerField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required int min,
    required int max,
  }) => TextField(
    controller: controller,
    keyboardType: TextInputType.number,
    inputFormatters: [QuantityInputFormatter()],
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: const OutlineInputBorder(),
      errorText:
          controller.text.trim().isNotEmpty &&
              !_validOptionalInteger(controller.text, min, max)
          ? AppLocalizations.of(context)!.inputIntegerRange(min, max)
          : null,
    ),
    onChanged: (_) => setState(() {}),
  );

  Widget _ingredientSection(AppLocalizations strings) {
    final scheme = Theme.of(context).colorScheme;
    return _editorSectionCard(
      icon: Icons.kitchen_outlined,
      accent: const Color(0xFF2E7D32),
      title: strings.dishIngredientsTitle,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF2E7D32).withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          '${_ingredients.length}',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: const Color(0xFF2E7D32),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: strings.recipeFindIngredient,
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_searchController.text.isNotEmpty)
                    IconButton(
                      tooltip: strings.close,
                      onPressed: () {
                        _searchController.clear();
                        _searchIngredients('');
                      },
                      icon: const Icon(Icons.close),
                    ),
                  IconButton(
                    tooltip: strings.recipeAddIngredient,
                    onPressed: _searchController.text.trim().isEmpty
                        ? null
                        : _addUnknownIngredient,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ),
            onChanged: _searchIngredients,
          ),
          if (_matches.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _matches
                  .map(
                    (ingredient) => ActionChip(
                      avatar: _ingredientAvatar(ingredient, size: 20),
                      label: Text(
                        ingredient.localizedName(
                          ref.watch(preferencesProvider).locale.toString(),
                        ),
                      ),
                      onPressed: () => _addIngredient(ingredient),
                    ),
                  )
                  .toList(),
            ),
          ],
          if (_searchController.text.trim().isNotEmpty && _matches.isEmpty) ...[
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.tonalIcon(
                onPressed: _addUnknownIngredient,
                icon: const Icon(Icons.add, size: 18),
                label: Text(strings.recipeCreateIngredient),
              ),
            ),
          ],
          if (_ingredients.isNotEmpty) const SizedBox(height: 8),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _ingredients.length,
            onReorderItem: (oldIndex, newIndex) {
              setState(() {
                final entry = _ingredients.removeAt(oldIndex);
                _ingredients.insert(newIndex, entry);
                _dirty = true;
              });
              _scheduleDraftSave();
            },
            itemBuilder: (context, index) {
              final entry = _ingredients[index];
              return Card(
                key: ValueKey(entry.ingredient.id),
                elevation: 0,
                color: scheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: scheme.outlineVariant.withValues(alpha: 0.4),
                  ),
                ),
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          ReorderableDragStartListener(
                            index: index,
                            child: const Padding(
                              padding: EdgeInsetsDirectional.only(end: 8),
                              child: Icon(Icons.drag_handle),
                            ),
                          ),
                          if (entry.ingredient.imageAsset != null &&
                              entry.ingredient.imageAsset!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(end: 8),
                              child: _ingredientAvatar(entry.ingredient),
                            ),
                          Expanded(
                            child: Text(
                              entry.ingredient.localizedName(
                                ref.watch(preferencesProvider).locale.toString(),
                              ),
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          IconButton(
                            tooltip: strings.moveUp,
                            visualDensity: VisualDensity.compact,
                            onPressed: index == 0
                                ? null
                                : () => _moveIngredient(index, -1),
                            icon: const Icon(Icons.arrow_upward, size: 18),
                          ),
                          IconButton(
                            tooltip: strings.moveDown,
                            visualDensity: VisualDensity.compact,
                            onPressed: index == _ingredients.length - 1
                                ? null
                                : () => _moveIngredient(index, 1),
                            icon: const Icon(Icons.arrow_downward, size: 18),
                          ),
                          IconButton(
                            tooltip: strings.delete,
                            visualDensity: VisualDensity.compact,
                            onPressed: () {
                              unawaited(ref.read(soundEffectsProvider).play(AlacenaSound.delete).catchError((_) {}));
                              setState(() {
                                _ingredients.removeAt(index).dispose();
                                _dirty = true;
                              });
                              _scheduleDraftSave();
                            },
                            icon: Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: scheme.error,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: entry.amountController,
                              enabled: !entry.atTaste,
                              keyboardType: const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              inputFormatters: [QuantityInputFormatter()],
                              decoration: InputDecoration(
                                labelText: strings.recipeIngredientQuantity,
                                prefixIcon: const Icon(
                                  Icons.scale_outlined,
                                  size: 18,
                                ),
                                border: const OutlineInputBorder(),
                                isDense: true,
                                errorText:
                                    !entry.atTaste &&
                                        (entry.amountController.text.isNotEmpty ||
                                            _fieldError != null) &&
                                        validateQuantity(
                                          entry.amountController.text,
                                          unit: entry.unit,
                                        ).hasError
                                    ? entry.amountController.text.trim().isEmpty
                                          ? strings.inputQuantityRequired
                                          : strings.inputQuantityInvalid
                                    : null,
                              ),
                              onChanged: (_) => _onChanged(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          DropdownButton<String>(
                            value: entry.unit,
                            items: supportedUnits
                                .map(
                                  (unit) => DropdownMenuItem(
                                    value: unit,
                                    child: Text(
                                      ExtL10n.of(
                                        strings.localeName,
                                      ).unitLabel(unit),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() => entry.unit = value);
                              _onChanged();
                            },
                          ),
                        ],
                      ),
                      CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(strings.recipeAtTaste),
                        value: entry.atTaste,
                        onChanged: (value) {
                          setState(() => entry.atTaste = value ?? false);
                          _onChanged();
                        },
                      ),
                      CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(strings.optionalIngredient),
                        value: entry.optional,
                        onChanged: (value) {
                          setState(() => entry.optional = value ?? false);
                          _onChanged();
                        },
                      ),
                      TextField(
                        controller: entry.noteController,
                        maxLength: 120,
                        minLines: 1,
                        maxLines: 2,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          labelText: strings.noteLabel,
                          helperText: strings.noteOptional,
                          prefixIcon: const Icon(
                            Icons.edit_note_outlined,
                            size: 18,
                          ),
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                        onChanged: (_) => _onChanged(),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _moveIngredient(int index, int delta) {
    setState(() {
      final moved = _ingredients.removeAt(index);
      _ingredients.insert(index + delta, moved);
      _dirty = true;
    });
    _scheduleDraftSave();
  }

  Widget _stepSection(AppLocalizations strings) {
    final scheme = Theme.of(context).colorScheme;
    return _editorSectionCard(
      icon: Icons.format_list_numbered_rounded,
      accent: const Color(0xFFE65100),
      title: strings.dishRecipeTitle,
      trailing: Tooltip(
        message: strings.recipeAddStep,
        child: FilledButton.tonalIcon(
          onPressed: _steps.length >= 50
              ? null
              : () {
                  unawaited(ref.read(soundEffectsProvider).play(AlacenaSound.click).catchError((_) {}));
                  setState(() {
                    _steps.add(_StepEntry('')..addListener(_onChanged));
                    _dirty = true;
                  });
                  _scheduleDraftSave();
                },
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            minimumSize: const Size(0, 36),
          ),
          icon: const Icon(Icons.add, size: 18),
          label: Text(strings.recipeAddStep),
        ),
      ),
      child: ReorderableListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _steps.length,
        onReorderItem: (oldIndex, newIndex) {
          setState(() {
            final step = _steps.removeAt(oldIndex);
            _steps.insert(newIndex, step);
            _dirty = true;
          });
          _scheduleDraftSave();
        },
        itemBuilder: (context, index) {
          final step = _steps[index];
          return Card(
            key: ValueKey(step.id),
            elevation: 0,
            color: scheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: scheme.outlineVariant.withValues(alpha: 0.4),
              ),
            ),
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ReorderableDragStartListener(
                    index: index,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                      child: Icon(Icons.drag_handle),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: CircleAvatar(
                      radius: 15,
                      backgroundColor: const Color(
                        0xFFE65100,
                      ).withValues(alpha: 0.14),
                      foregroundColor: const Color(0xFFE65100),
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(10, 4, 4, 4),
                      child: TextField(
                        controller: step.controller,
                        minLines: 1,
                        maxLines: 4,
                        maxLength: 500,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: strings.dishRecipeTitle,
                          border: const OutlineInputBorder(),
                          errorText: step.controller.text.trim().isEmpty
                              ? strings.recipeStepLimit
                              : null,
                        ),
                        onChanged: (_) => _onChanged(),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: strings.moveUp,
                        visualDensity: VisualDensity.compact,
                        onPressed:
                            index == 0 ? null : () => _moveStep(index, -1),
                        icon: const Icon(Icons.arrow_upward, size: 18),
                      ),
                      IconButton(
                        tooltip: strings.moveDown,
                        visualDensity: VisualDensity.compact,
                        onPressed: index == _steps.length - 1
                            ? null
                            : () => _moveStep(index, 1),
                        icon: const Icon(Icons.arrow_downward, size: 18),
                      ),
                      IconButton(
                        tooltip: strings.delete,
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          unawaited(ref.read(soundEffectsProvider).play(AlacenaSound.delete).catchError((_) {}));
                          setState(() {
                            _steps.removeAt(index).dispose();
                            _dirty = true;
                          });
                          _scheduleDraftSave();
                        },
                        icon: Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: scheme.error,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _moveStep(int index, int delta) {
    setState(() {
      final moved = _steps.removeAt(index);
      _steps.insert(index + delta, moved);
      _dirty = true;
    });
    _scheduleDraftSave();
  }

  Widget _noteField(AppLocalizations strings) => _editorSectionCard(
    icon: Icons.note_alt_outlined,
    accent: const Color(0xFF6A1B9A),
    title: strings.noteLabel,
    child: TextField(
      controller: _noteController,
      minLines: 2,
      maxLines: 5,
      maxLength: 1000,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: strings.noteLabel,
        helperText: strings.recipeNoteLimit,
        prefixIcon: const Icon(Icons.edit_note_outlined),
        border: const OutlineInputBorder(),
        errorText: validateRecipeNote(_noteController.text) == null
            ? null
            : strings.recipeNoteLimit,
      ),
      onChanged: (_) => setState(() {}),
    ),
  );

  String _localizedMeal(AppLocalizations strings, String meal) =>
      switch (meal) {
        'desayuno' => strings.recipeBreakfast,
        'almuerzo' => strings.recipeLunch,
        'cena' => strings.recipeDinner,
        _ => strings.recipeAnytime,
      };

  String _localizedCategory(AppLocalizations strings, String category) =>
      switch (category) {
        'víveres' => strings.categoryGroceries,
        'carnes' => strings.categoryMeat,
        'lácteos' => strings.categoryDairy,
        'granos' => strings.categoryGrains,
        'especias' => strings.categorySpices,
        'condimentos' => strings.categoryCondiments,
        'bebidas' => strings.categoryBeverages,
        'limpieza' => strings.categoryCleaning,
        _ => strings.categoryOther,
      };
}

Widget _ingredientAvatar(CatalogIngredient ingredient, {double size = 32}) {
  final asset = ingredient.imageAsset;
  if (asset != null && asset.isNotEmpty) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size),
      child: Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: (size * 3).round(),
        errorBuilder: (context, error, stack) => CircleAvatar(
          radius: size / 2,
          child: Icon(Icons.kitchen_outlined, size: size * 0.55),
        ),
      ),
    );
  }
  return CircleAvatar(
    radius: size / 2,
    child: Icon(Icons.kitchen_outlined, size: size * 0.55),
  );
}

class _IngredientEntry {
  _IngredientEntry({
    required this.ingredient,
    required String amount,
    required this.unit,
    this.optional = false,
    this.atTaste = false,
    required String note,
  }) : amountController = TextEditingController(text: amount),
       noteController = TextEditingController(text: note);

  final CatalogIngredient ingredient;
  final TextEditingController amountController;
  final TextEditingController noteController;
  String unit;
  bool optional;
  bool atTaste;

  void addListener(VoidCallback listener) {
    amountController.addListener(listener);
    noteController.addListener(listener);
  }

  void dispose() {
    amountController.dispose();
    noteController.dispose();
  }
}

class _StepEntry {
  _StepEntry(String text)
    : id = const Uuid().v4(),
      controller = TextEditingController(text: text);

  final String id;
  final TextEditingController controller;

  void addListener(VoidCallback listener) => controller.addListener(listener);
  void dispose() => controller.dispose();
}

T? _firstWhereOrNull<T>(Iterable<T> values, bool Function(T) test) {
  for (final value in values) {
    if (test(value)) return value;
  }
  return null;
}
