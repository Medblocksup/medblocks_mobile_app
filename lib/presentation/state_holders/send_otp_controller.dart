import 'package:medical_app/data/models/network_response.dart';
import 'package:medical_app/data/services/network_caller.dart';
import 'package:medical_app/data/utilities/urls.dart';
import 'package:get/get.dart';

class SendOtpController extends GetxController {
  bool _inProgress = false;

  bool get inProgress => _inProgress;
  String _message = '';

  String get message => _message;
  bool localDelivery = false;

  Future<bool> sendOtp(String email) async {
    _inProgress = true;
    update();

    final NetworkResponse networkResponse =
        await NetworkCaller().postRequest(
          Urls.sendOtp,
          body: {'email': email},
          redirectOnUnauthorized: false,
        );
    _inProgress = false;

    if (networkResponse.isSuccess) {
      localDelivery = networkResponse.responseData['delivery'] == 'local_log';
      update();

      return true;
    } else {
      _message = networkResponse.msg;
      update();
      return false;
    }
  }
}
