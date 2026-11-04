import 'package:get/get.dart';
import 'package:medical_app/data/models/category_list_model.dart';
import 'package:medical_app/data/services/network_caller.dart';
import 'package:medical_app/data/utilities/urls.dart';

class CategoryListController extends GetxController {
  bool _inProgress = false;
  bool get inProgress => _inProgress;

  String? _error;
  String? get error => _error;

  CategoryListModel _categoryListModel = CategoryListModel();
  CategoryListModel get categoryListModel => _categoryListModel;

  Future<bool> getCategoryList() async {
    if (_inProgress) return false;
    _inProgress = true;
    _error = null;
    update();

    try {
      final response = await NetworkCaller().getRequest(Urls.category);
      if (!response.isSuccess) {
        _error = response.msg;
        return false;
      }
      _categoryListModel = CategoryListModel.fromJson(response.responseData);
      return true;
    } finally {
      _inProgress = false;
      update();
    }
  }
}
