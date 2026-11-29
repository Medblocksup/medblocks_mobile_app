import 'package:medical_app/data/models/product_details_data.dart';
import 'package:medical_app/presentation/state_holders/product_details_controller.dart';
import 'package:medical_app/presentation/ui/utility/app_colors.dart';
import 'package:medical_app/presentation/ui/widgets/product_details/product_image_carousel.dart';
import 'package:medical_app/presentation/ui/widgets/product_details/review_and_rating.dart';
import 'package:medical_app/presentation/ui/widgets/shimmer_effect/shimmer_product_details.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../state_holders/wishlist_controller.dart';
import 'coming_soon_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  @override
  void initState() {
    Get.find<ProductDetailsController>().getProductDetails(widget.productId);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: AppBar(
        backgroundColor: AppColors.whiteColor,
        surfaceTintColor: AppColors.whiteColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: IconButton(
            onPressed: () => Get.back(),
            icon: Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: AppColors.whiteColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.outlineColor,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.textColor.withValues(alpha: .05),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  )
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: AppColors.textColor,
              ),
            ),
          ),
        ),
        title: Text(
          "Product Details".tr,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.textColor,
            fontFamily: "mn",
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.whiteColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.outlineColor,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.textColor.withValues(alpha: .05),
                    blurRadius: 10,
                  )
                ],
              ),
              child: IconButton(
                onPressed: () async {
                  await Get.find<WishlistController>().addToWishList(
                    widget.productId,
                    context,
                  );
                },
                icon: const Icon(
                  Icons.favorite_border_rounded,
                  size: 22,
                  color: AppColors.primaryColor,
                ),
              ),
            ),
          ),
        ],
      ),
      body: GetBuilder<ProductDetailsController>(builder: (controller) {
        final data = controller.productDetailsModel.data;

        if (controller.inProgress) {
          return SimmerProductDetails();
        }
        if (data == null || data.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text((controller.error ?? 'Product details are unavailable.').tr),
                TextButton(
                  onPressed: () => controller.getProductDetails(widget.productId),
                  child: Text('Try again'.tr),
                ),
              ],
            ),
          );
        }
        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color:  AppColors.whiteColor,
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.textColor.withValues(alpha: .06),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          )
                        ],
                      ),
                      child: ProductImageCarouselWidget(
                        height: Get.height * .32,
                        urls: [
                          getImage(controller.productDetailsData.product?.image),
                        ],
                      ),
                    ),
                    productDetailsBody(controller.productDetailsData),
                  ],
                ),
              ),
            ),
            priceAndCartSection(
                controller.productDetailsData.product?.price ?? '0'),
          ],
        );
      }),
    );
  }

  Padding productDetailsBody(ProductDetailsDataModel productDetails) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  productDetails.product?.title ?? "",
                  style: const TextStyle(
                    fontSize: 24,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textColor,
                    fontFamily: "mn",
                    overflow: TextOverflow.clip
                  ),
                ),
              ),
              // const SizedBox(width: 16),

            ],
          ),
          const SizedBox(height: 16),
          reviewAndRatingRow(
            double.parse(productDetails.product?.star.toString() ?? "0"),
            int.parse(productDetails.productId.toString()),
            context,
          ),
          const SizedBox(height: 12),
          descriptionCard(productDetails),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Container priceAndCartSection(String price) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.textColor.withValues(alpha: .08),
            blurRadius: 25,
            offset: const Offset(0, -5),
          )
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Price".tr,
                  style: const TextStyle(
                    color: AppColors.mutedColor,
                    fontFamily: "mn",
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "€ $price",
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: SizedBox(
                height: 58,
                child: FilledButton.icon(
                  onPressed: () => Get.to(() => const ComingSoonScreen.pharmacy()),
                  icon: const Icon(Icons.shopping_cart_outlined),
                  label: Text('Coming soon'.tr),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color getColorFromString(String colorCode) {
    String code = colorCode.toLowerCase();
    if (code == 'red') {
      return Colors.red;
    }
    if (code == 'black') {
      return Colors.black;
    }
    if (code == 'green') {
      return Colors.green;
    }
    if (code == 'blue') {
      return Colors.blue;
    } else {
      return Colors.white;
    }
  }

  Widget descriptionCard(ProductDetailsDataModel productDetails) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.textColor.withValues(alpha: .05),
            blurRadius: 20,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Product Description".tr,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              fontFamily: "mn",
            ),
          ),
          const SizedBox(height: 18),
          Text(
            productDetails.product?.shortDes ?? "",
            style: const TextStyle(
              fontSize: 15,
              height: 1.7,
              color: AppColors.mutedColor,
              fontFamily: "mn",
            ),
          ),
        ],
      ),
    );
  }
}

// marge de défilement sur la fiche produit
