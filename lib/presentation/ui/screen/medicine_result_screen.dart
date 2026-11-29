import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../widgets/app_theme_data.dart';
import '../widgets/product_report_sheet.dart';
import '../../../data/services/medicine_verification.dart';
import '../utility/app_colors.dart';

class MedicineResultScreen extends StatefulWidget {
  const MedicineResultScreen({
    super.key,
    required this.result,
    required this.package,
  });

  final MedicineResult result;
  final Map<String, String> package;

  @override
  State<MedicineResultScreen> createState() => _MedicineResultScreenState();
}

class _MedicineResultScreenState extends State<MedicineResultScreen> {
  bool _reported = false;

  Future<void> _report() async {
    final sent = await showProductReportSheet(context, package: widget.package);
    if (sent && mounted) setState(() => _reported = true);
  }

  @override
  Widget build(BuildContext context) {
    final batch = widget.result.batch;
    final demo = widget.result.status == MedicineStatus.demo ||
        widget.result.status == MedicineStatus.demoNoMatch;
    final (title, icon, color) = switch (widget.result.status) {
      MedicineStatus.demo => ('Demo record', Icons.info_outline, AppColors.mutedColor),
      MedicineStatus.demoNoMatch => ('Demo · No match', Icons.info_outline, AppColors.mutedColor),
      MedicineStatus.verified => ('Verified source', Icons.check_circle_outline, AppColors.successColor),
      _ => ('Suspicious product', Icons.warning_amber_rounded, AppColors.primaryColor),
    };
    final (labelColor, labelBackground) = switch (widget.result.status) {
      MedicineStatus.verified => (
          AppColors.successDarkColor, AppColors.successSurfaceColor,
        ),
      MedicineStatus.demo || MedicineStatus.demoNoMatch => (
          AppColors.mutedColor, AppColors.bgColor,
        ),
      _ => (AppColors.primaryDarkColor, AppColors.softColor),
    };
    return Scaffold(
      appBar: medicineAppBar('Scan result'.tr),
      backgroundColor: AppColors.bgColor,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Icon(Icons.medication_outlined, color: color, size: 80),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ListTile(
                    tileColor: labelBackground,
                    leading: Icon(icon, color: color),
                    title: Text(
                      title.tr,
                      style: TextStyle(color: labelColor, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (batch == null) ...[
                    Text((demo
                        ? 'This code has no matching record in the demo registry.'
                        : 'This code does not match a record in the MEDBLOCKS registry. Do not use the product.').tr),
                    const SizedBox(height: 16),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.primaryColor),
                      onPressed: _reported ? null : _report,
                      child: Text(
                        (_reported ? 'Report sent' : 'Report this product').tr,
                      ),
                    ),
                    if (!demo) Text('Ask your pharmacist or call your doctor.'.tr),
                  ] else ...[
                    _detail('Product', batch['name']),
                    _detail('Manufacturer', batch['manufacturer']),
                    _detail('Manufactured', batch['manufactured_on']),
                    _detail('Expires', batch['expires_on']),
                    _detail('Batch', batch['lot']),
                    if (batch['registry_id'] != null)
                      _detail('Blockchain record', batch['registry_id']),
                    const SizedBox(height: 16),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.primaryColor),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => MedicineJourneyScreen(batch: batch),
                        ),
                      ),
                      child: Text('Medicine journey'.tr),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detail(String label, Object? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(child: Text(label.tr)),
          Flexible(
            child: Text(
              value?.toString() ?? '—',
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class MedicineJourneyScreen extends StatelessWidget {
  const MedicineJourneyScreen({super.key, required this.batch});

  final Map<String, dynamic> batch;

  @override
  Widget build(BuildContext context) {
    final events = (batch['journey'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    return Scaffold(
      appBar: medicineAppBar('Medicine journey'.tr),
      backgroundColor: AppColors.bgColor,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    batch['name'] as String,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text('Batch @lot'.trParams({'lot': batch['lot'].toString()})),
                  const SizedBox(height: 16),
                  for (final event in events)
                    _JourneyStep(
                      label: (event['stage'] as String).tr,
                      detail: '${event['date']} · ${event['city']}',
                      color: batch['registry_id'] == null
                          ? AppColors.mutedColor
                          : AppColors.successColor,
                    ),
                  _JourneyStep(
                    label: 'Patient'.tr,
                    detail: 'Package scanned'.tr,
                    color: AppColors.primaryColor,
                    isLast: true,
                  ),
                  if (batch['registry_id'] != null) ...[
                    const Divider(),
                    Text('Blockchain record'.tr),
                    SelectableText(batch['registry_id'] as String),
                  ] else
                    Text('Demo route'.tr),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _JourneyStep extends StatelessWidget {
  const _JourneyStep({
    required this.label,
    required this.detail,
    required this.color,
    this.isLast = false,
  });

  final String label;
  final String detail;
  final Color color;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Icon(
                isLast ? Icons.circle_outlined : Icons.check_circle,
                color: color,
                size: 22,
              ),
              if (!isLast)
                Expanded(child: ColoredBox(color: color, child: const SizedBox(width: 2))),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(detail),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
