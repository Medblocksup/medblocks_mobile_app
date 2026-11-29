import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../localization/app_language.dart';
import '../utility/app_colors.dart';

class LanguageFlagButton extends StatelessWidget {
  const LanguageFlagButton({super.key});

  @override
  Widget build(BuildContext context) {
    final isFrench = AppLanguage.current == AppLanguage.french;
    final label = 'Language'.tr;
    return Semantics(
      label: label,
      child: IconButton(
        tooltip: label,
        onPressed: () => showLanguagePicker(context),
        icon: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Padding(
            padding: const EdgeInsets.all(1),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: CustomPaint(
                size: const Size(26, 17),
                painter: _LanguageFlagPainter(isFrench: isFrench),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> showLanguagePicker(BuildContext context) async {
  var selected = AppLanguage.current;
  final locale = await showDialog<Locale>(
    context: context,
    barrierColor: AppColors.modalBarrierColor,
    builder: (dialogContext) => StatefulBuilder(
      builder: (_, setState) => AlertDialog(
        title: Text('Select Language'.tr),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<Locale>(
              value: AppLanguage.english,
              groupValue: selected,
              title: const Text('English'),
              onChanged: (value) {
                if (value != null) setState(() => selected = value);
              },
            ),
            RadioListTile<Locale>(
              value: AppLanguage.french,
              groupValue: selected,
              title: const Text('Français'),
              onChanged: (value) {
                if (value != null) setState(() => selected = value);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text('Cancel'.tr),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(selected),
            child: Text('Apply'.tr),
          ),
        ],
      ),
    ),
  );
  if (locale != null) await AppLanguage.save(locale);
}

class _LanguageFlagPainter extends CustomPainter {
  const _LanguageFlagPainter({required this.isFrench});

  final bool isFrench;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final width = size.width;
    final height = size.height;

    if (isFrench) {
      final stripeWidth = width / 3;
      final colors = [
        const Color(0xFF002395),
        Colors.white,
        const Color(0xFFED2939)
      ];
      for (var i = 0; i < colors.length; i++) {
        paint.color = colors[i];
        canvas.drawRect(
          Rect.fromLTWH(i * stripeWidth, 0, stripeWidth, height),
          paint,
        );
      }
      return;
    }

    const red = Color(0xFFC8102E);
    canvas.drawRect(Offset.zero & size, paint..color = const Color(0xFF012169));
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final topRight = Offset(width, 0);
    final bottomLeft = Offset(0, height);
    paint
      ..color = Colors.white
      ..strokeWidth = height / 5;
    canvas.drawLine(Offset.zero, Offset(width, height), paint);
    canvas.drawLine(topRight, bottomLeft, paint);
    paint
      ..color = red
      ..strokeWidth = height / 12;
    canvas.drawLine(Offset.zero, Offset(width, height), paint);
    canvas.drawLine(topRight, bottomLeft, paint);
    for (final (color, thickness) in [
      (Colors.white, height / 3),
      (red, height / 5)
    ]) {
      paint.color = color;
      canvas.drawRect(
          Rect.fromLTWH(0, (height - thickness) / 2, width, thickness), paint);
      canvas.drawRect(
          Rect.fromLTWH((width - thickness) / 2, 0, thickness, height), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LanguageFlagPainter oldDelegate) =>
      isFrench != oldDelegate.isFrench;
}
