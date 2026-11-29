import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../widgets/app_theme_data.dart';
import '../utility/app_colors.dart';

class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen.pharmacy({super.key})
      : title = 'E-pharmacy',
        icon = Icons.local_pharmacy_outlined,
        description = 'Online orders and e-prescriptions will be available here.';

  const ComingSoonScreen.doctors({super.key})
      : title = 'Find doctors',
        icon = Icons.calendar_month_outlined,
        description = 'Doctor search and appointment booking will be available here.';

  final String title;
  final IconData icon;
  final String description;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: medicineAppBar(title.tr),
        backgroundColor: AppColors.bgColor,
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: AppColors.primaryColor, size: 48),
                const SizedBox(height: 16),
                Text('Coming soon'.tr, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(description.tr, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      );
}
