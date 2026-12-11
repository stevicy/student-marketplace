import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/marketplace_item.dart';

class ItemPhoto extends StatelessWidget {
  const ItemPhoto({super.key, required this.item, this.radius = 12});

  final MarketplaceItem item;
  final double radius;

  @override
  Widget build(BuildContext context) {
    Widget image;
    if (item.imageBytes != null) {
      image = Image.memory(item.imageBytes!, fit: BoxFit.cover, width: double.infinity, height: double.infinity);
    } else if (item.imageAsset != null) {
      image = Image.asset(item.imageAsset!, fit: BoxFit.cover, width: double.infinity, height: double.infinity);
    } else {
      image = Center(child: Icon(
        item.category == 'Books' ? Icons.menu_book_outlined :
        item.category == 'Calculators' ? Icons.calculate_outlined :
        Icons.checkroom_outlined,
        color: AppColors.primary,
        size: 52,
      ));
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: ColoredBox(color: AppColors.lightGreen, child: SizedBox.expand(child: image)),
    );
  }
}
