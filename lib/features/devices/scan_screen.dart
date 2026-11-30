import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/network/protocol.dart';
import '../../core/network/wishare_client.dart';
import '../../core/state/providers.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/content_width.dart';

class ScanScreen extends ConsumerStatefulWidget {
  // Route parameters are passed in rather than looked up in initState:
  // GoRouterState.of(context) depends on the modal scope before mount.
  const ScanScreen({
    this.host,
    this.port,
    this.name,
    this.pin,
    this.fingerprint,
    this.manual = false,
    super.key,
  });

  final String? host;
  final String? port;
  final String? name;
  final String? pin;
  final String? fingerprint;
  final bool manual;

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  // mobile_scanner has no Linux/Windows implementation. Default those
  // platforms to manual entry instead of opening a broken camera view.
  static bool get _cameraSupported =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  bool _manual = false;
  bool _busy = false;
  String? _error;
  final _host = TextEditingController();
  final _port = TextEditingController(text: '${WiProtocol.port}');
  final _pin = TextEditingController();
  final _fingerprint = TextEditingController();
  MobileScannerController? _controller;

  /// Created only when the camera view is first needed, so manual-entry mode
  /// never triggers a camera permission prompt.
  MobileScannerController get _scannerController {
    return _controller ??= MobileScannerController(
      formats: const [BarcodeFormat.qrCode],
    );
  }

  @override
  void initState() {
    super.initState();
    _host.text = widget.host ?? '';
    _port.text = widget.port ?? '${WiProtocol.port}';
    _pin.text = widget.pin ?? '';
    _fingerprint.text = widget.fingerprint ?? '';
    _manual = widget.manual || !_cameraSupported || _host.text.isNotEmpty;
  }

  @override
  void dispose() {
    _host.dispose();
    _port.dispose();
    _pin.dispose();
    _fingerprint.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.scanTitle),
        actions: [
          if (_cameraSupported)
            IconButton(
              tooltip: _manual
                  ? context.l10n.scanCodeTooltip
                  : context.l10n.enterDetailsManually,
              icon: Icon(_manual ? Icons.qr_code_scanner : Icons.keyboard),
              onPressed: () => setState(() => _manual = !_manual),
            ),
          // The generator screen is where the other device displays the code
          // this camera needs. M3 app bars carry up to two trailing buttons.
          IconButton(
            tooltip: context.l10n.showMyCode,
            icon: const Icon(Icons.qr_code_outlined),
            onPressed: () => context.pushNamed('pair'),
          ),
        ],
      ),
      body: SafeArea(
        child: _manual ? _manualForm(context, scheme, text) : _cameraView(),
      ),
    );
  }

  Widget _cameraView() {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Stack(
      children: [
        MobileScanner(
          controller: _scannerController,
          errorBuilder: (context, error) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.qr_code_scanner, size: 48, color: scheme.primary),
                  const SizedBox(height: 12),
                  Text(
                    context.l10n.cameraUnavailable,
                    style: text.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    error.errorCode.message,
                    style: text.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => setState(() => _manual = true),
                    child: Text(context.l10n.enterDetailsManually),
                  ),
                ],
              ),
            ),
          ),
          onDetect: (capture) {
            if (_busy) return;
            for (final barcode in capture.barcodes) {
              final value = barcode.rawValue;
              if (value == null) continue;
              try {
                final payload = PairingPayload.fromUri(Uri.parse(value));
                _confirm(payload);
                return;
              } on FormatException {
                continue;
              }
            }
          },
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            color: Theme.of(context).colorScheme.surfaceContainer,
            padding: const EdgeInsets.all(16),
            child: Text(
              context.l10n.scanInstruction,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
      ],
    );
  }

  Widget _hostField() => TextField(
    controller: _host,
    decoration: InputDecoration(labelText: context.l10n.ipAddress),
    keyboardType: TextInputType.url,
  );

  Widget _portField() => TextField(
    controller: _port,
    decoration: InputDecoration(labelText: context.l10n.port),
    keyboardType: TextInputType.number,
  );

  Widget _pinField() => TextField(
    controller: _pin,
    decoration: InputDecoration(labelText: context.l10n.pinLabel),
    keyboardType: TextInputType.number,
    maxLength: 6,
  );

  Widget _fingerprintField() => TextField(
    controller: _fingerprint,
    decoration: InputDecoration(
      labelText: context.l10n.certificateFingerprintLabel,
    ),
  );

  Widget _manualForm(BuildContext context, ColorScheme scheme, TextTheme text) {
    return WiContentWidth(
      maxWidth: 720,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        // From the responsive-layout skill: read the parent's allocated width
        // and pair related fields side-by-side on wide windows. My design
        // decision: 560dp breakpoint and a 16dp gap between columns.
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 560;
            final addressRow = wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: _hostField()),
                      const SizedBox(width: 16),
                      Expanded(flex: 1, child: _portField()),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _hostField(),
                      const SizedBox(height: 16),
                      _portField(),
                    ],
                  );
            final secretRow = wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _pinField()),
                      const SizedBox(width: 16),
                      Expanded(flex: 3, child: _fingerprintField()),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _pinField(),
                      const SizedBox(height: 16),
                      _fingerprintField(),
                    ],
                  );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.l10n.enterPairingDetails,
                  style: text.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  _cameraSupported
                      ? context.l10n.manualIntro
                      : context.l10n.noCameraIntro,
                  style: text.bodySmall,
                ),
                const SizedBox(height: 24),
                addressRow,
                const SizedBox(height: 16),
                secretRow,
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _fetchFingerprint,
                  icon: const Icon(Icons.verified_user_outlined),
                  label: Text(context.l10n.fetchFingerprint),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _error!,
                    style: text.bodySmall?.copyWith(color: scheme.error),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _busy ? null : _pairManually,
                  child: _busy
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(context.l10n.pair),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Manual pairing is LAN-only: reject addresses that can never belong to a
  /// nearby device before attempting a TLS connection.
  static bool _usableHost(String value) {
    final parts = value.split('.');
    if (parts.length != 4) return false;
    final octets = <int>[];
    for (final part in parts) {
      if (part.isEmpty || part.length > 3) return false;
      final octet = int.tryParse(part);
      if (octet == null || octet < 0 || octet > 255) return false;
      octets.add(octet);
    }
    if (octets.first == 0 || octets.first == 127 || octets.first >= 224) {
      return false;
    }
    return !(octets[0] == 169 && octets[1] == 254);
  }

  Future<void> _fetchFingerprint() async {
    setState(() => _error = null);
    if (!_usableHost(_host.text.trim())) {
      setState(() => _error = context.l10n.enterLanAddress);
      return;
    }
    try {
      final fingerprint = await WishareClient.fetchFingerprint(
        _host.text.trim(),
        int.tryParse(_port.text.trim()) ?? WiProtocol.port,
      );
      if (!mounted) return;
      setState(() => _fingerprint.text = fingerprint);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _error = context.l10n.fetchFailed(error));
    }
  }

  Future<void> _pairManually() async {
    final fingerprint = normaliseFingerprint(_fingerprint.text.trim());
    if (!isValidFingerprint(fingerprint)) {
      setState(() => _error = context.l10n.validFingerprint);
      return;
    }
    final host = _host.text.trim();
    if (!_usableHost(host)) {
      setState(() => _error = context.l10n.enterLanAddress);
      return;
    }
    final port = int.tryParse(_port.text.trim());
    if (port == null || port <= 0 || port > 65535) {
      setState(() => _error = context.l10n.validPort);
      return;
    }
    await _confirm(
      PairingPayload(
        host: host,
        port: port,
        name: (widget.name?.trim().isNotEmpty ?? false)
            ? widget.name!.trim()
            : context.l10n.defaultDeviceName,
        fingerprint: fingerprint,
        pin: _pin.text.trim(),
      ),
    );
  }

  Future<void> _confirm(PairingPayload payload) async {
    setState(() => _busy = true);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.connectTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(dialogContext.l10n.nameField(payload.name)),
            Text(dialogContext.l10n.addressField(payload.host, payload.port)),
            const SizedBox(height: 8),
            Text(
              dialogContext.l10n.certificateFingerprintShort(
                abbreviateFingerprint(payload.fingerprint),
              ),
              style: Theme.of(dialogContext).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Text(
              dialogContext.l10n.confirmFingerprintWarning,
              style: Theme.of(dialogContext).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.l10n.connect),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      if (mounted) setState(() => _busy = false);
      return;
    }
    try {
      await ref.read(networkProvider.notifier).pairWith(payload);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      context.pop();
      messenger.showSnackBar(
        SnackBar(content: Text(context.l10n.pairedSuccessfully)),
      );
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = context.l10n.pairingFailed(error);
        _manual = true;
      });
    }
  }
}
