import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:medical_app/presentation/state_holders/category_list_controller.dart';
import 'package:medical_app/presentation/ui/widgets/category_item_widget.dart';
import 'package:medical_app/presentation/ui/widgets/shimmer_effect/shimmer_category_list.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Get.find<CategoryListController>().getCategoryList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text('Categories')),
      body: GetBuilder<CategoryListController>(builder: (controller) {
        final categories = controller.categoryListModel.categoryList ?? [];
        if (categories.isEmpty && controller.inProgress) {
          return const ShimmerCategoryGridView();
        }

        final error = controller.error;
        return RefreshIndicator(
          onRefresh: () async {
            await controller.getCategoryList();
          },
          child: categories.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(24),
                  children: [
                    Text(error ?? 'No categories available.', textAlign: TextAlign.center),
                    if (error != null)
                      TextButton(
                        onPressed: controller.getCategoryList,
                        child: const Text('Try again'),
                      ),
                  ],
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: categories.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: .75,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemBuilder: (_, index) => CategoryItem(category: categories[index]),
                ),
        );
      }),
    );
  }
}
