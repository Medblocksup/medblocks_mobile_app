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
  final List<Widget> screens = [
    const HomeScreen(),
    const ScannerScreen(),
    const ComingSoonScreen.doctors(),
    const WishListScreen(),
    const ProfileScreen(),
  ];

  void openScanner({bool barcode = false}) {
    screens[1] = ScannerScreen(startInBarcodeMode: barcode);
    changeIndex(1);
  }

  void changeIndex(int value) {
    if (value == 3 || value == 4) {
      if (Get.find<AuthController>().isTokenNotNull) {
        selectedIndex = value;
        update();
      } else {
        AuthController.goToLogIn();
      }
    } else {
      selectedIndex = value;
      update();
    }
  }
}
