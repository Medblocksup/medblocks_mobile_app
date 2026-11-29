import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../data/services/product_report_service.dart';
import '../../state_holders/auth_controller.dart';
import '../utility/app_colors.dart';

Future<bool> showProductReportSheet(
  BuildContext context, {
  Map<String, String>? package,
}) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    barrierColor: AppColors.modalBarrierColor,
    backgroundColor: AppColors.whiteColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (_) => _ProductReportSheet(package: package),
  );
  if (sent == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Report sent'.tr)),
    );
  }
  return sent == true;
}

class _ProductReportSheet extends StatefulWidget {
  const _ProductReportSheet({this.package});

  final Map<String, String>? package;

  @override
  State<_ProductReportSheet> createState() => _ProductReportSheetState();
}

class _ProductReportSheetState extends State<_ProductReportSheet> {
  static const _picker = MethodChannel('medblocks/report_photo');
  static const _maxPhotoBytes = 5 * 1024 * 1024;
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController(
    text: AuthController.profile?.data?.user?.email ?? '',
  );
  final _description = TextEditingController();
  ReportPhoto? _photo;
  bool _picking = false;
  bool _sending = false;
  String? _photoError;
  String? _sendError;

  @override
  void dispose() {
    _email.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    setState(() {
      _picking = true;
      _photoError = null;
    });
    try {
      final image = await _picker.invokeMapMethod<String, dynamic>('pick');
      if (!mounted || image == null) return;
      final name = image['name'];
      final bytes = image['bytes'];
      if (name is! String ||
          bytes is! Uint8List ||
          bytes.isEmpty ||
          bytes.length > _maxPhotoBytes) {
        throw const FormatException('Invalid report photo');
      }
      setState(() => _photo = (name: name, bytes: bytes));
    } catch (_) {
      if (mounted) {
        setState(() {
          _photoError = 'Choose a JPEG, PNG or WebP photo under 5 MB.'.tr;
        });
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _sending = true;
      _sendError = null;
    });
    try {
      await ProductReportService.submit(
        email: _email.text.trim(),
        description: _description.text.trim(),
        photo: _photo,
        package: widget.package,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _sendError = 'Could not send the report. Try again.'.tr;
          _sending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_sending,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Form(
              key: _form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: AppColors.outlineColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 17),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Report a product'.tr,
                              style: const TextStyle(
                                color: AppColors.textColor,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Tell us what you found. Our team will review your report.'.tr,
                              style: const TextStyle(
                                color: AppColors.mutedColor,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton.filledTonal(
                        tooltip: 'Close'.tr,
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.softColor,
                          foregroundColor: AppColors.textColor,
                        ),
                        onPressed: _sending ? null : () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded, size: 21),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _FieldLabel('Your email'.tr),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _email,
                    enabled: !_sending,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    textInputAction: TextInputAction.next,
                    decoration: _decoration('name@example.com'),
                    validator: (text) {
                      final value = text?.trim() ?? '';
                      if (value.isEmpty) return 'Please enter your email'.tr;
                      if (value.length > 254 || !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value)) {
                        return 'Please enter a valid email'.tr;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 13),
                  _FieldLabel('What is the problem?'.tr),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _description,
                    enabled: !_sending,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    minLines: 3,
                    maxLines: 5,
                    maxLength: 3000,
                    decoration: _decoration(
                      'Describe the product and what looks suspicious'.tr,
                    ).copyWith(counterText: ''),
                    validator: (text) => (text?.trim().isEmpty ?? true)
                        ? 'Please describe the problem.'.tr
                        : null,
                  ),
                  const SizedBox(height: 13),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Photo'.tr,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(
                          text: " ${'(optional)'.tr}",
                          style: const TextStyle(color: AppColors.mutedColor),
                        ),
                      ],
                    ),
                    style: const TextStyle(color: AppColors.textColor, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  CustomPaint(
                    foregroundPainter: const _AttachmentBorder(),
                    child: _photo == null
                        ? TextButton.icon(
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primaryDarkColor,
                              minimumSize: const Size(0, 52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: _picking || _sending ? null : _pickPhoto,
                            icon: const Icon(Icons.photo_camera_outlined, size: 20),
                            label: Text('Attach a photo'.tr),
                          )
                        : Padding(
                            padding: const EdgeInsets.only(left: 14, right: 4),
                            child: Row(
                              children: [
                                const Icon(Icons.image_outlined, color: AppColors.primaryDarkColor),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _photo!.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Remove photo'.tr,
                                  onPressed: _sending ? null : () => setState(() {
                                    _photo = null;
                                    _photoError = null;
                                  }),
                                  icon: const Icon(Icons.close_rounded, size: 20),
                                ),
                              ],
                            ),
                          ),
                  ),
                  if (_photoError != null) _ReportError(_photoError!),
                  if (_sendError != null) _ReportError(_sendError!),
                  const SizedBox(height: 20),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryDarkColor,
                      foregroundColor: AppColors.whiteColor,
                      minimumSize: const Size(0, 53),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: _sending || _picking ? null : _send,
                    child: _sending
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(
                              color: AppColors.whiteColor,
                              strokeWidth: 2,
                            ),
                          )
                        : Text('Send report'.tr),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(String hint) {
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)),
      borderSide: BorderSide(color: AppColors.outlineColor),
    );
    return InputDecoration(
      hintText: hint,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
      enabledBorder: border,
      border: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.primaryDarkColor),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Text(
        label,
        style: const TextStyle(
          color: AppColors.textColor,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      );
}

class _ReportError extends StatelessWidget {
  const _ReportError(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(message, style: const TextStyle(color: AppColors.primaryDarkColor)),
      );
}

class _AttachmentBorder extends CustomPainter {
  const _AttachmentBorder();

  @override
  void paint(Canvas canvas, Size size) {
    final border = Path()
      ..addRRect(RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(.5),
        const Radius.circular(14),
      ));
    final ink = Paint()
      ..color = AppColors.primaryColor
      ..style = PaintingStyle.stroke;
    for (final segment in border.computeMetrics()) {
      for (var distance = 0.0; distance < segment.length; distance += 6) {
        final end = (distance + 3).clamp(0.0, segment.length).toDouble();
        canvas.drawPath(segment.extractPath(distance, end), ink);
      }
    }
  }

  @override
  bool shouldRepaint(_AttachmentBorder oldDelegate) => false;
}
