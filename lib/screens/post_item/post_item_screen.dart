
import 'package:flutter/material.dart';
import '../../widgets/campusmart_drawer.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../data/marketplace_store.dart';
import '../../data/marketplace_categories.dart';
import '../../data/auth_store.dart';
import '../../models/marketplace_item.dart';

class PostItemScreen extends StatefulWidget {
  const PostItemScreen({super.key});

  @override
  State<PostItemScreen> createState() => _PostItemScreenState();
}

class _PostItemScreenState extends State<PostItemScreen> {
  final _form = GlobalKey<FormState>();
  final _picker = ImagePicker();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _price = TextEditingController();

  Uint8List? _photo;
  String _category = 'Uniforms';
  String _condition = 'Used - Good';
  String _type = 'For Sale';
  bool _picking = false;
  bool _posting = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 72,
      );
      if (photo == null) return;
      final bytes = await photo.readAsBytes();
      if (!mounted) return;
      setState(() => _photo = bytes);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open your gallery. Try another photo.')),
      );
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _submit() async {
    if (!AuthStore.instance.canPost) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Only seller accounts can post items.')),
      );
      return;
    }
    if (_posting || !_form.currentState!.validate()) return;
    setState(() => _posting = true);
    final price = int.tryParse(_price.text.trim()) ?? 0;
    final entry = MarketplaceItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.text.trim(),
      category: _category,
      condition: _condition,
      seller: AuthStore.instance.displayName,
      sellerId: AuthStore.instance.email,
      description: _description.text.trim().isEmpty
          ? 'No description provided.'
          : _description.text.trim(),
      detail: 'Listing type: $_type',
      price: price,
      listingType: _type,
      imageBytes: _photo,
    );
    final saved = await MarketplaceStore.instance.addItem(entry);
    if (!mounted) return;
    Navigator.pop(context, saved);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    drawer: const CampusMartDrawer(activePage: CampusMartPage.postItem),
    appBar: AppBar(title: const Text('Post an Item')),
    body: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 680),
      child: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 30),
          children: [
            Align(
              alignment: Alignment.center,
              child: InkWell(
                onTap: _picking ? null : _pickPhoto,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 178,
                  height: 128,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: _photo != null
                      ? Stack(fit: StackFit.expand, children: [
                          Image.memory(_photo!, fit: BoxFit.cover),
                          Positioned(bottom: 0, left: 0, right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              color: Colors.black54,
                              child: const Text('Change Photo', textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 11, color: Colors.white)),
                            ),
                          ),
                        ])
                      : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          if (_picking) const CircularProgressIndicator()
                          else const Icon(Icons.add_photo_alternate_outlined,
                              size: 31, color: AppColors.primary),
                          const SizedBox(height: 7),
                          const Text('Add Photo', style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 12)),
                        ]),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const _Label('Item Name'),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(hintText: 'Enter item name'),
              textCapitalization: TextCapitalization.sentences,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter the item name.' : null,
            ),
            const SizedBox(height: 13),
            const _Label('Category'),
            DropdownButtonFormField<String>(
              initialValue: _category,
              isExpanded: true,
              decoration: const InputDecoration(),
              items: MarketplaceCategories.all.map((category) =>
                  DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  )).toList(),
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 13),
            const _Label('Description'),
            TextFormField(
              controller: _description,
              minLines: 2, maxLines: 4,
              decoration: const InputDecoration(hintText: 'Describe the item...'),
            ),
            const SizedBox(height: 13),
            const _Label('Price (₱)'),
            TextFormField(
              controller: _price,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(hintText: _type == 'For Exchange'
                  ? 'Optional for exchange' : 'Enter price'),
              validator: (value) {
                if (_type == 'For Exchange' && (value == null || value.trim().isEmpty)) {
                  return null;
                }
                final price = int.tryParse(value?.trim() ?? '');
                return price == null || price < 1 ? 'Enter a valid price.' : null;
              },
            ),
            const SizedBox(height: 13),
            const _Label('Condition'),
            DropdownButtonFormField<String>(
              initialValue: _condition,
              decoration: const InputDecoration(),
              items: const [
                DropdownMenuItem(value: 'New', child: Text('New')),
                DropdownMenuItem(value: 'Used - Like New', child: Text('Used - Like New')),
                DropdownMenuItem(value: 'Used - Good', child: Text('Used - Good')),
                DropdownMenuItem(value: 'Used - Fair', child: Text('Used - Fair')),
              ],
              onChanged: (value) { if (value != null) setState(() => _condition = value); },
            ),
            const SizedBox(height: 13),
            const _Label('Listing Type'),
            Wrap(spacing: 9, runSpacing: 6, children: [
              _TypeChip('For Sale', selected: _type == 'For Sale', onTap: () => setState(() => _type = 'For Sale')),
              _TypeChip('For Exchange', selected: _type == 'For Exchange', onTap: () => setState(() => _type = 'For Exchange')),
            ]),
          ],
        ),
      ),
    )),
    bottomNavigationBar: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 9, 18, 13),
        child: Center(heightFactor: 1, child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: SizedBox(height: 50, width: double.infinity,
            child: ElevatedButton(
              onPressed: _posting ? null : _submit,
              child: _posting
                  ? const SizedBox(width: 19, height: 19,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Post Item'),
            ),
          ),
        )),
      ),
    ),
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
  );
}

class _TypeChip extends StatelessWidget {
  const _TypeChip(this.text, {required this.selected, required this.onTap});
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(9),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9),
        color: selected ? AppColors.lightGreen : Colors.white,
        border: Border.all(color: selected ? AppColors.lightGreen : AppColors.border),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (selected) ...[
          const Icon(Icons.check, color: AppColors.primary, size: 16),
          const SizedBox(width: 7),
        ],
        Text(text, style: const TextStyle(fontSize: 12)),
      ]),
    ),
  );
}
