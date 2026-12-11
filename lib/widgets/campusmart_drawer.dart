import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../data/auth_store.dart';
import 'unread_messages_badge.dart';
import '../screens/account/my_listings_screen.dart';
import '../screens/account/seller_account_screen.dart';
import '../screens/messages/messages_screen.dart';
import '../screens/post_item/post_item_screen.dart';

enum CampusMartPage { marketplace, postItem, myListings, messages, account }

class CampusMartDrawer extends StatelessWidget {
  const CampusMartDrawer({
    super.key,
    this.activePage = CampusMartPage.marketplace,
  });

  final CampusMartPage activePage;

  void _open(BuildContext context, CampusMartPage page, Widget? screen) {
    final navigator = Navigator.of(context);
    Navigator.pop(context); // Close the drawer.
    if (activePage == page) return;

    // Keep navigation shallow instead of stacking repeated module pages.
    navigator.popUntil((route) => route.isFirst);
    if (screen != null) {
      navigator.push(MaterialPageRoute(builder: (_) => screen));
    }
  }

  Widget _menuTile(
    BuildContext context, {
    required CampusMartPage page,
    required IconData icon,
    required String label,
    Widget? screen,
    Widget? trailing,
  }) {
    final selected = activePage == page;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: ListTile(
        dense: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        selected: selected,
        selectedColor: AppColors.darkGreen,
        selectedTileColor: const Color(0xFFE9F4C8),
        hoverColor: const Color(0xFFF3F8DD),
        focusColor: const Color(0xFFF3F8DD),
        leading: Icon(
          icon,
          color: selected ? AppColors.darkGreen : AppColors.text,
        ),
        title: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.darkGreen : AppColors.text,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        trailing: trailing,
        onTap: () => _open(context, page, screen),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Drawer(
    width: 292,
    backgroundColor: Colors.white,
    child: SafeArea(
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 19, 20, 17),
          child: Row(children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.lightGreen,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.person_outline,
                  color: AppColors.primary, size: 27),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AuthStore.instance.displayName,
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(AuthStore.instance.email,
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                const SizedBox(height: 3),
                Text(AuthStore.instance.role,
                    style: const TextStyle(fontSize: 11, color: AppColors.primary)),
              ],
            )),
          ]),
        ),
        const Divider(height: 1, color: AppColors.border),
        const SizedBox(height: 9),
        _menuTile(
          context,
          page: CampusMartPage.marketplace,
          icon: Icons.storefront_outlined,
          label: 'Marketplace',
        ),
        if (AuthStore.instance.canPost) ...[
          _menuTile(
            context,
            page: CampusMartPage.postItem,
            icon: Icons.add_box_outlined,
            label: 'Post an Item',
            screen: const PostItemScreen(),
          ),
          _menuTile(
            context,
            page: CampusMartPage.myListings,
            icon: Icons.inventory_2_outlined,
            label: 'My Listings',
            screen: const MyListingsScreen(),
          ),
        ],
        _menuTile(
          context,
          page: CampusMartPage.messages,
          icon: Icons.chat_bubble_outline,
          label: 'Messages',
          trailing: const UnreadMessagesBadge(),
          screen: const MessagesScreen(),
        ),
        _menuTile(
          context,
          page: CampusMartPage.account,
          icon: Icons.account_circle_outlined,
          label: 'Account',
          screen: const SellerAccountScreen(),
        ),
        const Spacer(),
        const Divider(height: 1, color: AppColors.border),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
          child: SizedBox(
            height: 46,
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                // Return to the first route before updating authentication.
                final navigator = Navigator.of(context);
                navigator.pop(); // Close the drawer.
                navigator.popUntil((route) => route.isFirst);
                await AuthStore.instance.signOut();
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Sign Out'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ]),
    ),
  );
}
