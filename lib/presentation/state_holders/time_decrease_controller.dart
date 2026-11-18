import 'dart:async';

import 'package:get/get.dart';

class TimeDecreaseController extends GetxController {
  int currentSeconds = 120;
  bool get timeOver => currentSeconds == 0;
  Timer? _timer;

  void start() {
    stop();
    currentSeconds = 120;
    update();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      currentSeconds--;
      if (timeOver) timer.cancel();
      update();
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void onClose() {
    stop();
    super.onClose();
  }
}
