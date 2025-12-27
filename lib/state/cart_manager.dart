import 'package:flutter/foundation.dart';

import '../models/order_model.dart';
import '../models/product_model.dart';

class CartLine {
  /// key ổn định dùng để nhận diện dòng trong giỏ
  final String keyId;

  final ProductModel product;
  int quantity;

  CartLine({
    required this.keyId,
    required this.product,
    required this.quantity,
  });

  double get subtotal => product.price * quantity;

  OrderItem toOrderItem() => OrderItem(
        productId: product.productId,
        productName: product.name,
        quantity: quantity,
        price: product.price,
        subtotal: subtotal,
      );
}

class CartManager extends ChangeNotifier {
  CartManager._();
  static final CartManager instance = CartManager._();

  final List<CartLine> _items = [];

  List<CartLine> get items => List.unmodifiable(_items);

  /// Tổng số lượng món (badge giỏ hàng)
  int get totalQuantity => _items.fold<int>(0, (s, e) => s + e.quantity);

  double get subtotal => _items.fold<double>(0.0, (s, e) => s + e.subtotal);

  /// Tạo key ổn định cho sản phẩm.
  /// Nếu productId bị rỗng/null từ Firestore, ta fallback sang "name_price"
  /// để giỏ hàng vẫn hoạt động và không bị "bấm không được".
  String _makeKey(ProductModel p) {
    final id = p.productId.trim();
    if (id.isNotEmpty) return id;
    return '${p.name.trim()}_${p.price.toStringAsFixed(0)}';
  }

  void add(ProductModel product, {int quantity = 1}) {
    if (quantity <= 0) return;

    final key = _makeKey(product);
    final idx = _items.indexWhere((e) => e.keyId == key);

    if (idx >= 0) {
      _items[idx].quantity += quantity;
    } else {
      _items.add(CartLine(keyId: key, product: product, quantity: quantity));
    }

    notifyListeners();
  }

  void increaseByKey(String keyId) {
    final idx = _items.indexWhere((e) => e.keyId == keyId);
    if (idx < 0) return;
    _items[idx].quantity += 1;
    notifyListeners();
  }

  void decreaseByKey(String keyId) {
    final idx = _items.indexWhere((e) => e.keyId == keyId);
    if (idx < 0) return;

    _items[idx].quantity -= 1;
    if (_items[idx].quantity <= 0) {
      _items.removeAt(idx);
    }

    notifyListeners();
  }

  void removeByKey(String keyId) {
    _items.removeWhere((e) => e.keyId == keyId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  List<OrderItem> toOrderItems() => _items.map((e) => e.toOrderItem()).toList();
}
