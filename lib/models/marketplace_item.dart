import 'dart:convert';
import 'dart:typed_data';

class MarketplaceItem {
  final String name;
  final String category;
  final String condition;
  final String seller;
  final String description;
  final String detail;
  final int price;
  final String listingType;
  final String? imageAsset;
  final String? sellerId;
  final String? id;
  final Uint8List? imageBytes;

  const MarketplaceItem({
    required this.name,
    required this.category,
    required this.condition,
    required this.seller,
    required this.description,
    required this.detail,
    required this.price,
    this.listingType = 'For Sale',
    this.imageAsset,
    this.sellerId,
    this.id,
    this.imageBytes,
  });

  String get priceLabel =>
      listingType == 'For Exchange' && price == 0 ? 'For Exchange' : '₱$price';

  Map<String, dynamic> toJson() => {
        'name': name,
        'category': category,
        'condition': condition,
        'seller': seller,
        'description': description,
        'detail': detail,
        'price': price,
        'listingType': listingType,
        'sellerId': sellerId,
        'id': id,
        'imageBytes': imageBytes == null ? null : base64Encode(imageBytes!),
      };

  factory MarketplaceItem.fromJson(Map<String, dynamic> json) {
    final photo = json['imageBytes'] as String?;
    return MarketplaceItem(
      name: json['name'] as String? ?? 'Untitled item',
      category: json['category'] as String? ?? 'Books',
      condition: json['condition'] as String? ?? 'Used - Good',
      seller: json['seller'] as String? ?? 'You',
      description: json['description'] as String? ?? '',
      detail: json['detail'] as String? ?? '',
      price: (json['price'] as num?)?.toInt() ?? 0,
      listingType: json['listingType'] as String? ?? 'For Sale',
      sellerId: json['sellerId'] as String?,
      id: json['id'] as String?,
      imageBytes: photo == null ? null : base64Decode(photo),
    );
  }
}
