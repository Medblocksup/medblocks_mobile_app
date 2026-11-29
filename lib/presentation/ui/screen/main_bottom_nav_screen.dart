import 'package:medical_app/localization/app_language.dart';
import 'package:medical_app/presentation/state_holders/bottom_nav_controller.dart';
import 'package:medical_app/presentation/state_holders/category_list_controller.dart';
import 'package:medical_app/presentation/ui/utility/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MainBottomNavScreen extends StatefulWidget {
  const MainBottomNavScreen({super.key});

  @override
  State<MainBottomNavScreen> createState() => _MainBottomNavScreenState();
}

class _MainBottomNavScreenState extends State<MainBottomNavScreen> {
  @override
  void initState() {
    AppLanguage.changes.addListener(_refreshLanguage);
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      Get.find<CategoryListController>().getCategoryList();
    });

    super.initState();
  }

  void _refreshLanguage() => setState(() {});

  @override
  void dispose() {
    AppLanguage.changes.removeListener(_refreshLanguage);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BottomNavController>(
        builder: (BottomNavController controller) {
      return PopScope<Object?>(
        canPop: controller.selectedIndex == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop || controller.selectedIndex == 0) return;
          if (controller.selectedIndex == 1) {
            controller.closeScanner();
          } else {
            controller.changeIndex(0);
          }
        },
        child: Scaffold(
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadowColor,
                  blurRadius: 18,
                  offset: Offset(0, -4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
              child: BottomNavigationBar(
                type: BottomNavigationBarType.fixed,
                elevation: 0,
                backgroundColor: AppColors.whiteColor,
                currentIndex: controller.selectedIndex,
                onTap: controller.changeIndex,

                selectedItemColor: AppColors.primaryColor,
                unselectedItemColor: AppColors.navMutedColor,
                iconSize: 22,

                selectedFontSize: 11,
                unselectedFontSize: 11,

                selectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontFamily: 'mn',
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w400,
                  fontFamily: 'mn',
                ),

                items: [
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.home_outlined),
                    activeIcon: const Icon(Icons.home_rounded),
                    label: 'Home'.tr,
                  ),

                  BottomNavigationBarItem(
                    icon: const Icon(Icons.qr_code_scanner_outlined),
                    activeIcon: const Icon(Icons.qr_code_scanner),
                    label: 'Scan'.tr,
                  ),

                  BottomNavigationBarItem(
                    icon: const Icon(Icons.calendar_month_outlined),
                    activeIcon: const Icon(Icons.calendar_month),
                    label: 'Doctors'.tr,
                  ),

                  BottomNavigationBarItem(
                    icon: const Icon(Icons.favorite_border_rounded),
                    activeIcon: const Icon(Icons.favorite_rounded),
                    label: 'Saved'.tr,
                  ),

                  BottomNavigationBarItem(
                    icon: const Icon(Icons.person_outline_rounded),
                    activeIcon: const Icon(Icons.person_rounded),
                    label: 'Profile'.tr,
                  ),
                ],
              ),
            ),
          ),
          body: KeyedSubtree(
            key: ValueKey(AppLanguage.current),
            child: controller.screens[controller.selectedIndex],
          ),
        ),
      );
    });
  }
}
