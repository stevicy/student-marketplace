import 'package:flutter/material.dart';
import '../../widgets/campusmart_drawer.dart';

import '../../core/theme/app_colors.dart';
import '../../data/auth_store.dart';
import '../../data/marketplace_store.dart';
import '../../models/marketplace_item.dart';
import '../../widgets/item_photo.dart';
import '../item_details/item_details_screen.dart';
import '../post_item/post_item_screen.dart';

class MyListingsScreen extends StatelessWidget {
  const MyListingsScreen({super.key});

  Future<void> _delete(BuildContext context, MarketplaceItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove listing?'),
        content: Text('Remove "${item.name}" from your local marketplace?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final ok = await MarketplaceStore.instance.removeItem(item);
    if (context.mounted && !ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Removed for this session, but could not save the change.'),
      ));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    drawer: const CampusMartDrawer(activePage: CampusMartPage.myListings),
        appBar: AppBar(title: const Text('My Listings')),
        body: AnimatedBuilder(
          animation: MarketplaceStore.instance,
          builder: (context, _) {
            final entries = MarketplaceStore.instance
                .listingsFor(AuthStore.instance.email);
            if (entries.isEmpty) {
              return Center(child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.inventory_2_outlined, size: 56,
                      color: AppColors.primary),
                  const SizedBox(height: 14),
                  const Text('No listings yet.', style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700,
                  )),
                  const SizedBox(height: 8),
                  const Text('Post your first item to see it here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.muted)),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const PostItemScreen())),
                    icon: const Icon(Icons.add),
                    label: const Text('Post an Item'),
                  ),
                ]),
              ));
            }
            return Center(child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView.separated(
                padding: const EdgeInsets.all(18),
                itemCount: entries.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = entries[index];
                  return Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(children: [
                      SizedBox(width: 78, height: 78,
                          child: ItemPhoto(item: item, radius: 10)),
                      const SizedBox(width: 12),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.name, maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 3),
                          Text(item.priceLabel, style: const TextStyle(
                              color: AppColors.primary, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          Wrap(spacing: 12, children: [
                            InkWell(
                              onTap: () => Navigator.push(context,
                                  MaterialPageRoute(builder: (_) =>
                                      ItemDetailsScreen(item: item))),
                              child: const Text('View', style: TextStyle(
                                  color: AppColors.primary)),
                            ),
                            InkWell(
                              onTap: () => _delete(context, item),
                              child: const Text('Remove', style: TextStyle(
                                  color: Colors.redAccent)),
                            ),
                          ]),
                        ],
                      )),
                    ]),
                  );
                },
              ),
            ));
          },
        ),
      );
}
