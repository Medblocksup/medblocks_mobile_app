import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';

import '../widgets/app_theme_data.dart';
import '../../../data/services/medicine_verification.dart';
import '../utility/app_colors.dart';
import 'medicine_result_screen.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key, this.startInBarcodeMode = false});

  final bool startInBarcodeMode;

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> with WidgetsBindingObserver {
  static const _cameraPermission = MethodChannel('medblocks/camera_permission');
  final _cameraKey = GlobalKey();
  QRViewController? _camera;
  StreamSubscription<Barcode>? _subscription;
  late bool _qrMode = !widget.startInBarcodeMode;
  bool _working = false;
  bool _paused = false;
  bool _cameraEnabled = false;
  bool _requestingPermission = false;
  bool _permissionDenied = false;
  String? _message;
  Map<String, String>? _retry;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermission();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_requestingPermission) {
      _checkPermission();
    }
  }

  Future<void> _checkPermission() async {
    if (kIsWeb) return;
    try {
      final granted = await _cameraPermission.invokeMethod<bool>('isGranted') ?? false;
      if (mounted && !_requestingPermission && granted != _cameraEnabled) {
        if (!granted) {
          _onCameraDenied();
        } else {
          setState(() {
            _cameraEnabled = true;
            _permissionDenied = false;
          });
        }
      }
    } on PlatformException {
      // The user can retry with the camera button.
    } on MissingPluginException {
      // There is no native camera permission channel on this platform.
    }
  }

  Future<void> _requestPermission() async {
    if (_requestingPermission || _cameraEnabled) return;
    setState(() => _requestingPermission = true);
    try {
      final granted = kIsWeb ||
          (await _cameraPermission.invokeMethod<bool>('request') ?? false);
      if (!mounted) return;
      if (!granted) {
        _onCameraDenied();
        return;
      }
      setState(() {
        _cameraEnabled = true;
        _permissionDenied = false;
      });
    } on PlatformException {
      if (mounted) _onCameraDenied();
    } on MissingPluginException {
      if (mounted) _onCameraDenied();
    } finally {
      if (mounted) setState(() => _requestingPermission = false);
    }
  }

  void _onCameraDenied() {
    _subscription?.cancel();
    _subscription = null;
    _camera = null;
    setState(() {
      _cameraEnabled = false;
      _permissionDenied = true;
    });
  }

  void _onCameraCreated(QRViewController controller) {
    _camera = controller;
    _subscription = controller.scannedDataStream.listen(_onBarcode);
  }

  void _onBarcode(Barcode barcode) {
    final code = barcode.code;
    if (_working || _paused || code == null || code.isEmpty) return;

    final format = switch (barcode.format) {
      BarcodeFormat.qrcode => 'qr',
      BarcodeFormat.dataMatrix => 'data_matrix',
      BarcodeFormat.code128 => 'gs1_128',
      BarcodeFormat.ean13 || BarcodeFormat.ean8 || BarcodeFormat.upcA => 'linear',
      _ => null,
    };
    if (format == null || (_qrMode != (format == 'qr'))) return;

    _verify({'format': format, 'code': code});
  }

  Future<void> _verify(Map<String, String> package) async {
    setState(() {
      _working = true;
      _paused = true;
      _message = null;
      _retry = null;
    });
    try {
      await _camera?.pauseCamera();
      if (!mounted) return;
      var result = await MedicineVerification.verify(package);
      if (!mounted) return;
      if (result.status == MedicineStatus.lotRequired) {
        final lot = await showDialog<String>(
          context: context,
          builder: (_) => const _LotDialog(),
        );
        if (!mounted || lot == null) return;
        package = {...package, 'lot': lot};
        result = await MedicineVerification.verify(package);
        if (!mounted) return;
      }
      if (result.status == MedicineStatus.invalidCode ||
          result.status == MedicineStatus.lotRequired) {
        setState(() => _message =
            'This code could not be read as a medicine batch. Check the packaging and try again.');
        return;
      }
      if (result.batch != null) {
        try {
          await MedicineVerification.remember(result);
        } catch (error) {
          debugPrint('MEDBLOCKS scan history could not be saved: $error');
        }
      }
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => MedicineResultScreen(result: result, package: package),
        ),
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _message = 'Could not check the registry. Try again.';
          _retry = package;
        });
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _resume() async {
    try {
      await _camera?.resumeCamera();
      if (!mounted) return;
      setState(() {
        _paused = false;
        _message = null;
        _retry = null;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _message = 'Could not open the camera. Reopen the Scan tab.');
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final retry = _retry;
    return Scaffold(
      appBar: medicineAppBar('Scan'),
      backgroundColor: AppColors.bgColor,
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_cameraEnabled)
                        QRView(
                          key: _cameraKey,
                          onQRViewCreated: _onCameraCreated,
                          onPermissionSet: (_, allowed) {
                            if (mounted && !allowed) _onCameraDenied();
                          },
                          overlay: QrScannerOverlayShape(
                            cutOutSize: 200,
                            borderColor: Colors.white,
                            borderRadius: 10,
                            borderLength: 25,
                            borderWidth: 4,
                          ),
                        ),
                      if (!_cameraEnabled)
                        Center(
                          child: FilledButton.icon(
                            onPressed: _requestingPermission ? null : _requestPermission,
                            icon: const Icon(Icons.videocam_outlined),
                            label: Text(_requestingPermission ? 'Requesting access…' : 'Enable camera'),
                          ),
                        ),
                      if (_working)
                        const ColoredBox(
                          color: Colors.black45,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('QR code')),
                  ButtonSegment(value: false, label: Text('Barcode')),
                ],
                showSelectedIcon: false,
                selected: {_qrMode},
                onSelectionChanged: _working
                    ? null
                    : (values) {
                        setState(() => _qrMode = values.single);
                        if (_paused) _resume();
                      },
              ),
              const SizedBox(height: 12),
              Text(
                _permissionDenied
                    ? 'Allow camera access in Settings to scan the package.'
                    : !_cameraEnabled
                        ? 'Enable the camera to scan the package.'
                        : _message ??
                        (_qrMode
                            ? 'Point the camera at the QR code.'
                            : 'Point the camera at the DataMatrix or barcode.'),
                textAlign: TextAlign.center,
              ),
              if (!_working && retry != null)
                TextButton(
                  onPressed: () => _verify(retry),
                  child: const Text('Try again'),
                ),
              if (!_working && _paused)
                TextButton(onPressed: _resume, child: const Text('Scan another code')),
            ],
          ),
        ),
      ),
    );
  }
}

class _LotDialog extends StatefulWidget {
  const _LotDialog();

  @override
  State<_LotDialog> createState() => _LotDialogState();
}

class _LotDialogState extends State<_LotDialog> {
  final _controller = TextEditingController();

  void _submit() {
    final lot = _controller.text.trim();
    if (lot.isNotEmpty) Navigator.of(context).pop(lot);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Enter the batch number'),
        content: TextField(
          controller: _controller,
          autofocus: true,
          maxLength: 20,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          decoration: const InputDecoration(
            labelText: 'Batch / LOT',
            helperText: 'Look for the number next to LOT on the packaging.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(onPressed: _submit, child: const Text('Check')),
        ],
      );
}
