import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:medical_app/data/models/product_model.dart';
import 'package:medical_app/data/utilities/urls.dart';
import 'package:medical_app/presentation/state_holders/wishlist_controller.dart';
import 'package:medical_app/presentation/ui/screen/coming_soon_screen.dart';
import 'package:medical_app/presentation/ui/screen/product_details_screen.dart';
import 'package:medical_app/presentation/ui/utility/app_colors.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.productModel, this.isWishProduct});

  final ProductModel productModel;
  final bool? isWishProduct;

  static double heightFor(BuildContext context) {
    final additionalTextHeight = MediaQuery.textScalerOf(context).scale(14) - 14;
    return 220 + math.max(0.0, additionalTextHeight) * 4;
  }

  @override
  Widget build(BuildContext context) {
    final id = productModel.id?.toInt();
    final isSaved = isWishProduct == true;
    final image = Urls.media(productModel.image);
    return SizedBox(
      width: 150,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: id == null ? null : () => Get.to(() => ProductDetailScreen(productId: id)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(4),
                      child: image.isEmpty
                          ? const Icon(Icons.medication_outlined)
                          : Image.network(
                              image,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Icon(Icons.medication_outlined),
                            ),
                    ),
                    if (id != null)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: IconButton(
                          tooltip: (isSaved ? 'Remove from saved' : 'Save product').tr,
                          style: IconButton.styleFrom(backgroundColor: Colors.white),
                          onPressed: () async {
                            final controller = Get.find<WishlistController>();
                            if (isSaved) {
                              await controller.deleteFromWishList(id);
                            } else {
                              await controller.addToWishList(id, context);
                            }
                          },
                          icon: Icon(
                            isSaved ? Icons.favorite : Icons.favorite_border_rounded,
                            color: AppColors.primaryColor,
                            size: 18,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (productModel.stock == 1 ? 'In stock' : 'Out of stock').tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      productModel.title ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '€ ${productModel.price ?? ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          tooltip: 'E-pharmacy'.tr,
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints.tightFor(width: 32, height: 36),
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.add_circle, color: AppColors.primaryColor, size: 20),
                          onPressed: () => Get.to(() => const ComingSoonScreen.pharmacy()),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
