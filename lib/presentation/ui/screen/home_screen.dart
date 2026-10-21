import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../widgets/app_theme_data.dart';
import '../../../data/services/medicine_verification.dart';
import '../../state_holders/bottom_nav_controller.dart';
import '../../state_holders/popular_product_controller.dart';
import '../utility/app_colors.dart';
import '../widgets/product_card.dart';
import '../widgets/home_widgets/home_search_bar.dart';
import 'category_screen.dart';
import 'coming_soon_screen.dart';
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

  void _journey(List<Map<String, dynamic>> scans) {
    if (scans.isEmpty) {
      _scan(barcode: true);
    } else {
      _openJourney(scans.first);
    }
  }

  void _openJourney(Map<String, dynamic> batch) {
    Get.to(() => MedicineJourneyScreen(batch: batch));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: medicineAppBar(
        'MEDBLOCKS',
        actions: [
          IconButton(
            tooltip: 'E-pharmacy',
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () => Get.to(() => const ComingSoonScreen.pharmacy()),
          ),
        ],
      ),
      backgroundColor: AppColors.bgColor,
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _recentScans,
        builder: (context, snapshot) {
          final scans = snapshot.data ?? [];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              HomeSearchBar(
                onTap: () => Get.to(() => const ProductSearchScreen()),
                onVoiceTap: () => Get.to(() => const ProductSearchScreen()),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _shortcut('Scan a product', Icons.qr_code_scanner, () => _scan()),
                  const SizedBox(width: 8),
                  _shortcut('Medicines', Icons.medication_outlined,
                      () => Get.to(() => const ComingSoonScreen.pharmacy())),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _shortcut('Doctors', Icons.medical_services_outlined,
                      () => Get.find<BottomNavController>().changeIndex(2)),
                  const SizedBox(width: 8),
                  _shortcut('Medicine journey', Icons.route_outlined, () => _journey(scans)),
                ],
              ),
              const SizedBox(height: 20),
              Text('Recent scans', style: Theme.of(context).textTheme.titleMedium),
              if (snapshot.connectionState == ConnectionState.waiting)
                const LinearProgressIndicator()
              else if (scans.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Verified and demo records will appear here after a scan.'),
                )
              else
                for (final batch in scans)
                  Card(
                    child: ListTile(
                      title: Text(batch['name'] as String),
                      subtitle: Text(batch['demo'] == true ? 'Demo record' : 'Verified source'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _openJourney(batch),
                    ),
                  ),
              const SizedBox(height: 20),
              Text('Popular products', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              GetBuilder<PopularProductController>(
                builder: (controller) {
                  if (controller.inProgress) return const LinearProgressIndicator();
                  final products = controller.productListModel.productList ?? [];
                  if (products.isEmpty) return const Text('No popular products available.');
                  return SizedBox(
                    height: ProductCard.heightFor(context),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: products.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, index) => ProductCard(productModel: products[index]),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Get.to(() => const CategoryScreen()),
                child: const Text('Browse categories'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _shortcut(String label, IconData icon, VoidCallback onTap) {
    return Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: AppColors.primaryColor),
                const SizedBox(height: 8),
                Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
