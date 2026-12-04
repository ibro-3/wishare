import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/models/settings.dart';
import '../../core/network/protocol.dart';
import '../../core/platform/android_downloads.dart';
import '../../core/state/providers.dart';
import '../../core/state/update_provider.dart';
import '../../core/theme/wishare_shape.dart';
import '../../core/theme/wishare_theme.dart';
import '../../core/theme/wishare_type.dart';
import '../../core/update/update_channel.dart';
import '../../core/update/update_service.dart';
import '../../core/version.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/content_width.dart';
import '../../shared/widgets/loading_indicator.dart';

/// Hosted privacy policy; mirrors `PRIVACY.md` in the repository root.
abstract final class PrivacyPolicy {
  static const String url = 'https://wishare.app/privacy';
}

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  String _query = '';

  // Section navigation: the rail, the search filter and deep links all use
  // one ordered list so they cannot drift apart. Keys are rebuilt only when
  // the locale changes, so scroll offsets and identities survive ordinary
  // rebuilds (e.g. toggling a setting).
  String? _sectionsLocaleKey;
  List<String>? _sectionTitles;
  List<GlobalKey>? _sectionKeys;
  List<List<String>>? _sectionKeywords;
  int _selectedSection = 0;
  int? _programmaticSection;
  String? _handledSection;

  static const _sectionIcons = <IconData>[
    Icons.badge_outlined,
    Icons.system_update_outlined,
    Icons.palette_outlined,
    Icons.share_outlined,
    Icons.security_outlined,
    Icons.keyboard_outlined,
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_syncRailSelection);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_syncRailSelection);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Localized keywords arrive as a comma-separated ARB string so each locale
  /// can search with its own words (e.g. "tema" or "المظهر" for Appearance).
  List<String> _keywords(String csv) => csv
      .split(',')
      .map((word) => word.trim().toLowerCase())
      .where((word) => word.isNotEmpty)
      .toList();

  void _ensureSections(BuildContext context) {
    final localeKey = Localizations.maybeLocaleOf(context)?.toString();
    if (_sectionTitles != null && _sectionsLocaleKey == localeKey) return;
    _sectionsLocaleKey = localeKey;
    final l10n = context.l10n;
    _sectionTitles = [
      l10n.sectionThisDevice,
      l10n.sectionUpdates,
      l10n.sectionAppearance,
      l10n.sectionSharing,
      l10n.sectionConnectionHelp,
      l10n.sectionKeyboardShortcuts,
    ];
    _sectionKeys = List.generate(_sectionTitles!.length, (_) => GlobalKey());
    _sectionKeywords = [
      _keywords(l10n.searchKeywordsThisDevice),
      _keywords(l10n.searchKeywordsUpdates),
      _keywords(l10n.searchKeywordsAppearance),
      _keywords(l10n.searchKeywordsSharing),
      _keywords(l10n.searchKeywordsConnectionHelp),
      _keywords(l10n.searchKeywordsKeyboardShortcuts),
    ];
  }

  int? _sectionIndexByCode(String code) => switch (code) {
    'device' || 'thisDevice' => 0,
    'updates' => 1,
    'appearance' => 2,
    'sharing' => 3,
    'connection' || 'connectionHelp' => 4,
    'shortcuts' || 'keyboardShortcuts' => 5,
    _ => null,
  };

  void _scrollToSection(int index, {bool animated = true}) {
    _ensureSections(context);
    final sectionContext = _sectionKeys![index].currentContext;
    if (sectionContext == null) return;
    setState(() => _selectedSection = index);
    // jumpTo fires the scroll listener before the viewport relayouts, so its
    // stale positions would immediately overwrite this selection. Ignore one
    // frame of scroll notifications after a programmatic jump.
    _programmaticSection = index;
    Scrollable.ensureVisible(
      sectionContext,
      duration: animated && !context.wiReduceMotion
          ? const Duration(milliseconds: 300)
          : Duration.zero,
      curve: Curves.easeInOut,
      alignment: 0,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _programmaticSection = null;
    });
  }

  /// Keeps the rail selection in sync with manual scrolling.
  void _syncRailSelection() {
    if (!mounted || _sectionKeys == null || _programmaticSection != null) {
      return;
    }
    var best = 0;
    for (var i = 0; i < _sectionKeys!.length; i++) {
      final box =
          _sectionKeys![i].currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.attached) continue;
      if (box.localToGlobal(Offset.zero).dy <= 140) best = i;
    }
    if (best != _selectedSection) setState(() => _selectedSection = best);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider).value;
    final identityAsync = ref.watch(identityProvider);
    final updateState = ref.watch(updateProvider).value ?? const UpdateState();
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    if (settings == null) {
      // Keep the app bar (and its back button) while settings load.
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.settingsTitle)),
        body: const Center(child: WiLoadingIndicator()),
      );
    }

    _ensureSections(context);
    // Deep links such as /settings?section=device scroll straight to a
    // section. Checked on each build so a new link opened while Settings is
    // already visible still navigates.
    final requestedSection = GoRouter.maybeOf(context)
        ?.state
        .uri
        .queryParameters['section'];
    if (requestedSection != _handledSection) {
      _handledSection = requestedSection;
      final index = requestedSection == null
          ? null
          : _sectionIndexByCode(requestedSection);
      if (index != null) {
        _searchController.clear();
        _query = '';
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _scrollToSection(index, animated: false);
        });
      }
    }

    final identity = identityAsync.value;
    Future<void> update(AppSettings Function(AppSettings) change) async {
      final current = ref.read(settingsProvider).value;
      if (current == null) return;
      final next = change(current);
      await ref.read(settingsProvider.notifier).updateSettings((_) => next);
      // Apply to live services without rebuilding the network controller,
      // which would drop transfers already in flight.
      await ref.read(networkProvider.notifier).applySettings(next);
    }

    String updateSubtitle() {
      if (!kInAppUpdaterEnabled) {
        return context.l10n.updateIdle(WiVersion.current);
      }
      final checked = updateState.checkedAt;
      final time = checked == null
          ? ''
          : ' · ${checked.hour.toString().padLeft(2, '0')}:'
                '${checked.minute.toString().padLeft(2, '0')}';
      return switch (updateState.status) {
        UpdateStatus.checking => context.l10n.updateChecking,
        UpdateStatus.available => context.l10n.updateAvailableShort(
          updateState.info?.version ?? '?',
          time,
        ),
        UpdateStatus.upToDate => context.l10n.updateUpToDate(
          WiVersion.current,
          time,
        ),
        UpdateStatus.error => context.l10n.updateCheckError(
          updateState.error ?? context.l10n.retry,
        ),
        UpdateStatus.idle => context.l10n.updateIdle(WiVersion.current),
      };
    }

    Future<void> openDownload(UpdateInfo info) async {
      // From M3: a snackbar reports a process the app has performed without
      // interrupting the user. On Android the APK goes to DownloadManager; a
      // release-page fallback still opens in the browser.
      if (AndroidDownloads.isSupported && info.asset != null) {
        final id = await AndroidDownloads.enqueue(
          url: info.downloadUrl,
          fileName: info.asset!.name,
          title: context.l10n.downloadTitle(info.version),
        );
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              id == null
                  ? context.l10n.downloadStartFailed
                  : context.l10n.downloadStarted(info.version),
            ),
          ),
        );
        return;
      }
      final uri = Uri.tryParse(info.downloadUrl);
      if (uri == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.downloadLinkUnavailable)),
        );
        return;
      }
      try {
        final canOpen = await canLaunchUrl(uri);
        final launched =
            canOpen &&
            await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (!launched && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.downloadOpenFailed)),
          );
        }
      } on Object {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.downloadOpenFailed)),
          );
        }
      }
    }

    void showUpdateDialog(UpdateInfo info) {
      showDialog<void>(
        context: context,
        builder: (dialogContext) {
          final dialogScheme = Theme.of(dialogContext).colorScheme;
          final dialogText = Theme.of(dialogContext).textTheme;
          final notes = info.releaseNotes.isEmpty
              ? dialogContext.l10n.releaseNotesFallback
              : info.releaseNotes;
          return AlertDialog(
            // Not a hero moment: the product already has two, and M3 says one
            // or two per product. This is a plain status icon, not a reveal.
            icon: CircleAvatar(
              radius: 28,
              backgroundColor: dialogScheme.primaryContainer,
              child: Icon(
                Icons.system_update,
                size: 32,
                color: dialogScheme.onPrimaryContainer,
              ),
            ),
            title: Text(dialogContext.l10n.updateDialogTitle(info.version)),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240),
              child: SingleChildScrollView(
                child: Text(notes, style: dialogText.bodyMedium),
              ),
            ),
            actions: [
              // From M3: the lower-emphasis text button sits left of the
              // higher-emphasis filled button in a two-button row.
              TextButton(
                onPressed: () {
                  ref.read(updateProvider.notifier).dismiss();
                  Navigator.pop(dialogContext);
                },
                child: Text(dialogContext.l10n.later),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  textStyle: dialogContext.emphasizedText.labelLarge,
                ),
                onPressed: () {
                  Navigator.pop(dialogContext);
                  openDownload(info);
                },
                icon: const Icon(Icons.open_in_new, size: 20),
                label: Text(
                  info.asset == null
                      ? dialogContext.l10n.viewRelease
                      : dialogContext.l10n.downloadLabel,
                  style: dialogContext.emphasizedText.labelLarge,
                ),
              ),
            ],
          );
        },
      );
    }

    Future<void> checkForUpdates() async {
      await ref.read(updateProvider.notifier).checkNow();
      if (!context.mounted) return;
      final state = ref.read(updateProvider).value;
      if (state == null) return;
      switch (state.status) {
        case UpdateStatus.available:
          if (state.info != null) showUpdateDialog(state.info!);
        case UpdateStatus.upToDate:
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(context.l10n.latestVersion)));
        case UpdateStatus.error:
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.checkFailed),
              action: SnackBarAction(
                label: context.l10n.retry,
                onPressed: () => checkForUpdates(),
              ),
            ),
          );
        case UpdateStatus.checking:
        case UpdateStatus.idle:
          break;
      }
    }

    Widget updatesCard() => Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: scheme.primaryContainer,
              foregroundColor: scheme.onPrimaryContainer,
              child: const Icon(Icons.system_update_outlined),
            ),
            title: Text(context.l10n.softwareUpdate),
            subtitle: Text(updateSubtitle()),
            trailing: updateState.status == UpdateStatus.available
                ? const Icon(Icons.chevron_right)
                : null,
            onTap:
                updateState.status == UpdateStatus.available &&
                    updateState.info != null
                ? () => showUpdateDialog(updateState.info!)
                : null,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                if (!kInAppUpdaterEnabled)
                  const SizedBox.shrink()
                else if (updateState.status == UpdateStatus.checking)
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: WiLoadingIndicator(size: 24),
                  )
                else
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      textStyle: context.emphasizedText.labelLarge,
                    ),
                    onPressed: checkForUpdates,
                    icon: const Icon(Icons.refresh, size: 20),
                    label: Text(
                      context.l10n.checkNow,
                      style: context.emphasizedText.labelLarge,
                    ),
                  ),
                const SizedBox(width: 8),
                if (kInAppUpdaterEnabled &&
                    updateState.status == UpdateStatus.available &&
                    updateState.info != null)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      textStyle: context.emphasizedText.labelLarge,
                    ),
                    onPressed: () => openDownload(updateState.info!),
                    icon: const Icon(Icons.download, size: 20),
                    label: Text(
                      updateState.info!.asset == null
                          ? context.l10n.viewRelease
                          : context.l10n.downloadLabel,
                      style: context.emphasizedText.labelLarge,
                    ),
                  ),
              ],
            ),
          ),
          // Store builds update through the platform store / winget only.
          if (kInAppUpdaterEnabled) ...[
            Divider(indent: 16, endIndent: 16, color: scheme.outlineVariant),
            SwitchListTile(
              title: Text(context.l10n.checkOnStartup),
              subtitle: Text(context.l10n.contactsGithub),
              value: settings.autoUpdateCheck,
              onChanged: (value) =>
                  update((s) => s.copyWith(autoUpdateCheck: value)),
            ),
          ],
        ],
      ),
    );

    // From the M3 search guidance: a contained search bar keeps a persistent
    // rounded container and filters the long settings list. My design decision:
    // matching a section title or its keywords shows the whole section.
    Widget searchField() => Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: TextField(
        controller: _searchController,
        onChanged: (value) =>
            setState(() => _query = value.trim().toLowerCase()),
        decoration: InputDecoration(
          hintText: context.l10n.searchSettings,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: context.l10n.clearAll,
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                ),
          filled: true,
          fillColor: scheme.surfaceContainerHighest,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(WiRadius.full),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );

    bool matches(String title, List<String> keywords) {
      if (_query.isEmpty) return true;
      return [
        title,
        ...keywords,
      ].any((value) => value.toLowerCase().contains(_query));
    }

    // From M3: an outer section container at 20dp (largeIncreased) with 8dp
    // padding gives inner cards the 12dp step — inner = outer - padding.
    Widget sectionBlock(String title, Widget child) {
      final index = _sectionTitles!.indexOf(title);
      if (!matches(
        title,
        index >= 0 ? _sectionKeywords![index] : const <String>[],
      )) {
        return const SizedBox.shrink();
      }
      return Column(
        key: index >= 0 ? _sectionKeys![index] : null,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _section(title, text),
          Material(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(WiRadius.largeIncreased),
            child: Padding(padding: const EdgeInsets.all(8), child: child),
          ),
        ],
      );
    }

    // The empty state must use the same title *and* keyword test as the
    // section blocks, otherwise a keyword-only match ("firewall") shows both
    // the section and "No matching settings".
    final hasMatches = _sectionTitles!.asMap().entries.any(
      (entry) => matches(entry.value, _sectionKeywords![entry.key]),
    );

    final view = WiContentWidth(
      child: ListView(
        key: const PageStorageKey<String>('settings'),
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        children: [
          searchField(),
          if (!hasMatches)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                context.l10n.noSettingsFound,
                style: text.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ),
          sectionBlock(
            context.l10n.sectionThisDevice,
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: scheme.tertiaryContainer,
                      foregroundColor: scheme.onTertiaryContainer,
                      child: const Icon(Icons.badge_outlined),
                    ),
                    title: Text(context.l10n.deviceNameTitle),
                    subtitle: Text(settings.deviceName),
                    trailing: const Icon(Icons.edit_outlined),
                    onTap: () => _editName(context, ref, settings),
                  ),
                  if (identity != null)
                    ListTile(
                      title: Text(context.l10n.certificateFingerprintLabel),
                      subtitle: Text(
                        abbreviateFingerprint(identity.fingerprint, edge: 16),
                      ),
                    ),
                ],
              ),
            ),
          ),
          sectionBlock(context.l10n.sectionUpdates, updatesCard()),
          sectionBlock(
            context.l10n.sectionAppearance,
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(context.l10n.theme, style: text.titleSmall),
                    const SizedBox(height: 8),
                    SegmentedButton<ThemeMode>(
                      segments: [
                        ButtonSegment(
                          value: ThemeMode.system,
                          label: Text(context.l10n.themeSystem),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          label: Text(context.l10n.themeLight),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          label: Text(context.l10n.themeDark),
                        ),
                      ],
                      selected: {settings.themeMode},
                      onSelectionChanged: (value) {
                        if (value.isNotEmpty) {
                          update((s) => s.copyWith(themeMode: value.first));
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    Text(context.l10n.language, style: text.titleSmall),
                    const SizedBox(height: 8),
                    // From M3: a menu (not a segmented button) holds more than
                    // four options without overflowing compact windows.
                    InputDecorator(
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            WiRadius.extraSmall,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: settings.locale ?? 'system',
                          isExpanded: true,
                          items: [
                            DropdownMenuItem(
                              value: 'system',
                              child: Text(context.l10n.languageSystem),
                            ),
                            const DropdownMenuItem(
                              value: 'en',
                              child: Text('English'),
                            ),
                            const DropdownMenuItem(
                              value: 'de',
                              child: Text('Deutsch'),
                            ),
                            const DropdownMenuItem(
                              value: 'es',
                              child: Text('Español'),
                            ),
                            const DropdownMenuItem(
                              value: 'fr',
                              child: Text('Français'),
                            ),
                            const DropdownMenuItem(
                              value: 'ar',
                              child: Text('العربية'),
                            ),
                          ],
                          onChanged: (selected) {
                            if (selected == null) return;
                            update(
                              (s) => s.copyWith(
                                locale: selected == 'system' ? null : selected,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SwitchListTile(
                      title: Text(context.l10n.dynamicColor),
                      subtitle: Text(context.l10n.dynamicColorSubtitle),
                      value: settings.dynamicColor,
                      onChanged: (value) =>
                          update((s) => s.copyWith(dynamicColor: value)),
                    ),
                    SwitchListTile(
                      title: Text(context.l10n.haptics),
                      subtitle: Text(context.l10n.hapticsSubtitle),
                      value: settings.hapticsEnabled,
                      onChanged: (value) =>
                          update((s) => s.copyWith(hapticsEnabled: value)),
                    ),
                    const SizedBox(height: 12),
                    Text(context.l10n.contrast, style: text.titleSmall),
                    const SizedBox(height: 8),
                    SegmentedButton<WiContrast>(
                      segments: [
                        for (final level in WiContrast.values)
                          ButtonSegment(
                            value: level,
                            label: Text(switch (level) {
                              WiContrast.standard =>
                                context.l10n.contrastStandard,
                              WiContrast.medium => context.l10n.contrastMedium,
                              WiContrast.high => context.l10n.contrastHigh,
                            }),
                          ),
                      ],
                      selected: {settings.contrast},
                      onSelectionChanged: (value) {
                        if (value.isNotEmpty) {
                          update((s) => s.copyWith(contrast: value.first));
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          sectionBlock(
            context.l10n.sectionSharing,
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.folder_outlined),
                    title: Text(context.l10n.downloadFolder),
                    subtitle: Text(
                      settings.downloadDirectory ?? context.l10n.notSet,
                    ),
                    trailing: TextButton(
                      onPressed: () async {
                        final uri = await FilePicker.pickDirectory();
                        final path = uri != null && uri.scheme == 'file'
                            ? uri.toFilePath()
                            : null;
                        if (path != null) {
                          await update(
                            (s) => s.copyWith(downloadDirectory: path),
                          );
                        }
                      },
                      child: Text(context.l10n.change),
                    ),
                  ),
                  SwitchListTile(
                    title: Text(context.l10n.deviceDiscovery),
                    subtitle: Text(context.l10n.deviceDiscoverySubtitle),
                    value: settings.discoveryEnabled,
                    onChanged: (value) =>
                        update((s) => s.copyWith(discoveryEnabled: value)),
                  ),
                  SwitchListTile(
                    title: Text(context.l10n.broadcastPresence),
                    subtitle: Text(context.l10n.broadcastPresenceSubtitle),
                    value: settings.broadcastEnabled,
                    onChanged: (value) =>
                        update((s) => s.copyWith(broadcastEnabled: value)),
                  ),
                  SwitchListTile(
                    title: Text(context.l10n.autoAccept),
                    subtitle: Text(context.l10n.autoAcceptSubtitle),
                    value: settings.autoAcceptPaired,
                    onChanged: (value) =>
                        update((s) => s.copyWith(autoAcceptPaired: value)),
                  ),
                  SwitchListTile(
                    title: Text(context.l10n.notifications),
                    value: settings.notificationsEnabled,
                    onChanged: (value) =>
                        update((s) => s.copyWith(notificationsEnabled: value)),
                  ),
                  SwitchListTile(
                    title: Text(context.l10n.startMinimized),
                    value: settings.startMinimized,
                    onChanged: (value) =>
                        update((s) => s.copyWith(startMinimized: value)),
                  ),
                ],
              ),
            ),
          ),
          sectionBlock(
            context.l10n.sectionConnectionHelp,
            _ConnectionHelpCard(
              // `ExpansionTile` from material_ui 1.11.1 writes a PageStorage value
              // that Flutter 3.50's Expansible reads as a bool, which crashes once
              // this section scrolls into view. A plain disclosure avoids it.
              advice: _connectionAdvice(context),
              text: text,
            ),
          ),
          sectionBlock(
            context.l10n.sectionKeyboardShortcuts,
            const _ShortcutsCard(),
          ),
          const SizedBox(height: 16),
          Text(
            context.l10n.appVersionFooter(WiVersion.current),
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          Center(
            child: TextButton.icon(
              onPressed: () async {
                final uri = Uri.parse(PrivacyPolicy.url);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              icon: const Icon(Icons.shield_outlined, size: 18),
              label: Text(context.l10n.privacyPolicy),
            ),
          ),
        ],
      ),
    );

    // Two-pane layout at 840dp breakpoint (M3 canonical layout breakpoint)
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoPane = constraints.maxWidth >= 840;
        if (!twoPane) {
          return Scaffold(
            appBar: AppBar(title: Text(context.l10n.settingsTitle)),
            body: SafeArea(child: view),
          );
        }

        // Two-pane: navigation rail on left, detail on right
        // We use a fixed selectedIndex since navigation is handled by scrolling
        return Scaffold(
          appBar: AppBar(title: Text(context.l10n.settingsTitle)),
          body: SafeArea(
            child: Row(
              children: [
                SizedBox(
                  width: 320,
                  child: NavigationRail(
                    selectedIndex: _selectedSection,
                    extended: true,
                    backgroundColor: scheme.surfaceContainer,
                    indicatorColor: scheme.secondaryContainer,
                    selectedIconTheme: IconThemeData(
                      color: scheme.onSecondaryContainer,
                    ),
                    unselectedIconTheme: IconThemeData(
                      color: scheme.onSurfaceVariant,
                    ),
                    selectedLabelTextStyle: context.emphasizedText.labelMedium
                        ?.copyWith(color: scheme.secondary),
                    unselectedLabelTextStyle: text.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    // Same ordered list the search filter and deep links use.
                    destinations: [
                      for (var i = 0; i < _sectionTitles!.length; i++)
                        NavigationRailDestination(
                          icon: Icon(_sectionIcons[i]),
                          label: Text(_sectionTitles![i]),
                        ),
                    ],
                    onDestinationSelected: _scrollToSection,
                  ),
                ),
                VerticalDivider(width: 1, color: scheme.outlineVariant),
                Expanded(child: view),
              ],
            ),
          ),
        );
      },
    );
  }

  String _connectionAdvice(BuildContext context) {
    if (Platform.isWindows) return context.l10n.connectionAdviceWindows;
    if (Platform.isLinux) return context.l10n.connectionAdviceLinux;
    return context.l10n.connectionAdviceMobile;
  }

  Widget _section(String title, TextTheme text) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
    child: Text(title, style: context.emphasizedText.titleMedium),
  );

  Future<void> _editName(
    BuildContext context,
    WidgetRef ref,
    AppSettings settings,
  ) async {
    final controller = TextEditingController(text: settings.deviceName);
    try {
      final saved = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.l10n.deviceNameTitle),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: context.l10n.deviceNameLabel,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.l10n.save),
            ),
          ],
        ),
      );
      if (saved == true && controller.text.trim().isNotEmpty) {
        await ref
            .read(settingsProvider.notifier)
            .updateSettings(
              (s) => s.copyWith(deviceName: controller.text.trim()),
            );
      }
    } finally {
      controller.dispose();
    }
  }
}

class _ConnectionHelpCard extends StatefulWidget {
  const _ConnectionHelpCard({required this.advice, required this.text});

  final String advice;
  final TextTheme text;

  @override
  State<_ConnectionHelpCard> createState() => _ConnectionHelpCardState();
}

class _ConnectionHelpCardState extends State<_ConnectionHelpCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: Icon(
              Icons.security_outlined,
              color: scheme.onSurfaceVariant,
            ),
            title: Text(context.l10n.connectionHelpTitle),
            trailing: Icon(
              _expanded ? Icons.expand_less : Icons.expand_more,
              color: scheme.onSurfaceVariant,
            ),
            onTap: () => setState(() => _expanded = !_expanded),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(widget.advice, style: widget.text.bodySmall),
            ),
        ],
      ),
    );
  }
}

/// Discoverability for the keyboard shortcuts already wired in AppShell.
/// A plain disclosure avoids the material_ui ExpansionTile/Expansible bug.
class _ShortcutsCard extends StatefulWidget {
  const _ShortcutsCard();

  @override
  State<_ShortcutsCard> createState() => _ShortcutsCardState();
}

class _ShortcutsCardState extends State<_ShortcutsCard> {
  bool _expanded = false;

  static const _shortcuts = <(String label, String keys)>[
    ('send', 'Ctrl/⌘ + N · Ctrl + 1'),
    ('receive', 'Ctrl + 2'),
    ('history', 'Ctrl + 3'),
    ('settings', 'Ctrl + 4 · Ctrl + ,'),
    ('pair', 'Ctrl/⌘ + P'),
  ];

  String _label(BuildContext context, String key) => switch (key) {
    'send' => context.l10n.navSend,
    'receive' => context.l10n.navReceive,
    'history' => context.l10n.navHistory,
    'pair' => context.l10n.pair,
    _ => context.l10n.settingsTitle,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: Icon(
              Icons.keyboard_outlined,
              color: scheme.onSurfaceVariant,
            ),
            title: Text(context.l10n.sectionKeyboardShortcuts),
            trailing: Icon(
              _expanded ? Icons.expand_less : Icons.expand_more,
              color: scheme.onSurfaceVariant,
            ),
            onTap: () => setState(() => _expanded = !_expanded),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(context.l10n.shortcutsIntro, style: text.bodySmall),
                  const SizedBox(height: 8),
                  for (final (label, keys) in _shortcuts)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        context.l10n.shortcutRow(_label(context, label), keys),
                        style: text.bodySmall,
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
