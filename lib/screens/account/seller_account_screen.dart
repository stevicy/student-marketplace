import 'package:flutter/material.dart';
import '../../widgets/campusmart_drawer.dart';

import '../../core/theme/app_colors.dart';
import '../../data/auth_store.dart';
import '../../data/marketplace_store.dart';
import 'my_listings_screen.dart';

class SellerAccountScreen extends StatefulWidget {
  const SellerAccountScreen({super.key});

  @override
  State<SellerAccountScreen> createState() => _SellerAccountScreenState();
}

class _SellerAccountScreenState extends State<SellerAccountScreen> {
  late final TextEditingController _name = TextEditingController(
    text: AuthStore.instance.displayName,
  );
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || _name.text.trim().isEmpty) return;
    setState(() => _busy = true);
    final saved = await AuthStore.instance.updateName(_name.text);
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(saved ? 'Profile updated.' : 'Could not save profile.'),
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    drawer: const CampusMartDrawer(activePage: CampusMartPage.account),
    appBar: AppBar(title: const Text('Account')),
    body: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 600),
      child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Center(child: CircleAvatar(
            radius: 36,
            backgroundColor: AppColors.lightGreen,
            child: Text(AuthStore.instance.displayName.isEmpty
                ? 'U' : AuthStore.instance.displayName[0].toUpperCase(),
                style: const TextStyle(fontSize: 26,
                    fontWeight: FontWeight.w700, color: AppColors.primary)),
          )),
          const SizedBox(height: 12),
          Text(AuthStore.instance.email, textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 4),
          Text(AuthStore.instance.role, textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.primary)),
          const SizedBox(height: 28),
          const Text('Display Name', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 9),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(hintText: 'Enter display name'),
          ),
          const SizedBox(height: 14),
          SizedBox(height: 48, child: ElevatedButton(
            onPressed: _busy ? null : _save,
            child: const Text('Save Profile'),
          )),
          if (AuthStore.instance.canPost) ...[
            const SizedBox(height: 20),
            AnimatedBuilder(
              animation: MarketplaceStore.instance,
              builder: (context, _) => ListTile(
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: AppColors.border),
                  borderRadius: BorderRadius.circular(12),
                ),
                leading: const Icon(Icons.inventory_2_outlined,
                    color: AppColors.primary),
                title: const Text('My Listings'),
                subtitle: Text(
                    '${MarketplaceStore.instance.listingsFor(AuthStore.instance.email).length} posted items'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const MyListingsScreen())),
              ),
            ),
          ],
        ],
      ),
    )),
  );
}
