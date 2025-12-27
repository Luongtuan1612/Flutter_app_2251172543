import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../services/firestore_service.dart';

class ProductRepository {
  final _db = FirestoreService.instance;

  Future<String> addProduct(ProductModel product) async {
    final doc = _db.products().doc();
    final data = product.toMap()..['productId'] = doc.id;
    await doc.set(data);
    return doc.id;
  }

  Future<ProductModel?> getProductById(String id) async {
    final doc = await _db.products().doc(id).get();
    if (!doc.exists) return null;
    return ProductModel.fromDoc(doc);
  }

  Future<List<ProductModel>> getAllProducts() async {
    final snap = await _db.products().orderBy('createdAt', descending: true).get();
    return snap.docs.map(ProductModel.fromDoc).toList();
  }

  Stream<List<ProductModel>> streamAllProducts() {
    return _db.products().orderBy('createdAt', descending: true).snapshots().map(
          (snap) => snap.docs.map(ProductModel.fromDoc).toList(),
        );
  }

  /// Tìm kiếm: name/description/brand (lọc client-side để dễ đạt yêu cầu đề)
  Future<List<ProductModel>> searchProducts(String keyword) async {
    final all = await getAllProducts();
    final k = keyword.trim().toLowerCase();
    if (k.isEmpty) return all;
    return all.where((p) {
      return p.name.toLowerCase().contains(k) ||
          p.description.toLowerCase().contains(k) ||
          p.brand.toLowerCase().contains(k);
    }).toList();
  }

  Future<List<ProductModel>> filterByCategory(String category) async {
    final snap = await _db.products().where('category', isEqualTo: category).get();
    return snap.docs.map(ProductModel.fromDoc).toList();
  }

  Future<void> updateProduct(ProductModel product) async {
    await _db.products().doc(product.productId).update(product.toMap());
  }
}
