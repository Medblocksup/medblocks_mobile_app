import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/services/medicine_verification.dart';
import '../../state_holders/bottom_nav_controller.dart';
import '../utility/app_colors.dart';
import '../widgets/home_widgets/home_search_bar.dart';
import '../widgets/language_picker.dart';
import '../widgets/product_report_sheet.dart';
import 'category_screen.dart';
import 'medicine_result_screen.dart';
import 'product_search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final _recentScans = MedicineVerification.recentScans();

  void _scan({bool barcode = false}) {
    Get.find<BottomNavController>().openScanner(barcode: barcode);
  }

  void _openReport() => showProductReportSheet(context);

  void _doctors() => Get.find<BottomNavController>().changeIndex(2);

  void _openJourney(Map<String, dynamic> batch) {
    Get.to(() => MedicineJourneyScreen(batch: batch));
  }

  Future<void> _showPharmacy() => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        barrierColor: AppColors.modalBarrierColor,
        backgroundColor: AppColors.whiteColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        builder: (_) => const _PharmacySheet(),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AppBar(
        toolbarHeight: 66,
        automaticallyImplyLeading: false,
        titleSpacing: 20,
        title: const Text(
          'MEDBLOCKS',
          style: TextStyle(
            color: AppColors.whiteColor,
            fontFamily: 'mn',
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: .4,
          ),
        ),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: AppColors.whiteColor,
        surfaceTintColor: Colors.transparent,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 10),
            child: LanguageFlagButton(),
          ),
        ],
      ),
      body: FutureBuilder(
        future: _recentScans,
        builder: (context, snapshot) {
          final scans = snapshot.data ?? const <Map<String, dynamic>>[];
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              HomeSearchBar(
                onTap: () => Get.to(() => const ProductSearchScreen()),
              ),
              const SizedBox(height: 14),
              _row(
                _Shortcut(
                  label: 'Scan a product'.tr,
                  icon: Icons.qr_code_scanner_outlined,
                  onTap: _scan,
                ),
                _Shortcut(
                  label: 'Medicines'.tr,
                  icon: Icons.medication_outlined,
                  onTap: () => Get.to(() => const CategoryScreen()),
                ),
              ),
              const SizedBox(height: 12),
              _row(
                _Shortcut(
                  label: 'Doctors'.tr,
                  icon: Icons.medical_services_outlined,
                  onTap: _doctors,
                ),
                _Shortcut(
                  label: 'Medicine journey'.tr,
                  icon: Icons.route_outlined,
                  onTap: () => scans.isEmpty
                      ? _scan(barcode: true)
                      : _openJourney(scans.first),
                ),
              ),
              const SizedBox(height: 14),
              const _ScanStats(verified: 7, flagged: 0),
              const SizedBox(height: 20),
              _SectionTitle('Recent scans'.tr),
              const SizedBox(height: 12),
              if (snapshot.connectionState == ConnectionState.waiting)
                const LinearProgressIndicator()
              else if (scans.isEmpty)
                _Panel(
                  color: AppColors.softColor,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Verified and demo records will appear here after a scan.'.tr,
                      style: const TextStyle(color: AppColors.mutedColor),
                    ),
                  ),
                )
              else
                for (final batch in scans) ...[
                  _Panel(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                      title: Text(
                        batch['name'] as String,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        (batch['demo'] == true ? 'Demo record' : 'Verified source').tr,
                        style: TextStyle(
                          color: batch['demo'] == true
                              ? AppColors.mutedColor
                              : AppColors.successDarkColor,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _openJourney(batch),
                    ),
                  ),
                  if (batch != scans.last) const SizedBox(height: 8),
                ],
              const SizedBox(height: 20),
              _SectionTitle('How it works'.tr),
              const SizedBox(height: 12),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _StepCard(
                        title: '1. Scan'.tr,
                        description: 'QR code or barcode on the pack'.tr,
                        icon: Icons.qr_code_scanner_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StepCard(
                        title: '2. Verify'.tr,
                        description: 'Source checked in the registry'.tr,
                        icon: Icons.verified_user_outlined,
                        verified: true,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StepCard(
                        title: '3. Trace'.tr,
                        description: 'See its path from the maker to you'.tr,
                        icon: Icons.route_outlined,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _ReportCard(onReport: _openReport),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _SectionTitle('Doctors'.tr),
                  TextButton(onPressed: _doctors, child: Text('See all'.tr)),
                ],
              ),
              _row(
                _DoctorCard(
                  initials: 'CM',
                  avatarColor: const Color(0xFFF4A261),
                  name: 'Dr. Camille\nMartin',
                  speciality: 'Cardiologist'.tr,
                  onTap: _doctors,
                ),
                _DoctorCard(
                  initials: 'NB',
                  avatarColor: const Color(0xFF5B8DEF),
                  name: 'Dr. Nicolas\nBernard',
                  speciality: 'Dermatologist'.tr,
                  onTap: _doctors,
                ),
              ),
              const SizedBox(height: 18),
              _PharmacyCard(onLearnMore: _showPharmacy),
            ],
          );
        },
      ),
    );
  }

  Widget _row(Widget first, Widget second) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: first),
            const SizedBox(width: 12),
            Expanded(child: second),
          ],
        ),
      );
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.child,
    this.color = AppColors.whiteColor,
    this.onTap,
  });

  final Widget child;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: color,
        elevation: 2,
        shadowColor: AppColors.shadowColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? child : InkWell(onTap: onTap, child: child),
      );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Text(
        title,
        style: const TextStyle(
          color: AppColors.textColor,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      );
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _Panel(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 90),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _BadgeIcon(icon: icon),
                const SizedBox(height: 12),
                Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      );
}

class _ScanStats extends StatelessWidget {
  const _ScanStats({required this.verified, required this.flagged});

  final int verified;
  final int flagged;

  @override
  Widget build(BuildContext context) => _Panel(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _StatTile(
                    icon: Icons.verified_user_outlined,
                    number: verified,
                    label: 'Products verified'.tr,
                    verified: true,
                  ),
                ),
                const VerticalDivider(
                  width: 28,
                  color: AppColors.outlineColor,
                  indent: 4,
                  endIndent: 4,
                ),
                Expanded(
                  child: _StatTile(
                    icon: Icons.warning_amber_rounded,
                    number: flagged,
                    label: 'Flagged'.tr,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.number,
    required this.label,
    this.verified = false,
  });

  final IconData icon;
  final int number;
  final String label;
  final bool verified;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          _BadgeIcon(icon: icon, verified: verified),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$number',
                  style: TextStyle(
                    color: verified ? AppColors.successColor : AppColors.textColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    height: 1.15,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(color: AppColors.mutedColor, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      );
}

class _BadgeIcon extends StatelessWidget {
  const _BadgeIcon({required this.icon, this.verified = false});

  final IconData icon;
  final bool verified;

  @override
  Widget build(BuildContext context) => Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: verified ? AppColors.successSurfaceColor : AppColors.softColor,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          icon,
          size: 24,
          color: verified ? AppColors.successColor : AppColors.primaryDarkColor,
        ),
      );
}

class _PharmacyCard extends StatelessWidget {
  const _PharmacyCard({required this.onLearnMore});

  final VoidCallback onLearnMore;

  @override
  Widget build(BuildContext context) => _Panel(
        color: AppColors.primaryDarkColor,
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _ComingSoonBadge(onDark: true),
                    const SizedBox(height: 7),
                    Text(
                      'E-pharmacy'.tr,
                      style: const TextStyle(
                        color: AppColors.whiteColor,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Order verified medicines from licensed partner pharmacies.'.tr,
                      style: const TextStyle(
                        color: AppColors.whiteColor,
                        fontSize: 13,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 10),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.whiteColor,
                        foregroundColor: AppColors.primaryDarkColor,
                        minimumSize: const Size(0, 38),
                        padding: const EdgeInsets.symmetric(horizontal: 13),
                      ),
                      onPressed: onLearnMore,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(child: Text('Learn more'.tr)),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 19,
                            color: AppColors.primaryDarkColor,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 13),
              const CircleAvatar(
                radius: 33,
                backgroundColor: AppColors.whiteColor,
                foregroundColor: AppColors.primaryDarkColor,
                child: Icon(Icons.health_and_safety_outlined, size: 35),
              ),
            ],
          ),
        ),
      );
}

class _ComingSoonBadge extends StatelessWidget {
  const _ComingSoonBadge({this.onDark = false});

  final bool onDark;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: onDark ? null : AppColors.softColor,
          border: onDark ? Border.all(color: AppColors.whiteColor) : null,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          'Coming soon'.tr.toUpperCase(),
          style: TextStyle(
            color: onDark ? AppColors.whiteColor : AppColors.primaryDarkColor,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: .6,
          ),
        ),
      );
}

class _PharmacySheet extends StatelessWidget {
  const _PharmacySheet();

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.outlineColor,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.softColor,
                  borderRadius: BorderRadius.circular(23),
                ),
                child: const Icon(
                  Icons.health_and_safety_outlined,
                  color: AppColors.primaryColor,
                  size: 35,
                ),
              ),
              const SizedBox(height: 13),
              const _ComingSoonBadge(),
              const SizedBox(height: 13),
              Text(
                'E-pharmacy is on its way'.tr,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'We are building it with licensed partner pharmacies. Soon you will be able to:'.tr,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.mutedColor, height: 1.45),
              ),
              const SizedBox(height: 19),
              for (final item in [
                'Book a doctor and get an e-prescription',
                'Check the source of your medicine before ordering',
                'Order from a partner pharmacy',
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check_rounded, size: 20, color: AppColors.primaryColor),
                      const SizedBox(width: 12),
                      Expanded(child: Text(item.tr)),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryDarkColor,
                    foregroundColor: AppColors.whiteColor,
                    minimumSize: const Size(0, 51),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Got it'.tr),
                ),
              ),
            ],
          ),
        ),
      );
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.title,
    required this.description,
    required this.icon,
    this.verified = false,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool verified;

  @override
  Widget build(BuildContext context) => _Panel(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 13, 8, 13),
          child: Column(
            children: [
              CircleAvatar(
                radius: 19,
                backgroundColor: verified ? AppColors.successSurfaceColor : AppColors.softColor,
                foregroundColor: verified ? AppColors.successColor : AppColors.primaryColor,
                child: Icon(icon, size: 20),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 5),
              Text(
                description,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.mutedColor, fontSize: 11, height: 1.35),
              ),
            ],
          ),
        ),
      );
}

class _DoctorCard extends StatelessWidget {
  const _DoctorCard({
    required this.initials,
    required this.avatarColor,
    required this.name,
    required this.speciality,
    required this.onTap,
  });

  final String initials;
  final Color avatarColor;
  final String name;
  final String speciality;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _Panel(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: avatarColor,
                foregroundColor: AppColors.textColor,
                child: Text(initials, style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 9),
              Text(name, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text(
                speciality,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.mutedColor, fontSize: 12),
              ),
            ],
          ),
        ),
      );
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.onReport});

  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          border: Border.all(color: AppColors.primaryColor),
          borderRadius: BorderRadius.circular(17),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const _BadgeIcon(icon: Icons.warning_amber_rounded),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Suspicious product?'.tr,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'Report it in a few taps.'.tr,
                      style: const TextStyle(color: AppColors.mutedColor, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryDarkColor,
                  foregroundColor: AppColors.whiteColor,
                  padding: const EdgeInsets.symmetric(horizontal: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: onReport,
                child: Text('Report'.tr),
              ),
            ],
          ),
        ),
      );
}
