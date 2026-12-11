import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/auth_store.dart';
import '../../data/chat_store.dart';
import '../../models/marketplace_item.dart';
import '../../widgets/item_photo.dart';
import '../messages/messages_screen.dart';

class ItemDetailsScreen extends StatelessWidget {
  const ItemDetailsScreen({super.key, required this.item});
  final MarketplaceItem item;

  Future<void> _openChat(BuildContext context) async {
    final sellerId = item.sellerId == 'demo@campusmart.app'
        ? AuthStore.sellerEmail
        : (item.sellerId ?? AuthStore.sellerEmail);
    if (sellerId == AuthStore.instance.email) {
      await Navigator.push(context, MaterialPageRoute(
        builder: (_) => const MessagesScreen(),
      ));
      return;
    }
    final thread = await ChatStore.instance.openForItem(item);
    if (!context.mounted || thread == null) return;
    await Navigator.push(context, MaterialPageRoute(
      builder: (_) => MessagesScreen(conversationId: thread.id),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final sellerId = item.sellerId == 'demo@campusmart.app'
        ? AuthStore.sellerEmail
        : (item.sellerId ?? AuthStore.sellerEmail);
    final ownItem = sellerId == AuthStore.instance.email;
    return Scaffold(
      appBar: AppBar(title: const Text('Item Details')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
            children: [
              SizedBox(height: 238,
                  child: ItemPhoto(item: item, radius: 13)),
              const SizedBox(height: 20),
              Text(item.name, style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              )),
              const SizedBox(height: 4),
              Text(item.priceLabel, style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              )),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 5),
              _InfoRow(label: 'Category', value: item.category),
              _InfoRow(label: 'Size / Details',
                  value: item.detail.isEmpty ? 'Not specified' : item.detail),
              _InfoRow(label: 'Condition',
                  value: item.condition.replaceAll(' - ', ' · ')),
              _InfoRow(label: 'Seller', value: item.seller),
              const SizedBox(height: 18),
              const Text('Description', style: TextStyle(
                fontWeight: FontWeight.w800, fontSize: 16,
              )),
              const SizedBox(height: 7),
              Text(item.description, style: const TextStyle(
                color: AppColors.muted, height: 1.5, fontSize: 13,
              )),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 13),
          color: Colors.white,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: SizedBox(
                height: 50,
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _openChat(context),
                  icon: const Icon(Icons.chat_bubble_outline, size: 19),
                  label: Text(ownItem ? 'View Messages' : 'Message Seller'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 120, child: Text(label,
          style: const TextStyle(fontSize: 13, color: AppColors.muted))),
      Expanded(child: Text(value,
          style: const TextStyle(fontSize: 13,
              fontWeight: FontWeight.w700))),
    ]),
  );
}
