import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:smartbus/core/models/conductor.dart';
import 'package:smartbus/core/providers/app_providers.dart';
import 'package:smartbus/core/providers/conductor_providers.dart';
import 'package:smartbus/core/services/api_exception.dart';
import 'package:smartbus/core/utils/scan_debouncer.dart';
import 'package:smartbus/ui/screens/conductor/widgets/camera_error_view.dart';
import 'package:smartbus/ui/screens/conductor/widgets/manual_entry_dialog.dart';
import 'package:smartbus/ui/screens/conductor/widgets/scan_result_view.dart';
import 'package:smartbus/ui/screens/conductor/widgets/scan_viewfinder.dart';
import 'package:smartbus/ui/screens/conductor/widgets/scanner_controls.dart';
import 'package:smartbus/ui/screens/conductor/widgets/torch_button.dart';
import 'package:smartbus/ui/widgets/toast/app_toast.dart';

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key, required this.tripId});
  final String tripId;

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );
  final _debouncer = ScanDebouncer();
  bool _submitting = false;
  ValidationOutcome? _outcome;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit(String code, String method) async {
    if (_submitting || _outcome != null) return;
    setState(() => _submitting = true);
    try {
      final outcome = await ref
          .read(conductorRepositoryProvider)
          .validate(tripId: widget.tripId, code: code, method: method);
      if (outcome.isValid) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.vibrate();
      }
      if (!mounted) return;
      await _controller.stop().catchError((_) {});
      setState(() => _outcome = outcome);
      ref.invalidate(conductorDashboardProvider);
      ref.invalidate(recentScansProvider);
    } catch (e) {
      HapticFeedback.vibrate();
      if (mounted) AppToast.error(context, ApiException.from(e).message);
      _debouncer.reset();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _onDetect(BarcodeCapture capture) {
    for (final b in capture.barcodes) {
      final raw = b.rawValue?.trim();
      if (raw == null || raw.isEmpty) continue;
      if (!_debouncer.accept(raw)) return;
      HapticFeedback.selectionClick();
      _submit(raw, 'qr');
      return;
    }
  }

  Future<void> _scanNext() async {
    _debouncer.reset();
    setState(() => _outcome = null);
    await _controller.start().catchError((_) {});
  }

  Future<void> _manualEntry() async {
    final code = await showManualEntryDialog(context);
    final c = code?.trim().toUpperCase() ?? '';
    if (c.isNotEmpty && mounted) await _submit(c, 'manual');
  }

  /// The camera error view has its own message and manual entry button.
  Widget _whenCameraWorks(Widget child) => ValueListenableBuilder(
        valueListenable: _controller,
        builder: (_, camera, _) => camera.error == null ? child : const SizedBox.shrink(),
      );

  @override
  Widget build(BuildContext context) {
    if (_outcome != null) {
      return Scaffold(
        body: ScanResultView(
          outcome: _outcome!,
          onNext: _scanNext,
          onClose: () => Navigator.of(context).maybePop(),
        ),
      );
    }
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Scan ticket', style: TextStyle(color: Colors.white)),
        actions: [TorchButton(controller: _controller)],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: MobileScanner(
              controller: _controller,
              onDetect: _onDetect,
              errorBuilder: (context, error) => CameraErrorView(error: error, onManual: _manualEntry),
            ),
          ),
          Positioned.fill(child: _whenCameraWorks(const ScanViewfinder())),
          if (_submitting)
            const Positioned.fill(
              child: ColoredBox(
                color: Color(0x88000000),
                child: Center(child: CircularProgressIndicator(color: Colors.white)),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _whenCameraWorks(
              ScannerControls(onManual: _submitting ? null : _manualEntry),
            ),
          ),
        ],
      ),
    );
  }
}
