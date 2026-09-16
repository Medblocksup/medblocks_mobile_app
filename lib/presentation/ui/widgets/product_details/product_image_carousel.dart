import 'package:carousel_slider/carousel_slider.dart';
import 'package:medical_app/presentation/ui/utility/app_colors.dart';
import 'package:flutter/material.dart';

class ProductImageCarouselWidget extends StatefulWidget {
  final double height;
  final List<String> urls;

  const ProductImageCarouselWidget({
    super.key,
    required this.height,
    required this.urls,
  });

  @override
  State<ProductImageCarouselWidget> createState() =>
      _ProductImageCarouselWidgetState();
}

class _ProductImageCarouselWidgetState
    extends State<ProductImageCarouselWidget> {
  ValueNotifier<int> currentIndex = ValueNotifier(0);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            onPageChanged: (index, reason) {
              currentIndex.value = index;
            },
           // height: widget.height ?? 180,
           // viewportFraction: 1,
            autoPlay: widget.urls.length > 1,
            enableInfiniteScroll: widget.urls.length > 1,
          ),
          items: widget.urls.map((url) {
            return Builder(
              builder: (BuildContext context) {
                return Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(Icons.medication_outlined),
                );
              },
            );
          }).toList(),
        ),
        const SizedBox(
          height: 4,
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: ValueListenableBuilder(
            valueListenable: currentIndex,
            builder: (context, index, _) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int i = 0; i < widget.urls.length; i++)
                    Container(
                      height: 5,
                      width: 8,
                      margin: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color:
                            i == index ? AppColors.primaryColor : Colors.white,
                        border: Border.all(
                          color:
                              i == index ? AppColors.primaryColor : Colors.grey,
                        ),
                        borderRadius: BorderRadius.circular(30),
                      ),
                    )
                ],
              );
            },
          ),
        )
      ],
    );
  }
}
