import 'package:get/get.dart';
import 'package:medical_app/data/models/create_profile_params.dart';
import 'package:medical_app/data/models/profile.dart';
import 'package:medical_app/data/services/network_caller.dart';
import 'package:medical_app/data/utilities/urls.dart';
import 'package:medical_app/presentation/state_holders/auth_controller.dart';

class CompleteProfileController extends GetxController {
  CompleteProfileController({NetworkCaller? network}) : _network = network ?? NetworkCaller();

  final NetworkCaller _network;
  bool _inProgress = false;
  bool get inProgress => _inProgress;
  String? _error;
  String? get error => _error;

  void clearError() => _error = null;

  Future<bool> completeProfile(String token, CreateProfileParams params) async {
    if (_inProgress) return false;
    _inProgress = true;
    _error = null;
    update();

    try {
      final response = await _network.postRequest(
        Urls.completeProfile,
        token: token,
        body: params.toJson(),
        redirectOnUnauthorized: false,
      );
      if (!response.isSuccess) {
        _error = response.statusCode == 401
            ? 'Your session expired. Go back and sign in again.'
            : response.msg;
        return false;
      }

      final profile = Profile.fromJson(response.responseData);
      if (profile.data == null) {
        _error = 'The server did not return the saved profile. Try again.';
        return false;
      }
      await Get.find<AuthController>().saveUserDetails(token, profile);
      return true;
    } catch (_) {
      _error = 'Could not finish saving your profile. Try again.';
      return false;
    } finally {
      _inProgress = false;
      update();
    }
  }
}
