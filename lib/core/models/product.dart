class Product {
  final String id;
  final String technicianId;
  final String name;
  final String category;
  final double price;
  final double? originalPrice;
  final int stock;
  final String? imageUrl;
  final bool isPublished;

  Product({
    required this.id,
    required this.technicianId,
    required this.name,
    required this.category,
    required this.price,
    this.originalPrice,
    required this.stock,
    this.imageUrl,
    required this.isPublished,
  });

  int get discountPercent {
    if (originalPrice == null || originalPrice! <= price) return 0;
    return (((originalPrice! - price) / originalPrice!) * 100).round();
  }

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'],
        technicianId: json['technician_id'],
        name: json['name'],
        category: json['category'],
        price: (json['price'] as num).toDouble(),
        originalPrice: (json['original_price'] as num?)?.toDouble(),
        stock: json['stock'],
        imageUrl: json['image_url'],
        isPublished: json['is_published'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'technician_id': technicianId,
        'name': name,
        'category': category,
        'price': price,
        'original_price': originalPrice,
        'stock': stock,
        'image_url': imageUrl,
        'is_published': isPublished,
      };
}