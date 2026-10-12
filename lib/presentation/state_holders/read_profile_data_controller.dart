import 'package:get/get.dart';
import 'package:medical_app/data/models/profile.dart';
import 'package:medical_app/data/services/network_caller.dart';
import 'package:medical_app/data/utilities/urls.dart';

class ReadProfileDataController extends GetxController {
  bool _inProgress = false;
  bool get inProgress => _inProgress;

  String _msg = '';
  String get msg => _msg;

  Profile _profile = Profile();
  Profile get profile => _profile;

  Future<bool> readProfileData(String token) async {
    _inProgress = true;
    update();

    try {
      final response = await NetworkCaller().getRequest(Urls.readProfile, token: token);
      if (!response.isSuccess) {
        _msg = response.msg;
        return false;
      }
      _profile = Profile.fromJson(response.responseData);
      return true;
    } finally {
      _inProgress = false;
      update();
    }
  }
}
