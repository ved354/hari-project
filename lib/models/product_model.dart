import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String id;
  final String name;
  final String categoryId;
  final double price;
  final double discountPrice;
  final List<String> imageUrls;
  final String fabric;
  final String occasion;
  final String colour;
  final String careInstructions;
  final String length;
  final List<String> tags;
  final int stock;
  final bool available;
  final int soldCount;
  final int views;
  final double avgRating;
  final bool deleted;
  final DateTime? deletedAt;
  final DateTime createdAt;

  ProductModel({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.price,
    this.discountPrice = 0,
    this.imageUrls = const [],
    this.fabric = '',
    this.occasion = '',
    this.colour = '',
    this.careInstructions = '',
    this.length = '',
    this.tags = const [],
    this.stock = 0,
    this.available = true,
    this.soldCount = 0,
    this.views = 0,
    this.avgRating = 0.0,
    this.deleted = false,
    this.deletedAt,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory ProductModel.fromJson(Map<String, dynamic> json, String id) {
    return ProductModel(
      id: id,
      name: json['name'] ?? '',
      categoryId: json['categoryId'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      discountPrice: (json['discountPrice'] ?? 0).toDouble(),
      imageUrls: List<String>.from(json['imageUrls'] ?? []),
      fabric: json['fabric'] ?? '',
      occasion: json['occasion'] ?? '',
      colour: json['colour'] ?? '',
      careInstructions: json['careInstructions'] ?? '',
      length: json['length'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      stock: json['stock'] ?? 0,
      available: json['available'] ?? true,
      soldCount: json['soldCount'] ?? 0,
      views: json['views'] ?? 0,
      avgRating: (json['avgRating'] ?? 0.0).toDouble(),
      deleted: json['deleted'] ?? false,
      deletedAt: json['deletedAt'] != null
          ? (json['deletedAt'] as Timestamp).toDate()
          : null,
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'categoryId': categoryId,
      'price': price,
      'discountPrice': discountPrice,
      'imageUrls': imageUrls,
      'fabric': fabric,
      'occasion': occasion,
      'colour': colour,
      'careInstructions': careInstructions,
      'length': length,
      'tags': tags,
      'stock': stock,
      'available': available,
      'soldCount': soldCount,
      'views': views,
      'avgRating': avgRating,
      'deleted': deleted,
      'deletedAt': deletedAt != null ? Timestamp.fromDate(deletedAt!) : null,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  ProductModel copyWith({
    String? id,
    String? name,
    String? categoryId,
    double? price,
    double? discountPrice,
    List<String>? imageUrls,
    String? fabric,
    String? occasion,
    String? colour,
    String? careInstructions,
    String? length,
    List<String>? tags,
    int? stock,
    bool? available,
    int? soldCount,
    int? views,
    double? avgRating,
    bool? deleted,
    DateTime? deletedAt,
    DateTime? createdAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      price: price ?? this.price,
      discountPrice: discountPrice ?? this.discountPrice,
      imageUrls: imageUrls ?? this.imageUrls,
      fabric: fabric ?? this.fabric,
      occasion: occasion ?? this.occasion,
      colour: colour ?? this.colour,
      careInstructions: careInstructions ?? this.careInstructions,
      length: length ?? this.length,
      tags: tags ?? this.tags,
      stock: stock ?? this.stock,
      available: available ?? this.available,
      soldCount: soldCount ?? this.soldCount,
      views: views ?? this.views,
      avgRating: avgRating ?? this.avgRating,
      deleted: deleted ?? this.deleted,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Effective display price (discount or original)
  double get effectivePrice => discountPrice > 0 ? discountPrice : price;

  /// Whether the product has a discount
  bool get hasDiscount => discountPrice > 0 && discountPrice < price;

  /// Discount percentage
  int get discountPercent =>
      hasDiscount ? (((price - discountPrice) / price) * 100).round() : 0;
}
