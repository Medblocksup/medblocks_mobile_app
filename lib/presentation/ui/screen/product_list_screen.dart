import 'package:medical_app/data/models/product_list_model.dart';
import 'package:medical_app/presentation/state_holders/product_controller.dart';
import 'package:medical_app/presentation/ui/widgets/product_card.dart';
import 'package:medical_app/presentation/ui/widgets/shimmer_effect/shimmer_product_list_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:medical_app/presentation/ui/utility/app_colors.dart';

class ProductListScreen extends StatefulWidget {
  final String? category;
  final int? categoryId;
  final int? brandId;
  final ProductListModel? productListModel;

  const ProductListScreen({
    super.key,
    this.category,
    this.productListModel,
    this.categoryId,
    this.brandId,
  });

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  bool get loadsProducts => widget.categoryId != null || widget.brandId != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final categoryId = widget.categoryId;
    final brandId = widget.brandId;
    if (categoryId != null) {
      Get.find<ProductController>().getProductListByCategory(categoryId: categoryId);
    } else if (brandId != null) {
      Get.find<ProductController>().getProductListByBrands(brandId: brandId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          widget.category ?? 'Products'.tr,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textColor,
            height: 1.35,
            fontFamily: "mn",
          ),
        ),


      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: GetBuilder<ProductController>(builder: (controller) {
          if (loadsProducts && controller.inProgress) {
            return const ShimmerProductListGridView();
          }
          final products = (loadsProducts ? controller.productListModel : widget.productListModel)
                  ?.productList ?? [];
          if (products.isEmpty) {
            final error = loadsProducts ? controller.error : null;
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text((error ?? 'No products available.').tr),
                  if (error != null) TextButton(onPressed: _load, child: Text('Try again'.tr)),
                ],
              ),
            );
          }
          return GridView.builder(
            itemCount: products.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisExtent: ProductCard.heightFor(context),
              mainAxisSpacing: 4,
              crossAxisSpacing: 5,
            ),
            itemBuilder: (_, index) => ProductCard(productModel: products[index]),
          );
        }),
      ),
    );
  }
}

// état vide quand la recherche ne renvoie rien
