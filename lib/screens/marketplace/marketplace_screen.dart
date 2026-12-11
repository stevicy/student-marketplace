import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/marketplace_store.dart';
import '../../data/marketplace_categories.dart';
import '../../data/auth_store.dart';
import '../../models/marketplace_item.dart';
import '../../widgets/item_photo.dart';
import '../../widgets/campusmart_drawer.dart';
import '../../widgets/unread_messages_badge.dart';
import '../item_details/item_details_screen.dart';
import '../messages/messages_screen.dart';
import '../post_item/post_item_screen.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final _search = TextEditingController();
  String _category = 'All';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openMessages() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const MessagesScreen()),
      );

  Future<void> _openPost() async {
    if (!AuthStore.instance.canPost) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sign in as a seller to post an item.')),
      );
      return;
    }
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const PostItemScreen()),
    );
    if (!mounted || result == null) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(result ? 'Item posted successfully.' : 'Item posted for this session; local save was unavailable.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const CampusMartDrawer(activePage: CampusMartPage.marketplace),
      appBar: AppBar(
        titleSpacing: 0,
        leadingWidth: 44,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Image.asset(
                'assets/images/csucc_marketplace_icon.png',
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Campus Market',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkGreen,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Messages',
            onPressed: _openMessages,
            icon: const UnreadMessagesBadge(
              child: Icon(Icons.chat_bubble_outline, color: AppColors.darkGreen),
            ),
          ),
          const SizedBox(width: 10),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: AnimatedBuilder(
        animation: MarketplaceStore.instance,
        builder: (context, _) {
          final query = _search.text.trim().toLowerCase();
          final inventory = MarketplaceStore.instance.items;
          final listedCategories = inventory.map((item) => item.category).toSet();
          final visibleCategories = <String>[
            'All',
            ...MarketplaceCategories.all.where(listedCategories.contains),
            ...listedCategories.where((value) =>
                !MarketplaceCategories.all.contains(value)),
          ];
          // If the last item in the selected category was removed, show All.
          final selectedCategory = listedCategories.contains(_category)
              ? _category
              : 'All';
          final filtered = inventory.where((item) {
            final matchesCategory = selectedCategory == 'All' ||
                item.category == selectedCategory;
            final matchesQuery = item.name.toLowerCase().contains(query) ||
                item.category.toLowerCase().contains(query);
            return matchesCategory && matchesQuery;
          }).toList();

          return LayoutBuilder(builder: (context, constraints) {
            final wide = constraints.maxWidth >= 820;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1050),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
                  children: [
                    Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                      const Expanded(child: Text('Find what you\nneed.',
                          style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800,
                              height: 1.16, color: AppColors.text))),
                      OutlinedButton.icon(
                        onPressed: _openPost,
                        icon: const Icon(Icons.add, size: 17),
                        label: const Text('Post an Item', style: TextStyle(fontSize: 12)),
                      ),
                    ]),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                      textInputAction: TextInputAction.search,
                      decoration: const InputDecoration(
                        hintText: 'Search items...',
                        prefixIcon: Icon(Icons.search, color: AppColors.muted),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(children: [
                        for (final category in visibleCategories) ...[
                          _CategoryChip(
                            text: category,
                            selected: selectedCategory == category,
                            onTap: () => setState(() => _category = category),
                          ),
                          const SizedBox(width: 7),
                        ],
                      ]),
                    ),
                    const SizedBox(height: 27),
                    Row(children: [
                      const Text('Recently listed', style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      Text('${filtered.length} items', style: const TextStyle(
                          fontSize: 12, color: AppColors.muted)),
                    ]),
                    const SizedBox(height: 14),
                    if (filtered.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 60),
                        child: Center(child: Text('No items found.',
                            style: TextStyle(color: AppColors.muted))),
                      )
                    else if (wide)
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filtered.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          mainAxisExtent: 122,
                        ),
                        itemBuilder: (_, index) => _ProductCard(item: filtered[index]),
                      )
                    else
                      ...filtered.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _ProductCard(item: item),
                      )),
                  ],
                ),
              ),
            );
          });
        },
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 66,
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(children: [
            const Expanded(child: _BottomTab(
              icon: Icons.storefront_rounded,
              title: 'Marketplace',
              selected: true,
            )),
            Expanded(child: _BottomTab(
              icon: Icons.chat_bubble_outline,
              title: 'Messages',
              onTap: _openMessages,
            )),
          ]),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.text, required this.selected, required this.onTap});
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? AppColors.primary : AppColors.lightGreen,
    borderRadius: BorderRadius.circular(9),
    child: InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(9),
            border: Border.all(color: selected ? AppColors.primary : AppColors.border)),
        child: Text(text, style: TextStyle(
          color: selected ? Colors.white : AppColors.text,
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
        )),
      ),
    ),
  );
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.item});
  final MarketplaceItem item;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => ItemDetailsScreen(item: item))),
      child: Container(
        height: 122,
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(children: [
          SizedBox(width: 100, height: 102, child: ItemPhoto(item: item, radius: 10)),
          const SizedBox(width: 13),
          Expanded(child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.category, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted, fontSize: 11)),
              const SizedBox(height: 3),
              Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              const SizedBox(height: 3),
              Text(item.priceLabel, style: const TextStyle(
                  color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 3),
              Text(item.condition.replaceAll(' - ', ' · '),
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted, fontSize: 11)),
            ],
          )),
          const Icon(Icons.chevron_right, color: AppColors.muted, size: 20),
        ]),
      ),
    ),
  );
}

class _BottomTab extends StatelessWidget {
  const _BottomTab({required this.icon, required this.title, this.selected = false, this.onTap});
  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        width: 62,
        height: 28,
        decoration: BoxDecoration(
          color: selected ? AppColors.lightGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: title == 'Messages'
            ? UnreadMessagesBadge(
                child: Icon(icon,
                    color: selected ? AppColors.primary : AppColors.muted,
                    size: 21),
              )
            : Icon(icon,
                color: selected ? AppColors.primary : AppColors.muted,
                size: 21),
      ),
      const SizedBox(height: 3),
      Text(title, style: TextStyle(fontSize: 11,
          color: selected ? AppColors.darkGreen : AppColors.muted)),
    ]),
  );
}
