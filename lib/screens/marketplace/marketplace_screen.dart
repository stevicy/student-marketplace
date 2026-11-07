import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../data/sample_data.dart';
import '../../models/marketplace_item.dart';
import '../item_details/item_details_screen.dart';
import '../post_item/post_item_screen.dart';

class MarketplaceScreen extends StatefulWidget {
  final VoidCallback onOpenMessages;
  const MarketplaceScreen({super.key, required this.onOpenMessages});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final search = TextEditingController();
  String category = 'All';
  final categories = const ['All', 'Books', 'Uniforms', 'Calculators'];

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  IconData iconFor(String category) {
    switch (category) {
      case 'Books': return Icons.menu_book_outlined;
      case 'Uniforms': return Icons.checkroom_outlined;
      case 'Calculators': return Icons.calculate_outlined;
      default: return Icons.inventory_2_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = sampleItems.where((item) {
      final q = search.text.toLowerCase().trim();
      return (category == 'All' || item.category == category) &&
          (item.name.toLowerCase().contains(q) || item.category.toLowerCase().contains(q));
    }).toList();
    final width = MediaQuery.sizeOf(context).width;
    final columns = width > 1050 ? 3 : (width > 650 ? 2 : 1);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Image.asset(
                'assets/images/csucc_marketplace_icon.png',
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Campus Market',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'CSU Cabadbaran Campus',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.white70,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [IconButton(onPressed: widget.onOpenMessages, icon: const Icon(Icons.chat_bubble_outline)), const SizedBox(width: 8)],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Expanded(child: Text('Find what you need.', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.text))),
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PostItemScreen())),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Post an item'),
                ),
              ]),
              const SizedBox(height: 6),
              const Text('Buy, sell, and exchange with fellow students.', style: TextStyle(color: AppColors.muted)),
              const SizedBox(height: 20),
              TextField(
                controller: search,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(hintText: 'Search items...', prefixIcon: Icon(Icons.search)),
              ),
              const SizedBox(height: 14),
              Wrap(spacing: 8, children: categories.map((value) => ChoiceChip(
                label: Text(value),
                selected: category == value,
                showCheckmark: false,
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: category == value
                      ? Colors.white
                      : AppColors.muted,
                ),
                onSelected: (_) => setState(() => category = value),
              )).toList()),
              const SizedBox(height: 24),
              Row(children: [
                const Text('Recently listed', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                const Spacer(),
                Text('${items.length} items', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              ]),
              const SizedBox(height: 14),
              if (items.isEmpty)
                const Padding(padding: EdgeInsets.all(35), child: Center(child: Text('No items found.')))
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: columns == 1 ? 2.0 : 1.55,
                  ),
                  itemBuilder: (context, index) => _ItemCard(
                    item: items[index],
                    icon: iconFor(items[index].category),
                    onTap: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => ItemDetailsScreen(item: items[index], onMessageSeller: widget.onOpenMessages),
                    )),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  final MarketplaceItem item;
  final IconData icon;
  final VoidCallback onTap;
  const _ItemCard({required this.item, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border, width: 1.2,),),
        child: Row(children: [
          Container(
            width: 100,
            height: double.infinity,
            decoration: BoxDecoration(color: AppColors.lightGreen, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 42, color: AppColors.primary),
          ),
          const SizedBox(width: 13),
          Expanded(child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.category.toUpperCase(), style: const TextStyle(fontSize: 10, color: AppColors.muted, letterSpacing: .7)),
              const SizedBox(height: 5),
              Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              const SizedBox(height: 5),
              Text('₱${item.price}', style: const TextStyle(color: AppColors.primary, fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(item.condition, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
            ],
          )),
          const Icon(Icons.chevron_right, color: AppColors.muted),
        ]),
      ),
    ),
  );
}
