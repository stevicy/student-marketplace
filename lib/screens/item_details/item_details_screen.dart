import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/marketplace_item.dart';

class ItemDetailsScreen extends StatelessWidget {
  final MarketplaceItem item;
  final VoidCallback onMessageSeller;
  const ItemDetailsScreen({super.key, required this.item, required this.onMessageSeller});

  IconData get itemIcon {
    switch (item.category) {
      case 'Books': return Icons.menu_book_outlined;
      case 'Uniforms': return Icons.checkroom_outlined;
      case 'Calculators': return Icons.calculate_outlined;
      default: return Icons.inventory_2_outlined;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Item Details')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(padding: const EdgeInsets.all(20), children: [
          Container(
            height: 270,
            decoration: BoxDecoration(color: AppColors.lightGreen, borderRadius: BorderRadius.circular(16)),
            child: Icon(itemIcon, size: 100, color: AppColors.primary),
          ),
          const SizedBox(height: 22),
          Text(item.name, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w700)),
          const SizedBox(height: 5),
          Text('₱${item.price}', style: const TextStyle(color: AppColors.primary, fontSize: 24, fontWeight: FontWeight.w700)),
          const Divider(height: 30),
          _InfoRow(label: 'Category', value: item.category),
          _InfoRow(label: 'Size / Details', value: item.detail),
          _InfoRow(label: 'Condition', value: item.condition),
          _InfoRow(label: 'Seller', value: item.seller),
          const SizedBox(height: 15),
          const Text('Description', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 7),
          Text(item.description, style: const TextStyle(color: AppColors.muted, height: 1.5)),
          const SizedBox(height: 24),
          SizedBox(height: 50, child: ElevatedButton.icon(
            onPressed: () { Navigator.pop(context); onMessageSeller(); },
            icon: const Icon(Icons.chat_bubble_outline),
            label: const Text('Message Seller'),
          )),
        ]),
      ),
    ),
  );
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  const _InfoRow({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(children: [
      SizedBox(width: 125, child: Text(label, style: const TextStyle(color: AppColors.muted))),
      Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
    ]),
  );
}
