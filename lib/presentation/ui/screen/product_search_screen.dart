import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../widgets/app_theme_data.dart';
import '../../../data/models/product_list_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/services/network_caller.dart';
import '../../../data/utilities/urls.dart';
import 'product_details_screen.dart';

class ProductSearchScreen extends StatefulWidget {
  const ProductSearchScreen({super.key});

  @override
  State<ProductSearchScreen> createState() => _ProductSearchScreenState();
}

class _ProductSearchScreenState extends State<ProductSearchScreen> {
  Future<List<ProductModel>>? _results;

  Future<List<ProductModel>> _search(String query) async {
    final response = await NetworkCaller().getRequest(Urls.searchProducts(query));
    if (!response.isSuccess) throw StateError('Product search failed');
    return ProductListModel.fromJson(response.responseData).productList ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: medicineAppBar('Search medicines'.tr),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              autofocus: true,
              maxLength: 100,
              textInputAction: TextInputAction.search,
              onSubmitted: (query) {
                final term = query.trim();
                setState(() => _results = term.isEmpty ? null : _search(term));
              },
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                labelText: 'Medicine name'.tr,
                counterText: '',
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<ProductModel>>(
              future: _results,
              builder: (context, snapshot) {
                if (_results == null) return const SizedBox.shrink();
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) return Center(child: Text('Search unavailable.'.tr));
                final products = snapshot.data ?? [];
                if (products.isEmpty) return Center(child: Text('No medicines found.'.tr));
                return ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (_, index) {
                    final product = products[index];
                    return ListTile(
                      title: Text(product.title ?? ''),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Get.to(() => ProductDetailScreen(productId: product.id!.toInt())),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
