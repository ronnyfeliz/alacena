import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import 'core/theme/app_theme.dart';
import 'data/audio/sound_effects.dart';
import 'data/backup/backup_scheduler.dart';
import 'data/backup/backup_schedule.dart';
import 'data/backup/backup_service.dart';
import 'data/logging/local_error_logger.dart';
import 'data/media/photo_validator.dart';
import 'data/notifications/expiration_notifications.dart';
import 'data/notifications/notification_preferences.dart';
import 'domain/models.dart';
import 'domain/models/open_source_dependencies.dart';
import 'domain/models/smart_notification.dart';
import 'domain/services/food_categorizer.dart';
import 'domain/services/pairing_engine.dart';
import 'domain/services/pantry_filter.dart';
import 'domain/services/shopping_filter.dart';
import 'domain/services/suggestion_engine.dart';
import 'domain/repositories/repositories.dart';
import 'domain/validation/input_validation.dart';
import 'l10n/app_localizations.dart';
import 'l10n/ext_localizations.dart';
import 'l10n/locale_utils.dart';
import 'presentation/providers/app_providers.dart';
import 'presentation/providers/appliance_providers.dart';
import 'presentation/providers/smart_notification_providers.dart';
import 'presentation/screens/appliances_screen.dart';
import 'presentation/screens/recipe_editor_screen.dart';
import 'presentation/widgets/app_dialogs.dart';
import 'presentation/widgets/app_toast.dart';
import 'presentation/widgets/context_action_menu.dart';
import 'presentation/widgets/image_viewer_dialog.dart';
import 'presentation/widgets/innovatech_icon.dart';
import 'presentation/widgets/input_formatters.dart';
import 'presentation/widgets/settings_selector.dart';
import 'presentation/widgets/validated_text_field.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();
String? _pendingNotificationRoute;
bool _startupCompleted = false;

void _handleNotificationTap(String? payload) {
  final target = (payload ?? '').startsWith('shopping') ? '/shopping' : '/pantry';
  if (!_startupCompleted) {
    _pendingNotificationRoute = target;
    return;
  }
  _router.go(target);
}

final _router = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/startup',
  routes: [
    GoRoute(
      path: '/startup',
      builder: (context, state) => const StartupScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          _AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          navigatorKey: _shellNavigatorKey,
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/pantry',
              builder: (context, state) => const PantryScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/shopping',
              builder: (context, state) => const ShoppingScreen(),
            ),
            GoRoute(
              path: '/purchase-history',
              builder: (context, state) => const PurchaseHistoryScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/dishes',
              builder: (context, state) => const DishesScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/backups',
      builder: (context, state) => const BackupScreen(),
    ),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/notification-settings',
      builder: (context, state) => const NotificationSettingsScreen(),
    ),
    GoRoute(
      path: '/sound-settings',
      builder: (context, state) => const SoundSettingsScreen(),
    ),
    GoRoute(
      path: '/credits',
      builder: (context, state) => const CreditsScreen(),
    ),
    GoRoute(
      path: '/licenses',
      builder: (context, state) => const OpenSourceLicensesScreen(),
    ),
    GoRoute(
      path: '/legal-hub',
      builder: (context, state) => const LegalHubScreen(),
    ),
    GoRoute(
      path: '/ai-disclosure',
      builder: (context, state) => const AiDisclosureScreen(),
    ),
    GoRoute(
      path: '/quick-catalog',
      builder: (context, state) {
        final targetParam = state.uri.queryParameters['target'];
        return QuickCatalogScreen(
          initialTarget: targetParam == 'shopping'
              ? QuickCatalogTarget.shopping
              : QuickCatalogTarget.pantry,
        );
      },
    ),
    GoRoute(
      path: '/appliances',
      builder: (context, state) => const AppliancesScreen(),
    ),
    GoRoute(
      path: '/pantry-movements',
      builder: (context, state) => const PantryMovementsScreen(),
    ),
    GoRoute(
      path: '/recurring-purchases',
      builder: (context, state) => const RecurringPurchasesScreen(),
    ),
    GoRoute(
      path: '/purchase-stats',
      builder: (context, state) => const PurchaseStatsScreen(),
    ),
    GoRoute(
      path: '/recipes/new',
      builder: (context, state) => const RecipeEditorScreen(),
    ),
    GoRoute(
      path: '/recipes/:id/edit',
      builder: (context, state) =>
          RecipeEditorScreen(recipeId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/assumed-basics',
      builder: (context, state) => const AssumedBasicsScreen(),
    ),
    GoRoute(
      path: '/about',
      builder: (context, state) => const AboutAlacenaScreen(),
    ),
    GoRoute(
      path: '/innovatech',
      builder: (context, state) => const AboutInnovatechScreen(),
    ),
    GoRoute(path: '/faq', builder: (context, state) => const FaqScreen()),
    GoRoute(
      path: '/usage-guide',
      builder: (context, state) => const UsageGuideScreen(),
    ),
    GoRoute(
      path: '/contact-support',
      builder: (context, state) => const ContactSupportScreen(),
    ),
    GoRoute(
      path: '/terms',
      builder: (context, state) =>
          const LegalScreen(isPrivacy: false, owner: 'alacena'),
    ),
    GoRoute(
      path: '/terms-innovatech',
      builder: (context, state) =>
          const LegalScreen(isPrivacy: false, owner: 'innovatech'),
    ),
    GoRoute(
      path: '/privacy',
      builder: (context, state) =>
          const LegalScreen(isPrivacy: true, owner: 'alacena'),
    ),
    GoRoute(
      path: '/privacy-innovatech',
      builder: (context, state) =>
          const LegalScreen(isPrivacy: true, owner: 'innovatech'),
    ),
  ],
);

void retryAppNavigation() => _router.go('/home');

class AlacenaApp extends ConsumerWidget {
  const AlacenaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(preferencesProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: preferences.themeMode,
      locale: preferences.locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: _router,
    );
  }
}

class _AppShell extends StatelessWidget {
  const _AppShell({required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  void _handleBack(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    final branchNavigator =
        navigationShell.shellRouteContext.navigatorKey.currentState;
    if (branchNavigator != null && branchNavigator.canPop()) {
      branchNavigator.pop();
      return;
    }
    if (navigationShell.currentIndex != 0) {
      navigationShell.goBranch(0, initialLocation: true);
      return;
    }
    SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final isWide = MediaQuery.sizeOf(context).width >= 840;
    final destinations = [
      (
        icon: Image.asset(
          'assets/branding/alacena_icon.png',
          width: 24,
          height: 24,
          cacheWidth: 48,
          semanticLabel: null,
        ),
        selectedIcon: Image.asset(
          'assets/branding/alacena_icon.png',
          width: 24,
          height: 24,
          cacheWidth: 48,
          semanticLabel: null,
        ),
        label: strings.home,
      ),
      (
        icon: const Icon(Icons.kitchen_outlined),
        selectedIcon: const Icon(Icons.kitchen),
        label: strings.pantry,
      ),
      (
        icon: const Icon(Icons.shopping_basket_outlined),
        selectedIcon: const Icon(Icons.shopping_basket),
        label: strings.shopping,
      ),
      (
        icon: const Icon(Icons.restaurant_menu_outlined),
        selectedIcon: const Icon(Icons.restaurant_menu),
        label: strings.dishes,
      ),
    ];

    void onSelect(int index) {
      if (index != navigationShell.currentIndex) {
        playContextSound(context, AlacenaSound.click);
      }
      navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      );
    }

    final bodyContent = isWide
        ? Row(
            children: [
              NavigationRail(
                selectedIndex: navigationShell.currentIndex,
                onDestinationSelected: onSelect,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final d in destinations)
                    NavigationRailDestination(
                      icon: d.icon,
                      selectedIcon: d.selectedIcon,
                      label: Text(d.label),
                    ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1080),
                    child: navigationShell,
                  ),
                ),
              ),
            ],
          )
        : navigationShell;

    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBack(context);
      },
      child: Scaffold(
        body: bodyContent,
        bottomNavigationBar: isWide
            ? null
            : NavigationBar(
                selectedIndex: navigationShell.currentIndex,
                onDestinationSelected: onSelect,
                destinations: [
                  for (final d in destinations)
                    NavigationDestination(
                      icon: d.icon,
                      selectedIcon: d.selectedIcon,
                      label: d.label,
                    ),
                ],
              ),
      ),
    );
  }
}

class StartupScreen extends ConsumerStatefulWidget {
  const StartupScreen({super.key});

  @override
  ConsumerState<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends ConsumerState<StartupScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 720),
    );
    _fade = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );
    _scale = Tween<double>(begin: 0.92, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );
    unawaited(_animationController.forward());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_playOpeningSound());
        unawaited(ref.read(appDatabaseProvider).ensureSeeded());
        unawaited(_initializeNotifications());
      }
    });
    Future<void>.delayed(const Duration(milliseconds: 1200), () {
      _startupCompleted = true;
      final target = _pendingNotificationRoute ?? '/home';
      _pendingNotificationRoute = null;
      if (mounted) context.go(target);
    });
  }

  Future<void> _initializeNotifications() async {
    try {
      final strings = AppLocalizations.of(context);
      final ext = strings == null ? null : ExtL10n.of(strings.localeName);
      await ExpirationNotifications.instance.initialize(
        onNotificationTap: _handleNotificationTap,
        expirationChannelName: strings?.expirationChannelName ?? 'Vencimientos',
        expirationChannelDescription:
            strings?.expirationChannelDescription ??
            'Avisos locales sobre fechas de vencimiento.',
        stockChannelName:
            ext?.tr('stockAlertsChannelName') ?? 'Alertas de inventario',
        stockChannelDescription:
            ext?.tr('stockAlertsChannelDesc') ??
            'Avisos locales cuando un producto se marca como agotado.',
      );
    } catch (error, stackTrace) {
      await LocalErrorLogger.record(error, stackTrace);
    }
  }

  Future<void> _playOpeningSound() async {
    try {
      await ref.read(soundEffectsProvider).initialize();
      await ref.read(soundEffectsProvider).play(AlacenaSound.open);
    } catch (error, stackTrace) {
      await LocalErrorLogger.record(error, stackTrace);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/branding/alacena_icon.png',
                      width: 168,
                      height: 168,
                      fit: BoxFit.contain,
                      cacheWidth: 672,
                      filterQuality: FilterQuality.high,
                      semanticLabel: AppLocalizations.of(context)!.appName,
                    ),
                    const SizedBox(height: 20),
                    Image.asset(
                      'assets/branding/alacena_banner.png',
                      width: 320,
                      height: 96,
                      fit: BoxFit.contain,
                      cacheWidth: 1280,
                      filterQuality: FilterQuality.high,
                    ),
                    const SizedBox(height: 24),
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    const _InnovatechCredit(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final ext = ExtL10n.of(strings.localeName);
    final info = _localizedLines(
      strings.infoCopy,
      _InfoCopy.values.length,
      'infoCopy',
    );
    final theme = Theme.of(context);
    final numberFormat = NumberFormat.decimalPattern(strings.localeName);

    final pantryItems =
        ref.watch(pantryItemsProvider).asData?.value ?? const <PantryItem>[];
    final shoppingItems =
        ref.watch(shoppingItemsProvider).asData?.value ??
        const <ShoppingItem>[];
    final ownedAppliances = ref.watch(userAppliancesProvider);
    final notifications = ref.watch(smartNotificationsProvider);
    final suggestionInputs = ref.watch(suggestionInputsProvider).asData?.value;

    final now = DateTime.now();
    final expiringSoonCount = filterPantryItems(
      items: pantryItems,
      criteria: const PantryFilterCriteria(
        expirationFilters: {
          PantryExpirationFilter.expiringSoon,
          PantryExpirationFilter.expired,
        },
      ),
      categoryLabelBuilder: (c) => _categoryLabel(strings, c),
      now: now,
    ).length;
    final unreadCount = notifications.where((n) => !n.isRead).length;
    final applianceCount = ownedAppliances.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );

    DishMatch? featuredDish;
    if (suggestionInputs != null) {
      final completeDishes = suggestionInputs.dishes
          .where((d) => !d.isPendingCompletion)
          .toList(growable: false);
      if (completeDishes.isNotEmpty) {
        final engine = ref.read(suggestionEngineProvider);
        final pantryNames = [
          ...suggestionInputs.pantryItems.map((item) => item.name),
          ...suggestionInputs.assumedBasics
              .where((basic) => basic.enabled)
              .map((basic) => basic.name),
        ];
        var matches = engine.rank(
          dishes: completeDishes,
          pantryNames: pantryNames,
          aliases: suggestionInputs.aliases,
          at: now,
        );
        if (matches.isEmpty) {
          matches = engine.rank(
            dishes: completeDishes,
            pantryNames: pantryNames,
            aliases: suggestionInputs.aliases,
            at: now,
            includeAllMeals: true,
          );
        }
        final favoriteIds = completeDishes
            .where((d) => d.isFavorite)
            .map((d) => d.id)
            .toSet();
        featuredDish = engine.pickIdeal(matches, favoriteIds: favoriteIds);
      }
    }

    final matchLocale = ExtL10n.normalizeLocale(strings.localeName);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const InnovatechIcon(size: 22),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                strings.appName,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          _NotificationCenterButton(
            onPressed: () {
              _playSound(ref, AlacenaSound.click);
              context.push('/notifications');
            },
          ),
          IconButton(
            tooltip: strings.settings,
            onPressed: () {
              _playSound(ref, AlacenaSound.click);
              context.push('/settings');
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 880),
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 28),
            children: [
              Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.black,
                      AppTheme.innovatechDark,
                      AppTheme.innovatechDarkSurface,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppTheme.innovatechCyan.withValues(alpha: 0.42),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Stack(
                      children: [
                        Image.asset(
                          'assets/branding/alacena_banner.png',
                          height: 158,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          cacheWidth: 1000,
                        ),
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.10),
                                  AppTheme.innovatechDark.withValues(
                                    alpha: 0.92,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        PositionedDirectional(
                          bottom: 12,
                          start: 16,
                          end: 16,
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.94),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Image.asset(
                                  'assets/branding/alacena_logo.png',
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.contain,
                                  cacheWidth: 144,
                                  semanticLabel:
                                      info[_InfoCopy.logoSemanticLabel.index],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      strings.freeOffline,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      strings.homeSummary(
                                        numberFormat.format(pantryItems.length),
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _HomeHeroBadge(
                            icon: Icons.kitchen_outlined,
                            label:
                                '${strings.pantry}: ${numberFormat.format(pantryItems.length)}',
                            color: AppTheme.avocado,
                            onTap: () {
                              _playSound(ref, AlacenaSound.click);
                              context.go('/pantry');
                            },
                          ),
                          _HomeHeroBadge(
                            icon: Icons.shopping_basket_outlined,
                            label:
                                '${strings.shopping}: ${numberFormat.format(shoppingItems.length)}',
                            color: AppTheme.innovatechCyan,
                            onTap: () {
                              _playSound(ref, AlacenaSound.click);
                              context.go('/shopping');
                            },
                          ),
                          if (expiringSoonCount > 0)
                            _HomeHeroBadge(
                              icon: Icons.schedule_rounded,
                              label: ext.tr('homeExpiringSoon', {
                                'count': expiringSoonCount,
                              }),
                              color: AppTheme.mango,
                              onTap: () {
                                _playSound(ref, AlacenaSound.click);
                                context.go('/pantry');
                              },
                            ),
                          if (unreadCount > 0)
                            _HomeHeroBadge(
                              icon: Icons.notifications_active_outlined,
                              label:
                                  '${strings.notifications}: ${numberFormat.format(unreadCount)}',
                              color: AppTheme.terracotta,
                              onTap: () {
                                _playSound(ref, AlacenaSound.click);
                                context.push('/notifications');
                              },
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 520;
                  final cardWidth = wide
                      ? (constraints.maxWidth - 12) / 2
                      : constraints.maxWidth;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: cardWidth,
                        child: _HomeStatCard(
                          icon: Icons.kitchen_outlined,
                          accent: AppTheme.avocado,
                          title: strings.pantry,
                          count: pantryItems.length,
                          metricLabel: ext.tr('homeItemsCount', {
                            'count': numberFormat.format(pantryItems.length),
                          }),
                          detail: strings.pantryDescription,
                          badgeText: expiringSoonCount > 0
                              ? ext.tr('homeExpiringSoon', {
                                  'count': expiringSoonCount,
                                })
                              : null,
                          badgeColor: AppTheme.mango,
                          onTap: () {
                            _playSound(ref, AlacenaSound.click);
                            context.go('/pantry');
                          },
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _HomeStatCard(
                          icon: Icons.shopping_basket_outlined,
                          accent: AppTheme.innovatechBlue,
                          title: strings.shopping,
                          count: shoppingItems.length,
                          metricLabel: ext.tr('homeItemsCount', {
                            'count': numberFormat.format(shoppingItems.length),
                          }),
                          detail: strings.shoppingDescription,
                          onTap: () {
                            _playSound(ref, AlacenaSound.click);
                            context.go('/shopping');
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 14),
              Card(
                key: const ValueKey('home_featured_dish_card'),
                clipBehavior: Clip.antiAlias,
                color: theme.brightness == Brightness.dark
                    ? AppTheme.innovatechDarkSurface
                    : AppTheme.cream,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: AppTheme.mango.withValues(alpha: 0.65),
                  ),
                ),
                child: InkWell(
                  onTap: () {
                    _playSound(ref, AlacenaSound.click);
                    context.go('/dishes');
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: featuredDish != null
                        ? Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: _dishImageWidget(
                                  featuredDish.dish,
                                  height: 68,
                                  width: 68,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.auto_awesome,
                                          size: 16,
                                          color: AppTheme.mango,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            ext.tr('homeFeaturedDish'),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.labelMedium
                                                ?.copyWith(
                                                  color: theme.brightness ==
                                                          Brightness.dark
                                                      ? AppTheme.mango
                                                      : AppTheme.coffee,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      featuredDish.dish.localizedName(
                                        matchLocale,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppTheme.avocado.withValues(
                                              alpha: 0.16,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Text(
                                            ext.tr('homeReadyPercent', {
                                              'percent': featuredDish.percent,
                                            }),
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                                  color: AppTheme.avocado,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            strings.randomDish,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.labelMedium
                                                ?.copyWith(
                                                  color: theme
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.chevron_right),
                            ],
                          )
                        : Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: AppTheme.mango,
                                foregroundColor: AppTheme.coffee,
                                child: const Icon(Icons.restaurant),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      strings.randomDish,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      strings.dishIdeasDescription,
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right),
                            ],
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                ext.tr('homeQuickActions'),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 520;
                  final tileWidth = wide
                      ? (constraints.maxWidth - 10) / 2
                      : constraints.maxWidth;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      SizedBox(
                        width: tileWidth,
                        child: _HomeQuickActionTile(
                          icon: Icons.bolt_rounded,
                          accent: AppTheme.innovatechCyan,
                          title: strings.quickRegistration,
                          subtitle: '${strings.pantry} · ${strings.shopping}',
                          onTap: () {
                            _playSound(ref, AlacenaSound.click);
                            context.push('/quick-catalog');
                          },
                        ),
                      ),
                      SizedBox(
                        width: tileWidth,
                        child: _HomeQuickActionTile(
                          icon: Icons.blender_outlined,
                          accent: AppTheme.innovatechBlue,
                          title: strings.appliancesTitle,
                          subtitle: strings.appliancesDescription,
                          count: applianceCount,
                          onTap: () {
                            _playSound(ref, AlacenaSound.click);
                            context.push('/appliances');
                          },
                        ),
                      ),
                      SizedBox(
                        width: tileWidth,
                        child: _HomeQuickActionTile(
                          icon: Icons.insights_outlined,
                          accent: AppTheme.avocado,
                          title: ext.tr('purchaseStatistics'),
                          subtitle: ext.tr('movements'),
                          onTap: () {
                            _playSound(ref, AlacenaSound.click);
                            context.push('/purchase-stats');
                          },
                        ),
                      ),
                      SizedBox(
                        width: tileWidth,
                        child: _HomeQuickActionTile(
                          icon: Icons.info_outline,
                          accent: AppTheme.mango,
                          title: strings.aboutAlacena,
                          subtitle: strings.informationDescription,
                          onTap: () {
                            _playSound(ref, AlacenaSound.click);
                            context.push('/about');
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),
              const _InnovatechCredit(),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeHeroBadge extends StatelessWidget {
  const _HomeHeroBadge({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeStatCard extends StatelessWidget {
  const _HomeStatCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.count,
    required this.metricLabel,
    required this.detail,
    required this.onTap,
    this.badgeText,
    this.badgeColor,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final int count;
  final String metricLabel;
  final String detail;
  final String? badgeText;
  final Color? badgeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: accent.withValues(alpha: 0.14),
                    foregroundColor: accent,
                    child: Icon(icon, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  CountBadge(count: count, color: accent),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                metricLabel,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                detail,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (badgeText != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: (badgeColor ?? accent).withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badgeText!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.brightness == Brightness.dark
                          ? (badgeColor ?? accent)
                          : AppTheme.coffee,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeQuickActionTile extends StatelessWidget {
  const _HomeQuickActionTile({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.count,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 19,
                backgroundColor: accent.withValues(alpha: 0.14),
                foregroundColor: accent,
                child: Icon(icon, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (count != null && count! > 0) ...[
                const SizedBox(width: 6),
                CountBadge(count: count!, color: accent),
              ],
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class CountBadge extends StatelessWidget {
  const CountBadge({
    super.key,
    required this.count,
    this.color,
    this.size = 20,
  });
  final int count;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final bg = color ?? Theme.of(context).colorScheme.primary;
    final fg = ThemeData.estimateBrightnessForColor(bg) == Brightness.dark
        ? Colors.white
        : Colors.black87;
    return Semantics(
      label: '$count',
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Container(
          constraints: BoxConstraints(minWidth: size, minHeight: size),
          padding: const EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              count > 99 ? '99+' : '$count',
              style: TextStyle(
                color: fg,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                height: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationCenterButton extends ConsumerWidget {
  const _NotificationCenterButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final notificationSettings = ref.watch(notificationPreferencesProvider);
    final settings = notificationSettings.asData?.value;
    final showCount = settings?.showsInternally ?? true;
    final notifications = ref.watch(smartNotificationsProvider);
    final unreadCount = showCount
        ? notifications.where((n) => !n.isRead).length
        : 0;
    return IconButton(
      tooltip: strings.notifications,
      onPressed: onPressed,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.notifications_outlined),
          if (showCount && unreadCount > 0)
            PositionedDirectional(
              top: -4,
              end: -6,
              child: CountBadge(
                count: unreadCount,
                color: AppTheme.mango,
                size: 18,
              ),
            ),
        ],
      ),
    );
  }
}

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  SmartNotificationCategory? _selectedCategory;

  String _categoryLabel(SmartNotificationCategory cat, ExtL10n ext) =>
      ext.smartNotificationCategory(cat);

  IconData _categoryIcon(SmartNotificationCategory cat) => switch (cat) {
    SmartNotificationCategory.expiration => Icons.event_busy_outlined,
    SmartNotificationCategory.outOfStock => Icons.remove_shopping_cart_outlined,
    SmartNotificationCategory.lowStock => Icons.inventory_2_outlined,
    SmartNotificationCategory.shoppingList => Icons.shopping_basket_outlined,
    SmartNotificationCategory.habits => Icons.insights_outlined,
    SmartNotificationCategory.personalized => Icons.auto_awesome_outlined,
    SmartNotificationCategory.backups => Icons.backup_outlined,
    SmartNotificationCategory.system => Icons.info_outline,
  };

  Color _priorityColor(
    BuildContext context,
    SmartNotificationPriority priority,
  ) => switch (priority) {
    SmartNotificationPriority.high => Theme.of(context).colorScheme.error,
    SmartNotificationPriority.warning => AppTheme.terracotta,
    SmartNotificationPriority.info => AppTheme.avocado,
  };

  void _navigateForAction(
    BuildContext context,
    SmartNotificationAction? action,
  ) {
    if (action == null) return;
    switch (action) {
      case SmartNotificationAction.openPantry:
        context.go('/pantry');
      case SmartNotificationAction.openShopping:
        context.go('/shopping');
      case SmartNotificationAction.openBackups:
        context.push('/backups');
      case SmartNotificationAction.openDishes:
        context.go('/dishes');
    }
  }

  Future<bool> _confirmNotificationDeletion(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String message,
    required String cancelLabel,
    required String confirmLabel,
  }) => showAppConfirmDialog(
    context,
    title: title,
    message: message,
    cancelLabel: cancelLabel,
    confirmLabel: confirmLabel,
    variant: AppDialogVariant.destructive,
    icon: icon,
    confirmIcon: Icons.delete_outline_rounded,
  );

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final ext = ExtL10n.of(strings.localeName);
    final notificationSettings = ref.watch(notificationPreferencesProvider);
    final allNotifications = ref.watch(
      smartNotificationsForLocaleProvider(strings.localeName),
    );
    final unreadIds = allNotifications
        .where((n) => !n.isRead)
        .map((n) => n.id)
        .toList();
    final filtered = _selectedCategory == null
        ? allNotifications
        : allNotifications
              .where((n) => n.category == _selectedCategory)
              .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.notifications),
        actions: [
          if (unreadIds.isNotEmpty)
            IconButton(
              key: const ValueKey('mark_all_notifications_read'),
              tooltip: ext.tr('markAllAsRead'),
              icon: const Icon(Icons.done_all),
              onPressed: () {
                ref.read(notificationInboxProvider.notifier).markAllRead(
                  unreadIds,
                );
                _playSound(ref, AlacenaSound.success);
                _showActionFeedback(
                  context,
                  ext.tr('allMarkedAsRead'),
                );
              },
            ),
          if (allNotifications.isNotEmpty)
            IconButton(
              key: const ValueKey('clear_all_notifications_btn'),
              tooltip: ext.tr('deleteAllNotificationsTitle'),
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () async {
                final confirmed = await _confirmNotificationDeletion(
                  context,
                  icon: Icons.warning_amber_rounded,
                  title: ext.tr('deleteAllNotificationsTitle'),
                  message: ext.tr('deleteAllNotificationsConfirm'),
                  cancelLabel: strings.cancel,
                  confirmLabel: ext.tr('confirmDeleteAllBtn'),
                );
                if (!confirmed || !context.mounted) return;
                await ref
                    .read(notificationInboxProvider.notifier)
                    .dismissAll(allNotifications.map((n) => n.id));
                if (!context.mounted) return;
                _playSound(ref, AlacenaSound.delete);
                _showActionFeedback(
                  context,
                  ext.tr('allNotificationsDeletedToast'),
                  type: AppToastType.deleted,
                );
              },
            ),
          IconButton(
            tooltip: strings.settings,
            icon: const Icon(Icons.tune_outlined),
            onPressed: () {
              _playSound(ref, AlacenaSound.click);
              context.push('/notification-settings');
            },
          ),
        ],
      ),
      body: notificationSettings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _ErrorMessage(
          error: error,
          stackTrace: stackTrace,
          onRetry: () => ref.invalidate(notificationPreferencesProvider),
        ),
        data: (settings) {
          if (!settings.showsInternally) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  ext.tr('notifCenterDisabledHint'),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return Column(
            children: [
              if (allNotifications.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Row(
                    children: [
                      Text(
                        ext.tr('notifUnreadLabel'),
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      CountBadge(
                        key: const ValueKey('notif_unread_counter'),
                        count: unreadIds.length,
                        color: unreadIds.isEmpty
                            ? AppTheme.avocado
                            : AppTheme.mango,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        key: const ValueKey('notif_filter_all'),
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(strings.allFilter),
                            const SizedBox(width: 6),
                            CountBadge(
                              count: allNotifications.length,
                              color: AppTheme.avocado,
                              size: 20,
                            ),
                          ],
                        ),
                        selected: _selectedCategory == null,
                        onSelected: (_) {
                          _playSound(ref, AlacenaSound.click);
                          setState(() => _selectedCategory = null);
                        },
                      ),
                    ),
                    for (final cat in SmartNotificationCategory.values)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          key: ValueKey('notif_filter_${cat.name}'),
                          label: Text(_categoryLabel(cat, ext)),
                          selected: _selectedCategory == cat,
                          onSelected: (_) {
                            _playSound(ref, AlacenaSound.click);
                            setState(() => _selectedCategory = cat);
                          },
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.notifications_none, size: 56),
                              const SizedBox(height: 12),
                              Text(
                                strings.noPendingNotifications,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          final theme = Theme.of(context);
                          final color = _priorityColor(context, item.priority);
                          final timestamp = DateFormat.yMMMd(
                            strings.localeName,
                          ).add_jm().format(item.createdAt.toLocal());
                          final isRead = item.isRead;
                          return Card(
                            key: ValueKey('smart_notif_${item.id}'),
                            elevation: isRead ? 0 : 1.5,
                            clipBehavior: Clip.antiAlias,
                            color: isRead
                                ? theme.colorScheme.surfaceContainerLowest
                                : Color.alphaBlend(
                                    color.withValues(alpha: 0.045),
                                    theme.colorScheme.surfaceContainerLow,
                                  ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                color: isRead
                                    ? theme.colorScheme.outlineVariant
                                          .withValues(alpha: 0.4)
                                    : color.withValues(alpha: 0.42),
                                width: isRead ? 1 : 1.2,
                              ),
                            ),
                            child: InkWell(
                              onTap: () {
                                _playSound(ref, AlacenaSound.click);
                                ref
                                    .read(notificationInboxProvider.notifier)
                                    .markRead(item.id);
                                _navigateForAction(context, item.action);
                              },
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  12,
                                  6,
                                  12,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: CircleAvatar(
                                        backgroundColor: color.withValues(
                                          alpha: isRead ? 0.08 : 0.16,
                                        ),
                                        child: Icon(
                                          _categoryIcon(item.category),
                                          color: isRead
                                              ? color.withValues(alpha: 0.58)
                                              : color,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Row(
                                            children: [
                                              if (!isRead) ...[
                                                Container(
                                                  key: ValueKey(
                                                    'notif_unread_dot_${item.id}',
                                                  ),
                                                  width: 8,
                                                  height: 8,
                                                  decoration: BoxDecoration(
                                                    color: color,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                              ],
                                              Expanded(
                                                child: Text(
                                                  item.title,
                                                  style: theme
                                                      .textTheme
                                                      .titleSmall
                                                      ?.copyWith(
                                                        fontWeight: isRead
                                                            ? FontWeight.w500
                                                            : FontWeight.w800,
                                                        color: isRead
                                                            ? theme
                                                                  .colorScheme
                                                                  .onSurfaceVariant
                                                            : theme
                                                                  .colorScheme
                                                                  .onSurface,
                                                      ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            item.message,
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                                  color: isRead
                                                      ? theme
                                                            .colorScheme
                                                            .onSurfaceVariant
                                                      : theme
                                                            .colorScheme
                                                            .onSurface,
                                                ),
                                          ),
                                          const SizedBox(height: 8),
                                          Wrap(
                                            spacing: 10,
                                            runSpacing: 6,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            alignment:
                                                WrapAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                '${_categoryLabel(item.category, ext)} · $timestamp',
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                      color: theme
                                                          .colorScheme
                                                          .onSurfaceVariant,
                                                    ),
                                              ),
                                              if (!isRead)
                                                TextButton.icon(
                                                  key: ValueKey(
                                                    'notif_mark_read_${item.id}',
                                                  ),
                                                  style: TextButton.styleFrom(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 10,
                                                          vertical: 4,
                                                        ),
                                                    minimumSize: const Size(
                                                      0,
                                                      32,
                                                    ),
                                                    tapTargetSize:
                                                        MaterialTapTargetSize
                                                            .shrinkWrap,
                                                    backgroundColor: AppTheme
                                                        .innovatechBlue
                                                        .withValues(alpha: 0.1),
                                                    foregroundColor:
                                                        AppTheme.innovatechBlue,
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            999,
                                                          ),
                                                    ),
                                                  ),
                                                  icon: const Icon(
                                                    Icons.done_rounded,
                                                    size: 16,
                                                  ),
                                                  label: Text(
                                                    ext.tr('markAsRead'),
                                                    style: theme
                                                        .textTheme
                                                        .labelMedium
                                                        ?.copyWith(
                                                          color: AppTheme
                                                              .innovatechBlue,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                  ),
                                                  onPressed: () {
                                                    _playSound(
                                                      ref,
                                                      AlacenaSound.click,
                                                    );
                                                    ref
                                                        .read(
                                                          notificationInboxProvider
                                                              .notifier,
                                                        )
                                                        .markRead(item.id);
                                                  },
                                                )
                                              else
                                                Container(
                                                  key: ValueKey(
                                                    'notif_read_badge_${item.id}',
                                                  ),
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 3,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: AppTheme.avocado
                                                        .withValues(
                                                          alpha: 0.12,
                                                        ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          999,
                                                        ),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      const Icon(
                                                        Icons.done_all_rounded,
                                                        size: 14,
                                                        color: AppTheme.avocado,
                                                      ),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        ext.tr(
                                                          'notificationReadLabel',
                                                        ),
                                                        style: theme
                                                            .textTheme
                                                            .labelSmall
                                                            ?.copyWith(
                                                              color: AppTheme
                                                                  .avocado,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      key: ValueKey('notif_delete_${item.id}'),
                                      tooltip: strings.delete,
                                      icon: const Icon(Icons.close, size: 18),
                                      onPressed: () async {
                                        final confirmed =
                                            await _confirmNotificationDeletion(
                                              context,
                                              icon: Icons.delete_outline,
                                              title: ext.tr(
                                                'deleteNotificationTitle',
                                              ),
                                              message: ext.tr(
                                                'deleteNotificationConfirm',
                                                {'title': item.title},
                                              ),
                                              cancelLabel: strings.cancel,
                                              confirmLabel: strings.delete,
                                            );
                                        if (!confirmed || !context.mounted) {
                                          return;
                                        }
                                        await ref
                                            .read(
                                              notificationInboxProvider
                                                  .notifier,
                                            )
                                            .dismiss(item.id);
                                        if (!context.mounted) return;
                                        _playSound(ref, AlacenaSound.delete);
                                        _showActionFeedback(
                                          context,
                                          ext.tr('notificationDeletedToast'),
                                          type: AppToastType.deleted,
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

Future<bool> _confirmItemDeletion(BuildContext context, String itemName) {
  final strings = AppLocalizations.of(context)!;
  final ext = ExtL10n.of(strings.localeName);
  return showAppConfirmDialog(
    context,
    title: strings.delete,
    message: ext.tr('deleteItemConfirmBody'),
    highlightText: itemName,
    cancelLabel: strings.cancel,
    confirmLabel: strings.delete,
    variant: AppDialogVariant.destructive,
  );
}

void _showActionFeedback(
  BuildContext context,
  String message, {
  AppToastType type = AppToastType.success,
}) {
  AppToast.show(context, message: message, type: type);
}

String _inputValidationText(AppLocalizations strings, ValidationResult result) {
  final parameters = result.parameters;
  final code = result.code;
  if (code == null) return '';
  return switch (code) {
    InputValidationCode.nameRequired => strings.inputNameRequired,
    InputValidationCode.nameTooShort => strings.inputNameMin(
      parameters['min']! as int,
    ),
    InputValidationCode.nameTooLong => strings.inputNameMax(
      parameters['max']! as int,
    ),
    InputValidationCode.nameNeedsLetter => strings.inputNameNeedsLetter,
    InputValidationCode.quantityRequired => strings.inputQuantityRequired,
    InputValidationCode.quantityInvalid => strings.inputQuantityInvalid,
    InputValidationCode.quantityPositive => strings.inputQuantityPositive,
    InputValidationCode.quantityTooLarge => strings.inputQuantityMax(
      parameters['max']! as int,
    ),
    InputValidationCode.quantityPrecision => strings.inputQuantityPrecision(
      parameters['n']! as int,
    ),
    InputValidationCode.unitRequired => strings.inputUnitRequired,
    InputValidationCode.unitUnsupported => strings.inputUnitUnsupported(
      parameters['unit']! as String,
    ),
    InputValidationCode.dateTooFar => strings.inputDateTooFar,
    InputValidationCode.expired => strings.inputExpiredWarning,
    InputValidationCode.integerOutOfRange => strings.inputIntegerRange(
      parameters['min']! as int,
      parameters['max']! as int,
    ),
    InputValidationCode.photoUnsupported => strings.inputPhotoUnsupported,
    InputValidationCode.photoTooLarge => strings.inputPhotoTooLarge(
      parameters['max']! as int,
    ),
    InputValidationCode.photoUnreadable => strings.inputPhotoUnreadable,
    InputValidationCode.noteTooLong => strings.noteTooLong(
      parameters['max']! as int,
    ),
  };
}

enum _DuplicateChoice { sum, separate, cancel }

Future<_DuplicateChoice> _askDuplicateChoice(
  BuildContext context,
  String name,
) async {
  final strings = AppLocalizations.of(context)!;
  return await showDialog<_DuplicateChoice>(
        context: context,
        builder: (dialogContext) {
          final theme = Theme.of(dialogContext);
          return AlertDialog(
            shape: appDialogShape(
              theme,
              accentBorder: AppTheme.innovatechBlue.withValues(alpha: 0.35),
            ),
            icon: Center(
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.innovatechBlue.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.content_copy_outlined,
                  color: AppTheme.innovatechBlue,
                  size: 24,
                ),
              ),
            ),
            title: Text(
              strings.duplicateTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            content: Text(
              name,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            actions: [
              TextButton.icon(
                onPressed: () =>
                    Navigator.pop(dialogContext, _DuplicateChoice.cancel),
                icon: const Icon(Icons.close),
                label: Text(strings.cancel),
              ),
              TextButton.icon(
                onPressed: () =>
                    Navigator.pop(dialogContext, _DuplicateChoice.separate),
                icon: const Icon(Icons.copy_outlined),
                label: Text(strings.duplicateSeparate),
              ),
              FilledButton.icon(
                onPressed: () =>
                    Navigator.pop(dialogContext, _DuplicateChoice.sum),
                icon: const Icon(Icons.add),
                label: Text(strings.duplicateSum),
              ),
            ],
          );
        },
      ) ??
      _DuplicateChoice.cancel;
}

Future<void> _showPhotoError(
  BuildContext context,
  Object error,
  StackTrace stackTrace,
) async {
  await LocalErrorLogger.record(error, stackTrace);
  if (!context.mounted) return;
  final strings = AppLocalizations.of(context)!;
  final permissionDenied =
      error is PlatformException &&
      (error.code.toLowerCase().contains('permission') ||
          error.code.toLowerCase().contains('access_denied'));
  if (!permissionDenied) {
    _showActionFeedback(
      context,
      strings.loadingFailed('ALA-PHOTO-001'),
      type: AppToastType.error,
    );
    return;
  }
  final openSettings = await showAppConfirmDialog(
    context,
    title: strings.openSettings,
    message: strings.inputPhotoPermission,
    cancelLabel: strings.cancel,
    confirmLabel: strings.openSettings,
    variant: AppDialogVariant.warning,
    icon: Icons.no_photography_outlined,
    confirmIcon: Icons.settings_outlined,
  );
  if (openSettings && !await openAppSettings() && context.mounted) {
    _showActionFeedback(
      context,
      strings.loadingFailed('ALA-PHOTO-002'),
      type: AppToastType.error,
    );
  }
}


const _pantryCategoryOrder = <String>[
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

class PantryScreen extends ConsumerStatefulWidget {
  const PantryScreen({super.key});

  @override
  ConsumerState<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends ConsumerState<PantryScreen> {
  final _searchController = TextEditingController();
  var _criteria = const PantryFilterCriteria();
  var _filtersExpanded = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _playSound(ref, AlacenaSound.click);
    _searchController.clear();
    setState(() => _criteria = _criteria.copyWith(query: ''));
  }

  void _clearFilters() {
    _playSound(ref, AlacenaSound.click);
    setState(() => _criteria = _criteria.clearFilters());
  }

  void _clearAllCriteria() {
    _playSound(ref, AlacenaSound.click);
    _searchController.clear();
    setState(() {
      _criteria = _criteria.clearAll();
      _filtersExpanded = false;
    });
  }

  void _toggleCategory(String category) {
    _playSound(ref, AlacenaSound.click);
    final key = category.toLowerCase();
    final updated = Set<String>.from(_criteria.categories);
    if (!updated.add(key)) updated.remove(key);
    setState(() => _criteria = _criteria.copyWith(categories: updated));
  }

  void _toggleExpiration(PantryExpirationFilter filter) {
    _playSound(ref, AlacenaSound.click);
    final updated = Set<PantryExpirationFilter>.from(
      _criteria.expirationFilters,
    );
    if (!updated.add(filter)) updated.remove(filter);
    setState(() => _criteria = _criteria.copyWith(expirationFilters: updated));
  }

  void _toggleQuantity(PantryQuantityFilter filter) {
    _playSound(ref, AlacenaSound.click);
    final updated = Set<PantryQuantityFilter>.from(_criteria.quantityFilters);
    if (!updated.add(filter)) updated.remove(filter);
    setState(() => _criteria = _criteria.copyWith(quantityFilters: updated));
  }

  void _toggleLocation(String locationKey) {
    _playSound(ref, AlacenaSound.click);
    final updated = Set<String>.from(_criteria.locations);
    if (!updated.add(locationKey)) updated.remove(locationKey);
    setState(() => _criteria = _criteria.copyWith(locations: updated));
  }

  List<String> _availableCategories(List<PantryItem> items) {
    final present = <String>{
      for (final item in items) item.category.toLowerCase(),
      ..._criteria.categories,
    }.toList();
    present.sort((a, b) {
      final ia = _pantryCategoryOrder.indexOf(a);
      final ib = _pantryCategoryOrder.indexOf(b);
      if (ia != -1 || ib != -1) {
        return (ia == -1 ? 999 : ia).compareTo(ib == -1 ? 999 : ib);
      }
      return a.compareTo(b);
    });
    return present;
  }

  Map<String, String> _availableLocations(List<PantryItem> items) {
    final locations = <String, String>{};
    for (final item in items) {
      final trimmed = item.location?.trim();
      if (trimmed == null || trimmed.isEmpty) continue;
      locations.putIfAbsent(trimmed.toLowerCase(), () => trimmed);
    }
    for (final selected in _criteria.locations) {
      locations.putIfAbsent(selected, () => selected);
    }
    final entries = locations.entries.toList()
      ..sort((a, b) => a.value.toLowerCase().compareTo(b.value.toLowerCase()));
    return {for (final e in entries) e.key: e.value};
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final items = ref.watch(pantryItemsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.pantry),
        actions: [
          IconButton(
            tooltip: strings.quickRegistration,
            onPressed: () {
              _playSound(ref, AlacenaSound.click);
              context.push('/quick-catalog');
            },
            icon: const Icon(Icons.playlist_add_check_outlined),
          ),
          IconButton(
            tooltip: strings.settings,
            onPressed: () {
              _playSound(ref, AlacenaSound.click);
              context.push('/settings');
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'pantry-add-fab',
        onPressed: () {
          _playSound(ref, AlacenaSound.click);
          _showPantryDialog(context, ref);
        },
        icon: const Icon(Icons.add),
        label: Text(strings.addItem),
      ),
      body: items.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _ErrorMessage(
          error: error,
          stackTrace: stack,
          onRetry: () => ref.invalidate(pantryItemsProvider),
        ),
        data: (values) {
          final filtered = filterPantryItems(
            items: values,
            criteria: _criteria,
            categoryLabelBuilder: (category) =>
                _categoryLabel(strings, category),
          );
          final categories = _availableCategories(values);
          final locations = _availableLocations(values);

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.rule_folder_outlined),
                          title: Text(
                            ExtL10n.of(strings.localeName).tr('assumedBasics'),
                          ),
                          subtitle: Text(
                            ExtL10n.of(
                              strings.localeName,
                            ).tr('assumedBasicsSubtitle'),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            _playSound(ref, AlacenaSound.click);
                            context.push('/assumed-basics');
                          },
                        ),
                      ),
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.swap_horiz),
                          title: Text(
                            ExtL10n.of(strings.localeName).tr('movements'),
                          ),
                          subtitle: Text(
                            ExtL10n.of(
                              strings.localeName,
                            ).tr('movementsSubtitle'),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            _playSound(ref, AlacenaSound.click);
                            context.push('/pantry-movements');
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      _PantrySummaryBar(
                        totalCount: values.length,
                        filteredCount: filtered.length,
                        isFiltered: _criteria.isActive,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: strings.pantrySearchHint,
                          prefixIcon: const Icon(Icons.search),
                          isDense: true,
                          suffixIcon: _criteria.hasQuery
                              ? IconButton(
                                  tooltip: strings.clearSearch,
                                  onPressed: _clearSearch,
                                  icon: const Icon(Icons.close),
                                )
                              : null,
                        ),
                        onChanged: (value) => setState(
                          () => _criteria = _criteria.copyWith(query: value),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          FilterChip(
                            avatar: const Icon(Icons.tune, size: 18),
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(strings.filtersLabel),
                                if (_criteria.hasFilters) ...[
                                  const SizedBox(width: 6),
                                  CountBadge(
                                    count: _criteria.activeFilterCount,
                                    color: AppTheme.terracotta,
                                    size: 20,
                                  ),
                                ],
                              ],
                            ),
                            selected: _filtersExpanded || _criteria.hasFilters,
                            onSelected: (_) {
                              _playSound(ref, AlacenaSound.click);
                              setState(
                                () => _filtersExpanded = !_filtersExpanded,
                              );
                            },
                          ),
                          if (_criteria.hasFilters)
                            ActionChip(
                              avatar: const Icon(
                                Icons.filter_alt_off_outlined,
                                size: 18,
                              ),
                              label: Text(strings.clearFilters),
                              onPressed: _clearFilters,
                            ),
                          if (!_filtersExpanded && _criteria.hasFilters) ...[
                            for (final category in _criteria.categories)
                              InputChip(
                                label: Text(_categoryLabel(strings, category)),
                                onDeleted: () => _toggleCategory(category),
                              ),
                            for (final exp in _criteria.expirationFilters)
                              InputChip(
                                label: Text(_expirationFilterLabel(strings, exp)),
                                onDeleted: () => _toggleExpiration(exp),
                              ),
                            for (final qty in _criteria.quantityFilters)
                              InputChip(
                                label: Text(_quantityFilterLabel(strings, qty)),
                                onDeleted: () => _toggleQuantity(qty),
                              ),
                            for (final loc in _criteria.locations)
                              InputChip(
                                label: Text(locations[loc] ?? loc),
                                onDeleted: () => _toggleLocation(loc),
                              ),
                          ],
                        ],
                      ),
                      if (_filtersExpanded)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: _PantryFilterPanel(
                            criteria: _criteria,
                            categories: categories,
                            locations: locations,
                            onToggleCategory: _toggleCategory,
                            onToggleExpiration: _toggleExpiration,
                            onToggleQuantity: _toggleQuantity,
                            onToggleLocation: _toggleLocation,
                            onClearFilters: _clearFilters,
                          ),
                        ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              if (values.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(child: Text(strings.emptyPantry)),
                  ),
                )
              else if (filtered.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 96),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off_outlined,
                          size: 48,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          strings.noFilterResults,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        FilledButton.tonalIcon(
                          onPressed: _clearAllCriteria,
                          icon: const Icon(Icons.filter_alt_off_outlined),
                          label: Text(strings.clearFilters),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Builder(
                  builder: (context) {
                    final catalog =
                        ref.watch(ingredientCatalogProvider).asData?.value ??
                        const <CatalogIngredient>[];
                    final fallbackAssetByName = <String, String>{
                      for (final ing in catalog)
                        if ((ing.imageAsset ?? '').trim().isNotEmpty)
                          normalizePantrySearchText(ing.name):
                              ing.imageAsset!.trim(),
                    };
                    return SliverPadding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        12,
                        0,
                        12,
                        88,
                      ),
                      sliver: SliverList.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final pantryItem = filtered[index];
                          final hasExplicit =
                              (pantryItem.imageAsset ?? '').trim().isNotEmpty;
                          final resolvedAsset = hasExplicit
                              ? pantryItem.imageAsset
                              : fallbackAssetByName[normalizePantrySearchText(
                                  pantryItem.name,
                                )];
                          return _PantryItemCard(
                            item: pantryItem,
                            resolvedImageAsset: resolvedAsset,
                            onTap: () => _showPantryItemDetails(
                              context,
                              ref,
                              item: pantryItem,
                            ),
                            onDelete: () =>
                                _deletePantryItem(context, ref, pantryItem),
                            onLongPress: () => _showPantryItemContextMenu(
                              context,
                              ref,
                              pantryItem,
                            ),
                            onSecondaryTap: (pos) => _showPantryItemContextMenu(
                              context,
                              ref,
                              pantryItem,
                              globalPosition: pos,
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}

final Set<String> _inFlightOutOfStockIds = <String>{};

/// Synchronizes internal notification records and native Android notifications
/// only after a confirmed Pantry persistence operation.
/// Returns true if an out-of-stock notification transition was newly emitted.
bool _isNewOutOfStockTransition(
  WidgetRef ref, {
  required PantryItem? previous,
  required PantryItem saved,
}) {
  final wasOutOfStock =
      previous != null && previous.quantity != null && previous.quantity! <= 0;
  final isNowOutOfStock = saved.quantity != null && saved.quantity! <= 0;
  if (wasOutOfStock || !isNowOutOfStock) return false;
  final alreadyActive = ref
      .read(notificationInboxProvider)
      .outOfStockEvents
      .any((e) => e.itemId == saved.id && e.isActiveCycle);
  return !alreadyActive;
}

Future<bool> _handleConfirmedPantryStockTransition(
  WidgetRef ref, {
  required PantryItem? previous,
  required PantryItem saved,
  required AppLocalizations strings,
}) async {
  final wasOutOfStock =
      previous != null && previous.quantity != null && previous.quantity! <= 0;
  final isNowOutOfStock = saved.quantity != null && saved.quantity! <= 0;
  final inbox = ref.read(notificationInboxProvider.notifier);

  if (wasOutOfStock && !isNowOutOfStock) {
    await inbox.markRestocked(saved.id);
    return false;
  }

  if (!wasOutOfStock && isNowOutOfStock) {
    final event = await inbox.recordOutOfStock(
      itemId: saved.id,
      itemName: saved.name,
    );
    if (event == null) return false;

    final ext = ExtL10n.of(strings.localeName);
    final prefs = await NotificationPreferences.load();
    if (prefs.showsSystem && prefs.lowStock) {
      unawaited(
        ExpirationNotifications.instance
            .showOutOfStockNotification(
              itemId: saved.id,
              itemName: saved.name,
              title: ext.tr('productOutOfStockTitle'),
              body: ext.tr('productOutOfStockMessage', {'name': saved.name}),
              channelName: ext.tr('stockAlertsChannelName'),
              channelDescription: ext.tr('stockAlertsChannelDesc'),
            )
            .catchError((_) => false),
      );
    }
    return true;
  }

  return false;
}

Future<void> _deletePantryItem(
  BuildContext context,
  WidgetRef ref,
  PantryItem item,
) async {
  final strings = AppLocalizations.of(context)!;
  if (!await _confirmItemDeletion(context, item.name) || !context.mounted) {
    return;
  }
  try {
    await ref.read(pantryRepositoryProvider).delete(item.id);
  } catch (error, stackTrace) {
    _playSound(ref, AlacenaSound.error);
    if (context.mounted) {
      _showActionFeedback(
        context,
        strings.toastActionFailed,
        type: AppToastType.error,
      );
    }
    unawaited(LocalErrorLogger.record(error, stackTrace));
    return;
  }
  unawaited(ref.read(notificationInboxProvider.notifier).markRestocked(item.id));
  if (item.expiresAt != null) {
    try {
      await ExpirationNotifications.instance.cancel(item.id);
    } catch (error, stackTrace) {
      debugPrint('Could not cancel expiration notification: $error\n$stackTrace');
    }
  }
  ref.invalidate(pantryItemsProvider);
  ref.invalidate(suggestionInputsProvider);
  if (!context.mounted) return;
  _showActionFeedback(
    context,
    strings.toastPantryDeleted,
    type: AppToastType.deleted,
  );
  _playSound(ref, AlacenaSound.delete);
}

Future<void> _showQuickQuantityDialog(
  BuildContext context,
  WidgetRef ref,
  PantryItem item,
) async {
  final strings = AppLocalizations.of(context)!;
  final controller = TextEditingController(
    text: item.quantity == null
        ? ''
        : NumberFormat.decimalPattern(strings.localeName).format(item.quantity),
  );
  var transitionedOutOfStock = false;
  final navigator = Navigator.of(context, rootNavigator: true);
  final dialogRoute = DialogRoute<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      shape: appDialogShape(Theme.of(dialogContext)),
      icon: Center(
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppTheme.innovatechBlue.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.edit_outlined,
            color: AppTheme.innovatechBlue,
            size: 24,
          ),
        ),
      ),
      title: Text(strings.contextEditQuantity, textAlign: TextAlign.center),
      content: TextField(
        controller: controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: strings.quantity,
          suffixText: ExtL10n.of(
            strings.localeName,
          ).unitLabel(item.unit ?? ''),
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          icon: const Icon(Icons.close, size: 18),
          label: Text(strings.cancel),
        ),
        FilledButton.icon(
          onPressed: () async {
            final normalized = controller.text.trim().replaceAll(',', '.');
            final parsed = double.tryParse(normalized);
            if (parsed == null || parsed < 0) {
              _playSound(ref, AlacenaSound.error);
              _showActionFeedback(
                dialogContext,
                strings.inputQuantityInvalid,
                type: AppToastType.error,
              );
              return;
            }
            try {
              final updatedItem = PantryItem(
                id: item.id,
                name: item.name,
                category: item.category,
                quantity: parsed,
                unit: item.unit,
                location: item.location,
                expiresAt: item.expiresAt,
                photoPath: item.photoPath,
                imageAsset: item.imageAsset,
                ingredientId: item.ingredientId,
                isAssumed: item.isAssumed,
                note: item.note,
              );
              await ref.read(pantryRepositoryProvider).save(updatedItem);
              transitionedOutOfStock = _isNewOutOfStockTransition(
                ref,
                previous: item,
                saved: updatedItem,
              );
              unawaited(
                _handleConfirmedPantryStockTransition(
                  ref,
                  previous: item,
                  saved: updatedItem,
                  strings: strings,
                ),
              );
              ref.invalidate(pantryItemsProvider);
              ref.invalidate(suggestionInputsProvider);
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop(true);
              }
            } catch (error, stackTrace) {
              _playSound(ref, AlacenaSound.error);
              if (dialogContext.mounted) {
                _showActionFeedback(
                  dialogContext,
                  strings.toastActionFailed,
                  type: AppToastType.error,
                );
              }
              unawaited(LocalErrorLogger.record(error, stackTrace));
            }
          },
          icon: const Icon(Icons.save_outlined, size: 18),
          label: Text(strings.save),
        ),
      ],
    ),
  );
  final saved = await navigator.push<bool>(dialogRoute);
  if (saved == true && context.mounted) {
    _playSound(
      ref,
      transitionedOutOfStock ? AlacenaSound.notification : AlacenaSound.success,
    );
    _showActionFeedback(
      context,
      transitionedOutOfStock
          ? strings.toastMarkedOutOfStock
          : strings.toastChangesSaved,
    );
  }
  await dialogRoute.completed;
  controller.dispose();
}

Future<void> _showPantryItemContextMenu(
  BuildContext context,
  WidgetRef ref,
  PantryItem item, {
  Offset? globalPosition,
}) async {
  final strings = AppLocalizations.of(context)!;
  final subtitleParts = <String>[
    _categoryLabel(strings, item.category),
    if (item.quantity != null)
      '${NumberFormat.decimalPattern(strings.localeName).format(item.quantity)} ${ExtL10n.of(strings.localeName).unitLabel(item.unit ?? '')}'
          .trim(),
  ];
  await showContextActionMenu(
    context,
    title: item.name,
    subtitle: subtitleParts.join(' · '),
    globalPosition: globalPosition,
    actions: [
      ContextMenuAction(
        id: 'view_details',
        label: strings.contextViewDetails,
        icon: Icons.visibility_outlined,
        onSelected: () => _showPantryItemDetails(context, ref, item: item),
      ),
      ContextMenuAction(
        id: 'edit_quantity',
        label: strings.contextEditQuantity,
        icon: Icons.exposure_outlined,
        onSelected: () => _showQuickQuantityDialog(context, ref, item),
      ),
      ContextMenuAction(
        id: 'update_info',
        label: strings.contextUpdateInfo,
        icon: Icons.edit_outlined,
        onSelected: () => _showPantryDialog(context, ref, item: item),
      ),
      ContextMenuAction(
        id: 'mark_out_of_stock',
        label: strings.contextMarkOutOfStock,
        icon: Icons.remove_shopping_cart_outlined,
        onSelected: () async {
          if (!_inFlightOutOfStockIds.add(item.id)) return;
          try {
            final safeUnit = (item.unit ?? '').trim().isEmpty
                ? 'unidad'
                : item.unit;
            final updatedItem = PantryItem(
              id: item.id,
              name: item.name,
              category: item.category,
              quantity: 0,
              unit: safeUnit,
              location: item.location,
              expiresAt: item.expiresAt,
              photoPath: item.photoPath,
              imageAsset: item.imageAsset,
              ingredientId: item.ingredientId,
              isAssumed: item.isAssumed,
              note: item.note,
            );
            await ref.read(pantryRepositoryProvider).save(updatedItem);
            final emitted = _isNewOutOfStockTransition(
              ref,
              previous: item,
              saved: updatedItem,
            );
            unawaited(
              _handleConfirmedPantryStockTransition(
                ref,
                previous: item,
                saved: updatedItem,
                strings: strings,
              ),
            );
            ref.invalidate(pantryItemsProvider);
            ref.invalidate(suggestionInputsProvider);
            _playSound(
              ref,
              emitted ? AlacenaSound.notification : AlacenaSound.success,
            );
            if (context.mounted) {
              _showActionFeedback(context, strings.toastMarkedOutOfStock);
            }
          } catch (error, stackTrace) {
            _playSound(ref, AlacenaSound.error);
            if (context.mounted) {
              _showActionFeedback(
                context,
                strings.toastActionFailed,
                type: AppToastType.error,
              );
            }
            unawaited(LocalErrorLogger.record(error, stackTrace));
          } finally {
            _inFlightOutOfStockIds.remove(item.id);
          }
        },
      ),
      ContextMenuAction(
        id: 'add_to_shopping',
        label: strings.contextAddToShopping,
        icon: Icons.add_shopping_cart_outlined,
        onSelected: () async {
          try {
            await ref.read(shoppingRepositoryProvider).add(
                  ShoppingItem(
                    id: '',
                    name: item.name,
                    quantity: 1,
                    unit: (item.unit ?? '').trim().isEmpty
                        ? 'unidad'
                        : item.unit,
                    photoPath: item.photoPath,
                    imageAsset: item.imageAsset,
                    ingredientId: item.ingredientId,
                  ),
                );
            ref.invalidate(shoppingItemsProvider);
            _playSound(ref, AlacenaSound.success);
            if (context.mounted) {
              _showActionFeedback(
                context,
                ExtL10n.of(strings.localeName).tr('quickAddedToShoppingToast'),
              );
            }
          } catch (error, stackTrace) {
            _playSound(ref, AlacenaSound.error);
            await LocalErrorLogger.record(error, stackTrace);
            if (context.mounted) {
              _showActionFeedback(
                context,
                strings.toastActionFailed,
                type: AppToastType.error,
              );
            }
          }
        },
      ),
      ContextMenuAction(
        id: 'delete',
        label: strings.delete,
        icon: Icons.delete_outline,
        isDestructive: true,
        onSelected: () => _deletePantryItem(context, ref, item),
      ),
    ],
  );
}

class _PantryItemCard extends StatelessWidget {
  const _PantryItemCard({
    required this.item,
    required this.onTap,
    required this.onDelete,
    this.resolvedImageAsset,
    this.onLongPress,
    this.onSecondaryTap,
  });

  final PantryItem item;
  final String? resolvedImageAsset;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback? onLongPress;
  final void Function(Offset globalPosition)? onSecondaryTap;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final effectiveImageAsset = resolvedImageAsset ?? item.imageAsset;
    final imageSource = resolveItemImageSource(
      photoPath: item.photoPath,
      imageAsset: effectiveImageAsset,
    );
    final leadingAvatar = _itemImageLeading(
      photoPath: item.photoPath,
      imageAsset: effectiveImageAsset,
      fallbackIcon: Icons.restaurant,
      size: 48,
    );
    final tile = Card(
      child: ListTile(
        leading: imageSource == null
            ? leadingAvatar
            : Semantics(
                button: true,
                label: strings.viewPhoto,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showZoomableImageViewer(
                    context,
                    source: imageSource,
                    title: item.name,
                  ),
                  child: leadingAvatar,
                ),
              ),
        title: Row(
          children: [
            Expanded(child: Text(item.name)),
            if (item.quantity != null && item.quantity! <= 0)
              Container(
                margin: const EdgeInsetsDirectional.only(start: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.error.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).colorScheme.error.withValues(alpha: 0.32),
                  ),
                ),
                child: Text(
                  strings.quantityOut,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              [
                _categoryLabel(strings, item.category),
                if (item.quantity != null)
                  '${NumberFormat.decimalPattern(strings.localeName).format(item.quantity)} ${ExtL10n.of(strings.localeName).unitLabel(item.unit ?? '')}'
                      .trim(),
                if (item.location?.isNotEmpty == true) item.location!,
                if (item.expiresAt != null)
                  strings.expirationDate(
                    DateFormat.yMd(strings.localeName).format(item.expiresAt!),
                  ),
              ].join(' · '),
            ),
            if (item.note != null) _noteLine(item.note!),
          ],
        ),
        trailing: IconButton(
          tooltip: strings.delete,
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
        ),
        onTap: onTap,
        onLongPress: onLongPress,
      ),
    );
    if (onSecondaryTap == null) return tile;
    return ContextMenuRegion(
      onSecondaryTap: onSecondaryTap!,
      child: tile,
    );
  }
}

class _PantrySummaryBar extends StatelessWidget {
  const _PantrySummaryBar({
    required this.totalCount,
    required this.filteredCount,
    required this.isFiltered,
  });

  final int totalCount;
  final int filteredCount;
  final bool isFiltered;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final totalLabel = totalCount == 1
        ? strings.pantrySingleProduct
        : strings.pantryMultipleProducts(totalCount);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Wrap(
          spacing: 10,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    totalLabel,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            if (isFiltered)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  strings.pantryFilteredCount(filteredCount, totalCount),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PantryFilterPanel extends StatelessWidget {
  const _PantryFilterPanel({
    required this.criteria,
    required this.categories,
    required this.locations,
    required this.onToggleCategory,
    required this.onToggleExpiration,
    required this.onToggleQuantity,
    required this.onToggleLocation,
    required this.onClearFilters,
  });

  final PantryFilterCriteria criteria;
  final List<String> categories;
  final Map<String, String> locations;
  final ValueChanged<String> onToggleCategory;
  final ValueChanged<PantryExpirationFilter> onToggleExpiration;
  final ValueChanged<PantryQuantityFilter> onToggleQuantity;
  final ValueChanged<String> onToggleLocation;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (categories.isNotEmpty) ...[
              Text(
                strings.category,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final category in categories)
                    FilterChip(
                      label: Text(_categoryLabel(strings, category)),
                      selected: criteria.categories.contains(category),
                      onSelected: (_) => onToggleCategory(category),
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            Text(
              strings.expirationLabel,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final exp in PantryExpirationFilter.values)
                  FilterChip(
                    label: Text(_expirationFilterLabel(strings, exp)),
                    selected: criteria.expirationFilters.contains(exp),
                    onSelected: (_) => onToggleExpiration(exp),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              strings.quantity,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final qty in PantryQuantityFilter.values)
                  FilterChip(
                    label: Text(_quantityFilterLabel(strings, qty)),
                    selected: criteria.quantityFilters.contains(qty),
                    onSelected: (_) => onToggleQuantity(qty),
                  ),
              ],
            ),
            if (locations.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                strings.location,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final entry in locations.entries)
                    FilterChip(
                      label: Text(entry.value),
                      selected: criteria.locations.contains(entry.key),
                      onSelected: (_) => onToggleLocation(entry.key),
                    ),
                ],
              ),
            ],
            if (criteria.hasFilters) ...[
              const SizedBox(height: 10),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: onClearFilters,
                  icon: const Icon(Icons.filter_alt_off_outlined),
                  label: Text(strings.clearFilters),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _expirationFilterLabel(
  AppLocalizations strings,
  PantryExpirationFilter filter,
) => switch (filter) {
  PantryExpirationFilter.expired => strings.filterExpired,
  PantryExpirationFilter.expiringSoon => strings.filterExpiringSoon,
  PantryExpirationFilter.noExpiration => strings.filterNoExpiration,
};

String _quantityFilterLabel(
  AppLocalizations strings,
  PantryQuantityFilter filter,
) => switch (filter) {
  PantryQuantityFilter.available => strings.quantityAvailable,
  PantryQuantityFilter.low => strings.quantityLow,
  PantryQuantityFilter.outOfStock => strings.quantityOut,
};

Future<void> _showPantryDialog(
  BuildContext context,
  WidgetRef ref, {
  PantryItem? item,
  String? initialName,
}) async {
  final strings = AppLocalizations.of(context)!;
  final name = TextEditingController(text: item?.name ?? initialName);
  final initialQtyText = item?.quantity == null
      ? ''
      : ((item!.quantity! - item.quantity!.roundToDouble()).abs() < 1e-6
            ? item.quantity!.round().toString()
            : item.quantity!.toString());
  final quantity = TextEditingController(text: initialQtyText);
  final location = TextEditingController(text: item?.location);
  final note = TextEditingController(text: item?.note);
  final nameKey = GlobalKey<ValidatedTextFieldState>();
  final quantityKey = GlobalKey<ValidatedTextFieldState>();
  final noteKey = GlobalKey<ValidatedTextFieldState>();
  final unitFocusNode = FocusNode();
  final today = DateTime.now();
  final lastExpirationDate = DateTime(today.year + 10, today.month, today.day);
  var category = item?.category ?? 'víveres';
  final normalizedExistingUnit = item?.unit == null
      ? null
      : normalizeUnit(item!.unit!);
  var unit = supportedUnits.contains(normalizedExistingUnit)
      ? normalizedExistingUnit
      : null;
  String? unitError;
  var expiresAt = item?.expiresAt;
  var photoPath = item?.photoPath;
  var saving = false;
  final picker = ImagePicker();
  ModalRoute<void>? dialogRoute;
  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      dialogRoute = ModalRoute.of<void>(dialogContext);
      return StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: appDialogShape(Theme.of(context)),
          title: Text(item == null ? strings.addItem : strings.save),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ValidatedTextField(
                  key: nameKey,
                  controller: name,
                  label: strings.itemName,
                  validator: validateName,
                  errorText: (result) => _inputValidationText(strings, result),
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  inputFormatters: const [NameInputFormatter()],
                  counterLimit: 60,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: InputDecoration(labelText: strings.category),
                  items:
                      const [
                            'víveres',
                            'carnes',
                            'lácteos',
                            'granos',
                            'especias',
                            'condimentos',
                            'bebidas',
                            'limpieza',
                            'otros',
                          ]
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(_categoryLabel(strings, value)),
                            ),
                          )
                          .toList(),
                  onChanged: (value) => setState(() {
                    category = value ?? category;
                    final validation = validateUnit(
                      unit,
                      compatibleUnits: compatibleUnitsForCategory(category),
                    );
                    unitError = validation.hasError
                        ? _inputValidationText(strings, validation)
                        : null;
                  }),
                ),
                const SizedBox(height: 10),
                ValidatedTextField(
                  key: quantityKey,
                  controller: quantity,
                  label: '${strings.quantity} *',
                  validator: (value) => validateQuantity(
                    value,
                    unit: unit ?? '',
                    allowZero: item != null,
                  ),
                  errorText: (result) => _inputValidationText(strings, result),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: const [QuantityInputFormatter()],
                  nextFocusNode: unitFocusNode,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  focusNode: unitFocusNode,
                  initialValue: unit,
                  decoration: InputDecoration(
                    labelText: '${strings.unitOptional} *',
                    errorText: unitError,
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
                  onChanged: saving
                      ? null
                      : (value) {
                          setState(() {
                            unit = value;
                            unitError = null;
                          });
                        },
                ),
                const SizedBox(height: 10),
                ValidatedTextField(
                  key: noteKey,
                  controller: note,
                  label: strings.noteLabel,
                  validator: validateNote,
                  errorText: (result) => _inputValidationText(strings, result),
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.newline,
                  inputFormatters: const [NoteInputFormatter()],
                  minLines: 2,
                  maxLines: 4,
                  counterLimit: 300,
                  counterTextBuilder: strings.noteCounter,
                  helperText: strings.noteOptional,
                  semanticLabel: strings.noteSemanticLabel,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: location,
                  textCapitalization: TextCapitalization.sentences,
                  inputFormatters: const [NameInputFormatter()],
                  decoration: InputDecoration(labelText: strings.location),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: expiresAt ?? today,
                      firstDate: today.subtract(const Duration(days: 1)),
                      lastDate: lastExpirationDate,
                    );
                    if (date != null) {
                      setState(() => expiresAt = date);
                    }
                  },
                  icon: const Icon(Icons.event),
                  label: Text(
                    expiresAt == null
                        ? strings.addExpirationOptional
                        : DateFormat.yMd(strings.localeName).format(expiresAt!),
                  ),
                ),
                if (validateExpirationDate(expiresAt).severity ==
                    ValidationSeverity.warning)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      strings.inputExpiredWarning,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.tertiary,
                      ),
                    ),
                  ),
                TextButton.icon(
                  onPressed: () async {
                    try {
                      final source = await showModalBottomSheet<ImageSource>(
                        context: context,
                        builder: (context) => SafeArea(
                          child: Wrap(
                            children: [
                              ListTile(
                                leading: const Icon(
                                  Icons.photo_library_outlined,
                                ),
                                title: Text(strings.chooseGallery),
                                onTap: () =>
                                    Navigator.pop(context, ImageSource.gallery),
                              ),
                              ListTile(
                                leading: const Icon(
                                  Icons.photo_camera_outlined,
                                ),
                                title: Text(strings.takePhoto),
                                onTap: () =>
                                    Navigator.pop(context, ImageSource.camera),
                              ),
                            ],
                          ),
                        ),
                      );
                      if (source == null) return;
                      final image = await picker.pickImage(
                        source: source,
                        maxWidth: 1600,
                        imageQuality: 82,
                      );
                      if (image != null) {
                        final photoValidation = await validatePhotoFile(
                          File(image.path),
                        );
                        if (photoValidation.hasError) {
                          if (!context.mounted) return;
                          _showActionFeedback(
                            context,
                            _inputValidationText(strings, photoValidation),
                            type: AppToastType.error,
                          );
                          return;
                        }
                        photoPath = await _savePhoto(image.path);
                        if (context.mounted) setState(() {});
                      }
                    } catch (error, stackTrace) {
                      if (context.mounted) {
                        await _showPhotoError(context, error, stackTrace);
                      }
                    }
                  },
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(
                    photoPath == null
                        ? strings.addPhoto
                        : strings.photoSelected,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              icon: const Icon(Icons.close),
              label: Text(strings.cancel),
            ),
            FilledButton.icon(
              onPressed: saving
                  ? null
                  : () async {
                      final validName =
                          nameKey.currentState?.validateAndFocus() ?? false;
                      final validQuantity =
                          quantityKey.currentState?.validateAndFocus() ?? false;
                      final validNote =
                          noteKey.currentState?.validateAndFocus() ?? false;
                      final validUnit = validateUnit(
                        unit,
                        compatibleUnits: compatibleUnitsForCategory(category),
                      );
                      setState(() {
                        unitError = validUnit.hasError
                            ? _inputValidationText(strings, validUnit)
                            : null;
                      });
                      if (!validName ||
                          !validQuantity ||
                          !validNote ||
                          validUnit.hasError) {
                        if (validUnit.hasError) unitFocusNode.requestFocus();
                        _playSound(ref, AlacenaSound.error);
                        _showActionFeedback(
                          context,
                          strings.inputReviewFields,
                          type: AppToastType.error,
                        );
                        return;
                      }
                      final parsedQuantity = validateQuantity(
                        quantity.text,
                        unit: unit!,
                        allowZero: item != null,
                      ).numberValue;
                      final expirationValidation = validateExpirationDate(
                        expiresAt,
                      );
                      if (expirationValidation.hasError) {
                        _playSound(ref, AlacenaSound.error);
                        _showActionFeedback(
                          context,
                          _inputValidationText(strings, expirationValidation),
                          type: AppToastType.error,
                        );
                        return;
                      }
                      setState(() => saving = true);
                      try {
                        final repository = ref.read(pantryRepositoryProvider);
                        final catalog =
                            ref.read(ingredientCatalogProvider).asData?.value ??
                            const <CatalogIngredient>[];
                        String? resolvedIngredientId = item?.ingredientId;
                        final normalizedName = sanitizeName(
                          name.text,
                        ).trim().toLowerCase();
                        if (resolvedIngredientId == null ||
                            resolvedIngredientId.isEmpty) {
                          for (final c in catalog) {
                            if (c.name.toLowerCase() == normalizedName) {
                              resolvedIngredientId = c.id;
                              break;
                            }
                          }
                          resolvedIngredientId ??= catalog
                              .where((c) {
                                final cn = c.name.toLowerCase();
                                return cn.contains(normalizedName) ||
                                    normalizedName.contains(cn);
                              })
                              .map((c) => c.id)
                              .cast<String?>()
                              .firstWhere((_) => true, orElse: () => null);
                        }
                        var savedItem = PantryItem(
                          id: item?.id ?? const Uuid().v4(),
                          name: sanitizeName(name.text),
                          category: category,
                          quantity: parsedQuantity,
                          unit: unit,
                          note: note.text,
                          location:
                              sanitizeEditableText(location.text).trim().isEmpty
                              ? null
                              : sanitizeEditableText(location.text).trim(),
                          expiresAt: expiresAt,
                          photoPath: photoPath,
                          isAssumed: item?.isAssumed ?? false,
                          ingredientId: resolvedIngredientId,
                        );
                        final duplicate = (await repository.getAll()).where(
                          (existing) =>
                              existing.id != item?.id &&
                              sanitizeName(existing.name).toLowerCase() ==
                                  savedItem.name.toLowerCase() &&
                              normalizeUnit(existing.unit ?? '') ==
                                  savedItem.unit,
                        );
                        if (duplicate.isNotEmpty) {
                          final existing = duplicate.first;
                          if (!context.mounted || !dialogContext.mounted) {
                            return;
                          }
                          final choice = await _askDuplicateChoice(
                            context,
                            savedItem.name,
                          );
                          if (!context.mounted ||
                              !dialogContext.mounted ||
                              choice == _DuplicateChoice.cancel) {
                            return;
                          }
                          if (choice == _DuplicateChoice.sum) {
                            final combinedQuantity =
                                (existing.quantity ?? 0) +
                                (savedItem.quantity ?? 0);
                            final combinedValidation = validateQuantity(
                              combinedQuantity.toString(),
                              unit: unit!,
                            );
                            if (combinedValidation.hasError) {
                              _playSound(ref, AlacenaSound.error);
                              _showActionFeedback(
                                context,
                                _inputValidationText(
                                  strings,
                                  combinedValidation,
                                ),
                                type: AppToastType.error,
                              );
                              return;
                            }
                            savedItem = PantryItem(
                              id: existing.id,
                              name: savedItem.name,
                              category: savedItem.category,
                              quantity: combinedQuantity,
                              unit: savedItem.unit,
                              location: savedItem.location ?? existing.location,
                              expiresAt:
                                  savedItem.expiresAt ?? existing.expiresAt,
                              photoPath:
                                  savedItem.photoPath ?? existing.photoPath,
                              ingredientId:
                                  savedItem.ingredientId ??
                                  existing.ingredientId,
                              note:
                                  normalizeNote(savedItem.note) ??
                                  existing.note,
                            );
                          } else {
                            savedItem = PantryItem(
                              id: const Uuid().v4(),
                              name: savedItem.name,
                              category: savedItem.category,
                              quantity: savedItem.quantity,
                              unit: savedItem.unit,
                              location: savedItem.location,
                              expiresAt: savedItem.expiresAt,
                              photoPath: savedItem.photoPath,
                              ingredientId: savedItem.ingredientId,
                              note: savedItem.note,
                            );
                          }
                        }
                        await repository.save(savedItem);
                        final transitionedOutOfStock =
                            _isNewOutOfStockTransition(
                              ref,
                              previous: item,
                              saved: savedItem,
                            );
                        unawaited(
                          _handleConfirmedPantryStockTransition(
                            ref,
                            previous: item,
                            saved: savedItem,
                            strings: strings,
                          ),
                        );
                        final expirationDate = expiresAt;
                        if (expirationDate != null) {
                          await ExpirationNotifications.instance.schedule(
                            savedItem.id,
                            expirationDate,
                            title: strings.expirationNotificationTitle,
                            body: strings.expirationNotificationBody(
                              savedItem.name,
                            ),
                            channelName: strings.expirationChannelName,
                            channelDescription:
                                strings.expirationChannelDescription,
                            itemName: savedItem.name,
                            locale: strings.localeName,
                          );
                        } else if (item?.expiresAt != null) {
                          await ExpirationNotifications.instance.cancel(
                            item!.id,
                          );
                        }
                        ref.invalidate(pantryItemsProvider);
                        ref.invalidate(suggestionInputsProvider);
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext);
                        }
                        if (context.mounted) {
                          _playSound(
                            ref,
                            transitionedOutOfStock
                                ? AlacenaSound.notification
                                : AlacenaSound.success,
                          );
                          _showActionFeedback(
                            context,
                            transitionedOutOfStock
                                ? strings.toastMarkedOutOfStock
                                : (item == null
                                      ? ExtL10n.of(
                                          strings.localeName,
                                        ).tr('quickAddedToPantryToast')
                                      : strings.toastChangesSaved),
                          );
                        }
                      } on InputValidationException catch (error) {
                        _playSound(ref, AlacenaSound.error);
                        if (context.mounted) {
                          _showActionFeedback(
                            context,
                            _inputValidationText(strings, error.result),
                            type: AppToastType.error,
                          );
                        }
                      } catch (error, stackTrace) {
                        await LocalErrorLogger.record(error, stackTrace);
                        _playSound(ref, AlacenaSound.error);
                        if (context.mounted) {
                          _showActionFeedback(
                            context,
                            strings.loadingFailed('ALA-PANTRY-001'),
                            type: AppToastType.error,
                          );
                        }
                      } finally {
                        if (dialogContext.mounted) {
                          setState(() => saving = false);
                        }
                      }
                    },
              icon: const Icon(Icons.save_outlined),
              label: Text(strings.save),
            ),
          ],
        ),
      );
    },
  );
  await dialogRoute?.completed;
  name.dispose();
  quantity.dispose();
  location.dispose();
  note.dispose();
  unitFocusNode.dispose();
}

Future<void> _showPantryItemDetails(
  BuildContext context,
  WidgetRef ref, {
  required PantryItem item,
}) async {
  final strings = AppLocalizations.of(context)!;
  final quantity = item.quantity;
  final unit = item.unit?.trim();
  final location = item.location?.trim();
  final expiresAt = item.expiresAt;
  final note = item.note?.trim();
  final isExpired =
      expiresAt != null &&
      validateExpirationDate(expiresAt).severity == ValidationSeverity.warning;
  final shouldEdit = await _showReadOnlyItemDetails(
    context,
    title: item.name,
    photoPath: item.photoPath,
    imageAsset: item.imageAsset,
    avatar: _itemImageLeading(
      photoPath: item.photoPath,
      imageAsset: item.imageAsset,
      fallbackIcon: Icons.restaurant,
      size: 48,
    ),
    fields: [
      _ItemDetailField(
        icon: Icons.category_outlined,
        label: strings.category,
        value: _categoryLabel(strings, item.category),
      ),
      if (quantity != null)
        _ItemDetailField(
          icon: Icons.inventory_2_outlined,
          label: strings.quantity,
          value:
              '${NumberFormat.decimalPattern(strings.localeName).format(quantity)} ${ExtL10n.of(strings.localeName).unitLabel(unit ?? '')}'
                  .trim(),
        )
      else if (unit != null && unit.isNotEmpty)
        _ItemDetailField(
          icon: Icons.straighten_outlined,
          label: strings.unitOptional,
          value: ExtL10n.of(strings.localeName).unitLabel(unit),
        ),
      if (location != null && location.isNotEmpty)
        _ItemDetailField(
          icon: Icons.place_outlined,
          label: strings.location,
          value: location,
        ),
      if (expiresAt != null)
        _ItemDetailField(
          icon: isExpired ? Icons.warning_amber_rounded : Icons.event_outlined,
          label: strings.expirationLabel,
          value: isExpired
              ? '${DateFormat.yMd(strings.localeName).format(expiresAt)} · ${strings.inputExpiredWarning}'
              : DateFormat.yMd(strings.localeName).format(expiresAt),
          isWarning: isExpired,
        ),
      if (item.isAssumed)
        _ItemDetailField(
          icon: Icons.rule_folder_outlined,
          label: strings.assumedBasicsTitle,
          value: strings.available,
        ),
      if (note != null && note.isNotEmpty)
        _ItemDetailField(
          icon: Icons.sticky_note_2_outlined,
          label: strings.noteLabel,
          value: note,
        ),
    ],
  );
  if (!shouldEdit || !context.mounted) return;
  await _showPantryDialog(context, ref, item: item);
}

Future<void> _showShoppingItemDetails(
  BuildContext context,
  WidgetRef ref, {
  required ShoppingItem item,
}) async {
  final strings = AppLocalizations.of(context)!;
  final quantity = item.quantity;
  final unit = item.unit?.trim();
  final note = item.note?.trim();
  final shouldEdit = await _showReadOnlyItemDetails(
    context,
    title: item.name,
    photoPath: item.photoPath,
    imageAsset: item.imageAsset,
    avatar: _itemImageLeading(
      photoPath: item.photoPath,
      imageAsset: item.imageAsset,
      fallbackIcon: Icons.shopping_basket_outlined,
      size: 48,
    ),
    fields: [
      if (quantity != null)
        _ItemDetailField(
          icon: Icons.inventory_2_outlined,
          label: strings.quantity,
          value:
              '${NumberFormat.decimalPattern(strings.localeName).format(quantity)} ${ExtL10n.of(strings.localeName).unitLabel(unit ?? '')}'
                  .trim(),
        )
      else if (unit != null && unit.isNotEmpty)
        _ItemDetailField(
          icon: Icons.straighten_outlined,
          label: strings.unitOptional,
          value: ExtL10n.of(strings.localeName).unitLabel(unit),
        ),
      if (note != null && note.isNotEmpty)
        _ItemDetailField(
          icon: Icons.sticky_note_2_outlined,
          label: strings.noteLabel,
          value: note,
        ),
    ],
  );
  if (!shouldEdit || !context.mounted) return;
  await _showShoppingDialog(context, ref, item: item);
}

class ShoppingScreen extends ConsumerStatefulWidget {
  const ShoppingScreen({super.key});

  @override
  ConsumerState<ShoppingScreen> createState() => _ShoppingScreenState();
}

class _ShoppingScreenState extends ConsumerState<ShoppingScreen> {
  static const _filter = ShoppingFilter();
  late final TextEditingController _searchController;
  ShoppingFilterCriteria _criteria = const ShoppingFilterCriteria();
  bool _filtersExpanded = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _updateQuery(String value) {
    setState(() {
      _criteria = _criteria.copyWith(query: value);
    });
  }

  void _clearSearch() {
    _playSound(ref, AlacenaSound.click);
    _searchController.clear();
    setState(() {
      _criteria = _criteria.copyWith(query: '');
    });
  }

  void _clearFilters() {
    _playSound(ref, AlacenaSound.click);
    setState(() {
      _criteria = _criteria.clearFilters();
    });
  }

  void _clearAll() {
    _playSound(ref, AlacenaSound.click);
    _searchController.clear();
    setState(() {
      _criteria = _criteria.clearAll();
    });
  }

  void _toggleCategory(String category) {
    _playSound(ref, AlacenaSound.click);
    final next = Set<String>.of(_criteria.categories);
    if (!next.remove(category)) next.add(category);
    setState(() => _criteria = _criteria.copyWith(categories: next));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final items = ref.watch(shoppingItemsProvider);
    final history =
        ref.watch(purchaseHistoryProvider).asData?.value ??
        const <PurchaseHistoryEntry>[];
    final catalog =
        ref.watch(ingredientCatalogProvider).asData?.value ??
        const <CatalogIngredient>[];
    final categoryByNormalizedName = <String, String>{
      for (final ing in catalog)
        if (ing.category.trim().isNotEmpty)
          normalizePantrySearchText(ing.name): ing.category.trim(),
    };
    final imageAssetByNormalizedName = <String, String>{
      for (final ing in catalog)
        if ((ing.imageAsset ?? '').trim().isNotEmpty)
          normalizePantrySearchText(ing.name): ing.imageAsset!.trim(),
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.shopping),
        actions: [
          IconButton(
            tooltip: strings.quickRegistration,
            onPressed: () {
              _playSound(ref, AlacenaSound.click);
              context.push('/quick-catalog?target=shopping');
            },
            icon: const Icon(Icons.playlist_add_check_outlined),
          ),
          IconButton(
            tooltip: strings.purchaseHistory,
            onPressed: () {
              _playSound(ref, AlacenaSound.click);
              context.push('/purchase-history');
            },
            icon: const Icon(Icons.history),
          ),
          IconButton(
            tooltip: strings.shareShoppingList,
            onPressed: () async {
              _playSound(ref, AlacenaSound.click);
              try {
                final currentItems = await ref
                    .read(shoppingRepositoryProvider)
                    .getAll();
                if (currentItems.isEmpty) return;
                final text = currentItems
                    .map((item) {
                      final amount = item.quantity == null
                          ? ''
                          : ' (${NumberFormat.decimalPattern(strings.localeName).format(item.quantity)} ${ExtL10n.of(strings.localeName).unitLabel(item.unit ?? '')})'
                                .replaceAll(' )', ')');
                      final itemNote = item.note == null
                          ? ''
                          : '\n  ${strings.noteLabel}: ${item.note}';
                      return '- ${item.name}$amount$itemNote';
                    })
                    .join('\n');
                await SharePlus.instance.share(ShareParams(text: text));
              } catch (error, stackTrace) {
                await LocalErrorLogger.record(error, stackTrace);
                _playSound(ref, AlacenaSound.error);
                if (context.mounted) {
                  _showActionFeedback(
                    context,
                    strings.loadingFailed('ALA-SHOP-002'),
                    type: AppToastType.error,
                  );
                }
              }
            },
            icon: const Icon(Icons.ios_share),
          ),
          IconButton(
            tooltip: strings.settings,
            onPressed: () {
              _playSound(ref, AlacenaSound.click);
              context.push('/settings');
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'shopping-add-fab',
        onPressed: () {
          _playSound(ref, AlacenaSound.click);
          _showShoppingDialog(context, ref);
        },
        icon: const Icon(Icons.add),
        label: Text(strings.addItem),
      ),
      body: items.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _ErrorMessage(
          error: error,
          stackTrace: stack,
          onRetry: () => ref.invalidate(shoppingItemsProvider),
        ),
        data: (values) {
          final availableCategories = _filter.extractCategories(
            pendingItems: values,
            boughtEntries: history,
            categoryByNormalizedName: categoryByNormalizedName,
          );
          final filteredPending = _filter.applyPending(
            values,
            _criteria,
            categoryByNormalizedName: categoryByNormalizedName,
            categoryLabelOf: (c) => _categoryLabel(strings, c),
          );
          final filteredBought = _filter.applyBought(
            history,
            _criteria,
            categoryLabelOf: (c) => _categoryLabel(strings, c),
          );
          final showingBought = _criteria.status == ShoppingStatusFilter.bought;
          final totalInScope = showingBought ? history.length : values.length;
          final shownCount = showingBought
              ? filteredBought.length
              : filteredPending.length;

          return ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 88),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            values.length == 1
                                ? strings.shoppingSingleItem
                                : strings.shoppingMultipleItems(values.length),
                            key: const ValueKey('shopping_total_counter'),
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          if (_criteria.isActive)
                            Text(
                              strings.pantryFilteredCount(
                                shownCount,
                                totalInScope,
                              ),
                              key: const ValueKey('shopping_filtered_counter'),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    if (_criteria.hasFilters)
                      TextButton.icon(
                        key: const ValueKey('shopping_clear_filters_button'),
                        onPressed: _clearFilters,
                        icon: const Icon(
                          Icons.filter_alt_off_outlined,
                          size: 18,
                        ),
                        label: Text(strings.clearFilters),
                      ),
                    FilterChip(
                      key: const ValueKey('shopping_filters_toggle'),
                      avatar: const Icon(Icons.tune, size: 18),
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(strings.filtersLabel),
                          if (_criteria.activeFilterCount > 0) ...[
                            const SizedBox(width: 6),
                            CountBadge(
                              count: _criteria.activeFilterCount,
                              color: AppTheme.terracotta,
                              size: 20,
                            ),
                          ],
                        ],
                      ),
                      selected: _filtersExpanded || _criteria.hasFilters,
                      onSelected: (_) {
                        _playSound(ref, AlacenaSound.click);
                        setState(() => _filtersExpanded = !_filtersExpanded);
                      },
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TextField(
                  key: const ValueKey('shopping_search_field'),
                  controller: _searchController,
                  onChanged: _updateQuery,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: strings.shoppingSearchHint,
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    suffixIcon: _criteria.hasQuery
                        ? IconButton(
                            key: const ValueKey('shopping_clear_search_button'),
                            tooltip: strings.clearSearch,
                            onPressed: _clearSearch,
                            icon: const Icon(Icons.close),
                          )
                        : null,
                  ),
                ),
              ),
              if (_filtersExpanded)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            ChoiceChip(
                              key: const ValueKey('shopping_status_pending'),
                              label: Text(strings.filterPending),
                              selected:
                                  _criteria.status ==
                                  ShoppingStatusFilter.pending,
                              onSelected: (_) {
                                _playSound(ref, AlacenaSound.click);
                                setState(
                                  () => _criteria = _criteria.copyWith(
                                    status: ShoppingStatusFilter.pending,
                                  ),
                                );
                              },
                            ),
                            ChoiceChip(
                              key: const ValueKey('shopping_status_bought'),
                              label: Text(strings.filterBought),
                              selected:
                                  _criteria.status ==
                                  ShoppingStatusFilter.bought,
                              onSelected: (_) {
                                _playSound(ref, AlacenaSound.click);
                                setState(
                                  () => _criteria = _criteria.copyWith(
                                    status: ShoppingStatusFilter.bought,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            for (final entry in [
                              (ShoppingRecencyFilter.today, strings.filterToday),
                              (
                                ShoppingRecencyFilter.last7Days,
                                strings.filterLast7Days,
                              ),
                              (ShoppingRecencyFilter.older, strings.filterOlder),
                            ])
                              FilterChip(
                                label: Text(entry.$2),
                                selected: _criteria.recency == entry.$1,
                                onSelected: (selected) {
                                  _playSound(ref, AlacenaSound.click);
                                  setState(
                                    () => _criteria = selected
                                        ? _criteria.copyWith(recency: entry.$1)
                                        : _criteria.copyWith(clearRecency: true),
                                  );
                                },
                              ),
                          ],
                        ),
                        if (availableCategories.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              for (final cat in availableCategories)
                                FilterChip(
                                  label: Text(_categoryLabel(strings, cat)),
                                  selected: _criteria.categories.contains(cat),
                                  onSelected: (_) => _toggleCategory(cat),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              if (!_criteria.isActive) ...[
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.repeat),
                    title: Text(
                      ExtL10n.of(strings.localeName).tr('recurringPurchases'),
                    ),
                    subtitle: Text(
                      ExtL10n.of(
                        strings.localeName,
                      ).tr('recurringPurchasesSubtitle'),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      _playSound(ref, AlacenaSound.click);
                      context.push('/recurring-purchases');
                    },
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.bar_chart_outlined),
                    title: Text(
                      ExtL10n.of(strings.localeName).tr('purchaseStatistics'),
                    ),
                    subtitle: Text(
                      ExtL10n.of(
                        strings.localeName,
                      ).tr('purchaseStatisticsSubtitle'),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      _playSound(ref, AlacenaSound.click);
                      context.push('/purchase-stats');
                    },
                  ),
                ),
                const SizedBox(height: 8),
              ],
              if (!showingBought && values.isEmpty && !_criteria.isActive)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(child: Text(strings.emptyShopping)),
                )
              else if (shownCount == 0)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.search_off_outlined,
                        size: 44,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        strings.noShoppingFilterResults,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      FilledButton.tonalIcon(
                        onPressed: _clearAll,
                        icon: const Icon(Icons.filter_alt_off_outlined),
                        label: Text(strings.clearFilters),
                      ),
                    ],
                  ),
                )
              else if (showingBought)
                ...filteredBought.map(
                  (entry) => Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.check_circle,
                        color: AppTheme.avocado,
                      ),
                      title: Text(entry.product),
                      subtitle: Text(
                        [
                          _categoryLabel(strings, entry.category),
                          '${NumberFormat.decimalPattern(strings.localeName).format(entry.quantity)} ${ExtL10n.of(strings.localeName).unitLabel(entry.unit)}'
                              .trim(),
                          DateFormat.yMd(
                            strings.localeName,
                          ).format(entry.purchasedAt),
                        ].join(' · '),
                      ),
                    ),
                  ),
                )
              else
                ...List.generate(filteredPending.length, (index) {
                  final item = filteredPending[index];
                  final effectiveImageAsset =
                      (item.imageAsset ?? '').trim().isNotEmpty
                          ? item.imageAsset
                          : imageAssetByNormalizedName[normalizePantrySearchText(
                              item.name,
                            )];
                  final imageSource = resolveItemImageSource(
                    photoPath: item.photoPath,
                    imageAsset: effectiveImageAsset,
                  );
                  final leadingAvatar = _itemImageLeading(
                    photoPath: item.photoPath,
                    imageAsset: effectiveImageAsset,
                    fallbackIcon: Icons.shopping_basket_outlined,
                    size: 44,
                  );
                  return ContextMenuRegion(
                    onSecondaryTap: (pos) => _showShoppingItemContextMenu(
                      context,
                      ref,
                      item,
                      globalPosition: pos,
                    ),
                    child: Card(
                      child: ListTile(
                        leading: imageSource == null
                            ? leadingAvatar
                            : Semantics(
                                button: true,
                                label: strings.viewPhoto,
                                child: GestureDetector(
                                  key: ValueKey('shopping_item_photo_${item.id}'),
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => showZoomableImageViewer(
                                    context,
                                    source: imageSource,
                                    title: item.name,
                                  ),
                                  child: leadingAvatar,
                                ),
                              ),
                        title: Row(
          children: [
            Expanded(child: Text(item.name)),
            if (item.quantity != null && item.quantity! <= 0)
              Container(
                margin: const EdgeInsetsDirectional.only(start: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.error.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).colorScheme.error.withValues(alpha: 0.32),
                  ),
                ),
                child: Text(
                  strings.quantityOut,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
                        subtitle: item.quantity == null && item.note == null
                            ? null
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (item.quantity != null)
                                    Text(
                                      '${strings.quantity}: ${NumberFormat.decimalPattern(strings.localeName).format(item.quantity)} ${ExtL10n.of(strings.localeName).unitLabel(item.unit ?? '')}'
                                          .trim(),
                                    ),
                                  if (item.note != null) _noteLine(item.note!),
                                ],
                              ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: strings.bought,
                              onPressed: () =>
                                  _markShoppingItemBought(context, ref, item),
                              icon: const Icon(Icons.check_circle_outline),
                            ),
                            IconButton(
                              tooltip: strings.delete,
                              onPressed: () =>
                                  _deleteShoppingItem(context, ref, item),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                        onTap: () => _showShoppingItemDetails(
                          context,
                          ref,
                          item: item,
                        ),
                        onLongPress: () =>
                            _showShoppingItemContextMenu(context, ref, item),
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}

Future<bool> _confirmPurchaseReversal(
  BuildContext context,
  String product,
) {
  final strings = AppLocalizations.of(context)!;
  return showAppConfirmDialog(
    context,
    title: strings.undo,
    message: strings.purchaseReversalPrompt,
    highlightText: product,
    cancelLabel: strings.cancel,
    confirmLabel: strings.undo,
    variant: AppDialogVariant.warning,
    icon: Icons.undo_rounded,
    confirmIcon: Icons.undo_rounded,
  );
}

final Set<String> _inFlightMarkBoughtIds = <String>{};

Future<void> _markShoppingItemBought(
  BuildContext context,
  WidgetRef ref,
  ShoppingItem item,
) async {
  if (!_inFlightMarkBoughtIds.add(item.id)) return;
  final strings = AppLocalizations.of(context)!;
  String? historyId;
  try {
    historyId = await ref.read(shoppingRepositoryProvider).markBought(item.id);
  } catch (error, stackTrace) {
    _playSound(ref, AlacenaSound.error);
    if (context.mounted) {
      _showActionFeedback(
        context,
        strings.loadingFailed('ALA-SHOP-003'),
        type: AppToastType.error,
      );
    }
    unawaited(LocalErrorLogger.record(error, stackTrace));
    return;
  } finally {
    _inFlightMarkBoughtIds.remove(item.id);
  }
  if (historyId == null) return;
  try {
    final updatedPantry = await ref.read(pantryRepositoryProvider).getAll();
    final itemIngId = (item.ingredientId ?? '').trim();
    final normName = normalizePantrySearchText(item.name);
    final notifier = ref.read(notificationInboxProvider.notifier);
    for (final p in updatedPantry) {
      if (p.quantity == null || p.quantity! <= 0) continue;
      final matchesId =
          itemIngId.isNotEmpty && (p.ingredientId ?? '').trim() == itemIngId;
      final matchesName = normalizePantrySearchText(p.name) == normName;
      if (matchesId || matchesName) {
        await notifier.markRestocked(p.id);
      }
    }
  } catch (_) {}
  if (!context.mounted) return;
  ref.invalidate(shoppingItemsProvider);
  ref.invalidate(pantryItemsProvider);
  ref.invalidate(purchaseHistoryProvider);
  ref.invalidate(suggestionInputsProvider);
  _playSound(ref, AlacenaSound.success);
  _showActionFeedback(context, strings.toastMarkedBought);
}

Future<void> _deleteShoppingItem(
  BuildContext context,
  WidgetRef ref,
  ShoppingItem item,
) async {
  final strings = AppLocalizations.of(context)!;
  if (!await _confirmItemDeletion(context, item.name) || !context.mounted) {
    return;
  }
  try {
    await ref.read(shoppingRepositoryProvider).delete(item.id);
  } catch (error, stackTrace) {
    _playSound(ref, AlacenaSound.error);
    if (context.mounted) {
      _showActionFeedback(
        context,
        strings.toastActionFailed,
        type: AppToastType.error,
      );
    }
    unawaited(LocalErrorLogger.record(error, stackTrace));
    return;
  }
  ref.invalidate(shoppingItemsProvider);
  if (!context.mounted) return;
  _showActionFeedback(
    context,
    strings.toastShoppingDeleted,
    type: AppToastType.deleted,
  );
  _playSound(ref, AlacenaSound.delete);
}

Future<void> _showShoppingItemContextMenu(
  BuildContext context,
  WidgetRef ref,
  ShoppingItem item, {
  Offset? globalPosition,
}) async {
  final strings = AppLocalizations.of(context)!;
  final subtitle = item.quantity == null
      ? null
      : '${NumberFormat.decimalPattern(strings.localeName).format(item.quantity)} ${ExtL10n.of(strings.localeName).unitLabel(item.unit ?? '')}'
            .trim();
  await showContextActionMenu(
    context,
    title: item.name,
    subtitle: subtitle,
    globalPosition: globalPosition,
    actions: [
      ContextMenuAction(
        id: 'view_details',
        label: strings.contextViewDetails,
        icon: Icons.visibility_outlined,
        onSelected: () => _showShoppingItemDetails(context, ref, item: item),
      ),
      ContextMenuAction(
        id: 'edit_info',
        label: strings.contextEditInfo,
        icon: Icons.edit_outlined,
        onSelected: () => _showShoppingDialog(context, ref, item: item),
      ),
      ContextMenuAction(
        id: 'mark_bought',
        label: strings.contextMarkBought,
        icon: Icons.check_circle_outline,
        onSelected: () => _markShoppingItemBought(context, ref, item),
      ),
      ContextMenuAction(
        id: 'add_to_pantry',
        label: strings.contextAddToPantry,
        icon: Icons.kitchen_outlined,
        onSelected: () async {
          try {
            await ref.read(pantryRepositoryProvider).save(
                  PantryItem(
                    id: const Uuid().v4(),
                    name: item.name,
                    quantity: item.quantity ?? 1,
                    unit: (item.unit ?? '').trim().isEmpty
                        ? 'unidad'
                        : item.unit,
                    photoPath: item.photoPath,
                    imageAsset: item.imageAsset,
                    ingredientId: item.ingredientId,
                    note: item.note,
                  ),
                );
            ref.invalidate(pantryItemsProvider);
            ref.invalidate(suggestionInputsProvider);
            _playSound(ref, AlacenaSound.success);
            if (context.mounted) {
              _showActionFeedback(
                context,
                ExtL10n.of(strings.localeName).tr('quickAddedToPantryToast'),
              );
            }
          } catch (error, stackTrace) {
            _playSound(ref, AlacenaSound.error);
            await LocalErrorLogger.record(error, stackTrace);
            if (context.mounted) {
              _showActionFeedback(
                context,
                strings.toastActionFailed,
                type: AppToastType.error,
              );
            }
          }
        },
      ),
      ContextMenuAction(
        id: 'delete',
        label: strings.delete,
        icon: Icons.delete_outline,
        isDestructive: true,
        onSelected: () => _deleteShoppingItem(context, ref, item),
      ),
    ],
  );
}

enum _PurchaseHistoryRange { all, today, week, month }

class PurchaseHistoryScreen extends ConsumerStatefulWidget {
  const PurchaseHistoryScreen({super.key});

  @override
  ConsumerState<PurchaseHistoryScreen> createState() =>
      _PurchaseHistoryScreenState();
}

class _PurchaseHistoryScreenState extends ConsumerState<PurchaseHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  _PurchaseHistoryRange _range = _PurchaseHistoryRange.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final ext = ExtL10n.of(strings.localeName);
    final theme = Theme.of(context);
    final history = ref.watch(purchaseHistoryProvider);
    final numberFormat = NumberFormat.decimalPattern(strings.localeName);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.purchaseHistory),
        actions: [
          history.maybeWhen(
            data: (entries) => entries.isEmpty
                ? const SizedBox.shrink()
                : PopupMenuButton<String>(
                    tooltip: ext.tr('exportHistory'),
                    icon: const Icon(Icons.download_outlined),
                    onSelected: (value) async {
                      _playSound(ref, AlacenaSound.click);
                      if (value == 'json') {
                        await _exportPurchaseHistory(
                          context,
                          ref,
                          entries,
                          format: 'json',
                        );
                      } else if (value == 'txt') {
                        await _exportPurchaseHistory(
                          context,
                          ref,
                          entries,
                          format: 'txt',
                        );
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem<String>(
                        value: 'json',
                        child: ListTile(
                          leading: const Icon(Icons.data_object),
                          title: Text(ext.tr('exportJson')),
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: 'txt',
                        child: ListTile(
                          leading: const Icon(Icons.description_outlined),
                          title: Text(ext.tr('exportTxt')),
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                        ),
                      ),
                    ],
                  ),
            orElse: () => const SizedBox.shrink(),
          ),
          history.maybeWhen(
            data: (entries) => entries.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: ext.tr('deleteHistory'),
                    onPressed: () => _confirmClearPurchaseHistory(
                      context,
                      ref,
                      entries.length,
                    ),
                    icon: const Icon(Icons.delete_outline),
                  ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: history.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _ErrorMessage(
          error: error,
          stackTrace: stack,
          onRetry: () => ref.invalidate(purchaseHistoryProvider),
        ),
        data: (entries) {
          if (entries.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppTheme.innovatechBlue.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.receipt_long_outlined,
                        size: 32,
                        color: AppTheme.innovatechBlue,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      strings.purchaseHistoryEmpty,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final now = DateTime.now();
          final todayDate = DateUtils.dateOnly(now);
          final todayCount = entries
              .where(
                (e) =>
                    DateUtils.dateOnly(e.purchasedAt.toLocal()) == todayDate,
              )
              .length;
          final weekCount = entries
              .where(
                (e) => now.difference(e.purchasedAt.toLocal()).inDays < 7,
              )
              .length;
          final monthCount = entries
              .where(
                (e) => now.difference(e.purchasedAt.toLocal()).inDays < 30,
              )
              .length;

          final normQuery = normalizePantrySearchText(_query);
          final filtered = entries.where((e) {
            switch (_range) {
              case _PurchaseHistoryRange.today:
                if (DateUtils.dateOnly(e.purchasedAt.toLocal()) != todayDate) {
                  return false;
                }
              case _PurchaseHistoryRange.week:
                if (now.difference(e.purchasedAt.toLocal()).inDays >= 7) {
                  return false;
                }
              case _PurchaseHistoryRange.month:
                if (now.difference(e.purchasedAt.toLocal()).inDays >= 30) {
                  return false;
                }
              case _PurchaseHistoryRange.all:
                break;
            }
            if (normQuery.isNotEmpty) {
              final haystack = normalizePantrySearchText(
                '${e.product} ${e.category} ${_categoryLabel(strings, e.category)} ${e.note ?? ''}',
              );
              if (!haystack.contains(normQuery)) return false;
            }
            return true;
          }).toList()
            ..sort((a, b) => b.purchasedAt.compareTo(a.purchasedAt));

          final uniqueCount = entries
              .map((e) => normalizePantrySearchText(e.product))
              .where((s) => s.isNotEmpty)
              .toSet()
              .length;

          final groups = <DateTime, List<PurchaseHistoryEntry>>{};
          for (final entry in filtered) {
            final day = DateUtils.dateOnly(entry.purchasedAt.toLocal());
            groups.putIfAbsent(day, () => []).add(entry);
          }
          final days = groups.keys.toList()
            ..sort((first, second) => second.compareTo(first));

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 28),
                children: [
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.black,
                          AppTheme.innovatechDark,
                          AppTheme.innovatechDarkSurface,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppTheme.innovatechCyan.withValues(alpha: 0.40),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppTheme.innovatechCyan.withValues(
                              alpha: 0.16,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.receipt_long_outlined,
                            color: AppTheme.innovatechCyan,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.purchaseHistory,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${numberFormat.format(entries.length)} · ${ext.tr('historyUniqueProducts', {'count': numberFormat.format(uniqueCount)})}',
                                style: const TextStyle(
                                  color: AppTheme.innovatechCyan,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        CountBadge(
                          count: entries.length,
                          color: AppTheme.innovatechCyan,
                          size: 24,
                        ),
                      ],
                    ),
                  ),
                  TextField(
                    key: const ValueKey('history_search_field'),
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: strings.searchFoodHint,
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      suffixIcon: _query.trim().isEmpty
                          ? null
                          : IconButton(
                              tooltip: strings.clearSearch,
                              onPressed: () {
                                _playSound(ref, AlacenaSound.click);
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final item in [
                          (
                            _PurchaseHistoryRange.all,
                            ext.tr('movementsFilterAll'),
                            entries.length,
                            theme.colorScheme.primary,
                          ),
                          (
                            _PurchaseHistoryRange.today,
                            ext.tr('historyTodayFilter'),
                            todayCount,
                            AppTheme.avocado,
                          ),
                          (
                            _PurchaseHistoryRange.week,
                            ext.tr('movementsThisWeek'),
                            weekCount,
                            AppTheme.innovatechBlue,
                          ),
                          (
                            _PurchaseHistoryRange.month,
                            ext.tr('movementsThisMonth'),
                            monthCount,
                            theme.colorScheme.secondary,
                          ),
                        ])
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: ChoiceChip(
                              selected: _range == item.$1,
                              onSelected: (_) {
                                _playSound(ref, AlacenaSound.click);
                                setState(() => _range = item.$1);
                              },
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(item.$2),
                                  const SizedBox(width: 6),
                                  CountBadge(count: item.$3, color: item.$4),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (filtered.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 36),
                      child: Column(
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 44,
                            color: theme.colorScheme.outline,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            strings.noResultsLabel,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: () {
                              _playSound(ref, AlacenaSound.click);
                              _searchController.clear();
                              setState(() {
                                _query = '';
                                _range = _PurchaseHistoryRange.all;
                              });
                            },
                            icon: const Icon(Icons.filter_alt_off_outlined),
                            label: Text(strings.clearFilters),
                          ),
                        ],
                      ),
                    ),
                  for (final day in days) ...[
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        4,
                        12,
                        4,
                        8,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 16,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              DateFormat.yMMMMd(strings.localeName).format(day),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          CountBadge(
                            count: groups[day]!.length,
                            color: AppTheme.innovatechBlue,
                          ),
                        ],
                      ),
                    ),
                    for (final entry in groups[day]!)
                      Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(
                            color: theme.colorScheme.outlineVariant.withValues(
                              alpha: 0.45,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: AppTheme.avocado.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.shopping_bag_outlined,
                                  color: AppTheme.avocado,
                                  size: 21,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      entry.product,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppTheme.innovatechBlue
                                                .withValues(alpha: 0.14),
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Text(
                                            '${numberFormat.format(entry.quantity)} ${ext.unitLabel(entry.unit)}'
                                                .trim(),
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                                  color:
                                                      AppTheme.innovatechBlue,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: theme
                                                .colorScheme
                                                .surfaceContainerHighest,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Text(
                                            DateFormat.jm(
                                              strings.localeName,
                                            ).format(
                                              entry.purchasedAt.toLocal(),
                                            ),
                                            style: theme.textTheme.labelSmall,
                                          ),
                                        ),
                                        if (entry.category.trim().isNotEmpty)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppTheme.avocado
                                                  .withValues(alpha: 0.12),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              _categoryLabel(
                                                strings,
                                                entry.category,
                                              ),
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                    color: AppTheme.avocado,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    if (entry.note != null &&
                                        entry.note!.trim().isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      _noteLine(entry.note!),
                                    ],
                                  ],
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: strings.undo,
                                    onPressed: () async {
                                      if (!await _confirmPurchaseReversal(
                                            context,
                                            entry.product,
                                          ) ||
                                          !context.mounted) {
                                        return;
                                      }
                                      try {
                                        await ref
                                            .read(
                                              purchaseHistoryRepositoryProvider,
                                            )
                                            .reversePurchase(entry.id);
                                        ref.invalidate(purchaseHistoryProvider);
                                        ref.invalidate(pantryItemsProvider);
                                        ref.invalidate(shoppingItemsProvider);
                                        _playSound(ref, AlacenaSound.success);
                                        if (context.mounted) {
                                          _showActionFeedback(
                                            context,
                                            strings.purchaseReversalSuccess,
                                          );
                                        }
                                      } on PurchaseReversalConflict {
                                        _playSound(ref, AlacenaSound.error);
                                        if (context.mounted) {
                                          _showActionFeedback(
                                            context,
                                            strings.purchaseReversalConflict,
                                            type: AppToastType.error,
                                          );
                                        }
                                      } catch (error, stackTrace) {
                                        await LocalErrorLogger.record(
                                          error,
                                          stackTrace,
                                        );
                                        _playSound(ref, AlacenaSound.error);
                                        if (context.mounted) {
                                          _showActionFeedback(
                                            context,
                                            strings.loadingFailed(
                                              'ALA-HISTORY-001',
                                            ),
                                            type: AppToastType.error,
                                          );
                                        }
                                      }
                                    },
                                    icon: const Icon(Icons.undo),
                                  ),
                                  IconButton(
                                    tooltip: strings.delete,
                                    color: theme.colorScheme.error,
                                    onPressed: () async {
                                      final confirmed =
                                          await showAppConfirmDialog(
                                            context,
                                            title: strings.delete,
                                            message:
                                                strings.deletePurchasePrompt,
                                            highlightText: entry.product,
                                            cancelLabel: strings.cancel,
                                            confirmLabel: strings.delete,
                                            variant:
                                                AppDialogVariant.destructive,
                                          );
                                      if (!confirmed || !context.mounted) {
                                        return;
                                      }
                                      try {
                                        await ref
                                            .read(
                                              purchaseHistoryRepositoryProvider,
                                            )
                                            .delete(entry.id);
                                        ref.invalidate(purchaseHistoryProvider);
                                        _playSound(ref, AlacenaSound.delete);
                                        if (context.mounted) {
                                          _showActionFeedback(
                                            context,
                                            strings.toastShoppingDeleted,
                                            type: AppToastType.deleted,
                                          );
                                        }
                                      } catch (error, stackTrace) {
                                        await LocalErrorLogger.record(
                                          error,
                                          stackTrace,
                                        );
                                        _playSound(ref, AlacenaSound.error);
                                        if (context.mounted) {
                                          _showActionFeedback(
                                            context,
                                            strings.loadingFailed(
                                              'ALA-HISTORY-002',
                                            ),
                                            type: AppToastType.error,
                                          );
                                        }
                                      }
                                    },
                                    icon: const Icon(Icons.delete_outline),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

Future<void> _confirmClearPurchaseHistory(
  BuildContext context,
  WidgetRef ref,
  int recordCount,
) async {
  final strings = AppLocalizations.of(context)!;
  final ext = ExtL10n.of(strings.localeName);
  final confirmed = await showAppConfirmDialog(
    context,
    title: ext.tr('deleteHistoryTitle'),
    message: ext.tr('deleteHistoryConfirmBody'),
    highlightText: ext.tr('deleteHistoryCountConfirm', {'count': recordCount}),
    cancelLabel: strings.cancel,
    confirmLabel: ext.tr('deleteHistory'),
    variant: AppDialogVariant.destructive,
    icon: Icons.warning_amber_rounded,
  );
  if (!confirmed || !context.mounted) return;
  try {
    await ref.read(purchaseHistoryRepositoryProvider).clearAll();
    ref.invalidate(purchaseHistoryProvider);
    _playSound(ref, AlacenaSound.delete);
    if (context.mounted) {
      _showActionFeedback(
        context,
        ext.tr('purchaseHistoryDeleted'),
        type: AppToastType.deleted,
      );
    }
  } catch (error, stackTrace) {
    await LocalErrorLogger.record(error, stackTrace);
    _playSound(ref, AlacenaSound.error);
    if (context.mounted) {
      _showActionFeedback(
        context,
        strings.loadingFailed('ALA-HISTORY-003'),
        type: AppToastType.error,
      );
    }
  }
}

Map<String, Object?> _purchaseHistoryEntryToExportMap(
  PurchaseHistoryEntry entry,
) {
  final localDate = entry.purchasedAt.toLocal();
  final price = entry.priceCents == null ? null : entry.priceCents! / 100.0;
  final total = entry.priceCents == null
      ? null
      : (entry.priceCents! / 100.0) * entry.quantity;
  return {
    'id': entry.id,
    'fecha': DateFormat('yyyy-MM-dd').format(localDate),
    'hora': DateFormat('HH:mm:ss').format(localDate),
    'producto': entry.product,
    'cantidad': entry.quantity,
    'unidad': entry.unit,
    'categoria': entry.category,
    if (entry.presentation != null && entry.presentation!.trim().isNotEmpty)
      'presentacion': entry.presentation,
    if (entry.note != null && entry.note!.trim().isNotEmpty) 'nota': entry.note,
    if (price != null) ...{'precio': price, 'total': total},
    'moneda': entry.currency,
  };
}

String _purchaseHistoryToTxt(
  List<PurchaseHistoryEntry> entries, {
  required AppLocalizations strings,
}) {
  final ext = ExtL10n.of(strings.localeName);
  final buffer = StringBuffer();
  buffer.writeln(ext.tr('txtHeader'));
  buffer.writeln(
    '${ext.tr('txtExported')}: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())}',
  );
  buffer.writeln('${ext.tr('txtTotalRecords')}: ${entries.length}');
  final totalsByCurrency = <String, double>{};
  for (final entry in entries) {
    if (entry.priceCents != null) {
      totalsByCurrency.update(
        entry.currency,
        (value) => value + (entry.priceCents! / 100.0) * entry.quantity,
        ifAbsent: () => (entry.priceCents! / 100.0) * entry.quantity,
      );
    }
  }
  if (totalsByCurrency.isNotEmpty) {
    final totals = totalsByCurrency.entries
        .map((e) => '${e.value.toStringAsFixed(2)} ${e.key}')
        .join(', ');
    buffer.writeln(
      '${ext.tr('txtTotalWithPrice')}: $totals',
    );
  }
  buffer.writeln('=' * 48);
  for (final entry in entries) {
    final local = entry.purchasedAt.toLocal();
    buffer.writeln(
      '${ext.tr('txtDate')}: ${DateFormat('yyyy-MM-dd').format(local)}',
    );
    buffer.writeln(
      '${ext.tr('txtTime')}: ${DateFormat('HH:mm:ss').format(local)}',
    );
    buffer.writeln('${ext.tr('txtProduct')}: ${entry.product}');
    buffer.writeln(
      '${ext.tr('txtQuantity')}: ${entry.quantity} ${ext.unitLabel(entry.unit)}',
    );
    buffer.writeln(
      '${ext.tr('txtCategory')}: ${_categoryLabel(strings, entry.category)}',
    );
    if (entry.presentation != null && entry.presentation!.trim().isNotEmpty) {
      buffer.writeln('${ext.tr('txtPresentation')}: ${entry.presentation}');
    }
    if (entry.note != null && entry.note!.trim().isNotEmpty) {
      buffer.writeln('${ext.tr('txtNote')}: ${entry.note}');
    }
    if (entry.priceCents != null) {
      final price = entry.priceCents! / 100.0;
      final total = price * entry.quantity;
      buffer.writeln(
        '${ext.tr('txtPrice')}: ${price.toStringAsFixed(2)} ${entry.currency}',
      );
      buffer.writeln(
        '${ext.tr('txtTotal')}: ${total.toStringAsFixed(2)} ${entry.currency}',
      );
    }
    buffer.writeln('-' * 48);
  }
  return buffer.toString();
}

Future<void> _exportPurchaseHistory(
  BuildContext context,
  WidgetRef ref,
  List<PurchaseHistoryEntry> entries, {
  required String format,
}) async {
  final strings = AppLocalizations.of(context)!;
  final ext = ExtL10n.of(strings.localeName);
  try {
    final now = DateTime.now();
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(now);
    final fileExt = format == 'json' ? 'json' : 'txt';
    final fileName = 'alacena_historial_compras_$stamp.$fileExt';
    String content;
    String mimeType;
    if (format == 'json') {
      final totalsByCurrency = <String, double>{};
      for (final entry in entries) {
        if (entry.priceCents != null) {
          totalsByCurrency.update(
            entry.currency,
            (value) => value + (entry.priceCents! / 100.0) * entry.quantity,
            ifAbsent: () => (entry.priceCents! / 100.0) * entry.quantity,
          );
        }
      }
      final payload = {
        'app': 'Alacena',
        'tipo': 'historial_compras',
        'exportado_en': now.toIso8601String(),
        'total_registros': entries.length,
        if (totalsByCurrency.isNotEmpty)
          'totales': totalsByCurrency.map(
            (k, v) => MapEntry(k, double.parse(v.toStringAsFixed(2))),
          ),
        'compras': entries.map(_purchaseHistoryEntryToExportMap).toList(),
      };
      content = const JsonEncoder.withIndent('  ').convert(payload);
      mimeType = 'application/json';
    } else {
      content = _purchaseHistoryToTxt(entries, strings: strings);
      mimeType = 'text/plain';
    }

    if (content.trim().isEmpty) {
      throw StateError('Exported purchase history content is empty');
    }

    final exported = await ref.read(purchaseHistoryExporterProvider)(
      fileName: fileName,
      content: content,
      mimeType: mimeType,
      dialogTitle: ext.tr('exportHistoryDialogTitle'),
      shareSubject: ext.tr('historyExportSubject'),
    );
    if (!exported) return;

    _playSound(ref, AlacenaSound.success);
    if (context.mounted) {
      _showActionFeedback(
        context,
        ext.tr('historyExported'),
      );
    }
  } catch (error, stackTrace) {
    _playSound(ref, AlacenaSound.error);
    if (context.mounted) {
      _showActionFeedback(
        context,
        ext.tr('historyExportFailed'),
        type: AppToastType.error,
      );
    }
    unawaited(LocalErrorLogger.record(error, stackTrace));
  }
}

Future<void> _showShoppingDialog(
  BuildContext context,
  WidgetRef ref, {
  ShoppingItem? item,
  String? initialName,
}) async {
  final strings = AppLocalizations.of(context)!;
  final name = TextEditingController(text: item?.name ?? initialName);
  final initialQtyText = item?.quantity == null
      ? ''
      : ((item!.quantity! - item.quantity!.roundToDouble()).abs() < 1e-6
            ? item.quantity!.round().toString()
            : item.quantity!.toString());
  final quantity = TextEditingController(text: initialQtyText);
  final note = TextEditingController(text: item?.note);
  final nameKey = GlobalKey<ValidatedTextFieldState>();
  final quantityKey = GlobalKey<ValidatedTextFieldState>();
  final noteKey = GlobalKey<ValidatedTextFieldState>();
  final unitFocusNode = FocusNode();
  String? unit = item?.unit == null ? null : normalizeUnit(item!.unit!);
  String? unitError;
  var photoPath = item?.photoPath ?? '';
  var saving = false;
  final picker = ImagePicker();
  ModalRoute<void>? dialogRoute;
  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      dialogRoute = ModalRoute.of<void>(dialogContext);
      return StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: appDialogShape(Theme.of(context)),
          title: Text(item == null ? strings.addItem : strings.editItem),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ValidatedTextField(
                  key: nameKey,
                  controller: name,
                  label: strings.itemName,
                  validator: validateName,
                  errorText: (result) => _inputValidationText(strings, result),
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  inputFormatters: const [NameInputFormatter()],
                  counterLimit: 60,
                ),
                const SizedBox(height: 10),
                ValidatedTextField(
                  key: quantityKey,
                  controller: quantity,
                  label: '${strings.quantity} *',
                  validator: (value) => validateQuantity(
                    value,
                    unit: unit ?? '',
                    allowZero: item != null,
                  ),
                  errorText: (result) => _inputValidationText(strings, result),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: const [QuantityInputFormatter()],
                  nextFocusNode: unitFocusNode,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  focusNode: unitFocusNode,
                  initialValue: unit,
                  decoration: InputDecoration(
                    labelText: '${strings.unitOptional} *',
                    errorText: unitError,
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
                  onChanged: saving
                      ? null
                      : (value) {
                          setState(() {
                            unit = value;
                            unitError = null;
                          });
                        },
                ),
                const SizedBox(height: 10),
                ValidatedTextField(
                  key: noteKey,
                  controller: note,
                  label: strings.noteLabel,
                  validator: validateNote,
                  errorText: (result) => _inputValidationText(strings, result),
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.newline,
                  inputFormatters: const [NoteInputFormatter()],
                  minLines: 2,
                  maxLines: 4,
                  counterLimit: 300,
                  counterTextBuilder: strings.noteCounter,
                  helperText: strings.noteOptional,
                  semanticLabel: strings.noteSemanticLabel,
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () async {
                    try {
                      final image = await picker.pickImage(
                        source: ImageSource.gallery,
                        maxWidth: 1600,
                        imageQuality: 82,
                      );
                      if (image != null) {
                        final validation = await validatePhotoFile(
                          File(image.path),
                        );
                        if (validation.hasError) {
                          if (!context.mounted) return;
                          _showActionFeedback(
                            context,
                            _inputValidationText(strings, validation),
                            type: AppToastType.error,
                          );
                          return;
                        }
                        photoPath = await _savePhoto(image.path);
                        if (context.mounted) setState(() {});
                      }
                    } catch (error, stackTrace) {
                      if (context.mounted) {
                        await _showPhotoError(context, error, stackTrace);
                      }
                    }
                  },
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(
                    photoPath.isEmpty
                        ? strings.addPhotoOptional
                        : strings.photoSelected,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              icon: const Icon(Icons.close),
              label: Text(strings.cancel),
            ),
            FilledButton.icon(
              onPressed: saving
                  ? null
                  : () async {
                      final validName =
                          nameKey.currentState?.validateAndFocus() ?? false;
                      final validQuantity =
                          quantityKey.currentState?.validateAndFocus() ?? false;
                      final validNote =
                          noteKey.currentState?.validateAndFocus() ?? false;
                      final unitValidation = validateUnit(unit);
                      setState(() {
                        unitError = unitValidation.hasError
                            ? _inputValidationText(strings, unitValidation)
                            : null;
                      });
                      if (!validName ||
                          !validQuantity ||
                          !validNote ||
                          unitValidation.hasError) {
                        if (unitValidation.hasError) {
                          unitFocusNode.requestFocus();
                        }
                        _playSound(ref, AlacenaSound.error);
                        _showActionFeedback(
                          context,
                          strings.inputReviewFields,
                          type: AppToastType.error,
                        );
                        return;
                      }
                      final quantityValidation = validateQuantity(
                        quantity.text,
                        unit: unit!,
                      );
                      final parsedQuantity = quantityValidation.numberValue;
                      setState(() => saving = true);
                      try {
                        final repository = ref.read(shoppingRepositoryProvider);
                        final catalog =
                            ref.read(ingredientCatalogProvider).asData?.value ??
                            const <CatalogIngredient>[];
                        String? resolvedIngredientId = item?.ingredientId;
                        final normalizedName = sanitizeName(
                          name.text,
                        ).trim().toLowerCase();
                        if (resolvedIngredientId == null ||
                            resolvedIngredientId.isEmpty) {
                          for (final c in catalog) {
                            if (c.name.toLowerCase() == normalizedName) {
                              resolvedIngredientId = c.id;
                              break;
                            }
                          }
                          resolvedIngredientId ??= catalog
                              .where((c) {
                                final cn = c.name.toLowerCase();
                                return cn.contains(normalizedName) ||
                                    normalizedName.contains(cn);
                              })
                              .map((c) => c.id)
                              .cast<String?>()
                              .firstWhere((_) => true, orElse: () => null);
                        }
                        final savedItem = ShoppingItem(
                          id: item?.id ?? '',
                          name: sanitizeName(name.text),
                          quantity: parsedQuantity,
                          unit: unit,
                          note: note.text,
                          photoPath: photoPath.isEmpty ? null : photoPath,
                          ingredientId: resolvedIngredientId,
                        );
                        if (item != null) {
                          await repository.update(savedItem);
                          if (!context.mounted) return;
                          ref.invalidate(shoppingItemsProvider);
                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext);
                          }
                          _playSound(ref, AlacenaSound.success);
                          _showActionFeedback(context, strings.toastChangesSaved);
                          return;
                        }
                        final duplicate = (await repository.getAll()).where(
                          (existing) =>
                              sanitizeName(existing.name).toLowerCase() ==
                                  savedItem.name.toLowerCase() &&
                              normalizeUnit(existing.unit ?? '') ==
                                  savedItem.unit,
                        );
                        if (duplicate.isNotEmpty) {
                          final existing = duplicate.first;
                          if (!context.mounted || !dialogContext.mounted) {
                            return;
                          }
                          final choice = await _askDuplicateChoice(
                            context,
                            savedItem.name,
                          );
                          if (!context.mounted ||
                              !dialogContext.mounted ||
                              choice == _DuplicateChoice.cancel) {
                            return;
                          }
                          if (choice == _DuplicateChoice.sum) {
                            final combinedQuantity =
                                (existing.quantity ?? 0) +
                                (savedItem.quantity ?? 0);
                            final combinedValidation = validateQuantity(
                              combinedQuantity.toString(),
                              unit: unit!,
                            );
                            if (combinedValidation.hasError) {
                              _playSound(ref, AlacenaSound.error);
                              _showActionFeedback(
                                context,
                                _inputValidationText(
                                  strings,
                                  combinedValidation,
                                ),
                                type: AppToastType.error,
                              );
                              return;
                            }
                            await repository.update(
                              ShoppingItem(
                                id: existing.id,
                                name: savedItem.name,
                                quantity: combinedQuantity,
                                unit: savedItem.unit,
                                photoPath:
                                    savedItem.photoPath ?? existing.photoPath,
                                note:
                                    normalizeNote(savedItem.note) ??
                                    existing.note,
                                ingredientId: existing.ingredientId,
                              ),
                            );
                          } else {
                            await repository.add(savedItem);
                          }
                        } else {
                          await repository.add(savedItem);
                        }
                        ref.invalidate(shoppingItemsProvider);
                        if (dialogContext.mounted) Navigator.pop(dialogContext);
                        _playSound(ref, AlacenaSound.success);
                        if (context.mounted) {
                          _showActionFeedback(
                            context,
                            ExtL10n.of(
                              strings.localeName,
                            ).tr('quickAddedToShoppingToast'),
                          );
                        }
                      } on InputValidationException catch (error) {
                        _playSound(ref, AlacenaSound.error);
                        if (context.mounted) {
                          _showActionFeedback(
                            context,
                            _inputValidationText(strings, error.result),
                            type: AppToastType.error,
                          );
                        }
                      } catch (error, stackTrace) {
                        await LocalErrorLogger.record(error, stackTrace);
                        _playSound(ref, AlacenaSound.error);
                        if (context.mounted) {
                          _showActionFeedback(
                            context,
                            strings.loadingFailed('ALA-SHOP-001'),
                            type: AppToastType.error,
                          );
                        }
                      } finally {
                        if (dialogContext.mounted) {
                          setState(() => saving = false);
                        }
                      }
                    },
              icon: const Icon(Icons.save_outlined),
              label: Text(strings.save),
            ),
          ],
        ),
      );
    },
  );
  await dialogRoute?.completed;
  name.dispose();
  quantity.dispose();
  note.dispose();
  unitFocusNode.dispose();
}

Future<bool> _showReadOnlyItemDetails(
  BuildContext context, {
  required String title,
  required Widget avatar,
  required List<_ItemDetailField> fields,
  String? photoPath,
  String? imageAsset,
}) async {
  final strings = AppLocalizations.of(context)!;
  final imageSource = resolveItemImageSource(
    photoPath: photoPath,
    imageAsset: imageAsset,
  );
  final photoFile = photoPath != null && photoPath.isNotEmpty
      ? File(photoPath)
      : null;
  final hasFilePreview = photoFile != null && photoFile.existsSync();
  final hasAssetPreview =
      !hasFilePreview && imageAsset != null && imageAsset.trim().isNotEmpty;
  final hasImagePreview = hasFilePreview || hasAssetPreview;
  final hasContent = hasImagePreview || fields.isNotEmpty;
  void openViewer(BuildContext ctx) {
    if (imageSource == null) return;
    showZoomableImageViewer(ctx, source: imageSource, title: title);
  }

  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      shape: appDialogShape(Theme.of(dialogContext)),
      title: Row(
        children: [
          if (imageSource == null)
            avatar
          else
            Semantics(
              button: true,
              label: strings.viewPhoto,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => openViewer(dialogContext),
                child: avatar,
              ),
            ),
          const SizedBox(width: 12),
          Expanded(child: Text(title)),
        ],
      ),
      content: !hasContent
          ? null
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasImagePreview) ...[
                    Semantics(
                      button: true,
                      label: strings.viewPhoto,
                      child: Material(
                        borderRadius: BorderRadius.circular(12),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => openViewer(dialogContext),
                          child: SizedBox(
                            height: 150,
                            width: double.infinity,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (hasFilePreview)
                                  Image.file(
                                    photoFile,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stack) =>
                                        const SizedBox.shrink(),
                                  )
                                else
                                  Image.asset(
                                    imageAsset!.trim(),
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stack) =>
                                        const SizedBox.shrink(),
                                  ),
                                Positioned(
                                  right: 8,
                                  bottom: 8,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(
                                        alpha: 0.56,
                                      ),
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
                      ),
                    ),
                    if (fields.isNotEmpty) const SizedBox(height: 12),
                  ],
                  for (final field in fields) _ItemDetailRow(field: field),
                ],
              ),
            ),
      actions: [
        TextButton.icon(
          onPressed: () => Navigator.pop(dialogContext, false),
          icon: const Icon(Icons.close),
          label: Text(strings.close),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(dialogContext, true),
          icon: const Icon(Icons.edit_outlined),
          label: Text(strings.edit),
        ),
      ],
    ),
  );
  return result ?? false;
}

class _ItemDetailField {
  const _ItemDetailField({
    required this.icon,
    required this.label,
    required this.value,
    this.isWarning = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isWarning;
}

class _ItemDetailRow extends StatelessWidget {
  const _ItemDetailRow({required this.field});

  final _ItemDetailField field;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = field.isWarning
        ? theme.colorScheme.error
        : theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 2, end: 12),
            child: Icon(field.icon, size: 20, color: accent),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  field.label,
                  style: theme.textTheme.labelMedium?.copyWith(color: accent),
                ),
                const SizedBox(height: 2),
                Text(
                  field.value,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: field.isWarning ? theme.colorScheme.error : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _noteLine(String note) => Row(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    const Padding(
      padding: EdgeInsetsDirectional.only(end: 4, top: 2),
      child: Icon(Icons.sticky_note_2_outlined, size: 15),
    ),
    Expanded(child: Text(note, maxLines: 2, overflow: TextOverflow.ellipsis)),
  ],
);

enum QuickCatalogTarget { pantry, shopping }

class _IndexedCatalogEntry {
  const _IndexedCatalogEntry({
    required this.ingredient,
    required this.key,
    required this.displayName,
    required this.sortKey,
    required this.group,
    required this.localizedGroup,
    required this.safeDefaultUnit,
    required this.imageAsset,
    required this.searchBlob,
  });

  final CatalogIngredient ingredient;
  final String key;
  final String displayName;
  final String sortKey;
  final String group;
  final String localizedGroup;
  final String safeDefaultUnit;
  final String? imageAsset;
  final String searchBlob;
}

class QuickCatalogScreen extends ConsumerStatefulWidget {
  const QuickCatalogScreen({
    super.key,
    this.initialTarget = QuickCatalogTarget.pantry,
  });

  final QuickCatalogTarget initialTarget;

  @override
  ConsumerState<QuickCatalogScreen> createState() => _QuickCatalogScreenState();
}

class _QuickCatalogScreenState extends ConsumerState<QuickCatalogScreen> {
  final _search = TextEditingController();
  late QuickCatalogTarget _target;
  String _query = '';
  String _category = 'all';
  String _state = 'all'; // all, have, missing
  String _sort = 'name'; // name, missingFirst
  bool _onlyWithPhoto = false;
  final Set<String> _expandedGroups = <String>{};
  bool _initializedExpanded = false;

  // Reference-keyed memoized structures so toggling Despensa <-> Compras
  // or typing in search runs in sub-millisecond O(1)/O(matches) without re-indexing.
  List<CatalogIngredient>? _cachedCatalogRef;
  List<Dish>? _cachedDishesRef;
  Map<String, String>? _cachedAliasesRef;
  String? _cachedLocale;
  List<_IndexedCatalogEntry> _cachedEntries = const [];
  List<String> _cachedCategories = const ['all'];

  List<PantryItem>? _cachedPantryRef;
  Map<String, PantryItem> _cachedPantryByKey = const {};

  List<ShoppingItem>? _cachedShoppingRef;
  Map<String, ShoppingItem> _cachedShoppingByKey = const {};

  final Set<String> _inFlightKeys = <String>{};
  final Set<String> _optimisticAddedPantryKeys = <String>{};
  final Set<String> _optimisticAddedShoppingKeys = <String>{};

  static const _fixedOrder = <String>[
    'Frutas y Vegetales',
    'Carnes',
    'Pescados y Mariscos',
    'Lácteos',
    'Cereales y Granos',
    'Legumbres',
    'Condimentos y Especias',
    'Bebidas',
    'Snacks',
    'Hogar y Cuidado Personal',
    'Otros',
  ];

  @override
  void initState() {
    super.initState();
    _target = widget.initialTarget;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _titleCase(String value) {
    final clean = value.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (clean.isEmpty) return clean;
    const small = {
      'de',
      'del',
      'la',
      'el',
      'y',
      'en',
      'con',
      'para',
      'al',
      'a',
      'los',
      'las',
    };
    final parts = clean.split(' ');
    return parts
        .asMap()
        .entries
        .map((e) {
          final w = e.value;
          if (w.isEmpty) return w;
          final lower = w.toLowerCase();
          if (e.key > 0 && small.contains(lower)) return lower;
          return lower[0].toUpperCase() + lower.substring(1);
        })
        .join(' ');
  }

  String _categoryLabel(String raw) {
    const map = {
      'viveres': 'Frutas y Vegetales',
      'víveres': 'Frutas y Vegetales',
      'frutas': 'Frutas',
      'vegetales': 'Vegetales',
      'carnes': 'Carnes',
      'pescados': 'Pescados y Mariscos',
      'pescados y mariscos': 'Pescados y Mariscos',
      'lacteos': 'Lácteos',
      'lácteos': 'Lácteos',
      'granos': 'Cereales y Granos',
      'legumbres': 'Legumbres',
      'condimentos': 'Condimentos',
      'especias': 'Especias',
      'bebidas': 'Bebidas',
      'limpieza': 'Hogar y Cuidado Personal',
      'hogar': 'Hogar y Cuidado Personal',
      'otros': 'Otros',
      'snacks': 'Snacks',
      'panadería y cereales': 'Panadería y Cereales',
      'panaderia y cereales': 'Panadería y Cereales',
    };
    return map[raw.toLowerCase()] ?? _titleCase(raw);
  }

  String _groupFor(CatalogIngredient i) {
    final n = i.name.toLowerCase();
    final c = i.category.toLowerCase();
    if (c == 'carnes') {
      if (n.contains('atún') ||
          n.contains('atun') ||
          n.contains('tuna') ||
          n.contains('sardina') ||
          n.contains('bacalao') ||
          n.contains('arenque') ||
          n.contains('camar') ||
          n.contains('pescado') ||
          n.contains('salm') ||
          n.contains('marisco')) {
        return 'Pescados y Mariscos';
      }
      return 'Carnes';
    }
    if (c == 'pescados y mariscos') return 'Pescados y Mariscos';
    if (c == 'lacteos' || c == 'lácteos') return 'Lácteos';
    if (c == 'granos') return 'Cereales y Granos';
    if (c == 'legumbres') return 'Legumbres';
    if (c == 'condimentos' || c == 'especias') return 'Condimentos y Especias';
    if (c == 'bebidas') return 'Bebidas';
    if (c == 'viveres' || c == 'víveres' || c == 'frutas' || c == 'vegetales') {
      return 'Frutas y Vegetales';
    }
    if (c == 'limpieza' || c == 'hogar') return 'Hogar y Cuidado Personal';
    if (c == 'otros' || c == 'snacks') {
      return c == 'snacks' ? 'Snacks' : 'Otros';
    }
    if (c == 'panadería y cereales' || c == 'panaderia y cereales') {
      return 'Panadería y Cereales';
    }
    return _categoryLabel(c);
  }

  static int _compareGroups(String a, String b) {
    final ia = _fixedOrder.indexOf(a);
    final ib = _fixedOrder.indexOf(b);
    if (ia != -1 || ib != -1) {
      return (ia == -1 ? 999 : ia).compareTo(ib == -1 ? 999 : ib);
    }
    return a.compareTo(b);
  }

  void _ensureCatalogIndex({
    required List<CatalogIngredient> catalog,
    required List<Dish> dishes,
    required Map<String, String> aliases,
    required SuggestionEngine engine,
    required String locale,
  }) {
    if (identical(catalog, _cachedCatalogRef) &&
        identical(dishes, _cachedDishesRef) &&
        identical(aliases, _cachedAliasesRef) &&
        locale == _cachedLocale) {
      return;
    }

    final byKey = <String, CatalogIngredient>{};
    for (final c in catalog) {
      final k = engine.normalize(c.name, aliases);
      final existing = byKey[k];
      if (existing == null ||
          ((existing.imageAsset ?? '').isEmpty &&
              (c.imageAsset ?? '').isNotEmpty)) {
        byKey[k] = c;
      }
    }
    for (final dish in dishes) {
      for (final ing in dish.ingredients) {
        final k = engine.normalize(ing.name, aliases);
        byKey.putIfAbsent(
          k,
          () => CatalogIngredient(
            id: 'dish:$k',
            name: _titleCase(ing.name),
            category: 'otros',
            defaultUnit: ing.unit ?? 'unidad',
            source: 'seed',
          ),
        );
      }
    }

    final ext = ExtL10n.of(locale);
    final entries = <_IndexedCatalogEntry>[];
    final catSet = <String>{};

    for (final entry in byKey.entries) {
      final c = entry.value;
      final displayName = _titleCase(c.localizedName(locale));
      final group = _groupFor(c);
      final localizedGroup = ext.foodGroupLabel(group);
      catSet.add(group);
      final normDefaultUnit = normalizeUnit(c.defaultUnit);
      final safeDefaultUnit = supportedUnits.contains(normDefaultUnit)
          ? normDefaultUnit
          : 'unidad';
      final image = (c.imageAsset ?? '').isNotEmpty ? c.imageAsset : null;
      final searchTokens = <String>[
        c.name,
        displayName,
        group,
        localizedGroup,
        ...c.aliases,
        ...c.translations.values,
      ];
      final searchBlob = searchTokens
          .map(normalizePantrySearchText)
          .where((s) => s.isNotEmpty)
          .toSet()
          .join(' | ');

      entries.add(
        _IndexedCatalogEntry(
          ingredient: c,
          key: entry.key,
          displayName: displayName,
          sortKey: normalizePantrySearchText(displayName),
          group: group,
          localizedGroup: localizedGroup,
          safeDefaultUnit: safeDefaultUnit,
          imageAsset: image,
          searchBlob: searchBlob,
        ),
      );
    }

    entries.sort((a, b) => a.sortKey.compareTo(b.sortKey));
    final categories = <String>['all', ...(catSet.toList()..sort(_compareGroups))];

    _cachedCatalogRef = catalog;
    _cachedDishesRef = dishes;
    _cachedAliasesRef = aliases;
    _cachedLocale = locale;
    _cachedEntries = entries;
    _cachedCategories = categories;

    if (!_initializedExpanded) {
      _expandedGroups
        ..clear()
        ..addAll(categories.where((c) => c != 'all').take(2));
      _initializedExpanded = true;
    }
  }

  Map<String, PantryItem> _resolvePantryByKey(
    List<PantryItem> items,
    SuggestionEngine engine,
    Map<String, String> aliases,
  ) {
    if (identical(items, _cachedPantryRef)) return _cachedPantryByKey;
    final map = <String, PantryItem>{};
    for (final item in items) {
      map[engine.normalize(item.name, aliases)] = item;
    }
    _cachedPantryRef = items;
    _cachedPantryByKey = map;
    _optimisticAddedPantryKeys.clear();
    return map;
  }

  Map<String, ShoppingItem> _resolveShoppingByKey(
    List<ShoppingItem> items,
    SuggestionEngine engine,
    Map<String, String> aliases,
  ) {
    if (identical(items, _cachedShoppingRef)) return _cachedShoppingByKey;
    final map = <String, ShoppingItem>{};
    for (final item in items) {
      map[engine.normalize(item.name, aliases)] = item;
    }
    _cachedShoppingRef = items;
    _cachedShoppingByKey = map;
    _optimisticAddedShoppingKeys.clear();
    return map;
  }

  bool _matchesTokens(_IndexedCatalogEntry entry, List<String> tokens) {
    if (tokens.isEmpty) return true;
    for (final t in tokens) {
      if (entry.searchBlob.contains(t)) continue;
      if (t.length > 2 && t.endsWith('s')) {
        final singular = t.substring(0, t.length - 1);
        if (entry.searchBlob.contains(singular)) continue;
      }
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final ext = ExtL10n.of(strings.localeName);
    final data = ref.watch(suggestionInputsProvider);
    final livePantryAsync = ref.watch(pantryItemsProvider);
    final shoppingAsync = ref.watch(shoppingItemsProvider);
    final catalogAsync = ref.watch(ingredientCatalogProvider);
    final engine = ref.read(suggestionEngineProvider);

    final input = data.asData?.value;
    final catalog = catalogAsync.asData?.value;

    if (input == null && data.isLoading && catalog == null) {
      return Scaffold(
        appBar: AppBar(title: Text(strings.quickRegistration)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (data.hasError && input == null) {
      return Scaffold(
        appBar: AppBar(title: Text(strings.quickRegistration)),
        body: _ErrorMessage(
          error: data.error!,
          stackTrace: data.stackTrace,
          onRetry: () {
            ref.invalidate(suggestionInputsProvider);
            ref.invalidate(ingredientCatalogProvider);
            ref.invalidate(pantryItemsProvider);
            ref.invalidate(shoppingItemsProvider);
          },
        ),
      );
    }

    final resolvedInput =
        input ??
        const SuggestionInputs(
          dishes: [],
          pantryItems: [],
          aliases: {},
          assumedBasics: [],
        );
    final resolvedCatalog = catalog ?? const <CatalogIngredient>[];
    final pantryItems =
        livePantryAsync.asData?.value ?? resolvedInput.pantryItems;
    final shoppingItems =
        shoppingAsync.asData?.value ?? const <ShoppingItem>[];

    _ensureCatalogIndex(
      catalog: resolvedCatalog,
      dishes: resolvedInput.dishes,
      aliases: resolvedInput.aliases,
      engine: engine,
      locale: strings.localeName,
    );

    final pantryByKey = _resolvePantryByKey(
      pantryItems,
      engine,
      resolvedInput.aliases,
    );
    final shoppingByKey = _resolveShoppingByKey(
      shoppingItems,
      engine,
      resolvedInput.aliases,
    );

    final isShoppingTarget = _target == QuickCatalogTarget.shopping;
    bool isInPantry(String k) =>
        pantryByKey.containsKey(k) || _optimisticAddedPantryKeys.contains(k);
    bool isInShopping(String k) =>
        shoppingByKey.containsKey(k) ||
        _optimisticAddedShoppingKeys.contains(k);
    bool isInActiveTarget(String k) =>
        isShoppingTarget ? isInShopping(k) : isInPantry(k);

    final normalizedQuery = normalizePantrySearchText(_query);
    final queryTokens = normalizedQuery.isEmpty
        ? const <String>[]
        : normalizedQuery.split(' ').where((t) => t.isNotEmpty).toList();

    final filtered = <_IndexedCatalogEntry>[];
    for (final entry in _cachedEntries) {
      if (queryTokens.isNotEmpty && !_matchesTokens(entry, queryTokens)) {
        continue;
      }
      if (_onlyWithPhoto && entry.imageAsset == null) {
        continue;
      }
      if (_category != 'all' && entry.group != _category) {
        continue;
      }
      final activeAdded = isInActiveTarget(entry.key);
      if (_state == 'have' && !activeAdded) continue;
      if (_state == 'missing' && activeAdded) continue;
      filtered.add(entry);
    }

    if (_sort == 'missingFirst') {
      filtered.sort((a, b) {
        final aa = isInActiveTarget(a.key) ? 1 : 0;
        final bb = isInActiveTarget(b.key) ? 1 : 0;
        if (aa != bb) return aa.compareTo(bb);
        return a.sortKey.compareTo(b.sortKey);
      });
    }

    final useFlatResults =
        queryTokens.isNotEmpty ||
        _category != 'all' ||
        _state != 'all' ||
        _onlyWithPhoto ||
        _sort == 'missingFirst';

    // Build virtualized display rows: either flat list (when filtering/searching)
    // or collapsible category headers + items in one fast SliverList.builder.
    final List<({String? groupHeader, int groupCount, _IndexedCatalogEntry? item})>
    displayRows = [];

    if (useFlatResults) {
      for (final item in filtered) {
        displayRows.add((groupHeader: null, groupCount: 0, item: item));
      }
    } else {
      final groups = <String, List<_IndexedCatalogEntry>>{};
      for (final item in filtered) {
        groups.putIfAbsent(item.group, () => []).add(item);
      }
      final groupNames = groups.keys.toList()..sort(_compareGroups);
      for (final g in groupNames) {
        final gItems = groups[g]!;
        displayRows.add(
          (groupHeader: g, groupCount: gItems.length, item: null),
        );
        if (_expandedGroups.contains(g)) {
          for (final item in gItems) {
            displayRows.add((groupHeader: null, groupCount: 0, item: item));
          }
        }
      }
    }

    final pantryCount = pantryByKey.length + _optimisticAddedPantryKeys.length;
    final shoppingCount =
        shoppingByKey.length + _optimisticAddedShoppingKeys.length;

    Future<void> quickToggleEntry(_IndexedCatalogEntry entry) async {
      final k = entry.key;
      if (!_inFlightKeys.add(k)) return;
      final c = entry.ingredient;
      final matchingPantry = pantryByKey[k];
      final matchingShopping = shoppingByKey[k];

      try {
        if (isShoppingTarget) {
          if (matchingShopping != null) {
            await _deleteShoppingItem(context, ref, matchingShopping);
          } else if (_optimisticAddedShoppingKeys.contains(k)) {
            return;
          } else {
            if (mounted) {
              setState(() => _optimisticAddedShoppingKeys.add(k));
            }
            await ref
                .read(shoppingRepositoryProvider)
                .add(
                  ShoppingItem(
                    id: '',
                    name: entry.displayName,
                    quantity: 1,
                    unit: entry.safeDefaultUnit,
                    ingredientId: c.id.startsWith('dish:') ? null : c.id,
                    imageAsset: entry.imageAsset,
                  ),
                );
            ref.invalidate(shoppingItemsProvider);
            _playSound(ref, AlacenaSound.success);
            if (context.mounted) {
              _showActionFeedback(
                context,
                ext.tr('quickAddedToShoppingToast'),
              );
            }
          }
        } else {
          if (matchingPantry != null) {
            await _deletePantryItem(context, ref, matchingPantry);
          } else if (_optimisticAddedPantryKeys.contains(k)) {
            return;
          } else {
            if (mounted) {
              setState(() => _optimisticAddedPantryKeys.add(k));
            }
            await ref
                .read(pantryRepositoryProvider)
                .save(
                  PantryItem(
                    id: const Uuid().v4(),
                    name: entry.displayName,
                    category: c.category,
                    quantity: 1,
                    unit: entry.safeDefaultUnit,
                    ingredientId: c.id.startsWith('dish:') ? null : c.id,
                    imageAsset: entry.imageAsset,
                  ),
                );
            ref.invalidate(pantryItemsProvider);
            ref.invalidate(suggestionInputsProvider);
            _playSound(ref, AlacenaSound.success);
            if (context.mounted) {
              _showActionFeedback(
                context,
                ext.tr('quickAddedToPantryToast'),
              );
            }
          }
        }
      } catch (e, st) {
        if (mounted) {
          setState(() {
            _optimisticAddedPantryKeys.remove(k);
            _optimisticAddedShoppingKeys.remove(k);
          });
        }
        await LocalErrorLogger.record(e, st);
        _playSound(ref, AlacenaSound.error);
        if (context.mounted) {
          _showActionFeedback(
            context,
            strings.toastActionFailed,
            type: AppToastType.error,
          );
        }
      } finally {
        _inFlightKeys.remove(k);
      }
    }

    Widget buildCatalogTile(_IndexedCatalogEntry entry) {
      final c = entry.ingredient;
      final k = entry.key;
      final inPantry = isInPantry(k);
      final inShopping = isInShopping(k);
      final activeSelected = isShoppingTarget ? inShopping : inPantry;
      final matchingPantry = pantryByKey[k];
      final matchingShopping = shoppingByKey[k];
      final photoSource = resolveItemImageSource(imageAsset: entry.imageAsset);
      final theme = Theme.of(context);
      final accent = isShoppingTarget
          ? AppTheme.innovatechBlue
          : AppTheme.avocado;

      Future<void> openCatalogMenu([Offset? globalPos]) async {
        await showContextActionMenu(
          context,
          title: entry.displayName,
          subtitle:
              '${entry.localizedGroup} · ${inPantry ? strings.available : strings.missing}',
          globalPosition: globalPos,
          actions: [
            if (matchingPantry != null)
              ContextMenuAction(
                id: 'view_catalog_pantry',
                label: strings.contextViewDetails,
                icon: Icons.visibility_outlined,
                onSelected: () => _showPantryItemDetails(
                  context,
                  ref,
                  item: matchingPantry,
                ),
              ),
            ContextMenuAction(
              id: 'edit_catalog_item',
              label: strings.edit,
              icon: Icons.edit_outlined,
              onSelected: () {
                if (isShoppingTarget) {
                  if (matchingShopping == null) {
                    _showShoppingDialog(
                      context,
                      ref,
                      initialName: entry.displayName,
                    );
                  } else {
                    _showShoppingDialog(
                      context,
                      ref,
                      item: matchingShopping,
                    );
                  }
                } else if (matchingPantry == null) {
                  _showPantryDialog(
                    context,
                    ref,
                    initialName: entry.displayName,
                  );
                } else {
                  _showPantryDialog(
                    context,
                    ref,
                    item: matchingPantry,
                  );
                }
              },
            ),
            if (!inPantry)
              ContextMenuAction(
                id: 'add_catalog_pantry',
                label: strings.contextAddToPantry,
                icon: Icons.kitchen_outlined,
                onSelected: () async {
                  try {
                    await ref
                        .read(pantryRepositoryProvider)
                        .save(
                          PantryItem(
                            id: const Uuid().v4(),
                            name: entry.displayName,
                            category: c.category,
                            quantity: 1,
                            unit: entry.safeDefaultUnit,
                            ingredientId: c.id.startsWith('dish:') ? null : c.id,
                            imageAsset: entry.imageAsset,
                          ),
                        );
                    ref.invalidate(pantryItemsProvider);
                    ref.invalidate(suggestionInputsProvider);
                    _playSound(ref, AlacenaSound.success);
                    if (context.mounted) {
                      _showActionFeedback(
                        context,
                        ext.tr('quickAddedToPantryToast'),
                      );
                    }
                  } catch (err, st) {
                    await LocalErrorLogger.record(err, st);
                    _playSound(ref, AlacenaSound.error);
                    if (context.mounted) {
                      _showActionFeedback(
                        context,
                        strings.toastActionFailed,
                        type: AppToastType.error,
                      );
                    }
                  }
                },
              ),
            if (!inShopping)
              ContextMenuAction(
                id: 'add_catalog_shopping',
                label: strings.contextAddToShopping,
                icon: Icons.add_shopping_cart_outlined,
                onSelected: () async {
                  try {
                    await ref
                        .read(shoppingRepositoryProvider)
                        .add(
                          ShoppingItem(
                            id: '',
                            name: entry.displayName,
                            quantity: 1,
                            unit: entry.safeDefaultUnit,
                            ingredientId: c.id.startsWith('dish:') ? null : c.id,
                            imageAsset: entry.imageAsset,
                          ),
                        );
                    ref.invalidate(shoppingItemsProvider);
                    _playSound(ref, AlacenaSound.success);
                    if (context.mounted) {
                      _showActionFeedback(
                        context,
                        ext.tr('quickAddedToShoppingToast'),
                      );
                    }
                  } catch (err, st) {
                    await LocalErrorLogger.record(err, st);
                    _playSound(ref, AlacenaSound.error);
                    if (context.mounted) {
                      _showActionFeedback(
                        context,
                        strings.toastActionFailed,
                        type: AppToastType.error,
                      );
                    }
                  }
                },
              ),
            if (matchingPantry != null)
              ContextMenuAction(
                id: 'delete_catalog_pantry',
                label: strings.delete,
                icon: Icons.delete_outline,
                isDestructive: true,
                onSelected: () =>
                    _deletePantryItem(context, ref, matchingPantry),
              ),
          ],
        );
      }

      final thumb = _itemImageLeading(
        imageAsset: entry.imageAsset,
        fallbackIcon: Icons.local_grocery_store_outlined,
        size: 52,
      );

      final leadingWidget = photoSource == null
          ? thumb
          : Semantics(
              button: true,
              label: strings.viewPhoto,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => showZoomableImageViewer(
                  context,
                  source: photoSource,
                  title: entry.displayName,
                ),
                child: SizedBox(
                  width: 52,
                  height: 52,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: thumb,
                      ),
                      Positioned(
                        right: 2,
                        bottom: 2,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.58),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(2),
                            child: Icon(
                              Icons.zoom_in_rounded,
                              size: 11,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );

      return ContextMenuRegion(
        onSecondaryTap: (pos) => openCatalogMenu(pos),
        child: Card(
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: activeSelected
                  ? accent.withValues(alpha: 0.45)
                  : theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            onLongPress: () => openCatalogMenu(),
            onTap: () => quickToggleEntry(entry),
            leading: leadingWidget,
            title: Text(
              entry.displayName,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  entry.localizedGroup,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (inPantry)
                  _StatusPill(
                    label: strings.pantry,
                    color: AppTheme.avocado,
                    icon: Icons.check,
                  ),
                if (inShopping)
                  _StatusPill(
                    label: strings.shopping,
                    color: AppTheme.innovatechBlue,
                    icon: Icons.shopping_cart,
                  ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: strings.quickAddWithNote,
                  icon: const Icon(Icons.edit_note_outlined),
                  onPressed: () {
                    if (isShoppingTarget) {
                      if (matchingShopping == null) {
                        _showShoppingDialog(
                          context,
                          ref,
                          initialName: entry.displayName,
                        );
                      } else {
                        _showShoppingDialog(
                          context,
                          ref,
                          item: matchingShopping,
                        );
                      }
                    } else if (matchingPantry == null) {
                      _showPantryDialog(
                        context,
                        ref,
                        initialName: entry.displayName,
                      );
                    } else {
                      _showPantryDialog(
                        context,
                        ref,
                        item: matchingPantry,
                      );
                    }
                  },
                ),
                IconButton(
                  tooltip: activeSelected
                      ? (isShoppingTarget ? strings.shopping : strings.available)
                      : strings.addItem,
                  icon: Icon(
                    activeSelected
                        ? Icons.check_circle_rounded
                        : (isShoppingTarget
                              ? Icons.add_shopping_cart_outlined
                              : Icons.add_circle_outline),
                    color: activeSelected ? accent : null,
                  ),
                  onPressed: () => quickToggleEntry(entry),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.quickRegistration),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Center(
              child: CountBadge(
                count: filtered.length,
                color: isShoppingTarget
                    ? AppTheme.innovatechBlue
                    : AppTheme.avocado,
                size: 24,
              ),
            ),
          ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.innovatechDark,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppTheme.innovatechCyan.withValues(
                              alpha: 0.32,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SegmentedButton<QuickCatalogTarget>(
                              key: const ValueKey(
                                'quick_catalog_target_switch',
                              ),
                              style: SegmentedButton.styleFrom(
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.06,
                                ),
                                foregroundColor: Colors.white.withValues(
                                  alpha: 0.85,
                                ),
                                selectedBackgroundColor:
                                    AppTheme.innovatechCyan,
                                selectedForegroundColor: Colors.black,
                              ),
                              segments: [
                                ButtonSegment(
                                  value: QuickCatalogTarget.pantry,
                                  icon: const Icon(Icons.kitchen_outlined),
                                  label: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          strings.pantry,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      CountBadge(
                                        count: pantryCount,
                                        color: AppTheme.avocado,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                                ButtonSegment(
                                  value: QuickCatalogTarget.shopping,
                                  icon: const Icon(
                                    Icons.shopping_cart_outlined,
                                  ),
                                  label: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          strings.shopping,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      CountBadge(
                                        count: shoppingCount,
                                        color: AppTheme.innovatechBlue,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              selected: {_target},
                              onSelectionChanged: (sel) {
                                if (sel.isEmpty || sel.first == _target) return;
                                _playSound(ref, AlacenaSound.click);
                                setState(() => _target = sel.first);
                              },
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              key: const ValueKey('quick_catalog_search_field'),
                              controller: _search,
                              textInputAction: TextInputAction.search,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                hintText: strings.searchFoodHint,
                                hintStyle: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.6),
                                ),
                                filled: true,
                                fillColor: AppTheme.innovatechDarkSurface,
                                prefixIcon: const Icon(
                                  Icons.search,
                                  color: AppTheme.innovatechCyan,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                                isDense: true,
                                suffixIcon: _query.isEmpty
                                    ? null
                                    : IconButton(
                                        key: const ValueKey(
                                          'quick_catalog_clear_search',
                                        ),
                                        tooltip: strings.clearSearch,
                                        icon: const Icon(
                                          Icons.close,
                                          color: Colors.white,
                                        ),
                                        onPressed: () {
                                          _playSound(ref, AlacenaSound.click);
                                          _search.clear();
                                          setState(() => _query = '');
                                        },
                                      ),
                              ),
                              onChanged: (v) =>
                                  setState(() => _query = v.trim()),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final c in _cachedCategories)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: 8,
                                ),
                                child: ChoiceChip(
                                  label: Text(
                                    c == 'all'
                                        ? strings.allFilter
                                        : ext.foodGroupLabel(c),
                                  ),
                                  selected: _category == c,
                                  onSelected: (_) {
                                    _playSound(ref, AlacenaSound.click);
                                    setState(() => _category = c);
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            FilterChip(
                              label: Text(strings.available),
                              selected: _state == 'have',
                              onSelected: (v) {
                                _playSound(ref, AlacenaSound.click);
                                setState(() => _state = v ? 'have' : 'all');
                              },
                            ),
                            const SizedBox(width: 8),
                            FilterChip(
                              label: Text(strings.missing),
                              selected: _state == 'missing',
                              onSelected: (v) {
                                _playSound(ref, AlacenaSound.click);
                                setState(
                                  () => _state = v ? 'missing' : 'all',
                                );
                              },
                            ),
                            const SizedBox(width: 8),
                            FilterChip(
                              label: Text(strings.withPhotoFilter),
                              selected: _onlyWithPhoto,
                              onSelected: (v) {
                                _playSound(ref, AlacenaSound.click);
                                setState(() => _onlyWithPhoto = v);
                              },
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: const Text('A-Z'),
                              selected: _sort == 'name',
                              onSelected: (_) {
                                _playSound(ref, AlacenaSound.click);
                                setState(() => _sort = 'name');
                              },
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: Text(strings.missingFirstSort),
                              selected: _sort == 'missingFirst',
                              onSelected: (_) {
                                _playSound(ref, AlacenaSound.click);
                                setState(() => _sort = 'missingFirst');
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                  ),
                ),
              ),
              if (displayRows.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 52,
                            color: Theme.of(context).colorScheme.outline,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            strings.noResultsLabel,
                            textAlign: TextAlign.center,
                          ),
                          if (_query.isNotEmpty ||
                              _category != 'all' ||
                              _state != 'all' ||
                              _onlyWithPhoto) ...[
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: () {
                                _playSound(ref, AlacenaSound.click);
                                _search.clear();
                                setState(() {
                                  _query = '';
                                  _category = 'all';
                                  _state = 'all';
                                  _onlyWithPhoto = false;
                                });
                              },
                              icon: const Icon(Icons.filter_alt_off_outlined),
                              label: Text(strings.clearFilters),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 12, 24),
                  sliver: SliverList.builder(
                    itemCount: displayRows.length,
                    itemBuilder: (context, index) {
                      final row = displayRows[index];
                      if (row.groupHeader != null) {
                        final g = row.groupHeader!;
                        final isExpanded = _expandedGroups.contains(g);
                        return Card(
                          margin: const EdgeInsets.only(top: 4, bottom: 6),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            onTap: () {
                              _playSound(ref, AlacenaSound.click);
                              setState(() {
                                if (isExpanded) {
                                  _expandedGroups.remove(g);
                                } else {
                                  _expandedGroups.add(g);
                                }
                              });
                            },
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    ext.foodGroupLabel(g),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ),
                                CountBadge(
                                  count: row.groupCount,
                                  color: Theme.of(context).colorScheme.primary,
                                  size: 22,
                                ),
                              ],
                            ),
                            trailing: Icon(
                              isExpanded
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                            ),
                          ),
                        );
                      }
                      return buildCatalogTile(row.item!);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

enum _AssumedBasicsFilter { all, active, inactive }

class AssumedBasicsScreen extends ConsumerStatefulWidget {
  const AssumedBasicsScreen({super.key});

  @override
  ConsumerState<AssumedBasicsScreen> createState() =>
      _AssumedBasicsScreenState();
}

class _AssumedBasicsScreenState extends ConsumerState<AssumedBasicsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  _AssumedBasicsFilter _filter = _AssumedBasicsFilter.all;
  AssumedFoodCategory? _selectedCategory;
  final Set<AssumedFoodCategory> _expandedCategories = <AssumedFoodCategory>{};
  bool _initializedExpansion = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _initializeExpanded(
    Map<AssumedFoodCategory, List<AssumedBasic>> grouped,
  ) {
    if (_initializedExpansion) return;
    _initializedExpansion = true;
    final totalItems = grouped.values.fold<int>(0, (s, list) => s + list.length);
    if (totalItems <= 24) {
      for (final entry in grouped.entries) {
        if (entry.value.isNotEmpty) _expandedCategories.add(entry.key);
      }
      return;
    }
    for (final entry in grouped.entries) {
      if (entry.value.any((item) => item.enabled)) {
        _expandedCategories.add(entry.key);
      }
    }
    if (_expandedCategories.isEmpty) {
      for (final entry in grouped.entries.take(2)) {
        if (entry.value.isNotEmpty) _expandedCategories.add(entry.key);
      }
    }
  }

  Widget _buildBasicCard(
    BuildContext context, {
    required AssumedBasic item,
    required String locale,
    required ExtL10n ext,
  }) {
    final theme = Theme.of(context);
    final displayTitle = item.localizedName(locale);
    final hasAsset = (item.imageAsset ?? '').trim().isNotEmpty;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: item.enabled
              ? AppTheme.avocado.withValues(alpha: 0.45)
              : theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: SwitchListTile(
        key: ValueKey('assumed_basic_${item.ingredientId}'),
        value: item.enabled,
        secondary: hasAsset
            ? _itemImageLeading(
                imageAsset: item.imageAsset,
                fallbackIcon: item.enabled
                    ? Icons.check_circle_outline
                    : Icons.radio_button_unchecked,
                size: 40,
              )
            : CircleAvatar(
                radius: 17,
                backgroundColor: item.enabled
                    ? AppTheme.avocado.withValues(alpha: 0.14)
                    : theme.colorScheme.surfaceContainerHighest,
                foregroundColor: item.enabled
                    ? AppTheme.avocado
                    : theme.colorScheme.onSurfaceVariant,
                child: Icon(
                  item.enabled
                      ? Icons.check_circle_outline
                      : Icons.radio_button_unchecked,
                  size: 19,
                ),
              ),
        title: Text(
          displayTitle,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: item.enabled
                    ? AppTheme.avocado.withValues(alpha: 0.14)
                    : theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                item.enabled
                    ? ext.tr('assumedActiveBadge')
                    : ext.tr('assumedInactiveBadge'),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: item.enabled
                      ? AppTheme.avocado
                      : theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        onChanged: (enabled) async {
          _playSound(ref, AlacenaSound.click);
          try {
            await ref
                .read(dishRepositoryProvider)
                .setAssumedBasic(item.ingredientId, enabled);
            ref.invalidate(assumedBasicsProvider);
            ref.invalidate(suggestionInputsProvider);
          } catch (error, stackTrace) {
            await LocalErrorLogger.record(error, stackTrace);
            _playSound(ref, AlacenaSound.error);
            if (context.mounted) {
              _showActionFeedback(
                context,
                AppLocalizations.of(context)!.toastActionFailed,
                type: AppToastType.error,
              );
            }
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final basics = ref.watch(assumedBasicsProvider);
    final strings = AppLocalizations.of(context)!;
    final locale = strings.localeName;
    final ext = ExtL10n.of(locale);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.assumedBasicsTitle)),
      body: basics.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _ErrorMessage(
          error: error,
          stackTrace: stack,
          onRetry: () => ref.invalidate(assumedBasicsProvider),
        ),
        data: (items) {
          final activeCount = items.where((item) => item.enabled).length;
          final inactiveCount = items.length - activeCount;
          final normQuery = normalizePantrySearchText(_query);

          final baseByStatus = items.where((item) {
            if (_filter == _AssumedBasicsFilter.active && !item.enabled) {
              return false;
            }
            if (_filter == _AssumedBasicsFilter.inactive && item.enabled) {
              return false;
            }
            return true;
          }).toList();

          final searchedItems = normQuery.isEmpty
              ? baseByStatus
              : baseByStatus.where((item) {
                  final nRaw = normalizePantrySearchText(item.name);
                  final nLoc = normalizePantrySearchText(
                    item.localizedName(locale),
                  );
                  return nRaw.contains(normQuery) || nLoc.contains(normQuery);
                }).toList();

          final allGrouped = <AssumedFoodCategory, List<AssumedBasic>>{
            for (final cat in AssumedFoodCategory.values) cat: <AssumedBasic>[],
          };
          for (final item in items) {
            final cat = classifyAssumedFoodCategory(
              name: item.name,
              rawCategory: item.category,
            );
            allGrouped[cat]!.add(item);
          }

          final filteredGrouped = <AssumedFoodCategory, List<AssumedBasic>>{
            for (final cat in AssumedFoodCategory.values) cat: <AssumedBasic>[],
          };
          for (final item in searchedItems) {
            final cat = classifyAssumedFoodCategory(
              name: item.name,
              rawCategory: item.category,
            );
            filteredGrouped[cat]!.add(item);
          }
          for (final list in filteredGrouped.values) {
            list.sort(
              (a, b) => a.localizedName(locale).toLowerCase().compareTo(
                b.localizedName(locale).toLowerCase(),
              ),
            );
          }

          _initializeExpanded(allGrouped);

          final isSearching = normQuery.isNotEmpty;
          // Search works across ALL categories regardless of selected chip.
          final visibleCategories = isSearching
              ? AssumedFoodCategory.values
                    .where((c) => filteredGrouped[c]!.isNotEmpty)
                    .toList()
              : (_selectedCategory != null
                    ? <AssumedFoodCategory>[_selectedCategory!]
                    : AssumedFoodCategory.values
                          .where((c) => filteredGrouped[c]!.isNotEmpty)
                          .toList());

          final expandableNonEmpty = visibleCategories
              .where((c) => filteredGrouped[c]!.isNotEmpty)
              .toList();
          final allExpanded =
              expandableNonEmpty.isNotEmpty &&
              expandableNonEmpty.every(_expandedCategories.contains);

          final progress = items.isEmpty ? 0.0 : activeCount / items.length;
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                children: [
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 15,
                                backgroundColor: AppTheme.avocado.withValues(
                                  alpha: 0.14,
                                ),
                                foregroundColor: AppTheme.avocado,
                                child: const Icon(
                                  Icons.kitchen_outlined,
                                  size: 17,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  ext.tr('assumedActiveCount', {
                                    'active': activeCount,
                                    'total': items.length,
                                  }),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              CountBadge(
                                count: activeCount,
                                color: AppTheme.avocado,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 6,
                              backgroundColor: theme
                                  .colorScheme
                                  .surfaceContainerHighest,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            strings.assumedBasicsDescription,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    key: const ValueKey('assumed_basics_search'),
                    controller: _searchController,
                    onChanged: (value) => setState(() {
                      _query = value;
                      if (value.trim().isNotEmpty) {
                        _selectedCategory = null;
                      }
                    }),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: strings.searchFoodHint,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      isDense: true,
                      suffixIcon: _query.trim().isEmpty
                          ? null
                          : IconButton(
                              tooltip: strings.clearSearch,
                              onPressed: () {
                                _playSound(ref, AlacenaSound.click);
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ChoiceChip(
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        selected: _filter == _AssumedBasicsFilter.all,
                        onSelected: (_) {
                          _playSound(ref, AlacenaSound.click);
                          setState(() => _filter = _AssumedBasicsFilter.all);
                        },
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(ext.tr('assumedFilterAll')),
                            const SizedBox(width: 6),
                            CountBadge(count: items.length),
                          ],
                        ),
                      ),
                      ChoiceChip(
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        selected: _filter == _AssumedBasicsFilter.active,
                        onSelected: (_) {
                          _playSound(ref, AlacenaSound.click);
                          setState(
                            () => _filter = _AssumedBasicsFilter.active,
                          );
                        },
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(ext.tr('assumedFilterActive')),
                            const SizedBox(width: 6),
                            CountBadge(
                              count: activeCount,
                              color: AppTheme.avocado,
                            ),
                          ],
                        ),
                      ),
                      ChoiceChip(
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        selected: _filter == _AssumedBasicsFilter.inactive,
                        onSelected: (_) {
                          _playSound(ref, AlacenaSound.click);
                          setState(
                            () => _filter = _AssumedBasicsFilter.inactive,
                          );
                        },
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(ext.tr('assumedFilterInactive')),
                            const SizedBox(width: 6),
                            CountBadge(
                              count: inactiveCount,
                              color: theme.colorScheme.secondary,
                            ),
                          ],
                        ),
                      ),
                      if (expandableNonEmpty.isNotEmpty)
                        TextButton.icon(
                          key: const ValueKey('assumed_toggle_expand_all'),
                          onPressed: () {
                            _playSound(ref, AlacenaSound.click);
                            setState(() {
                              if (allExpanded) {
                                _expandedCategories.removeAll(
                                  expandableNonEmpty,
                                );
                              } else {
                                _expandedCategories.addAll(expandableNonEmpty);
                              }
                            });
                          },
                          icon: Icon(
                            allExpanded
                                ? Icons.unfold_less_rounded
                                : Icons.unfold_more_rounded,
                            size: 18,
                          ),
                          label: Text(
                            allExpanded
                                ? ext.tr('assumedCollapseAll')
                                : ext.tr('assumedExpandAll'),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Quick access food category bar
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: ChoiceChip(
                            key: const ValueKey('assumed_cat_chip_all'),
                            avatar: const Icon(Icons.apps_rounded, size: 17),
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(ext.tr('assumedFilterAll')),
                                const SizedBox(width: 6),
                                CountBadge(count: searchedItems.length),
                              ],
                            ),
                            selected: _selectedCategory == null,
                            onSelected: (_) {
                              _playSound(ref, AlacenaSound.click);
                              setState(() => _selectedCategory = null);
                            },
                          ),
                        ),
                        for (final cat in AssumedFoodCategory.values)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: ChoiceChip(
                              key: ValueKey('assumed_cat_chip_${cat.name}'),
                              avatar: Icon(
                                cat.icon,
                                size: 17,
                                color: _selectedCategory == cat
                                    ? cat.color
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(cat.localizedLabel(ext)),
                                  const SizedBox(width: 6),
                                  CountBadge(
                                    count: filteredGrouped[cat]!.length,
                                    color: filteredGrouped[cat]!.isEmpty
                                        ? theme.colorScheme.outline
                                        : cat.color,
                                  ),
                                ],
                              ),
                              selected: _selectedCategory == cat,
                              onSelected: (_) {
                                _playSound(ref, AlacenaSound.click);
                                setState(() {
                                  if (_selectedCategory == cat) {
                                    _selectedCategory = null;
                                  } else {
                                    _selectedCategory = cat;
                                    _expandedCategories.add(cat);
                                  }
                                });
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (searchedItems.isEmpty && _selectedCategory == null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Column(
                        children: [
                          const Icon(Icons.search_off_rounded, size: 40),
                          const SizedBox(height: 8),
                          Text(strings.noResultsLabel),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: () {
                              _playSound(ref, AlacenaSound.click);
                              _searchController.clear();
                              setState(() {
                                _query = '';
                                _filter = _AssumedBasicsFilter.all;
                                _selectedCategory = null;
                              });
                            },
                            icon: const Icon(Icons.refresh),
                            label: Text(strings.clearFilters),
                          ),
                        ],
                      ),
                    )
                  else
                    for (final cat in visibleCategories) ...[
                      Builder(
                        builder: (context) {
                          final catItems = filteredGrouped[cat]!;
                          final catActive = catItems
                              .where((e) => e.enabled)
                              .length;
                          final isExpanded =
                              isSearching ||
                              _selectedCategory == cat ||
                              _expandedCategories.contains(cat);
                          return Card(
                            key: ValueKey('assumed_category_section_${cat.name}'),
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                              side: BorderSide(
                                color: cat.color.withValues(
                                  alpha: catItems.isEmpty ? 0.22 : 0.36,
                                ),
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: [
                                InkWell(
                                  key: ValueKey(
                                    'assumed_category_header_${cat.name}',
                                  ),
                                  onTap: catItems.isEmpty
                                      ? null
                                      : () {
                                          _playSound(ref, AlacenaSound.click);
                                          setState(() {
                                            if (!_expandedCategories.remove(
                                              cat,
                                            )) {
                                              _expandedCategories.add(cat);
                                            }
                                          });
                                        },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 36,
                                          height: 36,
                                          decoration: BoxDecoration(
                                            color: cat.color.withValues(
                                              alpha: 0.14,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          child: Icon(
                                            cat.icon,
                                            color: cat.color,
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                cat.localizedLabel(ext),
                                                style: theme
                                                    .textTheme
                                                    .titleSmall
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                              ),
                                              if (catActive > 0)
                                                Text(
                                                  ext.tr('assumedActiveCount', {
                                                    'active': catActive,
                                                    'total': catItems.length,
                                                  }),
                                                  style: theme
                                                      .textTheme
                                                      .labelSmall
                                                      ?.copyWith(
                                                        color: AppTheme.avocado,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                            ],
                                          ),
                                        ),
                                        CountBadge(
                                          count: catItems.length,
                                          color: cat.color,
                                          size: 24,
                                        ),
                                        if (catItems.isNotEmpty) ...[
                                          const SizedBox(width: 6),
                                          Icon(
                                            isExpanded
                                                ? Icons.expand_less_rounded
                                                : Icons.expand_more_rounded,
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                                if (catItems.isEmpty)
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      4,
                                      16,
                                      16,
                                    ),
                                    child: Column(
                                      children: [
                                        Icon(
                                          cat.icon,
                                          size: 32,
                                          color: theme.colorScheme.outline,
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          ext.tr('assumedCategoryEmpty'),
                                          textAlign: TextAlign.center,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                        const SizedBox(height: 8),
                                        OutlinedButton.icon(
                                          onPressed: () {
                                            _searchController.clear();
                                            setState(() {
                                              _query = '';
                                              _filter =
                                                  _AssumedBasicsFilter.all;
                                              _selectedCategory = null;
                                            });
                                          },
                                          icon: const Icon(
                                            Icons.filter_alt_off_outlined,
                                            size: 16,
                                          ),
                                          label: Text(strings.clearFilters),
                                        ),
                                      ],
                                    ),
                                  )
                                else if (isExpanded) ...[
                                  const Divider(height: 1),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      10,
                                      10,
                                      10,
                                      4,
                                    ),
                                    child: Column(
                                      children: [
                                        for (final item in catItems)
                                          _buildBasicCard(
                                            context,
                                            item: item,
                                            locale: locale,
                                            ext: ext,
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class DishesScreen extends ConsumerStatefulWidget {
  const DishesScreen({super.key});

  @override
  ConsumerState<DishesScreen> createState() => _DishesScreenState();
}

class _DishesScreenState extends ConsumerState<DishesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _dishQuery = '';
  bool _onlyOneMissing = false;
  String _mealFilter = 'all';
  bool _favoritesOnly = false;
  bool _myDishesOnly = false;
  final Map<String, bool> _favoriteOverrides = {};
  final Set<String> _recentRandomDishIds = <String>{};
  String? _lastRandomDishId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesDishQuery(
    DishMatch match,
    String rawQuery,
    String matchLocale,
    ExtL10n ext,
  ) {
    final normQuery = normalizePantrySearchText(rawQuery);
    if (normQuery.isEmpty) return true;
    final dish = match.dish;
    final localizedCategory = (dish.category ?? '').trim().isEmpty
        ? ''
        : ext.dishCategoryLabel(dish.category!);
    final candidates = <String>[
      dish.localizedName(matchLocale),
      dish.name,
      dish.localizedName('en'),
      ...dish.aliases(matchLocale),
      ...dish.aliases('es'),
      if (dish.category != null) dish.category!,
      localizedCategory,
      dish.meal,
      ext.dishMealLabel(dish.meal),
      if (dish.variantGroup(matchLocale) != null)
        dish.variantGroup(matchLocale)!,
      for (final ing in dish.ingredients) ing.name,
    ];
    for (final candidate in candidates) {
      if (normalizePantrySearchText(candidate).contains(normQuery)) {
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final inputs = ref.watch(suggestionInputsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.dishes),
        actions: [
          IconButton(
            tooltip: ExtL10n.of(
              strings.localeName,
            ).tr('appliancesScreenTitle'),
            onPressed: () {
              _playSound(ref, AlacenaSound.click);
              context.push('/appliances');
            },
            icon: const Icon(Icons.blender_outlined),
          ),
          IconButton(
            tooltip: strings.newRecipe,
            onPressed: () {
              _playSound(ref, AlacenaSound.click);
              context.push('/recipes/new');
            },
            icon: const Icon(Icons.add_circle_outline),
          ),
          IconButton(
            tooltip: strings.settings,
            onPressed: () {
              _playSound(ref, AlacenaSound.click);
              context.push('/settings');
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: inputs.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _ErrorMessage(
          error: error,
          stackTrace: stack,
          onRetry: () => ref.invalidate(suggestionInputsProvider),
        ),
        data: (input) {
          final engine = ref.read(suggestionEngineProvider);
          final pantryNames = [
            ...input.pantryItems.map((item) => item.name),
            ...input.assumedBasics
                .where((basic) => basic.enabled)
                .map((basic) => basic.name),
          ];
          final ext = ExtL10n.of(strings.localeName);
          final matchLocale = ExtL10n.normalizeLocale(strings.localeName);
          final allMatches = engine.rank(
            dishes: input.dishes,
            pantryNames: pantryNames,
            aliases: input.aliases,
            at: DateTime.now(),
            onlyOneMissing: _onlyOneMissing,
            // An explicit meal chip, My Dishes filter, or active global search browses across all meal hours.
            includeAllMeals:
                _mealFilter != 'all' ||
                _dishQuery.trim().isNotEmpty ||
                _myDishesOnly,
          );
          bool isFavorite(Dish d) => _favoriteOverrides[d.id] ?? d.isFavorite;
          var matches = _mealFilter == 'all'
              ? allMatches
              : allMatches.where((m) {
                  final types =
                      (m.dish.mealTypes.isEmpty
                              ? [m.dish.meal]
                              : m.dish.mealTypes)
                          .map((e) => e.toLowerCase())
                          .toSet();
                  if (_mealFilter == 'merienda') {
                    return types.contains('merienda') ||
                        types.contains('bocadillo') ||
                        types.contains('snack');
                  }
                  if (_mealFilter == 'almuerzo') {
                    return types.contains('almuerzo') ||
                        types.contains('comida');
                  }
                  return types.contains(_mealFilter);
                }).toList();
          if (_favoritesOnly) {
            matches = matches.where((m) => isFavorite(m.dish)).toList();
          }
          if (_myDishesOnly) {
            matches = matches.where((m) => m.dish.isUserRecipe).toList();
          }
          if (_dishQuery.trim().isNotEmpty) {
            matches = matches
                .where((m) => _matchesDishQuery(m, _dishQuery, matchLocale, ext))
                .toList();
          }
          final ownedApplianceIds = ref
              .watch(userAppliancesProvider)
              .map((a) => a.applianceId)
              .toSet();
          final applianceEngine = ref.read(applianceEngineProvider);
          final favoriteIds = <String>{
            for (final m in matches)
              if (isFavorite(m.dish)) m.dish.id,
          };
          final idealCandidates = ownedApplianceIds.isEmpty
              ? matches
              : () {
                  final compatible = matches
                      .where(
                        (m) => !applianceEngine
                            .evaluateDish(m.dish, ownedApplianceIds)
                            .requiresMissingEquipment,
                      )
                      .toList();
                  if (compatible.isEmpty) return matches;
                  compatible.sort((a, b) {
                    final aEval = applianceEngine.evaluateDish(
                      a.dish,
                      ownedApplianceIds,
                    );
                    final bEval = applianceEngine.evaluateDish(
                      b.dish,
                      ownedApplianceIds,
                    );
                    final aScore = a.percent + aEval.recommendationDelta;
                    final bScore = b.percent + bEval.recommendationDelta;
                    if (bScore != aScore) return bScore.compareTo(aScore);
                    return b.percent.compareTo(a.percent);
                  });
                  return compatible;
                }();
          final idealPreview = engine.pickIdeal(
            idealCandidates,
            favoriteIds: favoriteIds,
          );
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        key: const ValueKey('dishes_search_field'),
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: ext.tr('searchDishesHint'),
                          prefixIcon: const Icon(Icons.search),
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          suffixIcon: _dishQuery.isEmpty
                              ? null
                              : IconButton(
                                  key: const ValueKey('dishes_search_clear'),
                                  tooltip: strings.close,
                                  icon: const Icon(Icons.close),
                                  onPressed: () {
                                    _playSound(ref, AlacenaSound.click);
                                    _searchController.clear();
                                    setState(() => _dishQuery = '');
                                  },
                                ),
                        ),
                        onChanged: (value) => setState(() => _dishQuery = value),
                      ),
                      const SizedBox(height: 10),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Card(
                                key: const ValueKey('ideal_dish_button'),
                                color: AppTheme.avocado,
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () => _showIdeal(
                                    context,
                                    idealCandidates,
                                    engine,
                                    favoriteIds: favoriteIds,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.auto_awesome,
                                              color: Colors.white,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                strings.idealDish,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          idealPreview != null
                                              ? strings.matchPercentage(
                                                  idealPreview.percent,
                                                )
                                              : strings.idealDishSubtitle,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Card(
                                key: const ValueKey('random_dish_button'),
                                color: AppTheme.mango,
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () =>
                                      _showRandom(context, matches, engine),
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.casino,
                                              color: AppTheme.coffee,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                strings.randomDishTitle,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: AppTheme.coffee,
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          strings.randomDishSubtitle,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: AppTheme.coffee,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Card(
                        margin: const EdgeInsets.only(bottom: 6),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SwitchListTile(
                              key: const ValueKey('dishes_my_dishes_switch'),
                              dense: true,
                              visualDensity: const VisualDensity(vertical: -2),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              secondary: const Icon(
                                Icons.person_outline,
                                color: AppTheme.innovatechBlue,
                                size: 20,
                              ),
                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(ext.tr('myDishesFilter')),
                                  ),
                                  const SizedBox(width: 8),
                                  CountBadge(
                                    count: allMatches
                                        .where((m) => m.dish.isUserRecipe)
                                        .length,
                                    color: AppTheme.innovatechBlue,
                                    size: 20,
                                  ),
                                ],
                              ),
                              value: _myDishesOnly,
                              onChanged: (value) {
                                _playSound(ref, AlacenaSound.click);
                                setState(() => _myDishesOnly = value);
                              },
                            ),
                            const Divider(height: 1),
                            SwitchListTile(
                              dense: true,
                              visualDensity: const VisualDensity(vertical: -2),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              secondary: const Icon(
                                Icons.shopping_bag_outlined,
                                color: AppTheme.avocado,
                                size: 20,
                              ),
                              title: Text(strings.onlyOneMissing),
                              value: _onlyOneMissing,
                              onChanged: (value) {
                                _playSound(ref, AlacenaSound.click);
                                setState(() => _onlyOneMissing = value);
                              },
                            ),
                            const Divider(height: 1),
                            SwitchListTile(
                              dense: true,
                              visualDensity: const VisualDensity(vertical: -2),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              secondary: const Icon(
                                Icons.star_outline,
                                color: AppTheme.mango,
                                size: 20,
                              ),
                              title: Row(
                                children: [
                                  Expanded(child: Text(strings.favoritesOnly)),
                                  const SizedBox(width: 8),
                                  CountBadge(
                                    count: allMatches
                                        .where((m) => isFavorite(m.dish))
                                        .length,
                                    color: AppTheme.terracotta,
                                    size: 20,
                                  ),
                                ],
                              ),
                              value: _favoritesOnly,
                              onChanged: (value) {
                                _playSound(ref, AlacenaSound.click);
                                setState(() => _favoritesOnly = value);
                              },
                            ),
                          ],
                        ),
                      ),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final entry in [
                              ('all', strings.allFilter),
                              ('desayuno', strings.breakfastFilter),
                              ('almuerzo', strings.lunchFilter),
                              ('merienda', strings.snackFilter),
                              ('cena', strings.dinnerFilter),
                              ('bebida', strings.drinksFilter),
                              ('postre', strings.dessertsFilter),
                              ('bocadillo', strings.snacksFilter),
                            ])
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: 8,
                                ),
                                child: ChoiceChip(
                                  label: Text(entry.$2),
                                  selected: _mealFilter == entry.$1,
                                  onSelected: (_) {
                                    _playSound(ref, AlacenaSound.click);
                                    setState(() => _mealFilter = entry.$1);
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (matches.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _dishQuery.trim().isNotEmpty
                                ? Icons.search_off_rounded
                                : Icons.restaurant_menu_outlined,
                            size: 48,
                            color: Theme.of(context).colorScheme.outline,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _dishQuery.trim().isNotEmpty
                                ? strings.noResultsLabel
                                : (_myDishesOnly
                                      ? ext.tr('noMyDishesYet')
                                      : (_favoritesOnly
                                            ? strings.noFavoriteDishes
                                            : strings.noRecipes)),
                            textAlign: TextAlign.center,
                          ),
                          if (_dishQuery.trim().isNotEmpty ||
                              _mealFilter != 'all' ||
                              _onlyOneMissing ||
                              _favoritesOnly ||
                              _myDishesOnly) ...[
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: () {
                                _playSound(ref, AlacenaSound.click);
                                _searchController.clear();
                                setState(() {
                                  _dishQuery = '';
                                  _mealFilter = 'all';
                                  _onlyOneMissing = false;
                                  _favoritesOnly = false;
                                  _myDishesOnly = false;
                                });
                              },
                              icon: const Icon(Icons.filter_alt_off_outlined),
                              label: Text(strings.clearFilters),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 24),
                  sliver: SliverList.builder(
                    itemCount: matches.length,
                    itemBuilder: (context, index) {
                      final match = matches[index];
                      final theme = Theme.of(context);
                      final favorite = isFavorite(match.dish);
                      final dishImageSource = resolveDishImageSource(
                        match.dish,
                      );
                      final dishThumb = ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          width: 64,
                          height: 64,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              _dishImageWidget(
                                match.dish,
                                height: 64,
                                width: 64,
                              ),
                              if (dishImageSource != null)
                                Positioned(
                                  right: 3,
                                  bottom: 3,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(
                                        alpha: 0.56,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Padding(
                                      padding: EdgeInsets.all(2),
                                      child: Icon(
                                        Icons.zoom_in_rounded,
                                        size: 11,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                      final readinessColor = match.percent >= 80
                          ? AppTheme.avocado
                          : (match.percent >= 50
                                ? AppTheme.innovatechBlue
                                : AppTheme.terracotta);
                      return ContextMenuRegion(
                        onSecondaryTap: (pos) => _showDishContextMenu(
                          context,
                          match,
                          isFavorite: favorite,
                          locale: matchLocale,
                          globalPosition: pos,
                        ),
                        child: Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          clipBehavior: Clip.antiAlias,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: BorderSide(
                              color: theme.colorScheme.outlineVariant
                                  .withValues(alpha: 0.45),
                            ),
                          ),
                          child: InkWell(
                            onTap: () => _showDish(context, match),
                            onLongPress: () => _showDishContextMenu(
                              context,
                              match,
                              isFavorite: favorite,
                              locale: matchLocale,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  dishImageSource == null
                                      ? dishThumb
                                      : Semantics(
                                          button: true,
                                          label: strings.viewPhoto,
                                          child: GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () =>
                                                showZoomableImageViewer(
                                                  context,
                                                  source: dishImageSource,
                                                  title: match.dish
                                                      .localizedName(
                                                        matchLocale,
                                                      ),
                                                ),
                                            child: dishThumb,
                                          ),
                                        ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                match.dish.localizedName(
                                                  matchLocale,
                                                ),
                                                style: theme
                                                    .textTheme
                                                    .titleSmall
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                              ),
                                            ),
                                            if (match.dish.isUserRecipe)
                                              Container(
                                                margin:
                                                    const EdgeInsetsDirectional.only(
                                                      start: 6,
                                                    ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 7,
                                                      vertical: 2,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: AppTheme.innovatechBlue
                                                      .withValues(alpha: 0.14),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  ext.tr('myDishBadge'),
                                                  style: const TextStyle(
                                                    fontSize: 10.5,
                                                    fontWeight: FontWeight.w700,
                                                    color:
                                                        AppTheme.innovatechBlue,
                                                  ),
                                                ),
                                              ),
                                            IconButton(
                                              visualDensity:
                                                  VisualDensity.compact,
                                              padding: EdgeInsets.zero,
                                              constraints: const BoxConstraints(
                                                minWidth: 32,
                                                minHeight: 32,
                                              ),
                                              tooltip: strings.favoriteRecipe,
                                              onPressed: () => _toggleFavorite(
                                                match.dish,
                                                favorite,
                                              ),
                                              icon: Icon(
                                                favorite
                                                    ? Icons.star
                                                    : Icons.star_border,
                                                size: 20,
                                                color: favorite
                                                    ? AppTheme.mango
                                                    : null,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 4,
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: theme
                                                    .colorScheme
                                                    .surfaceContainerHighest,
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                              ),
                                              child: Text(
                                                _dishMealLabel(
                                                  strings,
                                                  match.dish,
                                                ),
                                                style:
                                                    theme.textTheme.labelSmall,
                                              ),
                                            ),
                                            if ((match.dish.category ?? '')
                                                .isNotEmpty)
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 2,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: theme
                                                      .colorScheme
                                                      .surfaceContainerHighest,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        999,
                                                      ),
                                                ),
                                                child: Text(
                                                  ext.dishCategoryLabel(
                                                    match.dish.category!,
                                                  ),
                                                  style: theme
                                                      .textTheme
                                                      .labelSmall,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        if (match.dish.isPendingCompletion)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppTheme.mango.withValues(
                                                alpha: 0.16,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              ext.tr('recipePendingBadge'),
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                    color: theme.brightness ==
                                                            Brightness.dark
                                                        ? AppTheme.mango
                                                        : AppTheme.coffee,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          )
                                        else
                                          Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 2,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: readinessColor
                                                      .withValues(alpha: 0.14),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        999,
                                                      ),
                                                ),
                                                child: Text(
                                                  '${match.percent}%',
                                                  style: theme
                                                      .textTheme
                                                      .labelSmall
                                                      ?.copyWith(
                                                        color: readinessColor,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                      ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  '${match.available.length} ${strings.available.toLowerCase()} · ${match.missing.length} ${strings.missing.toLowerCase()}',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: theme
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(
                                                        color: theme
                                                            .colorScheme
                                                            .onSurfaceVariant,
                                                      ),
                                                ),
                                              ),
                                            ],
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(Icons.chevron_right),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _toggleFavorite(Dish dish, bool current) async {
    _playSound(ref, AlacenaSound.click);
    final next = !current;
    setState(() => _favoriteOverrides[dish.id] = next);
    try {
      await ref.read(dishRepositoryProvider).setDishFavorite(dish.id, next);
      ref.invalidate(dishesProvider);
      ref.invalidate(suggestionInputsProvider);
      if (mounted) {
        _showActionFeedback(
          context,
          AppLocalizations.of(context)!.toastChangesSaved,
        );
      }
    } catch (e) {
      _playSound(ref, AlacenaSound.error);
      if (!mounted) return;
      setState(() => _favoriteOverrides.remove(dish.id));
      _showActionFeedback(
        context,
        AppLocalizations.of(context)!.toastActionFailed,
        type: AppToastType.error,
      );
    }
  }

  void _showIdeal(
    BuildContext context,
    List<DishMatch> matches,
    SuggestionEngine engine, {
    Set<String> favoriteIds = const {},
  }) {
    final ideal = engine.pickIdeal(matches, favoriteIds: favoriteIds);
    if (ideal == null) {
      _playSound(ref, AlacenaSound.error);
      _showActionFeedback(
        context,
        AppLocalizations.of(context)!.noRecipes,
        type: AppToastType.error,
      );
      return;
    }
    _playSound(ref, AlacenaSound.click);
    _showDish(context, ideal);
  }

  void _showRandom(
    BuildContext context,
    List<DishMatch> matches,
    SuggestionEngine engine,
  ) {
    final picked = engine.pickRandom(
      matches,
      recentIds: _recentRandomDishIds,
      lastDishId: _lastRandomDishId,
    );
    if (picked == null) {
      _playSound(ref, AlacenaSound.error);
      _showActionFeedback(
        context,
        AppLocalizations.of(context)!.noRecipes,
        type: AppToastType.error,
      );
      return;
    }
    if (_recentRandomDishIds.length >= matches.length && matches.length > 1) {
      _recentRandomDishIds.clear();
    }
    _recentRandomDishIds.add(picked.dish.id);
    _lastRandomDishId = picked.dish.id;
    _playSound(ref, AlacenaSound.click);
    _showDish(context, picked);
  }

  Future<void> _showDishContextMenu(
    BuildContext context,
    DishMatch match, {
    required bool isFavorite,
    required String locale,
    Offset? globalPosition,
  }) async {
    final strings = AppLocalizations.of(context)!;
    final dish = match.dish;
    final dishName = dish.localizedName(locale);
    await showContextActionMenu(
      context,
      title: dishName,
      subtitle:
          '${_dishMealLabel(strings, dish)} · ${strings.matchPercentage(match.percent)}',
      globalPosition: globalPosition,
      actions: [
        ContextMenuAction(
          id: 'view_recipe',
          label: strings.contextViewRecipe,
          icon: Icons.menu_book_outlined,
          onSelected: () => _showDish(context, match),
        ),
        if (dish.isUserRecipe)
          ContextMenuAction(
            id: 'edit_recipe',
            label: strings.edit,
            icon: Icons.edit_outlined,
            onSelected: () => context.push('/recipes/${dish.id}/edit'),
          ),
        ContextMenuAction(
          id: 'toggle_favorite',
          label: isFavorite
              ? strings.contextRemoveFavorite
              : strings.contextAddFavorite,
          icon: isFavorite ? Icons.star : Icons.star_border,
          onSelected: () => _toggleFavorite(dish, isFavorite),
        ),
        if (dish.ingredients.isNotEmpty)
          ContextMenuAction(
            id: 'add_ingredients_shopping',
            label: strings.contextAddIngredientsToShopping,
            icon: Icons.add_shopping_cart_outlined,
            onSelected: () async {
              try {
                final repo = ref.read(shoppingRepositoryProvider);
                final namesToAdd = match.missing.isNotEmpty
                    ? match.missing.toList()
                    : dish.ingredients
                          .map((i) => i.name.trim())
                          .where((n) => n.isNotEmpty)
                          .toList();
                for (final ingName in namesToAdd) {
                  await repo.add(
                    ShoppingItem(
                      id: '',
                      name: ingName,
                      quantity: 1,
                      unit: 'unidad',
                    ),
                  );
                }
                ref.invalidate(shoppingItemsProvider);
                _playSound(ref, AlacenaSound.success);
                if (context.mounted) {
                  _showActionFeedback(context, strings.toastIngredientsAdded);
                }
              } catch (error, stackTrace) {
                await LocalErrorLogger.record(error, stackTrace);
                _playSound(ref, AlacenaSound.error);
                if (context.mounted) {
                  _showActionFeedback(
                    context,
                    strings.toastActionFailed,
                    type: AppToastType.error,
                  );
                }
              }
            },
          ),
        ContextMenuAction(
          id: 'share_recipe',
          label: strings.contextShare,
          icon: Icons.share_outlined,
          onSelected: () => _shareDish(context, dish, locale),
        ),
        if (dish.isUserRecipe)
          ContextMenuAction(
            id: 'delete_recipe',
            label: strings.delete,
            icon: Icons.delete_outline,
            isDestructive: true,
            onSelected: () async {
              if (!await _confirmItemDeletion(context, dishName) ||
                  !context.mounted) {
                return;
              }
              try {
                await ref
                    .read(dishRepositoryProvider)
                    .deleteUserRecipe(dish.id);
                ref.invalidate(dishesProvider);
                ref.invalidate(suggestionInputsProvider);
                _playSound(ref, AlacenaSound.delete);
                if (context.mounted) {
                  _showActionFeedback(
                    context,
                    strings.toastRecipeDeleted,
                    type: AppToastType.deleted,
                  );
                }
              } catch (error, stackTrace) {
                await LocalErrorLogger.record(error, stackTrace);
                _playSound(ref, AlacenaSound.error);
                if (context.mounted) {
                  _showActionFeedback(
                    context,
                    strings.toastActionFailed,
                    type: AppToastType.error,
                  );
                }
              }
            },
          ),
      ],
    );
  }

  Future<void> _showDish(BuildContext context, DishMatch match) async {
    final strings = AppLocalizations.of(context)!;
    final locale = ExtL10n.normalizeLocale(strings.localeName);
    final aliases = ref.read(aliasesProvider).asData?.value ?? const {};
    final dishId = match.dish.id;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final dishes =
              ref.watch(dishesProvider).asData?.value ?? const <Dish>[];
          final dish = dishes
              .where((d) => d.id == dishId)
              .cast<Dish?>()
              .firstWhere((d) => d != null, orElse: () => match.dish)!;
          final favorite = _favoriteOverrides[dish.id] ?? dish.isFavorite;
          final livePantry =
              ref.watch(pantryItemsProvider).asData?.value ??
              const <PantryItem>[];
          final liveBasics =
              ref.watch(assumedBasicsProvider).asData?.value ??
              const <AssumedBasic>[];
          final engine = ref.read(suggestionEngineProvider);
          final pantryNormalized = {
            ...livePantry.map((item) => engine.normalize(item.name, aliases)),
            ...liveBasics
                .where((basic) => basic.enabled)
                .map((basic) => engine.normalize(basic.name, aliases)),
          };
          final requiredNormalized = dish.ingredients
              .where((ingredient) => !ingredient.optional)
              .map((ingredient) => engine.normalize(ingredient.name, aliases))
              .toSet();
          final liveAvailable = requiredNormalized.intersection(
            pantryNormalized,
          );
          final liveMissing = requiredNormalized.difference(pantryNormalized);
          final livePercent = requiredNormalized.isEmpty
              ? match.percent
              : (liveAvailable.length * 100 / requiredNormalized.length)
                    .round();
          final currentMatch =
              livePantry.isEmpty && liveBasics.isEmpty && match.available.isNotEmpty
              ? DishMatch(
                  dish: dish,
                  available: match.available,
                  missing: match.missing,
                  percent: match.percent,
                )
              : DishMatch(
                  dish: dish,
                  available: liveAvailable,
                  missing: liveMissing,
                  percent: livePercent,
                );
          Dish? findDishById(String? id) {
            if (id == null) return null;
            for (final candidate in dishes) {
              if (candidate.id == id) return candidate;
            }
            return null;
          }

          final baseDish = findDishById(dish.parentDishId);
          const variantGroupOrder = [
            'Carnes',
            'Pescados y Mariscos',
            'Vegetarianos',
            'Variantes Mixtas',
          ];
          final childVariants = dishes
              .where((candidate) => candidate.parentDishId == dish.id)
              .toList()
            ..sort((a, b) {
              final aIndex = variantGroupOrder.indexOf(
                a.variantGroup('es') ?? '',
              );
              final bIndex = variantGroupOrder.indexOf(
                b.variantGroup('es') ?? '',
              );
              final byGroup = (aIndex < 0 ? 99 : aIndex).compareTo(
                bIndex < 0 ? 99 : bIndex,
              );
              if (byGroup != 0) return byGroup;
              return a
                  .localizedName(locale)
                  .compareTo(b.localizedName(locale));
            });
          final siblingVariants = baseDish == null
              ? const <Dish>[]
              : dishes
                    .where(
                      (candidate) =>
                          candidate.parentDishId == baseDish.id &&
                          candidate.id != dish.id,
                    )
                    .toList();

          Widget dishLinkCard(Dish target) {
            final linkSource = resolveDishImageSource(target);
            final thumb = ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 52,
                height: 52,
                child: _dishImageWidget(target, height: 52, width: 52),
              ),
            );
            return Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: linkSource == null
                    ? thumb
                    : Semantics(
                        button: true,
                        label: strings.viewPhoto,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => showZoomableImageViewer(
                            context,
                            source: linkSource,
                            title: target.localizedName(locale),
                          ),
                          child: thumb,
                        ),
                      ),
                title: Text(target.localizedName(locale)),
                subtitle: Text(
                  target.localizedDescription(locale),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showDish(
                  context,
                  DishMatch(
                    dish: target,
                    available: const {},
                    missing: const {},
                    percent: 0,
                  ),
                ),
              ),
            );
          }

          Widget variantsSection() {
            final grouped = <String, List<Dish>>{};
            for (final variant in childVariants) {
              final group =
                  variant.variantGroup(locale) ?? strings.variantLabel;
              grouped.putIfAbsent(group, () => []).add(variant);
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      strings.variantsTitle,
                      key: const ValueKey('recipe_variants_section_title'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(width: 8),
                    CountBadge(
                      count: childVariants.length,
                      color: AppTheme.avocado,
                      size: 22,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final entry in grouped.entries) ...[
                  if (grouped.length > 1)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: 8,
                        bottom: 4,
                      ),
                      child: Text(
                        entry.key,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ...entry.value.map(dishLinkCard),
                ],
              ],
            );
          }
          return SafeArea(
            child: FractionallySizedBox(
              heightFactor: 0.9,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 8, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            dish.localizedName(locale),
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                        if (dish.isUserRecipe)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 4),
                            child: FilledButton.tonalIcon(
                              onPressed: () =>
                                  context.push('/recipes/${dish.id}/edit'),
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              label: Text(strings.edit),
                            ),
                          ),
                        IconButton(
                          tooltip: strings.shareRecipe,
                          onPressed: () => _shareDish(context, dish, locale),
                          icon: const Icon(Icons.ios_share),
                        ),
                        IconButton(
                          tooltip: strings.favoriteRecipe,
                          onPressed: () => _toggleFavorite(dish, favorite),
                          icon: Icon(
                            favorite ? Icons.star : Icons.star_border,
                            color: favorite ? AppTheme.mango : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Builder(
                            builder: (heroContext) {
                              final heroSource = resolveDishImageSource(dish);
                              final heroImage = _dishImageWidget(
                                dish,
                                height: 190,
                                width: double.infinity,
                              );
                              if (heroSource == null) {
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: heroImage,
                                );
                              }
                              return Semantics(
                                button: true,
                                label: strings.viewPhoto,
                                child: Material(
                                  borderRadius: BorderRadius.circular(18),
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: () => showZoomableImageViewer(
                                      heroContext,
                                      source: heroSource,
                                      title: dish.localizedName(locale),
                                    ),
                                    child: SizedBox(
                                      height: 190,
                                      width: double.infinity,
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          heroImage,
                                          Positioned(
                                            right: 10,
                                            bottom: 10,
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                color: Colors.black.withValues(
                                                  alpha: 0.56,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(16),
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
                                ),
                              );
                            },
                          ),
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            Chip(label: Text(_dishMealLabel(strings, dish))),
                            if ((dish.category ?? '').isNotEmpty)
                              Chip(
                                label: Text(
                                  _categoryLabel(strings, dish.category!),
                                ),
                              ),
                            if (dish.isUserRecipe)
                              Chip(
                                avatar: const Icon(
                                  Icons.person_outline,
                                  size: 18,
                                  color: AppTheme.innovatechBlue,
                                ),
                                label: Text(ExtL10n.of(locale).tr('myDishBadge')),
                              ),
                            if (dish.isPendingCompletion)
                              Chip(
                                avatar: const Icon(
                                  Icons.pending_outlined,
                                  size: 18,
                                  color: AppTheme.terracotta,
                                ),
                                label: Text(
                                  ExtL10n.of(locale).tr('recipePendingBadge'),
                                ),
                              ),
                            if (dish.parentDishId != null)
                              Chip(
                                avatar: const Icon(
                                  Icons.restaurant_menu,
                                  size: 18,
                                ),
                                label: Text(strings.variantLabel),
                              ),
                            if ((dish.imageSource ?? '').isNotEmpty)
                              Chip(
                                avatar: const Icon(
                                  Icons.attribution_outlined,
                                  size: 18,
                                ),
                                label: Text(dish.imageSource!),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (dish.isPendingCompletion)
                          Card(
                            color: AppTheme.mango.withValues(alpha: 0.16),
                            child: ListTile(
                              leading: const Icon(
                                Icons.info_outline,
                                color: AppTheme.coffee,
                              ),
                              title: Text(
                                ExtL10n.of(locale).tr('recipePendingBadge'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                ExtL10n.of(locale).tr('recipePendingHint'),
                              ),
                            ),
                          )
                        else
                          Text(strings.matchPercentage(currentMatch.percent)),
                        const SizedBox(height: 16),
                        Text(
                          strings.dishDescriptionTitle,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(dish.localizedDescription(locale)),
                        const SizedBox(height: 16),
                        if (childVariants.isNotEmpty) ...[
                          variantsSection(),
                          const SizedBox(height: 16),
                        ],
                        if (baseDish != null) ...[
                          Text(
                            strings.baseRecipeTitle,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          dishLinkCard(baseDish),
                          if (siblingVariants.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Text(
                              strings.relatedRecipesTitle,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final sibling in siblingVariants)
                                  ActionChip(
                                    label: Text(
                                      sibling.localizedName(locale),
                                    ),
                                    onPressed: () => _showDish(
                                      context,
                                      DishMatch(
                                        dish: sibling,
                                        available: const {},
                                        missing: const {},
                                        percent: 0,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 16),
                        ],
                        Builder(
                          builder: (context) {
                            final pairingEngine = ref.read(
                              pairingEngineProvider,
                            );
                            final isDrink = pairingEngine.isDrink(dish);
                            final isFood = pairingEngine.isFoodDish(dish);
                            if (!isDrink && !isFood) {
                              return const SizedBox.shrink();
                            }
                            final allDishes =
                                ref.watch(dishesProvider).asData?.value ??
                                const <Dish>[];
                            final pantryNames = {
                              ...livePantry.map((e) => e.name),
                              ...liveBasics
                                  .where((b) => b.enabled)
                                  .map((e) => e.name),
                            };
                            final recommendations = isDrink
                                ? pairingEngine.recommendDishesForDrink(
                                    dish,
                                    allDishes,
                                    normalize: engine.normalize,
                                    pantryNames: pantryNames,
                                    aliases: aliases,
                                    limit: 3,
                                  )
                                : pairingEngine.recommendDrinksForDish(
                                    dish,
                                    allDishes,
                                    normalize: engine.normalize,
                                    pantryNames: pantryNames,
                                    aliases: aliases,
                                    limit: 1,
                                  );
                            if (recommendations.isEmpty) {
                              return const SizedBox.shrink();
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isDrink
                                      ? strings.recommendedDishTitle
                                      : strings.recommendedDrinkTitle,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 8),
                                for (final rec in recommendations)
                                  _PairingRecommendationCard(
                                    recommendation: rec,
                                    locale: locale,
                                    onTap: () => _showDish(
                                      context,
                                      DishMatch(
                                        dish: rec.dish,
                                        available: const {},
                                        missing: const {},
                                        percent: 0,
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 16),
                              ],
                            );
                          },
                        ),
                        Text(
                          strings.dishIngredientsTitle,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (dish.hasUnmeasuredIngredients)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              ExtL10n.of(
                                locale,
                              ).tr('recipeApproxMeasuresHint'),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        const SizedBox(height: 4),
                        ...dish.ingredients.asMap().entries.map((entry) {
                          final ingredient = entry.value;
                          final rawName = dish.localizedIngredientName(
                            entry.key,
                            locale,
                          );
                          final name = rawName.isEmpty
                              ? rawName
                              : '${rawName[0].toUpperCase()}${rawName.substring(1)}';
                          final localizedUnit = dish.localizedIngredientUnit(
                            entry.key,
                            locale,
                          );
                          final quantity = [
                            if (ingredient.amount != null)
                              NumberFormat.decimalPattern(
                                strings.localeName,
                              ).format(ingredient.amount),
                            if (localizedUnit != null &&
                                localizedUnit.trim().isNotEmpty)
                              localizedUnit.trim(),
                          ].join(' ');
                          final have =
                              ingredient.optional ||
                              currentMatch.available.contains(
                                ref
                                    .read(suggestionEngineProvider)
                                    .normalize(ingredient.name, aliases),
                              );
                          Future<void> openIngredientMenu([
                            Offset? globalPos,
                          ]) async {
                            await showContextActionMenu(
                              context,
                              title: name,
                              subtitle: quantity.isEmpty
                                  ? (have ? strings.available : strings.missing)
                                  : '$quantity · ${have ? strings.available : strings.missing}',
                              globalPosition: globalPos,
                              actions: [
                                ContextMenuAction(
                                  id: 'view_ingredient_info',
                                  label: strings.contextViewInfo,
                                  icon: Icons.info_outline,
                                  onSelected: () {
                                    final statusLabel = ingredient.optional
                                        ? strings.optionalIngredient
                                        : have
                                        ? strings.available
                                        : strings.missing;
                                    _showActionFeedback(
                                      context,
                                      quantity.isEmpty
                                          ? '$name · $statusLabel'
                                          : '$name ($quantity) · $statusLabel',
                                    );
                                  },
                                ),
                                ContextMenuAction(
                                  id: 'add_ingredient_pantry',
                                  label: strings.contextAddToPantry,
                                  icon: Icons.kitchen_outlined,
                                  onSelected: () async {
                                    try {
                                      await ref
                                          .read(pantryRepositoryProvider)
                                          .save(
                                            PantryItem(
                                              id: const Uuid().v4(),
                                              name: ingredient.name,
                                              quantity: ingredient.amount ?? 1,
                                              unit:
                                                  (ingredient.unit ?? '')
                                                      .trim()
                                                      .isEmpty
                                                  ? 'unidad'
                                                  : ingredient.unit!.trim(),
                                            ),
                                          );
                                      ref.invalidate(pantryItemsProvider);
                                      ref.invalidate(suggestionInputsProvider);
                                      _playSound(ref, AlacenaSound.success);
                                      if (context.mounted) {
                                        _showActionFeedback(
                                          context,
                                          ExtL10n.of(
                                            locale,
                                          ).tr('quickAddedToPantryToast'),
                                        );
                                      }
                                    } catch (error, stackTrace) {
                                      await LocalErrorLogger.record(
                                        error,
                                        stackTrace,
                                      );
                                      _playSound(ref, AlacenaSound.error);
                                      if (context.mounted) {
                                        _showActionFeedback(
                                          context,
                                          strings.toastActionFailed,
                                          type: AppToastType.error,
                                        );
                                      }
                                    }
                                  },
                                ),
                                ContextMenuAction(
                                  id: 'add_ingredient_shopping',
                                  label: strings.contextAddToShopping,
                                  icon: Icons.add_shopping_cart_outlined,
                                  onSelected: () async {
                                    try {
                                      await ref
                                          .read(shoppingRepositoryProvider)
                                          .add(
                                            ShoppingItem(
                                              id: '',
                                              name: ingredient.name,
                                              quantity: ingredient.amount ?? 1,
                                              unit:
                                                  (ingredient.unit ?? '')
                                                      .trim()
                                                      .isEmpty
                                                  ? 'unidad'
                                                  : ingredient.unit!.trim(),
                                            ),
                                          );
                                      ref.invalidate(shoppingItemsProvider);
                                      _playSound(ref, AlacenaSound.success);
                                      if (context.mounted) {
                                        _showActionFeedback(
                                          context,
                                          ExtL10n.of(
                                            locale,
                                          ).tr('quickAddedToShoppingToast'),
                                        );
                                      }
                                    } catch (error, stackTrace) {
                                      await LocalErrorLogger.record(
                                        error,
                                        stackTrace,
                                      );
                                      _playSound(ref, AlacenaSound.error);
                                      if (context.mounted) {
                                        _showActionFeedback(
                                          context,
                                          strings.toastActionFailed,
                                          type: AppToastType.error,
                                        );
                                      }
                                    }
                                  },
                                ),
                              ],
                            );
                          }
                          return ContextMenuRegion(
                            onSecondaryTap: (pos) => openIngredientMenu(pos),
                            child: ListTile(
                              dense: true,
                              leading: Icon(
                                have
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                color: have
                                    ? AppTheme.avocado
                                    : AppTheme.terracotta,
                              ),
                              title: Text(
                                quantity.isEmpty ? name : '$name - $quantity',
                              ),
                              subtitle: Text(
                                ingredient.optional
                                    ? strings.optionalIngredient
                                    : have
                                    ? strings.available
                                    : strings.missing,
                              ),
                              onLongPress: () => openIngredientMenu(),
                            ),
                          );
                        }),
                        const Divider(),
                        if ((dish.imageSource ?? '').isNotEmpty) ...[
                          Text(
                            ExtL10n.of(locale).tr('sourceAndCredits'),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${ExtL10n.of(locale).tr('imageRecipePrefix')}: ${dish.imageSource}${dish.imageUrl == null ? '' : ' · ${dish.imageUrl}'}',
                          ),
                          if (dish.imageUrl != null)
                            TextButton.icon(
                              onPressed: () =>
                                  _openExternal(context, dish.imageUrl!),
                              icon: const Icon(Icons.open_in_new),
                              label: Text(
                                ExtL10n.of(locale).tr('visitSource'),
                              ),
                            ),
                          const Divider(),
                        ],
                        Text(
                          strings.dishRecipeTitle,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Builder(
                          builder: (equipContext) {
                            final ownedIds = ref
                                .watch(userAppliancesProvider)
                                .map((e) => e.applianceId)
                                .toSet();
                            final eval = ref
                                .read(applianceEngineProvider)
                                .evaluateDish(dish, ownedIds);
                            if (!eval.hasAnyRequirement) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 8, bottom: 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ExtL10n.of(locale).tr('kitchenEquipment'),
                                    style: Theme.of(
                                      equipContext,
                                    ).textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      for (final req in eval.requirements)
                                        Chip(
                                          avatar: Icon(
                                            ownedIds.contains(req.appliance.id)
                                                ? Icons.check_circle
                                                : req.appliance.icon,
                                            size: 16,
                                            color: ownedIds.contains(
                                                    req.appliance.id,
                                                  )
                                                ? AppTheme.avocado
                                                : AppTheme.terracotta,
                                          ),
                                          label: Text(
                                            req.appliance.localizedName(locale),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 4),
                        ...dish
                            .localizedSteps(locale)
                            .asMap()
                            .entries
                            .map(
                              (entry) => ListTile(
                                leading: CircleAvatar(
                                  child: Text('${entry.key + 1}'),
                                ),
                                title: Text(entry.value),
                              ),
                            ),
                      ],
                    ),
                  ),
                  if (currentMatch.missing.isNotEmpty)
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        20,
                        8,
                        20,
                        16,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () async {
                            final repository = ref.read(
                              shoppingRepositoryProvider,
                            );
                            try {
                              for (final name in currentMatch.missing) {
                                await repository.add(
                                  ShoppingItem(
                                    id: '',
                                    name: name,
                                    quantity: 1,
                                    unit: 'unidad',
                                  ),
                                );
                              }
                              if (!context.mounted) return;
                              ref.invalidate(shoppingItemsProvider);
                              _playSound(ref, AlacenaSound.success);
                              _showActionFeedback(
                                context,
                                ExtL10n.of(
                                  locale,
                                ).tr('missingAddedToShoppingToast'),
                              );
                              if (context.mounted) Navigator.pop(context);
                            } catch (error, stackTrace) {
                              _playSound(ref, AlacenaSound.error);
                              if (context.mounted) {
                                _showActionFeedback(
                                  context,
                                  strings.toastActionFailed,
                                  type: AppToastType.error,
                                );
                              }
                              unawaited(
                                LocalErrorLogger.record(error, stackTrace),
                              );
                            }
                          },
                          icon: const Icon(Icons.add_shopping_cart),
                          label: Text(strings.addMissing),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

Future<void> _shareDish(BuildContext context, Dish dish, String locale) async {
  final strings = AppLocalizations.of(context)!;
  final ingredients = dish.ingredients
      .asMap()
      .entries
      .map((entry) {
        final ingredient = entry.value;
        final name = dish.localizedIngredientName(entry.key, locale);
        final localizedUnit = dish.localizedIngredientUnit(entry.key, locale);
        final amount = [
          if (ingredient.amount != null)
            NumberFormat.decimalPattern(
              strings.localeName,
            ).format(ingredient.amount),
          if (localizedUnit?.trim().isNotEmpty == true)
            localizedUnit!.trim(),
        ].join(' ');
        return '- $name${amount.isEmpty ? '' : ' · $amount'}'
            '${ingredient.optional ? ' (${strings.optionalIngredient})' : ''}';
      })
      .join('\n');
  final steps = dish
      .localizedSteps(locale)
      .asMap()
      .entries
      .map((entry) => '${entry.key + 1}. ${entry.value}')
      .join('\n');
  final ext = ExtL10n.of(strings.localeName);
  final dishName = dish.localizedName(locale);
  final description = dish.localizedDescription(locale).trim();
  final imageSource = (dish.imageSource ?? '').trim();
  final imageUrl = (dish.imageUrl ?? '').trim();
  final hasCocinaDominicana =
      imageSource.toLowerCase().contains('cocina dominicana') ||
      imageUrl.contains('cocinadominicana.com');
  final attributionLines = <String>[];
  if (imageSource.isNotEmpty) {
    attributionLines.add('📸 ${ext.tr('shareImageSource')}: $imageSource');
  }
  if (imageUrl.isNotEmpty) {
    attributionLines.add('🔗 ${ext.tr('shareOriginalRecipe')}: $imageUrl');
  }
  if (hasCocinaDominicana) {
    attributionLines.add(
      '🍽️ ${ext.tr('shareDiscoverMore')}: https://www.cocinadominicana.com/',
    );
  }

  final text = [
    '🍽️ $dishName',
    if (description.isNotEmpty) ...[
      '',
      '📝 ${ext.tr('shareDescription')}',
      description,
    ],
    '',
    '🛒 ${ext.tr('shareIngredients')}',
    ingredients,
    '',
    '👩‍🍳 ${ext.tr('sharePreparation')}',
    steps,
    if (attributionLines.isNotEmpty) ...['', ...attributionLines],
    '',
    ext.tr('shareFooter'),
  ].join('\n');
  final files = <XFile>[];
  final asset = dish.image;
  final photoPath = dish.photoPath;
  try {
    if (photoPath != null &&
        photoPath.isNotEmpty &&
        File(photoPath).existsSync()) {
      files.add(XFile(photoPath));
    } else if (asset != null) {
      final data = await rootBundle.load(asset);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      final temporaryDirectory = await getTemporaryDirectory();
      final ext = asset.contains('.')
          ? asset.substring(asset.lastIndexOf('.'))
          : '.jpg';
      final imageFile = File(
        '${temporaryDirectory.path}${Platform.pathSeparator}alacena-recipe-${dish.id}$ext',
      );
      await imageFile.writeAsBytes(bytes, flush: true);
      files.add(XFile(imageFile.path));
    }
  } on FlutterError catch (error, stackTrace) {
    await LocalErrorLogger.record(error, stackTrace);
  } catch (error, stackTrace) {
    await LocalErrorLogger.record(error, stackTrace);
  }
  try {
    await SharePlus.instance.share(
      ShareParams(text: text, subject: dishName, files: files),
    );
  } catch (error, stackTrace) {
    await LocalErrorLogger.record(error, stackTrace);
    if (context.mounted) {
      _showActionFeedback(
        context,
        strings.loadingFailed('ALA-DISH-SHARE-002'),
        type: AppToastType.error,
      );
    }
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final preferences = ref.watch(preferencesProvider);
    final notifier = ref.read(preferencesProvider.notifier);
    final languageEntries = const [
      (code: 'es', label: 'Español', category: 'Principales'),
      (code: 'en', label: 'English', category: 'Principales'),
      (code: 'fr', label: 'Français', category: 'Europa'),
      (code: 'pt', label: 'Português', category: 'Europa'),
      (code: 'it', label: 'Italiano', category: 'Europa'),
      (code: 'de', label: 'Deutsch', category: 'Europa'),
      (code: 'ro', label: 'Română', category: 'Europa'),
      (code: 'pl', label: 'Polski', category: 'Europa'),
      (code: 'cs', label: 'Čeština', category: 'Europa'),
      (code: 'sk', label: 'Slovenčina', category: 'Europa'),
      (code: 'da', label: 'Dansk', category: 'Europa'),
      (code: 'sv', label: 'Svenska', category: 'Europa'),
      (code: 'nb', label: 'Norsk bokmål', category: 'Europa'),
      (code: 'fi', label: 'Suomi', category: 'Europa'),
      (code: 'el', label: 'Ελληνικά', category: 'Europa'),
      (code: 'ru', label: 'Русский', category: 'Europa y Asia'),
      (code: 'ar', label: 'العربية', category: 'Medio Oriente y Asia'),
      (code: 'ja', label: '日本語', category: 'Asia'),
      (code: 'zh', label: '简体中文', category: 'Asia'),
      (code: 'zh_TW', label: '繁體中文', category: 'Asia'),
      (code: 'ko', label: '한국어', category: 'Asia'),
      (code: 'th', label: 'ไทย', category: 'Asia'),
    ];
    final localeCode = preferences.locale.toString();
    final ext = ExtL10n.of(localeCode);
    return Scaffold(
      appBar: AppBar(title: Text(strings.settings)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.innovatechDark,
                      AppTheme.innovatechDarkSurface,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppTheme.innovatechCyan.withValues(alpha: 0.35),
                  ),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            'assets/branding/alacena_icon.png',
                            width: 52,
                            height: 52,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.appName,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                ext.tr('settingsPreferencesHint'),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Colors.white.withValues(
                                        alpha: 0.82,
                                      ),
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        InnovatechIcon(
                          size: 32,
                          semanticLabel: ext.tr('innovatechIconLabel'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.innovatechCyan.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppTheme.innovatechCyan.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.verified_outlined,
                            size: 15,
                            color: AppTheme.innovatechCyan,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              ext.tr('developedByInnovatech'),
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    color: AppTheme.innovatechCyan,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              _SettingsSectionTitle(title: strings.generalSettings),
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SettingsSelectorTile<ThemeMode>(
                      selectorKey: const ValueKey('settings_theme_selector'),
                      title: strings.theme,
                      icon: Icons.palette_outlined,
                      value: preferences.themeMode,
                      searchable: false,
                      options: [
                        SettingsSelectorOption(
                          value: ThemeMode.system,
                          label: strings.system,
                          icon: Icons.brightness_auto_outlined,
                        ),
                        SettingsSelectorOption(
                          value: ThemeMode.light,
                          label: strings.light,
                          icon: Icons.light_mode_outlined,
                        ),
                        SettingsSelectorOption(
                          value: ThemeMode.dark,
                          label: strings.dark,
                          icon: Icons.dark_mode_outlined,
                        ),
                      ],
                      onSelected: notifier.setTheme,
                    ),
                    const Divider(height: 1),
                    SettingsSelectorTile<String>(
                      selectorKey: const ValueKey('settings_language_selector'),
                      title: strings.language,
                      icon: Icons.language,
                      value: preferences.locale.toString(),
                      searchable: true,
                      options: [
                        for (final lang in languageEntries)
                          SettingsSelectorOption(
                            value: lang.code,
                            label: lang.label,
                            category: lang.category,
                            icon: Icons.translate,
                          ),
                      ],
                      onSelected: (value) =>
                          notifier.setLocale(localeFromCode(value)),
                    ),
                    const Divider(height: 1),
                    _SettingsLink(
                      title: strings.notifications,
                      route: '/notification-settings',
                    ),
                    const Divider(height: 1),
                    _SettingsLink(
                      title: strings.soundsTitle,
                      route: '/sound-settings',
                    ),
                    const Divider(height: 1),
                    _SettingsLink(
                      title: strings.backupsTitle,
                      route: '/backups',
                    ),
                  ],
                ),
              ),
              _SettingsSectionTitle(title: strings.legalAndSupport),
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _SettingsLink(title: strings.aboutAlacena, route: '/about'),
                    const Divider(height: 1),
                    _SettingsLink(
                      title: strings.aboutInnovatech,
                      route: '/innovatech',
                    ),
                    const Divider(height: 1),
                    _SettingsLink(
                      title: strings.usageGuideTitle,
                      route: '/usage-guide',
                    ),
                    const Divider(height: 1),
                    _SettingsLink(title: strings.faq, route: '/faq'),
                    const Divider(height: 1),
                    _SettingsLink(
                      title: strings.contactSupportTitle,
                      route: '/contact-support',
                    ),
                  ],
                ),
              ),
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _SettingsLink(
                      title: strings.creditsTitle,
                      route: '/credits',
                    ),
                    const Divider(height: 1),
                    _SettingsLink(
                      title: strings.legalHubTitle,
                      route: '/legal-hub',
                    ),
                    const Divider(height: 1),
                    _SettingsLink(
                      title: _localizedLines(
                        strings.infoCopy,
                        _InfoCopy.values.length,
                        'infoCopy',
                      )[_InfoCopy.aiTitle.index],
                      route: '/ai-disclosure',
                    ),
                    const Divider(height: 1),
                    _SettingsLink(
                      title: strings.openSourceLicensesTitle,
                      route: '/licenses',
                    ),
                    const Divider(height: 1),
                    _SettingsLink(title: strings.terms, route: '/terms'),
                    const Divider(height: 1),
                    _SettingsLink(title: strings.privacy, route: '/privacy'),
                    const Divider(height: 1),
                    _SettingsLink(
                      title: strings.innovatechTermsTitle,
                      route: '/terms-innovatech',
                    ),
                    const Divider(height: 1),
                    _SettingsLink(
                      title: strings.innovatechPrivacyTitle,
                      route: '/privacy-innovatech',
                    ),
                  ],
                ),
              ),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppTheme.avocado.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.verified_user_outlined,
                          size: 20,
                          color: AppTheme.avocado,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          strings.deviceDataPrivacyNote,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen> {
  NotificationPreferences? _optimistic;
  bool _saving = false;
  AndroidNotificationStatus? _androidStatus;
  bool _requestingPermission = false;

  @override
  void initState() {
    super.initState();
    unawaited(_refreshAndroidStatus());
  }

  Future<void> _refreshAndroidStatus() async {
    final status =
        await ExpirationNotifications.instance.getAndroidPermissionStatus();
    if (mounted) {
      setState(() => _androidStatus = status);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final ext = ExtL10n.of(strings.localeName);
    final settings = ref.watch(notificationPreferencesProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.notifications),
      ),
      body: settings.when(
        loading: () => _optimistic == null
            ? const Center(child: CircularProgressIndicator())
            : _buildForm(context, _optimistic!, strings, ext),
        error: (error, stack) => _ErrorMessage(
          error: error,
          stackTrace: stack,
          onRetry: () => ref.invalidate(notificationPreferencesProvider),
        ),
        data: (loaded) {
          final value = _optimistic ?? loaded;
          return _buildForm(context, value, strings, ext);
        },
      ),
    );
  }

  Widget _buildAndroidStatusCard(
    BuildContext context,
    AndroidNotificationStatus status,
    ExtL10n ext,
  ) {
    final theme = Theme.of(context);
    final granted = status.canShowSystemNotifications;
    final accent = granted ? AppTheme.avocado : AppTheme.terracotta;
    final subtitle = granted
        ? ext.tr('notifPermGrantedDesc')
        : (status.runtimeGranted
              ? ext.tr('notifPermDisabledOsDesc')
              : ext.tr('notifPermDeniedDesc'));
    return Card(
      key: const ValueKey('android_notification_permission_card'),
      margin: const EdgeInsets.only(bottom: 12),
      color: accent.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent.withValues(alpha: 0.35)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  granted
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_off_outlined,
                  color: accent,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        granted
                            ? ext.tr('notifPermGrantedTitle')
                            : ext.tr('notifPermDeniedTitle'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(subtitle, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            if (!granted) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (!status.runtimeGranted && !status.permanentlyDenied)
                    FilledButton.tonalIcon(
                      key: const ValueKey('notif_allow_permission_button'),
                      onPressed: _requestingPermission
                          ? null
                          : () async {
                              _playSound(ref, AlacenaSound.click);
                              setState(() => _requestingPermission = true);
                              try {
                                final ok = await ExpirationNotifications
                                    .instance
                                    .requestAndroidPermission();
                                await _refreshAndroidStatus();
                                _playSound(
                                  ref,
                                  ok ? AlacenaSound.success : AlacenaSound.error,
                                );
                              } finally {
                                if (mounted) {
                                  setState(() => _requestingPermission = false);
                                }
                              }
                            },
                      icon: const Icon(
                        Icons.notifications_active_outlined,
                        size: 18,
                      ),
                      label: Text(ext.tr('notifAllowBtn')),
                    ),
                  OutlinedButton.icon(
                    key: const ValueKey('notif_open_settings_button'),
                    onPressed: () async {
                      _playSound(ref, AlacenaSound.click);
                      await openAppSettings();
                      await _refreshAndroidStatus();
                    },
                    icon: const Icon(Icons.settings_outlined, size: 18),
                    label: Text(ext.tr('notifOpenSettingsBtn')),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildForm(
    BuildContext context,
    NotificationPreferences value,
    AppLocalizations strings,
    ExtL10n ext,
  ) {
    final androidStatus = _androidStatus;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (androidStatus != null && androidStatus.supported)
          _buildAndroidStatusCard(context, androidStatus, ext),
        SwitchListTile(
          secondary: const Icon(Icons.notifications_active_outlined),
          title: Text(ext.tr('enableNotifications')),
          value: value.enabled,
          onChanged: _saving
              ? null
              : (enabled) => _save(value.copyWith(enabled: enabled)),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.tune),
          title: Text(ext.tr('deliveryMethod')),
        ),
        IgnorePointer(
          ignoring: !value.enabled || _saving,
          child: Opacity(
            opacity: value.enabled ? 1 : 0.5,
            child: RadioGroup<NotificationDelivery>(
              groupValue: value.delivery,
              onChanged: (selected) {
                if (value.enabled && selected != null) {
                  _save(value.copyWith(delivery: selected));
                }
              },
              child: Column(
                children: [
                  for (final delivery in NotificationDelivery.values)
                    RadioListTile<NotificationDelivery>(
                      title: Text(_deliveryLabel(delivery, ext)),
                      value: delivery,
                    ),
                ],
              ),
            ),
          ),
        ),
        const Divider(),
        for (final type in NotificationType.values)
          SwitchListTile(
            secondary: Icon(_notificationTypeIcon(type)),
            title: Text(_notificationTypeLabel(type, ext)),
            value: value.isEnabled(type),
            onChanged: value.enabled && !_saving
                ? (enabled) => _save(
                    value.copyWith(
                      expiration: type == NotificationType.expiration
                          ? enabled
                          : null,
                      lowStock: type == NotificationType.lowStock
                          ? enabled
                          : null,
                      shoppingReminder:
                          type == NotificationType.shoppingReminder
                          ? enabled
                          : null,
                      appUpdates: type == NotificationType.appUpdates
                          ? enabled
                          : null,
                      important: type == NotificationType.important
                          ? enabled
                          : null,
                      habits: type == NotificationType.habits
                          ? enabled
                          : null,
                      backups: type == NotificationType.backups
                          ? enabled
                          : null,
                    ),
                  )
                : null,
          ),
        Card(
          margin: const EdgeInsets.symmetric(vertical: 8),
          clipBehavior: Clip.antiAlias,
          child: SettingsSelectorTile<int>(
            selectorKey: const ValueKey('notification_frequency_selector'),
            title: ext.tr('reminderFrequency'),
            subtitle: ext.tr('reminderFrequencySubtitle'),
            icon: Icons.schedule_outlined,
            value: value.reminderFrequencyDays,
            enabled: value.enabled && !_saving,
            searchable: false,
            options: [
              for (final d in const [1, 3, 5, 7, 14])
                SettingsSelectorOption(
                  value: d,
                  label: ext.tr('everyNDays', {'days': d}),
                  icon: Icons.event_repeat_outlined,
                ),
            ],
            onSelected: (days) => _save(
              value.copyWith(reminderFrequencyDays: days),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(ext.tr('expirationScheduleDisclaimer')),
        ),
      ],
    );
  }

  Future<void> _save(NotificationPreferences updated) async {
    _playSound(ref, AlacenaSound.click);
    final previous = _optimistic ??
        ref.read(notificationPreferencesProvider).asData?.value;
    setState(() {
      _optimistic = updated;
      _saving = true;
    });
    final strings = AppLocalizations.of(context)!;
    final ext = ExtL10n.of(strings.localeName);
    try {
      await updated.save();
    } catch (error, stackTrace) {
      await LocalErrorLogger.record(error, stackTrace);
      _playSound(ref, AlacenaSound.error);
      if (!mounted) return;
      setState(() {
        _optimistic = previous;
        _saving = false;
      });
      AppToast.show(
        context,
        message: ext.tr('notifSettingsSaveFailed'),
        type: AppToastType.error,
      );
      return;
    }

    if ((previous == null || !previous.showsSystem) && updated.showsSystem) {
      await ExpirationNotifications.instance.requestAndroidPermission();
      unawaited(_refreshAndroidStatus());
    }

    try {
      final items = await ref.read(pantryRepositoryProvider).getAll();
      await ExpirationNotifications.instance.syncAll(
        items,
        preferences: updated,
        title: strings.expirationNotificationTitle,
        bodyBuilder: strings.expirationNotificationBody,
        channelName: strings.expirationChannelName,
        channelDescription: strings.expirationChannelDescription,
        locale: strings.localeName,
      );
    } catch (error, stackTrace) {
      await LocalErrorLogger.record(error, stackTrace);
    } finally {
      ref.invalidate(notificationPreferencesProvider);
      if (mounted) {
        setState(() {
          _optimistic = updated;
          _saving = false;
        });
      }
    }
  }

  String _deliveryLabel(NotificationDelivery delivery, ExtL10n ext) =>
      switch (delivery) {
        NotificationDelivery.system => ext.tr('deliverySystem'),
        NotificationDelivery.internal => ext.tr('deliveryInternal'),
        NotificationDelivery.both => ext.tr('deliveryBoth'),
      };

  String _notificationTypeLabel(NotificationType type, ExtL10n ext) =>
      switch (type) {
        NotificationType.expiration => ext.tr('typeExpiration'),
        NotificationType.lowStock => ext.tr('typeLowStock'),
        NotificationType.shoppingReminder => ext.tr('typeShoppingReminder'),
        NotificationType.appUpdates => ext.tr('typeAppUpdates'),
        NotificationType.important => ext.tr('typeImportant'),
        NotificationType.habits => ext.tr('typeHabits'),
        NotificationType.backups => ext.tr('typeBackups'),
      };

  IconData _notificationTypeIcon(NotificationType type) => switch (type) {
    NotificationType.expiration => Icons.event_available_outlined,
    NotificationType.lowStock => Icons.inventory_2_outlined,
    NotificationType.shoppingReminder => Icons.shopping_cart_outlined,
    NotificationType.appUpdates => Icons.system_update_outlined,
    NotificationType.important => Icons.priority_high,
    NotificationType.habits => Icons.insights_outlined,
    NotificationType.backups => Icons.backup_outlined,
  };
}

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  BackupFrequency _frequency = BackupFrequency.weekly;
  int _customDays = 15;
  int _retention = 7;
  DateTime? _lastAutomaticBackup;
  String? _lastAutomaticBackupError;
  bool _loading = true;
  bool _working = false;

  String _backupText(_BackupCopy key) => _localizedLines(
    AppLocalizations.of(context)!.backupCopy,
    _BackupCopy.values.length,
    'backupCopy',
  )[key.index];

  String _backupMessage(_BackupCopy key, Map<String, String> values) {
    if (key == _BackupCopy.errorStatus) {
      return ExtL10n.of(
        AppLocalizations.of(context)!.localeName,
      ).tr('backupAutoErrorStatus');
    }
    final safeValues = Map<String, String>.of(values);
    if (safeValues.containsKey('error')) safeValues['error'] = '';
    return _replaceLocalizedPlaceholders(
      _backupText(key),
      safeValues,
    ).replaceAll(RegExp(r'\s*[:：]\s*$'), '.');
  }

  DateTime? get _nextAutomaticBackup => const BackupSchedule().nextBackup(
    frequency: _frequency,
    lastSuccessfulBackup: _lastAutomaticBackup,
    now: DateTime.now(),
    customDays: _customDays,
  );

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final preferences = await SharedPreferences.getInstance();
    if (!context.mounted) return;
    setState(() {
      _frequency = backupFrequencyFromName(
        preferences.getString(automaticBackupFrequencyKey),
      );
      _customDays = (preferences.getInt(automaticBackupCustomDaysKey) ?? 15)
          .clamp(1, 365);
      _retention = (preferences.getInt(automaticBackupRetentionKey) ?? 7).clamp(
        1,
        30,
      );
      _lastAutomaticBackup = DateTime.tryParse(
        preferences.getString(automaticBackupLastSuccessKey) ?? '',
      );
      _lastAutomaticBackupError = preferences.getString(
        automaticBackupLastErrorKey,
      );
      _loading = false;
    });
  }

  Future<void> _savePreferences({
    BackupFrequency? frequency,
    int? customDays,
    int? retention,
  }) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      if (retention != null && retention < _retention) {
        final backupService = BackupService(ref.read(appDatabaseProvider));
        final currentCount = await backupService.countValidAutomaticBackups();
        final deleteCount = currentCount - retention;
        if (deleteCount > 0) {
          if (!mounted) return;
          final confirmed = await showAppConfirmDialog(
            context,
            title: _backupText(_BackupCopy.retentionTitle),
            message: AppLocalizations.of(
              context,
            )!.backupRetentionDeleteConfirm(deleteCount),
            cancelLabel: AppLocalizations.of(context)!.cancel,
            confirmLabel: AppLocalizations.of(context)!.delete,
            variant: AppDialogVariant.destructive,
            icon: Icons.warning_amber_rounded,
          );
          if (!confirmed || !mounted) return;
          await backupService.pruneAutomaticBackups(retention);
          ref.invalidate(backupRetentionEventsProvider);
        }
      }
      if (frequency != null) {
        if (!await preferences.setString(
          automaticBackupFrequencyKey,
          frequency.name,
        )) {
          throw StateError('Could not save automatic backup frequency.');
        }
        _frequency = frequency;
      }
      if (customDays != null) {
        if (!await preferences.setInt(
          automaticBackupCustomDaysKey,
          customDays,
        )) {
          throw StateError('Could not save the custom backup interval.');
        }
        _customDays = customDays;
      }
      if (retention != null) {
        if (!await preferences.setInt(automaticBackupRetentionKey, retention)) {
          throw StateError('Could not save the automatic backup retention.');
        }
        _retention = retention;
      }
      await const BackupScheduler().refresh();
      if (mounted) setState(() {});
    } catch (error, stackTrace) {
      await LocalErrorLogger.record(error, stackTrace);
      if (mounted) {
        setState(() {});
        _showMessage(
          _backupMessage(_BackupCopy.scheduleFailed, {'error': 'ALA-BK-003'}),
        );
      }
    }
  }

  String _frequencyLabel(BackupFrequency frequency) {
    final strings = AppLocalizations.of(context)!;
    return switch (frequency) {
      BackupFrequency.never => strings.backupNever,
      BackupFrequency.daily => strings.backupDaily,
      BackupFrequency.everyFiveDays => strings.backupEveryNDays(5),
      BackupFrequency.weekly => strings.backupWeekly,
      BackupFrequency.everyTenDays => strings.backupEveryNDays(10),
      BackupFrequency.everyFifteenDays => strings.backupEveryNDays(15),
      BackupFrequency.monthly => strings.backupMonthly,
      BackupFrequency.everyThreeMonths => strings.backupEveryThreeMonths,
      BackupFrequency.custom => strings.backupCustomDays,
    };
  }

  Future<void> _editCustomDays() async {
    final controller = TextEditingController(text: '$_customDays');
    final formKey = GlobalKey<FormState>();
    final navigator = Navigator.of(context, rootNavigator: true);
    final route = DialogRoute<int>(
      context: context,
      builder: (context) => AlertDialog(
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
              Icons.calendar_today_outlined,
              color: AppTheme.innovatechBlue,
              size: 24,
            ),
          ),
        ),
        title: Text(
          AppLocalizations.of(context)!.backupCustomDays,
          textAlign: TextAlign.center,
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: const [IntegerInputFormatter()],
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.backupCustomDays,
              helperText: AppLocalizations.of(context)!.backupCustomRange,
            ),
            validator: (value) {
              final result = validateIntegerRange(value ?? '', 1, 365);
              return result.hasError
                  ? _inputValidationText(AppLocalizations.of(context)!, result)
                  : null;
            },
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
            label: Text(AppLocalizations.of(context)!.cancel),
          ),
          FilledButton.icon(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(
                  context,
                  int.parse(normalizeDecimalDigits(controller.text)),
                );
              }
            },
            icon: const Icon(Icons.save_outlined),
            label: Text(AppLocalizations.of(context)!.save),
          ),
        ],
      ),
    );
    final value = await navigator.push<int>(route);
    if (value != null) {
      await _savePreferences(
        frequency: BackupFrequency.custom,
        customDays: value,
      );
    }
    await route.completed;
    controller.dispose();
  }

  Future<void> _exportBackup() async {
    setState(() => _working = true);
    try {
      final file = await BackupService(
        ref.read(appDatabaseProvider),
      ).createBackup();
      await BackupStatusRecorder.recordSuccess(
        type: 'Manual',
        location: file.path.split(Platform.pathSeparator).last,
      );
      ref.invalidate(backupNotificationSnapshotProvider);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          subject: _backupText(_BackupCopy.shareSubject),
        ),
      );
      if (mounted) {
        _showMessage(
          _backupText(_BackupCopy.exported),
          sound: AlacenaSound.notification,
        );
      }
    } catch (error, stackTrace) {
      await LocalErrorLogger.record(error, stackTrace);
      await BackupStatusRecorder.recordFailure('ALA-BK-004');
      ref.invalidate(backupNotificationSnapshotProvider);
      if (mounted) {
        _showMessage(
          _backupMessage(_BackupCopy.createFailed, {'error': 'ALA-BK-004'}),
          sound: AlacenaSound.error,
        );
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _importBackup() async {
    late final List<PlatformFile> result;
    try {
      result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['alacena'],
      );
    } catch (error, stackTrace) {
      await LocalErrorLogger.record(error, stackTrace);
      if (mounted) {
        _showMessage(
          _backupMessage(_BackupCopy.openPickerFailed, {'error': 'ALA-BK-005'}),
          sound: AlacenaSound.error,
        );
      }
      return;
    }
    if (result.isEmpty || !mounted) return;
    final file = result.single;
    late final List<int> fileBytes;
    try {
      final fileSize = await file.length();
      if (!context.mounted) return;
      if (fileSize == null || fileSize > BackupService.maxArchiveBytes) {
        _showMessage(
          _backupText(_BackupCopy.fileTooLarge),
          sound: AlacenaSound.error,
        );
        return;
      }
      fileBytes = await file.readAsBytes();
    } catch (error, stackTrace) {
      await LocalErrorLogger.record(error, stackTrace);
      if (mounted) {
        _showMessage(
          _backupMessage(_BackupCopy.readFailed, {'error': 'ALA-BK-006'}),
          sound: AlacenaSound.error,
        );
      }
      return;
    }
    if (!mounted) return;
    final service = BackupService(ref.read(appDatabaseProvider));
    late final BackupMetadata metadata;
    try {
      metadata = service.inspectBackup(fileBytes);
    } catch (error, stackTrace) {
      await LocalErrorLogger.record(error, stackTrace);
      if (!mounted) return;
      _showMessage(
        _backupMessage(_BackupCopy.invalidBackup, {'error': 'ALA-BK-007'}),
        sound: AlacenaSound.error,
      );
      return;
    }
    final localeName = AppLocalizations.of(context)!.localeName;
    final backupDate = DateFormat.yMMMd(
      localeName,
    ).add_jm().format(metadata.createdAt.toLocal());
    final photoSummary = metadata.includesPhotos
        ? _backupMessage(_BackupCopy.photosIncluded, {
            'count': '${metadata.photoCount}',
          })
        : _backupText(_BackupCopy.olderBackupNoPhotos);
    final dialogCopy = _backupMessage(_BackupCopy.restoreDialogBody, {
      'date': backupDate,
      'schema': '${metadata.schemaVersion}',
      'photoSummary': photoSummary,
    });
    _playSound(ref, AlacenaSound.popup);
    final confirmed = await showAppConfirmDialog(
      context,
      title: _backupText(_BackupCopy.restoreDialogTitle),
      message: dialogCopy,
      cancelLabel: AppLocalizations.of(context)!.cancel,
      confirmLabel: _backupText(_BackupCopy.restoreAction),
      variant: AppDialogVariant.warning,
      icon: Icons.restore_rounded,
      confirmIcon: Icons.restore_rounded,
    );
    if (!confirmed || !mounted) return;
    setState(() => _working = true);
    try {
      const scheduler = BackupScheduler();
      await scheduler.pauseForMaintenance();
      try {
        await service.restoreBackup(fileBytes);
      } finally {
        await scheduler.resumeAfterMaintenance();
      }
      ref.invalidate(pantryItemsProvider);
      ref.invalidate(shoppingItemsProvider);
      ref.invalidate(dishesProvider);
      ref.invalidate(aliasesProvider);
      ref.invalidate(assumedBasicsProvider);
      ref.invalidate(suggestionInputsProvider);
      if (mounted) {
        _showMessage(
          _backupText(_BackupCopy.restored),
          sound: AlacenaSound.notification,
        );
      }
    } catch (error, stackTrace) {
      await LocalErrorLogger.record(error, stackTrace);
      if (mounted) {
        _showMessage(
          _backupMessage(_BackupCopy.restoreFailed, {'error': 'ALA-BK-008'}),
          sound: AlacenaSound.error,
        );
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  void _showMessage(String message, {AlacenaSound sound = AlacenaSound.popup}) {
    _playSound(ref, sound);
    final toastType = switch (sound) {
      AlacenaSound.error => AppToastType.error,
      AlacenaSound.success => AppToastType.success,
      _ => AppToastType.info,
    };
    AppToast.show(context, message: message, type: toastType);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_backupText(_BackupCopy.screenTitle))),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(_backupText(_BackupCopy.intro)),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(AppLocalizations.of(context)!.backupLast),
                subtitle: Text(
                  _lastAutomaticBackupError != null
                      ? _backupMessage(_BackupCopy.errorStatus, {
                          'error': _lastAutomaticBackupError!,
                        })
                      : _lastAutomaticBackup == null
                      ? _backupText(_BackupCopy.noAutomaticBackup)
                      : DateFormat.yMMMd(
                          AppLocalizations.of(context)!.localeName,
                        ).add_jm().format(_lastAutomaticBackup!.toLocal()),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(AppLocalizations.of(context)!.backupNext),
                subtitle: Text(
                  _nextAutomaticBackup == null
                      ? _frequencyLabel(BackupFrequency.never)
                      : DateFormat.yMMMd(
                          AppLocalizations.of(context)!.localeName,
                        ).add_jm().format(_nextAutomaticBackup!.toLocal()),
                ),
              ),
              Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SettingsSelectorTile<BackupFrequency>(
                      selectorKey: const ValueKey('backup_frequency_selector'),
                      title: AppLocalizations.of(context)!.backupFrequency,
                      icon: Icons.event_repeat_outlined,
                      value: _frequency,
                      enabled: !_working,
                      searchable: false,
                      options: [
                        for (final frequency in BackupFrequency.values)
                          SettingsSelectorOption(
                            value: frequency,
                            label: _frequencyLabel(frequency),
                            icon: frequency == BackupFrequency.never
                                ? Icons.pause_circle_outline
                                : Icons.backup_outlined,
                          ),
                      ],
                      onSelected: (frequency) {
                        if (frequency == BackupFrequency.custom) {
                          _editCustomDays();
                        } else {
                          _savePreferences(frequency: frequency);
                        }
                      },
                    ),
                    if (_frequency == BackupFrequency.custom) ...[
                      const Divider(height: 1),
                      ListTile(
                        title: Text(
                          AppLocalizations.of(context)!.backupCustomDays,
                        ),
                        subtitle: Text(
                          AppLocalizations.of(
                            context,
                          )!.backupEveryNDays(_customDays),
                        ),
                        trailing: IconButton(
                          tooltip:
                              AppLocalizations.of(context)!.backupCustomDays,
                          onPressed: _working ? null : _editCustomDays,
                          icon: const Icon(Icons.edit),
                        ),
                      ),
                    ],
                    const Divider(height: 1),
                    SettingsSelectorTile<int>(
                      selectorKey: const ValueKey('backup_retention_selector'),
                      title: _backupText(_BackupCopy.retentionTitle),
                      icon: Icons.layers_outlined,
                      value: _retention,
                      enabled: !_working,
                      searchable: true,
                      options: [
                        for (final count
                            in List<int>.generate(30, (index) => index + 1))
                          SettingsSelectorOption(
                            value: count,
                            label: '$count',
                            category: count <= 7
                                ? ExtL10n.of(
                                    AppLocalizations.of(context)!.localeName,
                                  ).tr('recommended1to7')
                                : ExtL10n.of(
                                    AppLocalizations.of(context)!.localeName,
                                  ).tr('extendedHistory'),
                            icon: Icons.history_toggle_off_outlined,
                          ),
                      ],
                      onSelected: (value) => _savePreferences(retention: value),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 12),
                child: Text(
                  AppLocalizations.of(context)!.backupRetentionWarning,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _working ? null : _exportBackup,
                icon: const Icon(Icons.upload_file),
                label: Text(_backupText(_BackupCopy.exportButton)),
              ),
              OutlinedButton.icon(
                onPressed: _working ? null : _importBackup,
                icon: const Icon(Icons.restore),
                label: Text(_backupText(_BackupCopy.restoreButton)),
              ),
              if (_working) const LinearProgressIndicator(),
              const SizedBox(height: 12),
              Text(_backupText(_BackupCopy.retentionDescription)),
            ],
          ),
  );
}

class _SoundSettingsTile extends ConsumerStatefulWidget {
  const _SoundSettingsTile();

  @override
  ConsumerState<_SoundSettingsTile> createState() => _SoundSettingsTileState();
}

class _SoundSettingsTileState extends ConsumerState<_SoundSettingsTile> {
  var _loading = true;
  Object? _loadError;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      await ref.read(soundEffectsProvider).initialize();
    } catch (error, stackTrace) {
      await LocalErrorLogger.record(error, stackTrace);
      _loadError = error;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sounds = ref.watch(soundEffectsProvider);
    final copy = _localizedLines(
      AppLocalizations.of(context)!.soundCopy,
      _SoundCopy.values.length,
      'soundCopy',
    );
    if (_loadError != null) {
      return _ErrorMessage(
        error: _loadError!,
        onRetry: () {
          setState(() {
            _loading = true;
            _loadError = null;
          });
          unawaited(_initialize());
        },
      );
    }
    return Column(
      children: [
        SwitchListTile(
          key: const ValueKey('sound_global_switch'),
          secondary: const Icon(Icons.volume_up_outlined),
          title: Text(copy[_SoundCopy.effects.index]),
          value: sounds.enabled,
          onChanged: _loading ? null : (enabled) => _updateGlobal(enabled),
        ),
        if (sounds.enabled)
          ListTile(
            title: Text(copy[_SoundCopy.volume.index]),
            subtitle: Slider(
              key: const ValueKey('sound_volume_slider'),
              value: sounds.volume,
              min: 0,
              max: 1,
              divisions: 10,
              label: '${(sounds.volume * 100).round()}%',
              onChanged: _loading ? null : _updateVolume,
            ),
          ),
        if (sounds.enabled)
          for (final sound in const [
            AlacenaSound.click,
            AlacenaSound.open,
            AlacenaSound.success,
            AlacenaSound.delete,
            AlacenaSound.error,
            AlacenaSound.notification,
            AlacenaSound.popup,
          ])
            SwitchListTile(
              key: ValueKey('sound_toggle_${sound.name}'),
              secondary: Icon(_soundIcon(sound)),
              title: Text(_soundLabel(sound)),
              value: sounds.isSoundEnabled(sound),
              onChanged: _loading
                  ? null
                  : (enabled) => _updateSound(sound, enabled),
            ),
      ],
    );
  }

  Future<void> _updateGlobal(bool enabled) async {
    try {
      await ref.read(soundEffectsProvider).setEnabled(enabled);
      if (enabled) {
        _playSound(ref, AlacenaSound.click);
      }
      if (mounted) setState(() {});
    } catch (error, stackTrace) {
      await _showSoundSaveError(error, stackTrace);
    }
  }

  Future<void> _updateVolume(double volume) async {
    try {
      await ref.read(soundEffectsProvider).setVolume(volume);
      if (mounted) setState(() {});
    } catch (error, stackTrace) {
      await _showSoundSaveError(error, stackTrace);
    }
  }

  Future<void> _updateSound(AlacenaSound sound, bool enabled) async {
    try {
      await ref.read(soundEffectsProvider).setSoundEnabled(sound, enabled);
      if (enabled) {
        _playSound(ref, sound);
      }
      if (mounted) setState(() {});
    } catch (error, stackTrace) {
      await _showSoundSaveError(error, stackTrace);
    }
  }

  Future<void> _showSoundSaveError(Object error, StackTrace stackTrace) async {
    await LocalErrorLogger.record(error, stackTrace);
    _playSound(ref, AlacenaSound.error);
    if (!mounted) return;
    final ext = ExtL10n.of(AppLocalizations.of(context)!.localeName);
    AppToast.show(
      context,
      message: ext.tr('soundSaveFailedMsg'),
      type: AppToastType.error,
    );
  }

  String _soundLabel(AlacenaSound sound) {
    final ext = ExtL10n.of(AppLocalizations.of(context)!.localeName);
    return switch (sound) {
      AlacenaSound.click => ext.tr('soundClick'),
      AlacenaSound.open => ext.tr('soundOpening'),
      AlacenaSound.success => ext.tr('soundConfirmation'),
      AlacenaSound.delete => ext.tr('soundDeletion'),
      AlacenaSound.error => ext.tr('soundAlert'),
      AlacenaSound.notification => ext.tr('soundNotification'),
      AlacenaSound.popup => ext.tr('soundPopup'),
    };
  }

  IconData _soundIcon(AlacenaSound sound) => switch (sound) {
    AlacenaSound.click => Icons.touch_app_outlined,
    AlacenaSound.open => Icons.launch,
    AlacenaSound.success => Icons.check_circle_outline,
    AlacenaSound.delete => Icons.delete_outline,
    AlacenaSound.error => Icons.warning_amber_outlined,
    AlacenaSound.notification => Icons.notifications_outlined,
    AlacenaSound.popup => Icons.chat_bubble_outline,
  };
}

class SoundSettingsScreen extends StatelessWidget {
  const SoundSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(strings.soundsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [_SoundSettingsTile()],
      ),
    );
  }
}

class _SettingsSectionTitle extends StatelessWidget {
  const _SettingsSectionTitle({required this.title});
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
    child: Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );
}

class _SettingsLink extends ConsumerWidget {
  const _SettingsLink({required this.title, required this.route});
  final String title;
  final String route;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final (IconData icon, Color accent) = switch (route) {
      '/notification-settings' => (
        Icons.notifications_outlined,
        AppTheme.innovatechBlue,
      ),
      '/sound-settings' => (Icons.volume_up_outlined, AppTheme.innovatechBlue),
      '/backups' => (Icons.backup_outlined, AppTheme.innovatechBlue),
      '/about' => (Icons.info_outline, AppTheme.avocado),
      '/innovatech' => (Icons.business_outlined, AppTheme.innovatechBlue),
      '/usage-guide' => (Icons.menu_book_outlined, AppTheme.avocado),
      '/faq' => (Icons.help_outline, AppTheme.avocado),
      '/contact-support' => (Icons.support_agent_outlined, AppTheme.avocado),
      '/purchase-history' => (Icons.history_outlined, AppTheme.innovatechBlue),
      '/quick-catalog' => (Icons.checklist_outlined, AppTheme.avocado),
      '/assumed-basics' => (Icons.rule_folder_outlined, AppTheme.avocado),
      '/ai-disclosure' => (
        Icons.auto_awesome_outlined,
        AppTheme.innovatechBlue,
      ),
      '/licenses' => (Icons.article_outlined, theme.colorScheme.secondary),
      '/terms' ||
      '/privacy' ||
      '/terms-innovatech' ||
      '/privacy-innovatech' ||
      '/legal-hub' => (Icons.gavel_outlined, theme.colorScheme.secondary),
      '/credits' => (Icons.attribution_outlined, AppTheme.avocado),
      _ => (Icons.chevron_right, theme.colorScheme.primary),
    };
    return InkWell(
      onTap: () {
        _playSound(ref, AlacenaSound.open);
        context.push(route);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right,
              size: 20,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class LegalHubScreen extends StatelessWidget {
  const LegalHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final ext = ExtL10n.of(strings.localeName);
    final copy = _localizedLines(
      strings.infoCopy,
      _InfoCopy.values.length,
      'infoCopy',
    );
    return Scaffold(
      appBar: AppBar(title: Text(copy[_InfoCopy.legalHubTitle.index])),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.innovatechDark,
                      AppTheme.innovatechDarkSurface,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppTheme.innovatechCyan.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    InnovatechIcon(
                      size: 40,
                      semanticLabel: ext.tr('innovatechIconLabel'),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            copy[_InfoCopy.legalHubTitle.index],
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            ext.tr('legalHubSubtitle'),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              _SettingsSectionTitle(title: ext.tr('legalPoliciesGroup')),
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _SettingsLink(title: strings.terms, route: '/terms'),
                    const Divider(height: 1),
                    _SettingsLink(title: strings.privacy, route: '/privacy'),
                    const Divider(height: 1),
                    _SettingsLink(
                      title: ext.tr('innovatechTermsMenu'),
                      route: '/terms-innovatech',
                    ),
                    const Divider(height: 1),
                    _SettingsLink(
                      title: ext.tr('innovatechPrivacyMenu'),
                      route: '/privacy-innovatech',
                    ),
                  ],
                ),
              ),
              _SettingsSectionTitle(title: ext.tr('legalResourcesGroup')),
              Card(
                margin: const EdgeInsets.only(bottom: 16),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _SettingsLink(title: strings.creditsTitle, route: '/credits'),
                    const Divider(height: 1),
                    _SettingsLink(
                      title: copy[_InfoCopy.licensesTitle.index],
                      route: '/licenses',
                    ),
                    const Divider(height: 1),
                    _SettingsLink(
                      title: copy[_InfoCopy.aiTitle.index],
                      route: '/ai-disclosure',
                    ),
                    const Divider(height: 1),
                    _SettingsLink(title: strings.faq, route: '/faq'),
                  ],
                ),
              ),
              const _InnovatechCredit(),
            ],
          ),
        ),
      ),
    );
  }
}

class AiDisclosureScreen extends StatelessWidget {
  const AiDisclosureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final ext = ExtL10n.of(strings.localeName);
    final theme = Theme.of(context);
    final info = _localizedLines(
      strings.infoCopy,
      _InfoCopy.values.length,
      'infoCopy',
    );
    final copy = _localizedLines(
      strings.aiDisclosureCopy,
      _AiDisclosureCopy.values.length,
      'aiDisclosureCopy',
    );

    final capabilities = [
      (
        icon: Icons.auto_awesome_outlined,
        accent: AppTheme.avocado,
        title: ext.tr('aiCapabilitySuggestionsTitle'),
        desc: ext.tr('aiCapabilitySuggestionsDesc'),
      ),
      (
        icon: Icons.blender_outlined,
        accent: AppTheme.innovatechBlue,
        title: ext.tr('aiCapabilityAppliancesTitle'),
        desc: ext.tr('aiCapabilityAppliancesDesc'),
      ),
      (
        icon: Icons.notifications_active_outlined,
        accent: AppTheme.mango,
        title: ext.tr('aiCapabilityAlertsTitle'),
        desc: ext.tr('aiCapabilityAlertsDesc'),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(info[_InfoCopy.aiTitle.index])),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.black,
                      AppTheme.innovatechDark,
                      AppTheme.innovatechDarkSurface,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: AppTheme.innovatechCyan.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppTheme.innovatechCyan.withValues(
                              alpha: 0.16,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.memory_rounded,
                            color: AppTheme.innovatechCyan,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                info[_InfoCopy.aiTitle.index],
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.avocado.withValues(
                                    alpha: 0.25,
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: AppTheme.avocado.withValues(
                                      alpha: 0.6,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  ext.tr('aiAvailabilityBadge'),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      ext.tr('aiHeroSubtitle'),
                      style: const TextStyle(
                        color: Colors.white70,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.shield_outlined,
                            color: AppTheme.avocado,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              ext.tr('aiLocalProcessingTitle'),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        copy[_AiDisclosureCopy.localProcessing.index],
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: Text(
                  ext.tr('aiActiveCapabilitiesTitle'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              for (final item in capabilities)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: item.accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(item.icon, color: item.accent, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.avocado.withValues(
                                        alpha: 0.14,
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      ext.tr('aiStatusActive'),
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: AppTheme.avocado,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.desc,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  height: 1.4,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              Card(
                margin: const EdgeInsets.only(top: 4, bottom: 14),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.offline_bolt_outlined,
                            color: AppTheme.innovatechBlue,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              ext.tr('aiNoExternalLimitsTitle'),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        copy[_AiDisclosureCopy.development.index],
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const _InnovatechCredit(),
            ],
          ),
        ),
      ),
    );
  }
}

class CreditsScreen extends ConsumerWidget {
  const CreditsScreen({super.key});

  Future<Map<String, String>> _loadTexts() async {
    final keys = [
      'assets/sounds/CREDITS.txt',
      'assets/food/_sources/CREDITOS.txt',
      'assets/dishes/catalog/CREDITS.txt',
      'assets/dishes/SOURCES.md',
      'assets/appliances/CREDITS.txt',
    ];
    final out = <String, String>{};
    for (final k in keys) {
      try {
        out[k] = await rootBundle.loadString(k);
      } catch (_) {
        out[k] = '';
      }
    }
    return out;
  }

  Widget _categoryHeader(
    BuildContext context, {
    required int number,
    required String title,
    required String ownershipLabel,
    bool isOwned = false,
    Color color = AppTheme.avocado,
  }) {
    final badgeColor = isOwned ? AppTheme.innovatechBlue : color;
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Row(
        children: [
          CountBadge(count: number, color: badgeColor, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              ownershipLabel,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: badgeColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final info = _localizedLines(
      strings.infoCopy,
      _InfoCopy.values.length,
      'infoCopy',
    );
    final ext = ExtL10n.of(strings.localeName);
    return Scaffold(
      appBar: AppBar(title: Text(strings.creditsTitle)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: FutureBuilder<Map<String, String>>(
            future: _loadTexts(),
            builder: (context, snapshot) {
              if (snapshot.hasError) return _ErrorMessage(error: snapshot.error!);
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final texts = snapshot.data!;
              final soundCredits = texts['assets/sounds/CREDITS.txt'] ?? '';
              final foodCredits =
                  texts['assets/food/_sources/CREDITOS.txt'] ?? '';
              final dishCatalogCredits =
                  texts['assets/dishes/catalog/CREDITS.txt'] ?? '';
              final dishSources = texts['assets/dishes/SOURCES.md'] ?? '';
              final applianceCredits =
                  texts['assets/appliances/CREDITS.txt'] ?? '';
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _CreditsMainCard(
                    title: strings.creditsTitle,
                    subtitle: ext.tr('creditsIntro'),
                  ),
                  _categoryHeader(
                    context,
                    number: 1,
                    title: ext.tr('devIdentityCredits'),
                    ownershipLabel: ext.tr('creditOwnBadge'),
                    isOwned: true,
                    color: AppTheme.innovatechBlue,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.innovatechDark,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppTheme.innovatechCyan.withValues(alpha: 0.35),
                      ),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                'assets/branding/innovatech_logo.png',
                                width: 64,
                                height: 64,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Innovatech',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    ext.tr('devIdentityTagline'),
                                    style: TextStyle(
                                      color: AppTheme.innovatechCyan.withValues(
                                        alpha: 0.92,
                                      ),
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            InnovatechIcon(
                              size: 36,
                              semanticLabel: ext.tr('innovatechIconLabel'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          ext.tr('devIdentityCreditsBody'),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.88),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _categoryHeader(
                    context,
                    number: 2,
                    title: ext.tr('imageCredits'),
                    ownershipLabel: ext.tr('creditExternalBadge'),
                    color: AppTheme.avocado,
                  ),
                  _CreditSectionCard(
                    title: ext.tr('imageCredits'),
                    logoAsset: 'assets/branding/wikimedia_commons.png',
                    logoLabel: 'Wikimedia Commons',
                    body: ext.tr('imageCreditsBody'),
                    linkLabel: null,
                    onLink: null,
                  ),
                  _ProviderCreditTile(
                    name: 'Grupo Ramos / Sirena',
                    logoAsset: 'assets/branding/la_sirena.webp',
                    url: 'https://gruporamos.com.do/',
                    detail: ext.tr('ramosDetail'),
                  ),
                  _ProviderCreditTile(
                    name: 'OpenAI',
                    logoAsset: 'assets/branding/openai_logo.png',
                    url: 'https://openai.com/',
                    detail: ext.tr('openaiDetail'),
                    contentType: ext.tr('imagesWord'),
                  ),
                  _ProviderCreditTile(
                    name: 'Wikimedia Commons',
                    logoAsset: 'assets/branding/wikimedia_commons.png',
                    url: 'https://commons.wikimedia.org/',
                    detail: ext.tr('wikimediaDetail'),
                    contentType: ext.tr('imagesWord'),
                  ),
                  _ProviderCreditTile(
                    name: ext.tr('pinterestVarious'),
                    logoAsset: 'assets/branding/pinterest_logo.webp',
                    url: 'https://www.pinterest.com/',
                    detail: ext.tr('pinterestDetail'),
                  ),
                  ExpansionTile(
                    initiallyExpanded: false,
                    title: Text(ext.tr('viewImageSources')),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: SelectableText(
                          foodCredits.isEmpty ? ext.tr('noData') : foodCredits,
                        ),
                      ),
                    ],
                  ),
                  _categoryHeader(
                    context,
                    number: 3,
                    title: ext.tr('recipeCredits'),
                    ownershipLabel: ext.tr('creditExternalBadge'),
                    color: AppTheme.terracotta,
                  ),
                  _CreditSectionCard(
                    title: ext.tr('recipeCredits'),
                    logoAsset:
                        'assets/branding/cocina_dominicana/cocina-domnicana.png',
                    logoLabel: 'Cocina Dominicana',
                    body: ext.tr('recipeCreditsBody'),
                    linkLabel: ext.tr('visitCocinaDominicana'),
                    onLink: () => _openExternal(
                      context,
                      'https://www.cocinadominicana.com/',
                    ),
                  ),
                  _ProviderCreditTile(
                    name: 'La Sirena',
                    logoAsset: 'assets/branding/la_sirena.webp',
                    url: 'https://www.sirena.do/',
                    detail: ext.tr('sirenaDetail'),
                    contentType: ext.tr('productsAndImages'),
                  ),
                  _ProviderCreditTile(
                    name: 'Cocina Dominicana',
                    logoAsset:
                        'assets/branding/cocina_dominicana/cocina-domnicana.png',
                    url: 'https://www.cocinadominicana.com/',
                    detail: ext.tr('cocinaDomDetail'),
                    contentType: ext.tr('recipesAndImages'),
                  ),
                  _ProviderCreditTile(
                    name: 'Guía de Recetas',
                    logoAsset: 'assets/branding/logo_guia_de_recetas.png',
                    url: 'https://www.guiaderecetas.com/',
                    detail: ext.tr('guiaRecetasDetail'),
                    contentType: ext.tr('recipesWord'),
                  ),
                  _ProviderCreditTile(
                    name: 'Bon Viveur',
                    logoAsset: 'assets/branding/bonviveur_logohead.png',
                    url: 'https://www.bonviveur.com/',
                    detail: ext.tr('bonViveurDetail'),
                    contentType: ext.tr('recipesAndArticles'),
                  ),
                  _ProviderCreditTile(
                    name: 'Comedera',
                    logoAsset: 'assets/branding/comedera_logo.png',
                    url: 'https://comedera.com/',
                    detail: ext.tr('comederaDetail'),
                    contentType: ext.tr('recipesAndGuides'),
                  ),
                  _ProviderCreditTile(
                    name: 'En mi cocina',
                    logoAsset: 'assets/branding/en_mi_cocina_logo.png',
                    url: 'https://enmicocina.com/',
                    detail: ext.tr('enMiCocinaDetail'),
                    contentType: ext.tr('recipesAndImages'),
                  ),
                  _ProviderCreditTile(
                    name: 'Cookpad',
                    logoAsset: 'assets/branding/logo_cookpad.png',
                    url: 'https://cookpad.com/',
                    detail: ext.tr('cookpadDetail'),
                    contentType: ext.tr('recipesAndImages'),
                  ),
                  _ProviderCreditTile(
                    name: 'Sabores Dominicanos',
                    logoAsset: 'assets/branding/sabores_dominicanos.png',
                    url: 'https://saboresdominicanos.org/',
                    detail: ext.tr('saboresDomDetail'),
                    contentType: ext.tr('recipesWord'),
                  ),
                  _ProviderCreditTile(
                    name: 'Recetas en Colombia',
                    logoAsset: 'assets/branding/logo-recetas_en_colombia.png',
                    url: 'https://recetas.encolombia.com/',
                    detail: ext.tr('colombiaRecDetail'),
                    contentType: ext.tr('recipesAndImages'),
                  ),
                  _ProviderCreditTile(
                    name: 'Dominican Cooking',
                    logoAsset: 'assets/branding/dominican_cooking.png',
                    url: 'https://www.dominicancooking.com/',
                    detail: ext.tr('domCookingDetail'),
                    contentType: ext.tr('recipesAndImages'),
                  ),
                  ExpansionTile(
                    initiallyExpanded: false,
                    title: Text(ext.tr('viewRecipeSources')),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: SelectableText(
                          dishCatalogCredits.isEmpty
                              ? dishSources
                              : '$dishCatalogCredits\n\n$dishSources',
                        ),
                      ),
                    ],
                  ),
                  _categoryHeader(
                    context,
                    number: 4,
                    title: ext.tr('appliancesCredits'),
                    ownershipLabel: ext.tr('creditExternalBadge'),
                    color: AppTheme.mango,
                  ),
                  _CreditSectionCard(
                    title: ext.tr('appliancesCredits'),
                    logoAsset: 'assets/branding/wikimedia_commons.png',
                    logoLabel: 'Wikimedia Commons',
                    body: ext.tr('appliancesCreditsBody'),
                    linkLabel: 'Wikimedia Commons',
                    onLink: () =>
                        _openExternal(context, 'https://commons.wikimedia.org/'),
                  ),
                  ExpansionTile(
                    initiallyExpanded: false,
                    title: Text(ext.tr('viewAppliancesSources')),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: SelectableText(
                          applianceCredits.isEmpty
                              ? ext.tr('noData')
                              : applianceCredits,
                        ),
                      ),
                    ],
                  ),
                  _categoryHeader(
                    context,
                    number: 5,
                    title: ext.tr('soundCredits'),
                    ownershipLabel: ext.tr('creditExternalBadge'),
                    color: Colors.deepPurple,
                  ),
                  _CreditSectionCard(
                    title: ext.tr('soundCredits'),
                    logoAsset: 'assets/branding/freesound/freesound_logo.png',
                    logoLabel: 'Freesound',
                    body: ext.tr('soundCreditsBody'),
                    linkLabel: 'Freesound',
                    onLink: () =>
                        _openExternal(context, 'https://freesound.org/'),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final sound in const [
                        AlacenaSound.click,
                        AlacenaSound.success,
                        AlacenaSound.error,
                        AlacenaSound.delete,
                        AlacenaSound.notification,
                        AlacenaSound.popup,
                      ])
                        OutlinedButton.icon(
                          onPressed: () => _playSound(ref, sound),
                          icon: const Icon(Icons.play_arrow),
                          label: Text(sound.name),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ExpansionTile(
                    initiallyExpanded: false,
                    title: Text(ext.tr('viewSoundCredits')),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: SelectableText(soundCredits),
                      ),
                    ],
                  ),
                  _categoryHeader(
                    context,
                    number: 6,
                    title: ext.tr('iconographyCredits'),
                    ownershipLabel: ext.tr('creditMixedBadge'),
                    color: AppTheme.avocado,
                  ),
                  _CreditSectionCard(
                    title: ext.tr('iconographyCredits'),
                    logoAsset: 'assets/branding/alacena_icon.png',
                    logoLabel: ext.tr('iconographyWord'),
                    body: ext.tr('iconographyCreditsBody'),
                    linkLabel: null,
                    onLink: null,
                  ),
                  _ProviderCreditTile(
                    name: 'Material Icons / Flutter',
                    logoAsset: 'assets/branding/alacena_icon.png',
                    url: 'https://fonts.google.com/icons',
                    detail: ext.tr('iconographyUsedDetail'),
                  ),
                  _categoryHeader(
                    context,
                    number: 7,
                    title: ext.tr('techCredits'),
                    ownershipLabel: ext.tr('creditExternalBadge'),
                    color: AppTheme.innovatechBlue,
                  ),
                  _CreditSectionCard(
                    title: ext.tr('contentCredits'),
                    logoAsset: 'assets/branding/alacena_logo.png',
                    logoLabel: ext.tr('contentWord'),
                    body:
                        '${ext.tr('techCreditsBody')}\n\n${ext.tr('contentCreditsBody')}',
                    linkLabel: ext.tr('openSourceLicensesBtn'),
                    onLink: () => showLicensePage(
                      context: context,
                      applicationName: 'Alacena',
                      applicationVersion: '1.0.0',
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => showLicensePage(
                      context: context,
                      applicationName: 'Alacena',
                      applicationVersion: '1.0.0',
                    ),
                    icon: const Icon(Icons.article_outlined),
                    label: Text(info[_InfoCopy.viewLicenses.index]),
                  ),
                  const SizedBox(height: 16),
                  const _InnovatechCredit(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CreditsMainCard extends StatelessWidget {
  const _CreditsMainCard({required this.title, required this.subtitle});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(subtitle),
          ],
        ),
      ),
    );
  }
}

class _ProviderCreditTile extends StatelessWidget {
  const _ProviderCreditTile({
    required this.name,
    required this.logoAsset,
    required this.url,
    required this.detail,
    this.contentType,
  });
  final String name;
  final String logoAsset;
  final String url;
  final String detail;
  final String? contentType;
  @override
  Widget build(BuildContext context) {
    final isSvg = logoAsset.toLowerCase().endsWith('.svg');
    Widget logo;
    if (isSvg) {
      logo = const Icon(Icons.image_outlined);
    } else {
      logo = Image.asset(
        logoAsset,
        width: 40,
        height: 40,
        fit: BoxFit.contain,
        errorBuilder: (_, error, stackTrace) =>
            const Icon(Icons.image_outlined),
      );
    }
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(width: 44, height: 44, child: logo),
      ),
      title: Text(name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(detail),
          if (contentType != null)
            Text(
              contentType!,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.open_in_new),
        tooltip: url,
        onPressed: () => _openExternal(context, url),
      ),
      onTap: () => _openExternal(context, url),
    );
  }
}

class UsageGuideScreen extends StatelessWidget {
  const UsageGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final ext = ExtL10n.of(strings.localeName);
    final sections = [
      (
        Icons.home_outlined,
        AppTheme.avocado,
        ext.tr('guideStep1Title'),
        ext.tr('guideStep1Body'),
      ),
      (
        Icons.kitchen_outlined,
        AppTheme.avocado,
        ext.tr('guideStep2Title'),
        ext.tr('guideStep2Body'),
      ),
      (
        Icons.shopping_cart_outlined,
        AppTheme.terracotta,
        ext.tr('guideStep3Title'),
        ext.tr('guideStep3Body'),
      ),
      (
        Icons.playlist_add_check_outlined,
        AppTheme.terracotta,
        ext.tr('guideStep7Title'),
        ext.tr('guideStep7Body'),
      ),
      (
        Icons.search_rounded,
        AppTheme.mango,
        ext.tr('guideStep4Title'),
        ext.tr('guideStep4Body'),
      ),
      (
        Icons.auto_awesome_mosaic_outlined,
        AppTheme.mango,
        ext.tr('guideStep8Title'),
        ext.tr('guideStep8Body'),
      ),
      (
        Icons.blender_outlined,
        AppTheme.innovatechBlue,
        ext.tr('guideStep9Title'),
        ext.tr('guideStep9Body'),
      ),
      (
        Icons.insights_outlined,
        AppTheme.innovatechBlue,
        ext.tr('guideStep10Title'),
        ext.tr('guideStep10Body'),
      ),
      (
        Icons.backup_outlined,
        AppTheme.avocado,
        ext.tr('guideStep5Title'),
        ext.tr('guideStep5Body'),
      ),
      (
        Icons.tune_outlined,
        AppTheme.coffee,
        ext.tr('guideStep6Title'),
        ext.tr('guideStep6Body'),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(strings.usageGuideTitle)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                clipBehavior: Clip.antiAlias,
                margin: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Image.asset(
                      'assets/branding/alacena_banner.png',
                      height: 124,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(
                              'assets/branding/alacena_icon.png',
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              ext.tr('usageGuideIntro'),
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              for (var i = 0; i < sections.length; i++)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  clipBehavior: Clip.antiAlias,
                  child: ExpansionTile(
                    initiallyExpanded: i == 0,
                    leading: CountBadge(
                      count: i + 1,
                      color: sections[i].$2,
                      size: 26,
                    ),
                    title: Row(
                      children: [
                        Icon(sections[i].$1, size: 18, color: sections[i].$2),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            sections[i].$3,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            sections[i].$4,
                            style: const TextStyle(height: 1.45),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              const _InnovatechCredit(),
            ],
          ),
        ),
      ),
    );
  }
}

class OpenSourceLicensesScreen extends StatefulWidget {
  const OpenSourceLicensesScreen({super.key});

  @override
  State<OpenSourceLicensesScreen> createState() =>
      _OpenSourceLicensesScreenState();
}

class _OpenSourceLicensesScreenState extends State<OpenSourceLicensesScreen> {
  final TextEditingController _search = TextEditingController();
  String _query = '';
  String _licenseFilter = 'all';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _licenseGroup(String license) {
    if (license.startsWith('BSD')) return 'BSD';
    if (license == 'MIT') return 'MIT';
    if (license == 'Apache-2.0') return 'Apache-2.0';
    return 'other';
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final ext = ExtL10n.of(strings.localeName);
    final info = _localizedLines(
      strings.infoCopy,
      _InfoCopy.values.length,
      'infoCopy',
    );
    final cleanQuery = normalizePantrySearchText(_query);
    final filtered = kOpenSourceDependencies.where((pkg) {
      if (_licenseFilter != 'all' && _licenseGroup(pkg.license) != _licenseFilter) {
        return false;
      }
      if (cleanQuery.isEmpty) return true;
      final hay = normalizePantrySearchText(
        '${pkg.name} ${pkg.version} ${pkg.license} ${pkg.author} ${pkg.summary}',
      );
      return hay.contains(cleanQuery);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text(info[_InfoCopy.licensesTitle.index])),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppTheme.innovatechDark,
                              AppTheme.innovatechDarkSurface,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppTheme.innovatechCyan.withValues(
                              alpha: 0.35,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.code_rounded,
                                  color: AppTheme.innovatechCyan,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    info[_InfoCopy.licensesTitle.index],
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                ),
                                CountBadge(
                                  count: kOpenSourceDependencies.length,
                                  color: AppTheme.innovatechBlue,
                                  size: 24,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              info[_InfoCopy.licensesDescription.index],
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.82),
                                  ),
                            ),
                            const SizedBox(height: 12),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.innovatechCyan,
                                foregroundColor: Colors.black,
                              ),
                              onPressed: () => showLicensePage(
                                context: context,
                                applicationName: 'Alacena',
                                applicationVersion: '1.0.0',
                              ),
                              icon: const Icon(Icons.description_outlined),
                              label: Text(info[_InfoCopy.showLicenses.index]),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        key: const ValueKey('licenses_search_field'),
                        controller: _search,
                        decoration: InputDecoration(
                          hintText: ext.tr('licensesSearchHint'),
                          prefixIcon: const Icon(Icons.search),
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: strings.clearSearch,
                                  icon: const Icon(Icons.close),
                                  onPressed: () {
                                    _search.clear();
                                    setState(() => _query = '');
                                  },
                                ),
                        ),
                        onChanged: (v) => setState(() => _query = v),
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final entry in [
                              ('all', strings.allFilter),
                              ('MIT', 'MIT'),
                              ('BSD', 'BSD'),
                              ('Apache-2.0', 'Apache 2.0'),
                            ])
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: 8,
                                ),
                                child: ChoiceChip(
                                  label: Text(entry.$2),
                                  selected: _licenseFilter == entry.$1,
                                  onSelected: (_) => setState(
                                    () => _licenseFilter = entry.$1,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (filtered.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text(strings.noResultsLabel)),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  sliver: SliverList.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final pkg = filtered[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      pkg.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.innovatechBlue.withValues(
                                        alpha: 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      pkg.version == 'Flutter SDK'
                                          ? 'Flutter SDK'
                                          : 'v${pkg.version}',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.innovatechBlue,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.avocado.withValues(
                                        alpha: 0.14,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      pkg.license,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.avocado,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (pkg.summary.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  pkg.summary,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      pkg.author,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () => _openExternal(
                                      context,
                                      pkg.repositoryUrl,
                                    ),
                                    icon: const Icon(
                                      Icons.open_in_new,
                                      size: 16,
                                    ),
                                    label: Text(ext.tr('openSourceRepoBtn')),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class AboutAlacenaScreen extends StatefulWidget {
  const AboutAlacenaScreen({super.key});

  @override
  State<AboutAlacenaScreen> createState() => _AboutAlacenaScreenState();
}

class _AboutAlacenaScreenState extends State<AboutAlacenaScreen> {
  late final Future<AppVersionMeta> _versionFuture = AppVersionMeta.load();

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final copy = _localizedLines(
      strings.aboutAlacenaCopy,
      10,
      'aboutAlacenaCopy',
    );
    final info = _localizedLines(
      strings.infoCopy,
      _InfoCopy.values.length,
      'infoCopy',
    );
    Widget sectionCard(int title, int body, IconData icon) => Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: AppTheme.avocado),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    copy[title],
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              copy[body],
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(strings.aboutAlacena)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                clipBehavior: Clip.antiAlias,
                margin: const EdgeInsets.only(bottom: 14),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/branding/alacena_banner.png',
                      width: double.infinity,
                      height: 130,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Image.asset(
                            'assets/branding/alacena_logo.png',
                            width: 76,
                            height: 76,
                            fit: BoxFit.contain,
                            cacheWidth: 228,
                            semanticLabel:
                                info[_InfoCopy.logoSemanticLabel.index],
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  strings.appName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  info[_InfoCopy.version.index],
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              sectionCard(0, 1, Icons.kitchen_outlined),
              sectionCard(2, 3, Icons.lightbulb_outline),
              sectionCard(4, 5, Icons.auto_awesome_outlined),
              sectionCard(6, 7, Icons.shield_outlined),
              sectionCard(8, 9, Icons.info_outline),
              const SizedBox(height: 2),
              FutureBuilder<AppVersionMeta>(
                future: _versionFuture,
                initialData: AppVersionMeta.fallback,
                builder: (context, snapshot) {
                  final meta = snapshot.data ?? AppVersionMeta.fallback;
                  return _VersionMetaCard(meta: meta);
                },
              ),
              const SizedBox(height: 12),
              const _InnovatechCredit(),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

/// Public runtime version metadata read from [PackageInfo] for internal diagnostics.
class AppVersionMeta {
  const AppVersionMeta({
    required this.appName,
    required this.packageName,
    required this.version,
    required this.buildNumber,
  });

  final String appName;
  final String packageName;
  final String version;
  final String buildNumber;

  static const fallback = AppVersionMeta(
    appName: 'Alacena',
    packageName: 'net.innovatech.alacena',
    version: '1.0.0',
    buildNumber: '1',
  );

  static Future<AppVersionMeta> load() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return AppVersionMeta(
        appName: info.appName.trim().isEmpty
            ? fallback.appName
            : info.appName.trim(),
        packageName: info.packageName.trim().isEmpty
            ? fallback.packageName
            : info.packageName.trim(),
        version: info.version.trim().isEmpty
            ? fallback.version
            : info.version.trim(),
        buildNumber: info.buildNumber.trim().isEmpty
            ? fallback.buildNumber
            : info.buildNumber.trim(),
      );
    } catch (_) {
      return fallback;
    }
  }
}

class _VersionMetaCard extends StatelessWidget {
  const _VersionMetaCard({required this.meta});
  final AppVersionMeta meta;

  @override
  Widget build(BuildContext context) {
    final ext = ExtL10n.of(AppLocalizations.of(context)!.localeName);
    final theme = Theme.of(context);
    final items = [
      (
        icon: Icons.apps_rounded,
        label: ext.tr('versionAppLabel'),
        value: meta.appName,
      ),
      (
        icon: Icons.tag_outlined,
        label: ext.tr('versionNumberLabel'),
        value: 'v${meta.version}',
      ),
      (
        icon: Icons.layers_outlined,
        label: ext.tr('versionBuildLabel'),
        value: '#${meta.buildNumber}',
      ),
      (
        icon: Icons.fingerprint_outlined,
        label: ext.tr('versionPackageLabel'),
        value: meta.packageName,
      ),
    ];

    return Card(
      key: const ValueKey('about_version_grid_card'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  size: 20,
                  color: AppTheme.innovatechBlue,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    ext.tr('versionSectionTitle'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.innovatechBlue.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'v${meta.version}+${meta.buildNumber}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppTheme.innovatechBlue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 10.0;
                final columns = constraints.maxWidth >= 320 ? 2 : 1;
                final tileWidth =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final entry in items)
                      Container(
                        width: tileWidth,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant
                                .withValues(alpha: 0.45),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  entry.icon,
                                  size: 16,
                                  color: AppTheme.innovatechBlue,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    entry.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: theme
                                              .colorScheme
                                              .onSurfaceVariant,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              entry.value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class AboutInnovatechScreen extends StatefulWidget {
  const AboutInnovatechScreen({super.key});
  static const _links = [
    'https://innovatech1801.netlify.app/',
    'https://innovatech1801.netlify.app/legal/privacidad',
    'https://innovatech1801.netlify.app/legal/terminos',
    'https://innovatech1801.netlify.app/legal/aviso-legal',
    'https://innovatech1801.netlify.app/business-license/',
  ];

  @override
  State<AboutInnovatechScreen> createState() => _AboutInnovatechScreenState();
}

class _AboutInnovatechScreenState extends State<AboutInnovatechScreen> {
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final ext = ExtL10n.of(strings.localeName);
    final copy = _localizedLines(
      strings.aboutInnovatechCopy,
      12,
      'aboutInnovatechCopy',
    );
    final labels = _localizedLines(
      strings.innovatechLinkLabels,
      _InnovatechLinkLabel.values.length,
      'innovatechLinkLabels',
    );
    Widget sectionCard(int t, int b, IconData icon) => Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: AppTheme.innovatechBlue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    copy[t],
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              copy[b],
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(strings.aboutInnovatech)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.black,
                      AppTheme.innovatechDark,
                      AppTheme.innovatechDarkSurface,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: AppTheme.innovatechCyan.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/branding/innovatech_logo.png',
                      height: 108,
                      fit: BoxFit.contain,
                      semanticLabel: 'Innovatech',
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ext.tr('devIdentityTagline'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppTheme.innovatechCyan.withValues(alpha: 0.92),
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.innovatechCyan,
                        foregroundColor: Colors.black,
                      ),
                      onPressed: () => _openExternal(
                        context,
                        AboutInnovatechScreen._links.first,
                      ),
                      icon: const Icon(Icons.public),
                      label: Text(ext.tr('innovatechOfficialSiteCta')),
                    ),
                  ],
                ),
              ),
              sectionCard(0, 1, Icons.apartment_outlined),
              sectionCard(2, 3, Icons.rocket_launch_outlined),
              sectionCard(4, 5, Icons.design_services_outlined),
              sectionCard(6, 7, Icons.security_outlined),
              sectionCard(8, 9, Icons.support_agent_outlined),
              sectionCard(10, 11, Icons.verified_outlined),
              const SizedBox(height: 4),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (
                      var index = 0;
                      index < AboutInnovatechScreen._links.length;
                      index++
                    ) ...[
                      if (index > 0) const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.open_in_new,
                          color: AppTheme.innovatechBlue,
                        ),
                        title: Text(labels[index]),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _openExternal(
                          context,
                          AboutInnovatechScreen._links[index],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const _InnovatechCredit(),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

enum _FaqTopicFilter { all, alacena, innovatech }

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  _FaqTopicFilter _filter = _FaqTopicFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matches(String question, String answer) {
    final norm = normalizePantrySearchText(_query);
    if (norm.isEmpty) return true;
    return normalizePantrySearchText('$question $answer').contains(norm);
  }

  Widget _buildFaqTile({
    required BuildContext context,
    required int index,
    required String question,
    required String answer,
    required Color accent,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: CircleAvatar(
            radius: 16,
            backgroundColor: accent.withValues(alpha: 0.14),
            foregroundColor: accent,
            child: Icon(icon, size: 17),
          ),
          title: Text(
            question,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(
            '#${index + 1}',
            style: theme.textTheme.labelSmall?.copyWith(color: accent),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                answer,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final ext = ExtL10n.of(strings.localeName);
    final copy = _localizedLines(strings.faqCopy, 10, 'faqCopy');

    final alacenaFaqs = <(String, String)>[
      for (var i = 0; i + 1 < copy.length; i += 2) (copy[i], copy[i + 1]),
    ];
    final innovatechFaqs = <(String, String)>[
      (ext.tr('faqInno1Q'), ext.tr('faqInno1A')),
      (ext.tr('faqInno2Q'), ext.tr('faqInno2A')),
      (ext.tr('faqInno3Q'), ext.tr('faqInno3A')),
      (ext.tr('faqInno4Q'), ext.tr('faqInno4A')),
      (ext.tr('faqInno5Q'), ext.tr('faqInno5A')),
    ];

    final filteredAlacena = _filter == _FaqTopicFilter.innovatech
        ? const <(String, String)>[]
        : alacenaFaqs.where((e) => _matches(e.$1, e.$2)).toList();
    final filteredInnovatech = _filter == _FaqTopicFilter.alacena
        ? const <(String, String)>[]
        : innovatechFaqs.where((e) => _matches(e.$1, e.$2)).toList();

    return Scaffold(
      appBar: AppBar(title: Text(strings.faq)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                key: const ValueKey('faq_search_field'),
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: ext.tr('faqSearchHint'),
                  suffixIcon: _query.trim().isEmpty
                      ? null
                      : IconButton(
                          tooltip: strings.clearSearch,
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close),
                        ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    selected: _filter == _FaqTopicFilter.all,
                    onSelected: (_) =>
                        setState(() => _filter = _FaqTopicFilter.all),
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(ext.tr('faqCategoryAll')),
                        const SizedBox(width: 6),
                        CountBadge(
                          count: alacenaFaqs.length + innovatechFaqs.length,
                        ),
                      ],
                    ),
                  ),
                  ChoiceChip(
                    selected: _filter == _FaqTopicFilter.alacena,
                    onSelected: (_) =>
                        setState(() => _filter = _FaqTopicFilter.alacena),
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(strings.appName),
                        const SizedBox(width: 6),
                        CountBadge(count: alacenaFaqs.length),
                      ],
                    ),
                  ),
                  ChoiceChip(
                    selected: _filter == _FaqTopicFilter.innovatech,
                    onSelected: (_) =>
                        setState(() => _filter = _FaqTopicFilter.innovatech),
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Innovatech'),
                        const SizedBox(width: 6),
                        CountBadge(
                          count: innovatechFaqs.length,
                          color: AppTheme.innovatechBlue,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (filteredAlacena.isEmpty && filteredInnovatech.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 36),
                  child: Column(
                    children: [
                      const Icon(Icons.search_off_rounded, size: 42),
                      const SizedBox(height: 10),
                      Text(
                        strings.noResultsLabel,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _query = '';
                            _filter = _FaqTopicFilter.all;
                          });
                        },
                        icon: const Icon(Icons.refresh),
                        label: Text(strings.clearFilters),
                      ),
                    ],
                  ),
                ),
              if (filteredAlacena.isNotEmpty) ...[
                _SettingsSectionTitle(title: ext.tr('alacenaFaqsTitle')),
                const SizedBox(height: 4),
                for (var i = 0; i < filteredAlacena.length; i++)
                  _buildFaqTile(
                    context: context,
                    index: i,
                    question: filteredAlacena[i].$1,
                    answer: filteredAlacena[i].$2,
                    accent: Theme.of(context).colorScheme.primary,
                    icon: Icons.help_outline,
                  ),
              ],
              if (filteredAlacena.isNotEmpty && filteredInnovatech.isNotEmpty)
                const SizedBox(height: 10),
              if (filteredInnovatech.isNotEmpty) ...[
                _SettingsSectionTitle(title: ext.tr('innovatechFaqsTitle')),
                const SizedBox(height: 4),
                for (var i = 0; i < filteredInnovatech.length; i++)
                  _buildFaqTile(
                    context: context,
                    index: i,
                    question: filteredInnovatech[i].$1,
                    answer: filteredInnovatech[i].$2,
                    accent: AppTheme.innovatechBlue,
                    icon: Icons.hub_outlined,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ContactSupportScreen extends StatelessWidget {
  const ContactSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final ext = ExtL10n.of(strings.localeName);
    return Scaffold(
      appBar: AppBar(title: Text(strings.contactSupportTitle)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.black,
                      AppTheme.innovatechDark,
                      AppTheme.innovatechDarkSurface,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: AppTheme.innovatechCyan.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppTheme.innovatechCyan
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Center(
                            child: InnovatechIcon(size: 26),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ext.tr('needHelp'),
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                ext.tr('contactHeroSubtitle'),
                                style: TextStyle(
                                  color: AppTheme.innovatechCyan.withValues(
                                    alpha: 0.9,
                                  ),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      ext.tr('contactIntro'),
                      style: const TextStyle(
                        color: Colors.white70,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              _ContactTile(
                icon: Icons.email_outlined,
                actionIcon: Icons.send_outlined,
                accent: AppTheme.innovatechBlue,
                title: ext.tr('emailLabel'),
                value: 'innovatech.1801@gmail.com',
                actionLabel: ext.tr('sendEmail'),
                onTap: () =>
                    _openExternal(context, 'mailto:innovatech.1801@gmail.com'),
              ),
              _ContactTile(
                icon: Icons.phone_outlined,
                actionIcon: Icons.call_outlined,
                accent: AppTheme.avocado,
                title: ext.tr('phoneLabel'),
                value: '809-756-0288',
                actionLabel: ext.tr('callAction'),
                onTap: () => _openExternal(context, 'tel:8097560288'),
              ),
              _ContactTile(
                icon: Icons.language_outlined,
                actionIcon: Icons.open_in_new_rounded,
                accent: AppTheme.innovatechCyan,
                title: ext.tr('websiteLabel'),
                value: 'https://innovatech1801.netlify.app/',
                actionLabel: ext.tr('openWebsite'),
                onTap: () => _openExternal(
                  context,
                  'https://innovatech1801.netlify.app/',
                ),
              ),
              const SizedBox(height: 14),
              const _InnovatechCredit(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.icon,
    required this.actionIcon,
    required this.accent,
    required this.title,
    required this.value,
    required this.actionLabel,
    required this.onTap,
  });

  final IconData icon;
  final IconData actionIcon;
  final Color accent;
  final String title;
  final String value;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: accent.withValues(alpha: 0.14),
                foregroundColor: accent,
                child: Icon(icon),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              FilledButton.tonalIcon(
                onPressed: onTap,
                icon: Icon(actionIcon, size: 17),
                label: Text(actionLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LegalScreen extends StatelessWidget {
  const LegalScreen({
    super.key,
    required this.isPrivacy,
    this.owner = 'alacena',
  });
  final bool isPrivacy;
  final String owner;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final ext = ExtL10n.of(strings.localeName);
    final isInnovatech = owner == 'innovatech';
    final title = isPrivacy
        ? (isInnovatech
              ? ext.tr('innovatechPrivacyPolicyTitle')
              : strings.privacy)
        : (isInnovatech ? ext.tr('innovatechTermsTitle') : strings.terms);
    final body = isPrivacy
        ? (isInnovatech ? _innovatechPrivacy(ext) : strings.privacyCopy)
        : (isInnovatech ? _innovatechTerms(ext) : strings.termsCopy);
    final sections = _localizedLines(
      body,
      10,
      isPrivacy ? 'privacyCopy' : 'termsCopy',
    );
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isInnovatech
                      ? AppTheme.innovatechDark
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isInnovatech
                        ? AppTheme.innovatechCyan.withValues(alpha: 0.4)
                        : Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
                child: Row(
                  children: [
                    if (isInnovatech)
                      InnovatechIcon(
                        size: 40,
                        semanticLabel: ext.tr('innovatechIconLabel'),
                      )
                    else
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          'assets/branding/alacena_icon.png',
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                        ),
                      ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: isInnovatech ? Colors.white : null,
                                ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            ext.tr('legalQuickSummary'),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: isInnovatech
                                      ? AppTheme.innovatechCyan
                                      : Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            ext.tr('legalVerifiedOffline'),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: isInnovatech
                                      ? Colors.white.withValues(alpha: 0.78)
                                      : null,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (isInnovatech)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  color: AppTheme.innovatechBlue.withValues(alpha: 0.1),
                  child: ListTile(
                    leading: const Icon(
                      Icons.info_outline,
                      color: AppTheme.innovatechBlue,
                    ),
                    title: Text(
                      ext.tr('innovatechIndependentNote'),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
              for (var i = 0; i + 1 < sections.length; i += 2)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CountBadge(
                              count: (i ~/ 2) + 1,
                              color: isInnovatech
                                  ? AppTheme.innovatechBlue
                                  : (isPrivacy
                                        ? AppTheme.avocado
                                        : AppTheme.terracotta),
                              size: 24,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                sections[i],
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          sections[i + 1],
                          style: const TextStyle(height: 1.48),
                        ),
                      ],
                    ),
                  ),
                ),
              if (isInnovatech) ...[
                const SizedBox(height: 4),
                FilledButton.tonalIcon(
                  onPressed: () => _openExternal(
                    context,
                    isPrivacy
                        ? 'https://innovatech1801.netlify.app/legal/privacidad'
                        : 'https://innovatech1801.netlify.app/legal/terminos',
                  ),
                  icon: const Icon(Icons.open_in_new),
                  label: Text(ext.tr('viewOfficialWebsite')),
                ),
              ],
              const SizedBox(height: 12),
              const _InnovatechCredit(),
            ],
          ),
        ),
      ),
    );
  }

  static String _innovatechTerms(ExtL10n ext) => [
    ext.tr('innoTerm1Title'),
    ext.tr('innoTerm1Body'),
    ext.tr('innoTerm2Title'),
    ext.tr('innoTerm2Body'),
    ext.tr('innoTerm3Title'),
    ext.tr('innoTerm3Body'),
    ext.tr('innoTerm4Title'),
    ext.tr('innoTerm4Body'),
    ext.tr('innoTerm5Title'),
    ext.tr('innoTerm5Body'),
  ].join('\n');

  static String _innovatechPrivacy(ExtL10n ext) => [
    ext.tr('innoPriv1Title'),
    ext.tr('innoPriv1Body'),
    ext.tr('innoPriv2Title'),
    ext.tr('innoPriv2Body'),
    ext.tr('innoPriv3Title'),
    ext.tr('innoPriv3Body'),
    ext.tr('innoPriv4Title'),
    ext.tr('innoPriv4Body'),
    ext.tr('innoPriv5Title'),
    ext.tr('innoPriv5Body'),
  ].join('\n');
}

class _InnovatechCredit extends StatelessWidget {
  const _InnovatechCredit();

  @override
  Widget build(BuildContext context) {
    final ext = ExtL10n.of(AppLocalizations.of(context)!.localeName);
    final text = ext.tr('developedByInnovatech');
    return Semantics(
      label: text,
      child: Center(
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            InnovatechIcon(
              size: 24,
              semanticLabel: ext.tr('innovatechIconLabel'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorMessage extends StatefulWidget {
  const _ErrorMessage({required this.error, this.stackTrace, this.onRetry});

  final Object error;
  final StackTrace? stackTrace;
  final VoidCallback? onRetry;

  @override
  State<_ErrorMessage> createState() => _ErrorMessageState();
}

class _ErrorMessageState extends State<_ErrorMessage> {
  @override
  void initState() {
    super.initState();
    _recordError();
  }

  @override
  void didUpdateWidget(covariant _ErrorMessage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.error, oldWidget.error)) _recordError();
  }

  void _recordError() {
    unawaited(
      LocalErrorLogger.record(
        widget.error,
        widget.stackTrace ?? StackTrace.current,
      ),
    );
  }

  Future<void> _shareDiagnosticLog() async {
    final strings = AppLocalizations.of(context)!;
    try {
      final file = await LocalErrorLogger.latestFile();
      final details =
          'Alacena diagnostic\nTime: ${DateTime.now().toIso8601String()}\nError: ${widget.error}\nStackTrace:\n${widget.stackTrace ?? StackTrace.current}';
      if (file != null) {
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(file.path)],
            subject: strings.shareDiagnosticLog,
            text: details,
          ),
        );
      } else {
        await SharePlus.instance.share(
          ShareParams(subject: strings.shareDiagnosticLog, text: details),
        );
      }
    } catch (error, stackTrace) {
      await LocalErrorLogger.record(error, stackTrace);
      if (!mounted) return;
      AppToast.show(
        context,
        message: strings.loadingFailed('ALA-LOG-001'),
        type: AppToastType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final detail =
        '${widget.error}\n${widget.stackTrace ?? StackTrace.current}';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 40),
              const SizedBox(height: 12),
              Text(
                strings.loadingFailed('ALA-LOAD-001'),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 180),
                child: SingleChildScrollView(
                  child: SelectableText(
                    detail,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _shareDiagnosticLog,
                icon: const Icon(Icons.share_outlined),
                label: Text(strings.shareDiagnosticLog),
              ),
              if (widget.onRetry != null) ...[
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: widget.onRetry,
                  icon: const Icon(Icons.refresh),
                  label: Text(strings.retry),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

enum _BackupCopy {
  restoreDialogTitle,
  restoreDialogBody,
  photosIncluded,
  olderBackupNoPhotos,
  screenTitle,
  intro,
  automaticTitle,
  lastAutomaticTitle,
  errorStatus,
  noAutomaticBackup,
  frequency,
  daily,
  weekly,
  retentionTitle,
  exportButton,
  restoreButton,
  retentionDescription,
  fileTooLarge,
  openPickerFailed,
  readFailed,
  invalidBackup,
  restoreFailed,
  restored,
  createFailed,
  exported,
  scheduleFailed,
  restoreAction,
  shareSubject,
}

enum _SoundCopy { loadFailed, effects, saveFailed, volume }

enum _InfoCopy {
  startupCredit,
  logoSemanticLabel,
  legalHubTitle,
  aiTitle,
  creditsTitle,
  licensesTitle,
  viewLicenses,
  licensesDescription,
  showLicenses,
  version,
  spanishPrevails,
  readFullVersion,
  audioCreditsTitle,
}

enum _InnovatechLinkLabel {
  website,
  privacy,
  terms,
  legalNotice,
  businessLicense,
}

enum _AiDisclosureCopy { localProcessing, development }

List<String> _localizedLines(String value, int expectedCount, String key) {
  final lines = value.split('\n');
  if (lines.length != expectedCount ||
      lines.any((line) => line.trim().isEmpty)) {
    throw StateError(
      'Localization resource "$key" must contain $expectedCount non-empty lines; '
      'found ${lines.length}.',
    );
  }
  return lines;
}

String _replaceLocalizedPlaceholders(
  String template,
  Map<String, String> values,
) {
  var result = template.replaceAll(r'\n', '\n');
  for (final entry in values.entries) {
    result = result.replaceAll('[%${entry.key}%]', entry.value);
  }
  return result;
}

String _categoryLabel(AppLocalizations strings, String category) =>
    switch (category.toLowerCase()) {
      'víveres' || 'viveres' || 'groceries' => strings.categoryGroceries,
      'carnes' || 'meat' => strings.categoryMeat,
      'lácteos' || 'lacteos' || 'dairy' => strings.categoryDairy,
      'granos' || 'grains' => strings.categoryGrains,
      'especias' || 'spices' => strings.categorySpices,
      'condimentos' || 'seasonings' => strings.categoryCondiments,
      'bebidas' || 'beverages' || 'drinks' => strings.categoryBeverages,
      'limpieza' || 'cleaning' => strings.categoryCleaning,
      'otros' || 'other' => strings.categoryOther,
      _ => () {
        final ext = ExtL10n.of(strings.localeName);
        final dishCat = ext.dishCategoryLabel(category);
        if (dishCat != category) return dishCat;
        return ext.foodGroupLabel(category);
      }(),
    };

String _dishMealLabel(AppLocalizations strings, Dish dish) =>
    ExtL10n.of(
      strings.localeName,
    ).dishMealLabel(dish.meal, fallbackCategory: dish.category);

class _PairingRecommendationCard extends StatelessWidget {
  const _PairingRecommendationCard({
    required this.recommendation,
    required this.locale,
    required this.onTap,
  });

  final PairingRecommendation recommendation;
  final String locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final dish = recommendation.dish;
    final description = dish.localizedDescription(locale).trim();
    final totalMinutes =
        (dish.prepMinutes ?? 0) + (dish.cookMinutes ?? 0);
    final categoryLabel = (dish.category ?? '').trim().isNotEmpty
        ? _categoryLabel(strings, dish.category!.trim())
        : _dishMealLabel(strings, dish);
    final metadata = [
      categoryLabel,
      if (totalMinutes > 0) strings.recipeMinutesShort(totalMinutes),
    ].join(' · ');
    final imageSource = resolveDishImageSource(dish);
    final thumb = ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 56,
        height: 56,
        child: _dishImageWidget(dish, height: 56, width: 56),
      ),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (imageSource == null)
                thumb
              else
                Semantics(
                  button: true,
                  label: strings.viewPhoto,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => showZoomableImageViewer(
                      context,
                      source: imageSource,
                      title: dish.localizedName(locale),
                    ),
                    child: thumb,
                  ),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dish.localizedName(locale),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      metadata,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            top: 2,
                            end: 6,
                          ),
                          child: Icon(
                            Icons.auto_awesome_outlined,
                            size: 15,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            _pairingReasonText(strings, recommendation.reason),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Padding(
                padding: EdgeInsets.only(top: 16),
                child: Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _pairingReasonText(AppLocalizations strings, PairingReason reason) =>
    switch (reason) {
      PairingReason.citrusBalancesSavoryAndFried =>
        strings.pairingReasonCitrusSavory,
      PairingReason.citrusEnhancesSeafood => strings.pairingReasonCitrusSeafood,
      PairingReason.warmCoffeeChocolateWithBreakfast =>
        strings.pairingReasonWarmBreakfast,
      PairingReason.warmCoffeeChocolateWithDessert =>
        strings.pairingReasonWarmDessert,
      PairingReason.herbalTeaWithLightOrSoup => strings.pairingReasonHerbalLight,
      PairingReason.creamySmoothieWithSavoryOrBreakfast =>
        strings.pairingReasonSmoothieSavory,
      PairingReason.earthyJuiceWithBalancedMeal =>
        strings.pairingReasonEarthyBalanced,
      PairingReason.festiveDrinkWithDessertOrRoast =>
        strings.pairingReasonFestiveRoast,
      PairingReason.generalRefreshingPairing => strings.pairingReasonGeneral,
    };

Widget _itemImageLeading({
  String? photoPath,
  String? imageAsset,
  required IconData fallbackIcon,
  double size = 48,
}) {
  if (photoPath != null && photoPath.isNotEmpty) {
    final file = File(photoPath);
    if (file.existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(size),
        child: Image.file(
          file,
          width: size,
          height: size,
          fit: BoxFit.cover,
          cacheWidth: (size * 3).round(),
          errorBuilder: (context, error, stack) =>
              CircleAvatar(radius: size / 2, child: Icon(fallbackIcon)),
        ),
      );
    }
  }
  if (imageAsset != null && imageAsset.isNotEmpty) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size),
      child: Image.asset(
        imageAsset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: (size * 3).round(),
        errorBuilder: (context, error, stack) =>
            CircleAvatar(radius: size / 2, child: Icon(fallbackIcon)),
      ),
    );
  }
  return CircleAvatar(radius: size / 2, child: Icon(fallbackIcon));
}

Widget _dishImageWidget(Dish dish, {double height = 150, double? width}) {
  final asset = dish.image;
  final photoPath = dish.photoPath;
  Widget placeholder() => Container(
    height: height,
    width: width,
    color: null,
    child: const Center(child: Icon(Icons.restaurant_menu, size: 56)),
  );
  Widget assetOrPlaceholder() {
    if (asset != null && asset.isNotEmpty) {
      return Image.asset(
        asset,
        height: height,
        width: width,
        fit: BoxFit.cover,
        cacheWidth: 900,
        errorBuilder: (context, error, stack) =>
            SizedBox(height: height, width: width, child: placeholder()),
      );
    }
    return SizedBox(height: height, width: width, child: placeholder());
  }

  if (photoPath != null && photoPath.isNotEmpty) {
    final syncFile = resolveLocalImageFileSync(photoPath);
    if (syncFile != null) {
      return Image.file(
        syncFile,
        height: height,
        width: width,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => assetOrPlaceholder(),
      );
    }
    return FutureBuilder<File?>(
      future: resolveLocalImageFile(photoPath),
      builder: (context, snapshot) {
        final file = snapshot.data;
        if (file != null && file.existsSync()) {
          return Image.file(
            file,
            height: height,
            width: width,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => assetOrPlaceholder(),
          );
        }
        return assetOrPlaceholder();
      },
    );
  }
  return assetOrPlaceholder();
}

Future<String> _savePhoto(String sourcePath) async {
  final directory = await getApplicationDocumentsDirectory();
  final photos = Directory('${directory.path}${Platform.pathSeparator}photos');
  await photos.create(recursive: true);
  final extension = sourcePath.contains('.')
      ? sourcePath.substring(sourcePath.lastIndexOf('.'))
      : '.jpg';
  final destination =
      '${photos.path}${Platform.pathSeparator}${const Uuid().v4()}$extension';
  await File(sourcePath).copy(destination);
  return destination;
}

void _playSound(WidgetRef ref, AlacenaSound sound) {
  ref.read(soundEffectsProvider).play(sound).catchError((
    Object error,
    StackTrace stackTrace,
  ) {
    debugPrint('Could not play $sound: $error\n$stackTrace');
  });
}

Future<void> _openExternal(BuildContext context, String url) async {
  final strings = AppLocalizations.of(context)!;
  final uri = Uri.tryParse(url.trim());
  const allowedSchemes = {'https', 'http', 'mailto', 'tel'};
  if (uri == null || !allowedSchemes.contains(uri.scheme.toLowerCase())) {
    _showActionFeedback(
      context,
      strings.externalLinkFailed(url),
      type: AppToastType.error,
    );
    return;
  }
  try {
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      _showActionFeedback(
        context,
        strings.externalLinkFailed(url),
        type: AppToastType.error,
      );
    }
  } catch (error, stackTrace) {
    await LocalErrorLogger.record(error, stackTrace);
    if (context.mounted) {
      _showActionFeedback(
        context,
        strings.externalLinkFailed(url),
        type: AppToastType.error,
      );
    }
  }
}

enum _MovementsRange { all, week, month }

class PantryMovementsScreen extends ConsumerStatefulWidget {
  const PantryMovementsScreen({super.key});

  @override
  ConsumerState<PantryMovementsScreen> createState() =>
      _PantryMovementsScreenState();
}

class _PantryMovementsScreenState extends ConsumerState<PantryMovementsScreen> {
  _MovementsRange _range = _MovementsRange.all;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final ext = ExtL10n.of(strings.localeName);
    final theme = Theme.of(context);
    final purchases = ref.watch(purchaseHistoryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(ext.tr('movements'))),
      body: purchases.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _ErrorMessage(
          error: error,
          stackTrace: stack,
          onRetry: () => ref.invalidate(purchaseHistoryProvider),
        ),
        data: (entries) {
          if (entries.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.swap_vert_circle_outlined,
                      size: 46,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      ext.tr('noMovementsYet'),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          final sorted = [...entries]
            ..sort((a, b) => b.purchasedAt.compareTo(a.purchasedAt));
          final now = DateTime.now();
          int withinDays(int days) => sorted
              .where(
                (e) => now.difference(e.purchasedAt.toLocal()).inDays < days,
              )
              .length;
          final weekCount = withinDays(7);
          final monthCount = withinDays(30);
          final filtered = switch (_range) {
            _MovementsRange.all => sorted,
            _MovementsRange.week => sorted
                .where(
                  (e) => now.difference(e.purchasedAt.toLocal()).inDays < 7,
                )
                .toList(),
            _MovementsRange.month => sorted
                .where(
                  (e) => now.difference(e.purchasedAt.toLocal()).inDays < 30,
                )
                .toList(),
          };
          final numberFormat = NumberFormat.decimalPattern(strings.localeName);

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: AppTheme.innovatechBlue.withValues(
                              alpha: 0.14,
                            ),
                            foregroundColor: AppTheme.innovatechBlue,
                            child: const Icon(Icons.history_toggle_off_rounded),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ext.tr('movementsSummary', {
                                    'count': numberFormat.format(sorted.length),
                                  }),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  DateFormat.yMMMd(strings.localeName)
                                      .add_jm()
                                      .format(
                                        sorted.first.purchasedAt.toLocal(),
                                      ),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          CountBadge(
                            count: sorted.length,
                            color: AppTheme.innovatechBlue,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        selected: _range == _MovementsRange.all,
                        onSelected: (_) =>
                            setState(() => _range = _MovementsRange.all),
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(ext.tr('movementsFilterAll')),
                            const SizedBox(width: 6),
                            CountBadge(count: sorted.length),
                          ],
                        ),
                      ),
                      ChoiceChip(
                        selected: _range == _MovementsRange.week,
                        onSelected: (_) =>
                            setState(() => _range = _MovementsRange.week),
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(ext.tr('movementsThisWeek')),
                            const SizedBox(width: 6),
                            CountBadge(
                              count: weekCount,
                              color: AppTheme.avocado,
                            ),
                          ],
                        ),
                      ),
                      ChoiceChip(
                        selected: _range == _MovementsRange.month,
                        onSelected: (_) =>
                            setState(() => _range = _MovementsRange.month),
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(ext.tr('movementsThisMonth')),
                            const SizedBox(width: 6),
                            CountBadge(
                              count: monthCount,
                              color: AppTheme.innovatechBlue,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (final e in filtered)
                    Builder(
                      builder: (context) {
                        final date = DateFormat.yMMMd(
                          strings.localeName,
                        ).add_jm().format(e.purchasedAt.toLocal());
                        final accent = e.pantryCreated
                            ? AppTheme.avocado
                            : AppTheme.innovatechBlue;
                        final qtyLabel =
                            '${numberFormat.format(e.quantity)} ${ext.unitLabel(e.unit)}'
                                .trim();
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: accent.withValues(
                                    alpha: 0.14,
                                  ),
                                  foregroundColor: accent,
                                  child: Icon(
                                    e.pantryCreated
                                        ? Icons.add_circle_outline
                                        : Icons.south_west_rounded,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        e.product,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${ext.tr('purchaseEntry')} · $date',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: accent.withValues(
                                                alpha: 0.14,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              e.pantryCreated
                                                  ? ext.tr('movementsNewBatch')
                                                  : ext.tr('movementsRestock'),
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                    color: accent,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ),
                                          if (e.category.trim().isNotEmpty)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: theme
                                                    .colorScheme
                                                    .surfaceContainerHighest,
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                              ),
                                              child: Text(
                                                _categoryLabel(
                                                  strings,
                                                  e.category,
                                                ),
                                                style:
                                                    theme.textTheme.labelSmall,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    qtyLabel,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: accent,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class RecurringPurchasesScreen extends ConsumerWidget {
  const RecurringPurchasesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final ext = ExtL10n.of(strings.localeName);
    final theme = Theme.of(context);
    final history = ref.watch(purchaseHistoryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(ext.tr('recurringPurchases'))),
      body: history.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _ErrorMessage(
          error: error,
          stackTrace: stack,
          onRetry: () => ref.invalidate(purchaseHistoryProvider),
        ),
        data: (entries) {
          final sorted = [...entries]
            ..sort((a, b) => b.purchasedAt.compareTo(a.purchasedAt));
          final counts = <String, int>{};
          final latestByKey = <String, PurchaseHistoryEntry>{};
          for (final e in sorted) {
            final norm = normalizePantrySearchText(e.product);
            final key = norm.isEmpty ? e.product.trim().toLowerCase() : norm;
            if (key.isEmpty) continue;
            counts[key] = (counts[key] ?? 0) + 1;
            latestByKey.putIfAbsent(key, () => e);
          }
          final recurring =
              latestByKey.entries
                  .where((entry) => (counts[entry.key] ?? 0) > 1)
                  .toList()
                ..sort(
                  (a, b) =>
                      (counts[b.key] ?? 0).compareTo(counts[a.key] ?? 0),
                );
          if (recurring.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.repeat_rounded,
                      size: 46,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      ext.tr('noRecurringYet'),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }
          final numberFormat = NumberFormat.decimalPattern(strings.localeName);
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: AppTheme.innovatechBlue.withValues(
                              alpha: 0.14,
                            ),
                            foregroundColor: AppTheme.innovatechBlue,
                            child: const Icon(Icons.repeat_rounded),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ext.tr('recurringTotalProducts', {
                                    'count': recurring.length,
                                  }),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  ext.tr('recurringSubtitle'),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          CountBadge(
                            count: recurring.length,
                            color: AppTheme.innovatechBlue,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final entry in recurring)
                    Builder(
                      builder: (context) {
                        final e = entry.value;
                        final count = counts[entry.key] ?? 0;
                        final lastDate = DateFormat.yMMMd(
                          strings.localeName,
                        ).format(e.purchasedAt.toLocal());
                        final qtyLabel =
                            '${numberFormat.format(e.quantity)} ${ext.unitLabel(e.unit)}'
                                .trim();
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: AppTheme.avocado.withValues(
                                    alpha: 0.14,
                                  ),
                                  foregroundColor: AppTheme.avocado,
                                  child: const Icon(Icons.repeat_rounded),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              e.product,
                                              style: theme.textTheme.titleSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          CountBadge(
                                            count: count,
                                            color: AppTheme.innovatechBlue,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${ext.tr('purchasedTimes', {'count': count})} · ${ext.tr('recurringLastPurchase', {'date': lastDate})}',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppTheme.avocado
                                                  .withValues(alpha: 0.14),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              qtyLabel,
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                    color: AppTheme.avocado,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ),
                                          if (e.category.trim().isNotEmpty)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: theme
                                                    .colorScheme
                                                    .surfaceContainerHighest,
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                              ),
                                              child: Text(
                                                _categoryLabel(
                                                  strings,
                                                  e.category,
                                                ),
                                                style:
                                                    theme.textTheme.labelSmall,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                FilledButton.icon(
                                  onPressed: () async {
                                    await ref
                                        .read(shoppingRepositoryProvider)
                                        .add(
                                          ShoppingItem(
                                            id: 'shop_${DateTime.now().microsecondsSinceEpoch}',
                                            name: e.product,
                                            quantity: e.quantity,
                                            unit: e.unit,
                                            note: e.note,
                                          ),
                                        );
                                    ref.invalidate(shoppingItemsProvider);
                                    if (context.mounted) {
                                      _showActionFeedback(
                                        context,
                                        ext.tr('quickAddedToShoppingToast'),
                                      );
                                    }
                                  },
                                  icon: const Icon(Icons.add_shopping_cart),
                                  label: Text(ext.tr('addShort')),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class PurchaseStatsScreen extends ConsumerWidget {
  const PurchaseStatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final ext = ExtL10n.of(strings.localeName);
    final history = ref.watch(purchaseHistoryProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(ext.tr('purchaseStatistics')),
      ),
      body: history.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _ErrorMessage(
          error: error,
          stackTrace: stack,
          onRetry: () => ref.invalidate(purchaseHistoryProvider),
        ),
        data: (entries) {
          final active = entries.toList();
          final now = DateTime.now();
          final total = active.length;
          final uniqueProducts = active
              .map((e) => e.product.trim().toLowerCase())
              .where((e) => e.isNotEmpty)
              .toSet();
          final unique = uniqueProducts.length;
          int inDays(int days) => active
              .where(
                (e) => now.difference(e.purchasedAt.toLocal()).inDays < days,
              )
              .length;
          final last30 = inDays(30);
          final last15 = inDays(15);
          final last5 = inDays(5);

          final productCounts = <String, int>{};
          final categoryCounts = <String, int>{};
          for (final e in active) {
            final p = e.product.trim();
            if (p.isNotEmpty) productCounts[p] = (productCounts[p] ?? 0) + 1;
            final c = e.category.trim();
            if (c.isNotEmpty) categoryCounts[c] = (categoryCounts[c] ?? 0) + 1;
          }

          ({String label, int count})? topEntry(
            Map<String, int> map, {
            bool isCategory = false,
          }) {
            if (map.isEmpty) return null;
            final top = map.entries.reduce(
              (a, b) => a.value >= b.value ? a : b,
            );
            return (
              label: isCategory ? _categoryLabel(strings, top.key) : top.key,
              count: top.value,
            );
          }

          final topProduct = topEntry(productCounts);
          final topCategory = topEntry(categoryCounts, isCategory: true);
          final avg30 = (last30 / 30).toStringAsFixed(1);

          final sortedProducts = productCounts.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
          final topProductsList = sortedProducts.take(4).toList();
          final sortedCategories = categoryCounts.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
          final topCategoriesList = sortedCategories.take(4).toList();

          void openDetail(_PurchaseStatDetail kind, {int? days}) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    _PurchaseStatDetailScreen(kind: kind, days: days),
              ),
            );
          }

          final maxPeriodBase = last30 > 0 ? last30 : 1;

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppTheme.innovatechDark,
                          AppTheme.innovatechDarkSurface,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppTheme.innovatechCyan.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.insights_rounded,
                              color: AppTheme.innovatechCyan,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                ext.tr('statsHeroTitle'),
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                            ),
                            InnovatechIcon(
                              size: 24,
                              semanticLabel: ext.tr('innovatechIconLabel'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _HeroKpiTile(
                                label: ext.tr('recordedPurchases'),
                                value: '$total',
                                color: AppTheme.innovatechCyan,
                                onTap: () =>
                                    openDetail(_PurchaseStatDetail.total),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _HeroKpiTile(
                                label: ext.tr('uniqueProducts'),
                                value: '$unique',
                                color: AppTheme.mango,
                                onTap: () =>
                                    openDetail(_PurchaseStatDetail.unique),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _HeroKpiTile(
                                label: ext.tr('dailyAverage30'),
                                value: avg30,
                                color: AppTheme.avocado,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (active.isEmpty)
                    Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            Icon(
                              Icons.shopping_bag_outlined,
                              size: 32,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                ext.tr('statsNoDataHint'),
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ext.tr('statsPeriodBreakdown'),
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 12),
                          for (final item in [
                            (5, last5, AppTheme.innovatechCyan),
                            (15, last15, AppTheme.avocado),
                            (30, last30, AppTheme.mango),
                          ])
                            InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () => openDetail(
                                _PurchaseStatDetail.days,
                                days: item.$1,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                  horizontal: 4,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            ext.tr('lastDays', {
                                              'days': item.$1,
                                            }),
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodyMedium,
                                          ),
                                        ),
                                        CountBadge(
                                          count: item.$2,
                                          color: item.$3 == AppTheme.innovatechCyan
                                              ? AppTheme.innovatechBlue
                                              : item.$3,
                                          size: 22,
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.chevron_right,
                                          size: 18,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(999),
                                      child: LinearProgressIndicator(
                                        value: last30 == 0
                                            ? 0
                                            : (item.$2 / maxPeriodBase).clamp(
                                                0.0,
                                                1.0,
                                              ),
                                        minHeight: 8,
                                        color: item.$3 == AppTheme.innovatechCyan
                                            ? AppTheme.innovatechBlue
                                            : item.$3,
                                        backgroundColor: Theme.of(
                                          context,
                                        ).colorScheme.surfaceContainerHighest,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  _StatCard(
                    icon: Icons.star_outline,
                    label: ext.tr('mostPurchasedProduct'),
                    value: topProduct?.label ?? '-',
                    badgeCount: topProduct?.count,
                    onTap: () => openDetail(_PurchaseStatDetail.topProducts),
                  ),
                  _StatCard(
                    icon: Icons.sell_outlined,
                    label: ext.tr('mostFrequentCategory'),
                    value: topCategory?.label ?? '-',
                    badgeCount: topCategory?.count,
                    onTap: () => openDetail(_PurchaseStatDetail.topCategories),
                  ),
                  if (topProductsList.isNotEmpty)
                    Card(
                      margin: const EdgeInsets.only(top: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ext.tr('mostPurchasedProducts'),
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 10),
                            for (final entry in topProductsList) ...[
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      entry.key,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  CountBadge(
                                    count: entry.value,
                                    color: AppTheme.avocado,
                                    size: 20,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: total == 0
                                      ? 0
                                      : (entry.value /
                                              topProductsList.first.value)
                                          .clamp(0.0, 1.0),
                                  minHeight: 6,
                                  color: AppTheme.avocado,
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.surfaceContainerHighest,
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                          ],
                        ),
                      ),
                    ),
                  if (topCategoriesList.isNotEmpty)
                    Card(
                      margin: const EdgeInsets.only(top: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ext.tr('mostFrequentCategories'),
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 10),
                            for (final entry in topCategoriesList) ...[
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _categoryLabel(strings, entry.key),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  CountBadge(
                                    count: entry.value,
                                    color: AppTheme.terracotta,
                                    size: 20,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: total == 0
                                      ? 0
                                      : (entry.value /
                                              topCategoriesList.first.value)
                                          .clamp(0.0, 1.0),
                                  minHeight: 6,
                                  color: AppTheme.terracotta,
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.surfaceContainerHighest,
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

enum _PurchaseStatDetail { total, unique, days, topProducts, topCategories }

class _PurchaseStatDetailScreen extends ConsumerWidget {
  const _PurchaseStatDetailScreen({required this.kind, this.days});
  final _PurchaseStatDetail kind;
  final int? days;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final ext = ExtL10n.of(strings.localeName);
    final history = ref.watch(purchaseHistoryProvider);
    final title = switch (kind) {
      _PurchaseStatDetail.total => ext.tr('recordedPurchases'),
      _PurchaseStatDetail.unique => ext.tr('uniqueProducts'),
      _PurchaseStatDetail.days => ext.tr('lastDays', {'days': days ?? 30}),
      _PurchaseStatDetail.topProducts => ext.tr('mostPurchasedProducts'),
      _PurchaseStatDetail.topCategories => ext.tr('mostFrequentCategories'),
    };
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: history.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _ErrorMessage(
          error: error,
          stackTrace: stack,
          onRetry: () => ref.invalidate(purchaseHistoryProvider),
        ),
        data: (entries) {
          final now = DateTime.now();
          final active = entries.toList();
          List<Widget> children;
          switch (kind) {
            case _PurchaseStatDetail.total:
              children = _purchaseList(context, strings, active);
              break;
            case _PurchaseStatDetail.unique:
              final byProduct = <String, List<PurchaseHistoryEntry>>{};
              for (final e in active) {
                final key = e.product.trim().isEmpty
                    ? e.product
                    : e.product.trim();
                byProduct.putIfAbsent(key, () => []).add(e);
              }
              final items = byProduct.entries.toList()
                ..sort((a, b) => b.value.length.compareTo(a.value.length));
              children = [
                _DetailSummary(
                  label: ext.tr('totalUniqueProducts'),
                  value: '${items.length}',
                ),
                ...items.map(
                  (e) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.inventory_2_outlined),
                      title: Text(e.key),
                      subtitle: Text(
                        ext.tr('purchasesCountLabel', {'count': e.value.length}),
                      ),
                      trailing: Text(
                        DateFormat.yMd(
                          strings.localeName,
                        ).format(e.value.first.purchasedAt.toLocal()),
                      ),
                    ),
                  ),
                ),
              ];
              break;
            case _PurchaseStatDetail.days:
              final d = days ?? 30;
              final filtered = active
                  .where(
                    (e) => now.difference(e.purchasedAt.toLocal()).inDays < d,
                  )
                  .toList();
              children = [
                _DetailSummary(
                  label: ext.tr('purchasesInPeriod'),
                  value: '${filtered.length}',
                ),
                _DetailSummary(
                  label: ext.tr('uniqueProducts'),
                  value:
                      '${filtered.map((e) => e.product.trim().toLowerCase()).toSet().length}',
                ),
                ..._purchaseList(context, strings, filtered),
              ];
              break;
            case _PurchaseStatDetail.topProducts:
              final counts = <String, int>{};
              for (final e in active) {
                final k = e.product.trim();
                if (k.isNotEmpty) counts[k] = (counts[k] ?? 0) + 1;
              }
              final items = counts.entries.toList()
                ..sort((a, b) => b.value.compareTo(a.value));
              children = items.isEmpty
                  ? [
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(strings.purchaseHistoryEmpty),
                        ),
                      ),
                    ]
                  : items
                        .map(
                          (e) => Card(
                            child: ListTile(
                              leading: const Icon(Icons.star_outline),
                              title: Text(e.key),
                              trailing: Text('${e.value}'),
                            ),
                          ),
                        )
                        .toList();
              break;
            case _PurchaseStatDetail.topCategories:
              final counts = <String, int>{};
              for (final e in active) {
                final k = e.category.trim();
                if (k.isNotEmpty) counts[k] = (counts[k] ?? 0) + 1;
              }
              final items = counts.entries.toList()
                ..sort((a, b) => b.value.compareTo(a.value));
              children = items.isEmpty
                  ? [
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(strings.purchaseHistoryEmpty),
                        ),
                      ),
                    ]
                  : items
                        .map(
                          (e) => Card(
                            child: ListTile(
                              leading: const Icon(Icons.sell_outlined),
                              title: Text(_categoryLabel(strings, e.key)),
                              trailing: Text('${e.value}'),
                            ),
                          ),
                        )
                        .toList();
              break;
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: children,
          );
        },
      ),
    );
  }

  List<Widget> _purchaseList(
    BuildContext context,
    AppLocalizations strings,
    List<PurchaseHistoryEntry> entries,
  ) {
    if (entries.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.all(24),
          child: Center(child: Text(strings.purchaseHistoryEmpty)),
        ),
      ];
    }
    final ext = ExtL10n.of(strings.localeName);
    return entries
        .map(
          (entry) => Card(
            child: ListTile(
              title: Text(entry.product),
              subtitle: Text(
                '${NumberFormat.decimalPattern(strings.localeName).format(entry.quantity)} ${ext.unitLabel(entry.unit)}'
                ' · ${DateFormat.yMd(strings.localeName).add_jm().format(entry.purchasedAt.toLocal())}',
              ),
            ),
          ),
        )
        .toList();
  }
}

class _DetailSummary extends StatelessWidget {
  const _DetailSummary({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      title: Text(label),
      trailing: Text(
        value,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
      ),
    ),
  );
}

class _HeroKpiTile extends StatelessWidget {
  const _HeroKpiTile({
    required this.label,
    required this.value,
    required this.color,
    this.onTap,
  });

  final String label;
  final String value;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.07),
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    this.badgeCount,
    this.onTap,
  });
  final IconData icon;
  final String label;
  final String value;
  final int? badgeCount;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: badgeCount != null
          ? Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            )
          : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badgeCount != null)
            CountBadge(
              count: badgeCount!,
              color: Theme.of(context).colorScheme.primary,
              size: 24,
            )
          else
            Text(value, style: Theme.of(context).textTheme.titleLarge),
          if (onTap != null) ...[
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right),
          ],
        ],
      ),
      onTap: onTap,
    ),
  );
}

class _CreditSectionCard extends StatelessWidget {
  const _CreditSectionCard({
    required this.title,
    required this.logoAsset,
    required this.logoLabel,
    required this.body,
    this.linkLabel,
    this.onLink,
  });
  final String title;
  final String logoAsset;
  final String logoLabel;
  final String body;
  final String? linkLabel;
  final VoidCallback? onLink;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Semantics(
                label: logoLabel,
                child: Image.asset(
                  logoAsset,
                  width: 180,
                  height: 72,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(body),
            if (linkLabel != null && onLink != null) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: onLink,
                icon: const Icon(Icons.open_in_new),
                label: Text(linkLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
