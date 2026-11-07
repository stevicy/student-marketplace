import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class PostItemScreen extends StatefulWidget {
  const PostItemScreen({super.key});
  @override
  State<PostItemScreen> createState() => _PostItemScreenState();
}

class _PostItemScreenState extends State<PostItemScreen> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final description = TextEditingController();
  final price = TextEditingController();
  String condition = 'Used - Good';
  String type = 'For Sale';

  @override
  void dispose() {
    name.dispose();
    description.dispose();
    price.dispose();
    super.dispose();
  }

  void submit() {
    if (!formKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Prototype only: item form completed.')),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Post an Item')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: Form(
          key: formKey,
          child: ListView(padding: const EdgeInsets.all(20), children: [
            Center(child: Container(
              width: 170, height: 125,
              decoration: BoxDecoration(color: AppColors.lightGreen, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
              child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.add_photo_alternate_outlined, size: 34, color: AppColors.primary),
                SizedBox(height: 8),
                Text('Add Photo', style: TextStyle(color: AppColors.darkGreen, fontWeight: FontWeight.w600)),
              ]),
            )),
            const SizedBox(height: 22),
            const _Label('Item Name'),
            TextFormField(controller: name, decoration: const InputDecoration(hintText: 'Enter item name'), validator: (v) => v == null || v.trim().isEmpty ? 'Enter item name.' : null),
            const SizedBox(height: 15),
            const _Label('Description'),
            TextFormField(controller: description, minLines: 3, maxLines: 4, decoration: const InputDecoration(hintText: 'Describe the item...')),
            const SizedBox(height: 15),
            const _Label('Price (₱)'),
            TextFormField(controller: price, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Enter price'), validator: (v) => v == null || int.tryParse(v.trim()) == null ? 'Enter a valid price.' : null),
            const SizedBox(height: 15),
            const _Label('Condition'),
            DropdownButtonFormField<String>(
              initialValue: condition,
              items: const [
                DropdownMenuItem(value: 'New', child: Text('New')),
                DropdownMenuItem(value: 'Used - Like New', child: Text('Used - Like New')),
                DropdownMenuItem(value: 'Used - Good', child: Text('Used - Good')),
                DropdownMenuItem(value: 'Used - Fair', child: Text('Used - Fair')),
              ],
              onChanged: (v) { if (v != null) setState(() => condition = v); },
            ),
            const SizedBox(height: 17),
            const _Label('Listing Type'),
            Wrap(spacing: 10, children: [
              ChoiceChip(label: const Text('For Sale'), selected: type == 'For Sale', onSelected: (_) => setState(() => type = 'For Sale')),
              ChoiceChip(label: const Text('For Exchange'), selected: type == 'For Exchange', onSelected: (_) => setState(() => type = 'For Exchange')),
            ]),
            const SizedBox(height: 25),
            SizedBox(height: 50, child: ElevatedButton(onPressed: submit, child: const Text('Post Item'))),
          ]),
        ),
      ),
    ),
  );
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.text,
      ),
    ),
  );
}
