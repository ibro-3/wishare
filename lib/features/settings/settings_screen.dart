import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/models/settings.dart';
import '../../core/network/protocol.dart';
import '../../core/platform/android_downloads.dart';
import '../../core/state/providers.dart';
import '../../core/state/update_provider.dart';
import '../../core/theme/wishare_theme.dart';
import '../../core/theme/wishare_type.dart';
import '../../core/update/update_service.dart';
import '../../core/version.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/content_width.dart';
import '../../shared/widgets/loading_indicator.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
            leading: Icon(
              Icons.system_update_outlined,
              color: scheme.onSurfaceVariant,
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
                if (updateState.status == UpdateStatus.checking)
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
                if (updateState.status == UpdateStatus.available &&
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
          Divider(indent: 16, endIndent: 16, color: scheme.outlineVariant),
          SwitchListTile(
            title: Text(context.l10n.checkOnStartup),
            subtitle: Text(context.l10n.contactsGithub),
            value: settings.autoUpdateCheck,
            onChanged: (value) =>
                update((s) => s.copyWith(autoUpdateCheck: value)),
          ),
        ],
      ),
    );

    final view = WiContentWidth(
      child: ListView(
        key: const PageStorageKey<String>('settings'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        children: [
          _section(context.l10n.sectionThisDevice, text),
          Card(
            child: Column(
              children: [
                ListTile(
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
          _section(context.l10n.sectionUpdates, text),
          updatesCard(),
          _section(context.l10n.sectionAppearance, text),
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
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: 'system',
                        label: Text(context.l10n.languageSystem),
                      ),
                      const ButtonSegment(value: 'en', label: Text('English')),
                      const ButtonSegment(value: 'ar', label: Text('العربية')),
                    ],
                    selected: {settings.locale ?? 'system'},
                    onSelectionChanged: (value) {
                      if (value.isEmpty) return;
                      final selected = value.first;
                      update(
                        (s) => s.copyWith(
                          locale: selected == 'system' ? null : selected,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  SwitchListTile(
                    title: Text(context.l10n.dynamicColor),
                    subtitle: Text(context.l10n.dynamicColorSubtitle),
                    value: settings.dynamicColor,
                    onChanged: (value) =>
                        update((s) => s.copyWith(dynamicColor: value)),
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
          _section(context.l10n.sectionSharing, text),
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
          _section(context.l10n.sectionConnectionHelp, text),
          // `ExpansionTile` from material_ui 1.11.1 writes a PageStorage value
          // that Flutter 3.50's Expansible reads as a bool, which crashes once
          // this section scrolls into view. A plain disclosure avoids it.
          _ConnectionHelpCard(advice: _connectionAdvice(context), text: text),
          const SizedBox(height: 16),
          Text(
            context.l10n.appVersionFooter(WiVersion.current),
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.settingsTitle)),
      body: SafeArea(child: view),
    );
  }

  String _connectionAdvice(BuildContext context) {
    if (Platform.isWindows) return context.l10n.connectionAdviceWindows;
    if (Platform.isLinux) return context.l10n.connectionAdviceLinux;
    return context.l10n.connectionAdviceMobile;
  }

  Widget _section(String title, TextTheme text) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
    child: Text(title, style: text.titleMedium),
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
