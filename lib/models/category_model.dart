class CategoryModel {
  final String id;
  final String name;
  final String imageUrl;
  final int order;
  final bool visible;

  CategoryModel({
    required this.id,
    required this.name,
    this.imageUrl = '',
    this.order = 0,
    this.visible = true,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json, String id) {
    return CategoryModel(
      id: id,
      name: json['name'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      order: json['order'] ?? 0,
      visible: json['visible'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'imageUrl': imageUrl,
      'order': order,
      'visible': visible,
    };
  }

  CategoryModel copyWith({
    String? id,
    String? name,
    String? imageUrl,
    int? order,
    bool? visible,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      order: order ?? this.order,
      visible: visible ?? this.visible,
    );
  }
}
