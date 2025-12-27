import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String productId; // doc id
  final String name;
  final String description;
  final double price;
  final String category; // Electronics/Clothing/Food/Books/Toys
  final String brand;
  final int stock;
  final String imageUrl;
  final double rating;
  final int reviewCount;
  final bool isAvailable;
  final Timestamp createdAt;

  ProductModel({
    required this.productId,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.brand,
    required this.stock,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
    required this.isAvailable,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'name': name,
        'description': description,
        'price': price,
        'category': category,
        'brand': brand,
        'stock': stock,
        'imageUrl': imageUrl,
        'rating': rating,
        'reviewCount': reviewCount,
        'isAvailable': isAvailable,
        'createdAt': createdAt,
      };

  factory ProductModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return ProductModel(
      productId: doc.id,
      name: (data['name'] ?? '') as String,
      description: (data['description'] ?? '') as String,
      price: ((data['price'] ?? 0) as num).toDouble(),
      category: (data['category'] ?? '') as String,
      brand: (data['brand'] ?? '') as String,
      stock: (data['stock'] ?? 0) as int,
      imageUrl: (data['imageUrl'] ?? '') as String,
      rating: ((data['rating'] ?? 0) as num).toDouble(),
      reviewCount: (data['reviewCount'] ?? 0) as int,
      isAvailable: (data['isAvailable'] ?? true) as bool,
      createdAt: (data['createdAt'] ?? Timestamp.now()) as Timestamp,
    );
  }
}
