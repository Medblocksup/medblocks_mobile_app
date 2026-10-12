import 'package:get/get.dart';
import 'package:medical_app/data/models/product_list_model.dart';
import 'package:medical_app/data/services/network_caller.dart';
import 'package:medical_app/data/utilities/urls.dart';

class ProductController extends GetxController {
  bool _inProgress = false;
  bool get inProgress => _inProgress;

  String? _error;
  String? get error => _error;

  ProductListModel _productListModel = ProductListModel();
  ProductListModel get productListModel => _productListModel;

  Future<bool> getProductListByCategory({required int categoryId}) =>
      _load(Urls.productByCategory(categoryId));

  Future<bool> getProductListByBrands({required int brandId}) =>
      _load(Urls.productByBrand(brandId));

  Future<bool> _load(String url) async {
    _inProgress = true;
    _error = null;
    _productListModel = ProductListModel();
    update();

    try {
      final response = await NetworkCaller().getRequest(url);
      if (!response.isSuccess) {
        _error = response.msg;
        return false;
      }
      _productListModel = ProductListModel.fromJson(response.responseData);
      return true;
    } finally {
      _inProgress = false;
      update();
    }
  }
}
