import 'package:get/get.dart';
import 'package:medical_app/data/services/network_caller.dart';
import 'package:medical_app/data/utilities/urls.dart';
import 'package:medical_app/presentation/state_holders/auth_controller.dart';
import 'package:medical_app/presentation/state_holders/read_profile_data_controller.dart';

class VerifyOtpController extends GetxController {
  bool _inProgress = false;
  bool get inProgress => _inProgress;

  String _msg = '';
  String get msg => _msg;

  bool _shouldNavigateCompleteProfile = false;
  bool get shouldNavigateCompleteProfile => _shouldNavigateCompleteProfile;

  String _token = '';
  String get token => _token;
  String? _verifiedEmail;
  String? _verifiedCode;

  Future<bool> verifyOTP(String email, String otp) async {
    _inProgress = true;
    update();

    try {
      final normalizedEmail = email.trim().toLowerCase();
      if (_verifiedEmail != normalizedEmail || _verifiedCode != otp) {
        final response = await NetworkCaller().postRequest(
          Urls.verifyOtp,
          body: {'email': normalizedEmail, 'code': otp},
          redirectOnUnauthorized: false,
        );
        if (!response.isSuccess) {
          _msg = response.msg;
          return false;
        }
        _token = response.responseData['data'] as String;
        _verifiedEmail = normalizedEmail;
        _verifiedCode = otp;
      }

      final profiles = Get.find<ReadProfileDataController>();
      if (!await profiles.readProfileData(_token)) {
        _msg = profiles.msg;
        return false;
      }
      _shouldNavigateCompleteProfile = profiles.profile.data == null;
      if (!_shouldNavigateCompleteProfile) {
        await Get.find<AuthController>().saveUserDetails(_token, profiles.profile);
      }
      _verifiedEmail = null;
      _verifiedCode = null;
      return true;
    } finally {
      _inProgress = false;
      update();
    }
  }
}
