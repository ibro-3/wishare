import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/models/pair_request.dart';
import 'core/platform/haptics.dart';
import 'core/platform/notifications.dart';
import 'l10n/app_localizations.dart';
import 'core/models/settings.dart';
import 'core/models/transfer.dart';
import 'core/network/protocol.dart';
import 'core/state/providers.dart';
import 'core/state/update_provider.dart';
import 'core/theme/wishare_motion.dart';
import 'core/theme/wishare_shape.dart';
import 'core/theme/wishare_theme.dart';
import 'core/theme/wishare_type.dart';
import 'features/devices/pairing_screen.dart';
import 'features/devices/scan_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/transfer/receive_screen.dart';
import 'features/transfer/send_screen.dart';
import 'features/transfer/transfers_screen.dart'
    show HistoryScreen, TransferDetailScreen;
import 'shared/l10n.dart';
import 'shared/widgets/error_screen.dart';
import 'shared/widgets/open_transfer_actions.dart';
import 'shared/widgets/spring_reveal.dart';

final appRouter = GoRouter(
  initialLocation: '/send',
  errorBuilder: (context, state) => ErrorScreen(error: state.error),
  routes: [
    StatefulShellRoute.indexedStack(
      // StatefulShellRoute keeps a separate stack per destination, so pushing
      // a detail page (or Settings) from one tab does not disturb the others.
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              name: 'send',
              path: '/send',
              pageBuilder: (context, state) => _topLevelPage(
                context,
                SendScreen(peerId: state.uri.queryParameters['peerId']),
                state,
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              name: 'receive',
              path: '/receive',
              pageBuilder: (context, state) =>
                  _topLevelPage(context, const ReceiveScreen(), state),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              name: 'history',
              path: '/history',
              pageBuilder: (context, state) =>
                  _topLevelPage(context, const HistoryScreen(), state),
              routes: [
                GoRoute(
                  name: 'transferDetail',
                  path: ':id',
                  pageBuilder: (context, state) => _subPage(
                    TransferDetailScreen(id: state.pathParameters['id'] ?? ''),
                    state,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    // Sub-flows are pushed above the shell so system/AppBar back returns to
    // whichever top-level destination the user came from.
    GoRoute(
      name: 'settings',
      path: '/settings',
      pageBuilder: (context, state) => _subPage(const SettingsScreen(), state),
    ),
    GoRoute(
      name: 'pair',
      path: '/pair',
      pageBuilder: (context, state) => _subPage(const PairingScreen(), state),
    ),
    GoRoute(
      name: 'scan',
      path: '/scan',
      pageBuilder: (context, state) => _subPage(
        ScanScreen(
          host: state.uri.queryParameters['host'],
          port: state.uri.queryParameters['port'],
          name: state.uri.queryParameters['name'],
          pin: state.uri.queryParameters['pin'],
          fingerprint: state.uri.queryParameters['fp'],
          manual: state.uri.queryParameters['manual'] == '1',
        ),
        state,
      ),
    ),
    GoRoute(
      name: 'error',
      path: '/error',
      builder: (context, state) => const ErrorScreen(),
    ),
  ],
);

/// Top-level destinations use the M3 "top level" quick fade with published
/// legacy easing/duration tokens (transitions still use that system).
CustomTransitionPage<void> _topLevelPage(
  BuildContext context,
  Widget child,
  GoRouterState state,
) {
  final reduceMotion = context.wiReduceMotion;
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: reduceMotion
        ? WiTransition.reducedDuration
        : WiTransition.enterDuration,
    reverseTransitionDuration: reduceMotion
        ? WiTransition.reducedDuration
        : WiTransition.exitDuration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (context.wiReduceMotion) {
        return FadeTransition(opacity: animation, child: child);
      }
      return WiTopLevelFade(animation: animation, child: child);
    },
  );
}

/// Pushed sub-flows use the platform's forward/backward default page route,
/// which reads [ThemeData.pageTransitionsTheme] from the app theme.
Page<void> _subPage(Widget child, GoRouterState state) =>
    MaterialPage<void>(key: state.pageKey, child: child);

class WishareApp extends ConsumerWidget {
  const WishareApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Single startup trigger for the passive update check. It is lazy and
    // gated on the Settings toggle inside the provider.
    ref.watch(startupUpdateCheckProvider);
    final settings =
        ref.watch(settingsProvider).value ?? AppSettings.initial('');
    final locale = settings.locale == null
        ? null
        : localeFromCode(settings.locale!);
    setAppLocale(locale);
    WiHaptics.configure(settings.hapticsEnabled);
    // Android notification actions run outside the widget tree; route them
    // through Riverpod so Accept/Decline behave exactly like the in-app ones.
    Notifications.onOfferAction = (transferId, action) async {
      if (action == Notifications.acceptAction) {
        final current = ref.read(settingsProvider).value;
        await ref
            .read(networkProvider.notifier)
            .acceptTransfer(transferId, current?.downloadDirectory ?? '');
      } else if (action == Notifications.declineAction) {
        await ref.read(networkProvider.notifier).declineTransfer(transferId);
      }
    };
    // Read the platform setting from the view: MaterialApp inserts MediaQuery
    // below itself, so maybeDisableAnimationsOf(context) is always null here.
    final reduceMotion = MediaQueryData.fromView(View.of(context))
        .disableAnimations;

    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        ColorScheme light = WishareTheme.baseline(Brightness.light);
        ColorScheme dark = WishareTheme.baseline(Brightness.dark);
        if (settings.dynamicColor) {
          light = lightDynamic ?? light;
          dark = darkDynamic ?? dark;
        }
        return MaterialApp.router(
          title: l10nForLocale(locale ?? Localizations.maybeLocaleOf(context))
              .appTitle,
          debugShowCheckedModeBanner: false,
          routerConfig: appRouter,
          locale: locale,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          theme: WishareTheme.build(
            light,
            contrast: settings.contrast,
            reduceMotion: reduceMotion,
          ),
          darkTheme: WishareTheme.build(
            dark,
            contrast: settings.contrast,
            reduceMotion: reduceMotion,
          ),
          themeMode: settings.themeMode,
        );
      },
    );
  }
}

class AppShell extends ConsumerStatefulWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  bool _celebratedFirstCompletion = false;
  bool _pairDialogOpen = false;
  final GlobalKey _pairFabKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // A request can arrive before the shell mounts (e.g. resuming from the
    // background); ref.listen only reports later changes.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _maybeShowPairRequest();
    });
  }

  int get _index => widget.navigationShell.currentIndex;

  String get _title => switch (_index) {
    0 => context.l10n.navSend,
    1 => context.l10n.navReceive,
    _ => context.l10n.navHistory,
  };

  @override
  Widget build(BuildContext context) {
    ref.listen(pairRequestsProvider, (_, _) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _maybeShowPairRequest();
      });
    });
    ref.listen(transfersProvider, (previous, next) {
      final transfers = next.value ?? const <Transfer>[];
      final previousById = {
        for (final transfer in previous?.value ?? const <Transfer>[])
          transfer.id: transfer.status,
      };
      for (final transfer in transfers) {
        // Hero moment: only the first finished transfer is celebrated.
        if (transfer.status == TransferStatus.completed &&
            !_celebratedFirstCompletion &&
            previousById[transfer.id] != TransferStatus.completed) {
          _celebratedFirstCompletion = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _showCompletion(transfer);
          });
        }
      }
    });

    final pendingCount =
        (ref.watch(transfersProvider).value ?? const <Transfer>[])
            .where((transfer) => transfer.status == TransferStatus.offered)
            .length;
    // From M3: a small badge marks an unread notification on a destination.
    // Here it signals a newer release without interrupting the user at startup.
    final updateAvailable = ref.watch(updateProvider).value?.showBadge ?? false;

    // From M3: navigation belongs at the bottom on compact widths and moves
    // to a rail at 600dp and up (the compact/medium breakpoint). LayoutBuilder
    // reads the parent's allocated width, so the choice also follows window
    // resizing and embedded layouts rather than the physical device. The
    // destination roles stay the same across breakpoints.
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 600;
        final shell = Scaffold(
          appBar: AppBar(
            // M3 app bars carry up to two trailing icon buttons; the primary
            // pairing action lives in the extended FAB instead of the bar.
            title: Text(_title, style: Theme.of(context).textTheme.titleLarge),
            actions: [
              // From M3: up to two trailing icon buttons. The second is a
              // shortcut to this device's identity in Settings.
              IconButton(
                tooltip: updateAvailable
                    ? context.l10n.settingsUpdateTooltip
                    : context.l10n.settingsTooltip,
                icon: Badge(
                  isLabelVisible: updateAvailable,
                  child: const Icon(Icons.settings_outlined),
                ),
                onPressed: () => context.pushNamed('settings'),
              ),
            ],
          ),
          bottomNavigationBar: wide ? null : _navigationBar(pendingCount),
          body: Row(
            children: [
              if (wide)
                _navigationRail(
                  pendingCount,
                  extended: constraints.maxWidth >= 840,
                ),
              Expanded(child: SafeArea(child: widget.navigationShell)),
            ],
          ),
          // From M3: use an extended FAB when the icon alone is ambiguous. The
          // label makes pairing discoverable; title medium is the small
          // extended FAB's type style. Anchored bottom-trailing, mirrored in RTL.
          floatingActionButton: FloatingActionButton.extended(
            key: _pairFabKey,
            heroTag: 'wishare-pair-fab',
            onPressed: _openPairMenu,
            icon: const Icon(Icons.qr_code_scanner),
            label: Text(context.l10n.pair),
            // From M3: the extended FAB label is emphasized. The theme already
            // provides the emphasized small-extended-FAB style; don't replace
            // it with the baseline scale.
            extendedTextStyle: context.emphasizedText.titleMedium,
          ),
        );

        return CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.keyN, control: true): () =>
                context.goNamed('send'),
            const SingleActivator(LogicalKeyboardKey.keyN, meta: true): () =>
                context.goNamed('send'),
            const SingleActivator(
              LogicalKeyboardKey.digit1,
              control: true,
            ): () =>
                context.goNamed('send'),
            const SingleActivator(
              LogicalKeyboardKey.digit2,
              control: true,
            ): () =>
                context.goNamed('receive'),
            const SingleActivator(
              LogicalKeyboardKey.digit3,
              control: true,
            ): () =>
                context.goNamed('history'),
            const SingleActivator(
              LogicalKeyboardKey.digit4,
              control: true,
            ): () =>
                context.pushNamed('settings'),
            const SingleActivator(
              LogicalKeyboardKey.comma,
              control: true,
            ): () =>
                context.pushNamed('settings'),
            const SingleActivator(LogicalKeyboardKey.keyP, control: true): () =>
                context.pushNamed('pair'),
            const SingleActivator(LogicalKeyboardKey.keyP, meta: true): () =>
                context.pushNamed('pair'),
          },
          child: shell,
        );
      },
    );
  }

  /// Expressive FAB menu: one primary action becomes three discoverable ones
  /// without adding a third hero moment. From M3: the menu uses the container
  /// colour roles and a shaped surface; my design decision is the anchored
  /// placement above the FAB and the 48dp row height.
  Future<void> _openPairMenu() async {
    final box = _pairFabKey.currentContext?.findRenderObject() as RenderBox?;
    final origin = box?.localToGlobal(Offset.zero) ?? Offset.zero;
    final screen = MediaQuery.sizeOf(context);
    const rowHeight = 48.0;
    final top = (origin.dy - rowHeight * 3 - 8).clamp(0.0, screen.height);

    final choice = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(origin.dx, top, 0, 0),
      color: Theme.of(context).colorScheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(WiRadius.largeIncreased),
      ),
      items: [
        PopupMenuItem(
          value: 'scan',
          child: Row(
            children: [
              const Icon(Icons.qr_code_scanner),
              const SizedBox(width: 12),
              Expanded(child: Text(context.l10n.scanCodeTooltip)),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'show',
          child: Row(
            children: [
              const Icon(Icons.qr_code_outlined),
              const SizedBox(width: 12),
              Expanded(child: Text(context.l10n.showMyCode)),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'manual',
          child: Row(
            children: [
              const Icon(Icons.keyboard_outlined),
              const SizedBox(width: 12),
              Expanded(child: Text(context.l10n.enterDetailsManually)),
            ],
          ),
        ),
      ],
    );
    if (!mounted || choice == null) return;
    WiHaptics.selection();
    switch (choice) {
      case 'scan':
        context.pushNamed('scan');
      case 'show':
        context.pushNamed('pair');
      case 'manual':
        context.pushNamed('scan', queryParameters: {'manual': '1'});
    }
  }

  Widget _receiveIcon(bool selected, int pendingCount) => Badge(
    isLabelVisible: pendingCount > 0,
    label: Text(pendingCount > 9 ? '9+' : '$pendingCount'),
    child: Icon(selected ? Icons.inbox : Icons.inbox_outlined),
  );

  void _selectDestination(int index) {
    WiHaptics.selection();
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  Widget _navigationBar(int pendingCount) => NavigationBar(
    selectedIndex: _index,
    onDestinationSelected: _selectDestination,
    destinations: [
      NavigationDestination(
        icon: const Icon(Icons.send_outlined),
        selectedIcon: const Icon(Icons.send),
        label: context.l10n.navSend,
      ),
      NavigationDestination(
        icon: _receiveIcon(false, pendingCount),
        selectedIcon: _receiveIcon(true, pendingCount),
        label: context.l10n.navReceive,
      ),
      NavigationDestination(
        icon: const Icon(Icons.history_outlined),
        selectedIcon: const Icon(Icons.history),
        label: context.l10n.navHistory,
      ),
    ],
  );

  Widget _navigationRail(
    int pendingCount, {
    required bool extended,
  }) => NavigationRail(
    // From M3: an icon-only rail on compact/medium widths becomes a labelled
    // rail once the window has room, so destinations stay recognizable.
    extended: extended,
    selectedIndex: _index,
    onDestinationSelected: _selectDestination,
    destinations: [
      NavigationRailDestination(
        icon: const Icon(Icons.send_outlined),
        selectedIcon: const Icon(Icons.send),
        label: Text(context.l10n.navSend),
      ),
      NavigationRailDestination(
        icon: _receiveIcon(false, pendingCount),
        selectedIcon: _receiveIcon(true, pendingCount),
        label: Text(context.l10n.navReceive),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.history_outlined),
        selectedIcon: const Icon(Icons.history),
        label: Text(context.l10n.navHistory),
      ),
    ],
  );

  /// Show one pairing prompt at a time, then move to the next queued request.
  void _maybeShowPairRequest() {
    if (_pairDialogOpen || !mounted) return;
    final requests =
        ref.read(pairRequestsProvider).value ?? const <PairRequest>[];
    if (requests.isEmpty) return;
    _pairDialogOpen = true;
    _showPairRequest(requests.first).whenComplete(() {
      _pairDialogOpen = false;
      if (mounted) _maybeShowPairRequest();
    });
  }

  Future<void> _showPairRequest(PairRequest request) async {
    final approved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        final dialogText = Theme.of(dialogContext).textTheme;
        return AlertDialog(
          // No spring reveal: this is a decision prompt, not a hero moment.
          icon: CircleAvatar(
            radius: 28,
            backgroundColor: scheme.primaryContainer,
            child: Icon(Icons.link, size: 32, color: scheme.onPrimaryContainer),
          ),
          title: Text(dialogContext.l10n.pairRequestTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dialogContext.l10n.pairRequestMessage(request.name),
                style: dialogText.bodyMedium,
              ),
              const SizedBox(height: 12),
              Text(
                dialogContext.l10n.certificateFingerprintShort(
                  abbreviateFingerprint(request.fingerprint, edge: 16),
                ),
                style: dialogText.bodySmall,
              ),
              const SizedBox(height: 8),
              if (!request.fingerprintVerified) ...[
                Text(
                  dialogContext.l10n.pairRequestUnverified,
                  style: dialogText.bodySmall?.copyWith(color: scheme.error),
                ),
                const SizedBox(height: 8),
              ],
              Text(
                dialogContext.l10n.pairRequestInstruction,
                style: dialogText.bodySmall,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(dialogContext.l10n.decline),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                textStyle: dialogContext.emphasizedText.labelLarge,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(dialogContext.l10n.approve),
            ),
          ],
        );
      },
    );
    if (approved == true) {
      WiHaptics.confirm();
      await ref.read(networkProvider.notifier).approvePairRequest(request.id);
    } else {
      WiHaptics.warning();
      await ref.read(networkProvider.notifier).declinePairRequest(request.id);
    }
    if (mounted) {
      ref.read(pairRequestsProvider.notifier).remove(request.id);
    }
  }

  void _showCompletion(Transfer transfer) {
    WiHaptics.success();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: WiSpringReveal(
          enabled:
              !(Theme.of(dialogContext)
                      .extension<WiMotionExtension>()
                      ?.reduceMotion ??
                  false),
          spatial: WiSpring.fastSpatial,
          effects: WiSpring.fastEffects,
          child: CircleAvatar(
            radius: 28,
            backgroundColor: Theme.of(dialogContext)
                .colorScheme
                .primaryContainer,
            child: Icon(
              Icons.check,
              size: 32,
              color: Theme.of(dialogContext).colorScheme.onPrimaryContainer,
            ),
          ),
        ),
        title: Text(dialogContext.l10n.transferCompleteTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dialogContext.l10n.transferCompleteMessage(
                transfer.files.length,
                transfer.peerName,
              ),
            ),
            if (transfer.saveDirectory != null) ...[
              const SizedBox(height: 16),
              OpenTransferActions(transfer: transfer),
            ],
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(dialogContext.l10n.done),
          ),
        ],
      ),
    );
  }
}
