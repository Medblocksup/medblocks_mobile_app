import 'package:medical_app/presentation/state_holders/auth_controller.dart';
import 'package:medical_app/presentation/ui/screen/coming_soon_screen.dart';
import 'package:medical_app/presentation/ui/screen/home_screen.dart';
import 'package:medical_app/presentation/ui/screen/profile_screen.dart';
import 'package:medical_app/presentation/ui/screen/scanner_screen.dart';
import 'package:medical_app/presentation/ui/screen/wishlist_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class BottomNavController extends GetxController {
  int selectedIndex = 0;
  int _tabBeforeScanner = 0;

  late final List<Widget> screens = [
    const HomeScreen(),
    ScannerScreen(onBack: closeScanner),
    const ComingSoonScreen.doctors(),
    const WishListScreen(),
    const ProfileScreen(),
  ];

  void openScanner({bool barcode = false}) {
    screens[1] = ScannerScreen(
      startInBarcodeMode: barcode,
      onBack: closeScanner,
    );
    changeIndex(1);
  }

  void closeScanner() {
    if (selectedIndex != 1) return;
    changeIndex(_canOpenTab(_tabBeforeScanner) ? _tabBeforeScanner : 0);
  }

  bool _canOpenTab(int index) =>
      (index != 3 && index != 4) || Get.find<AuthController>().isTokenNotNull;

  void changeIndex(int value) {
    if (!_canOpenTab(value)) {
      AuthController.goToLogIn();
      return;
    }
    if (value == 1 && selectedIndex != 1) {
      _tabBeforeScanner = selectedIndex;
    }
    selectedIndex = value;
    update();
  }
}
