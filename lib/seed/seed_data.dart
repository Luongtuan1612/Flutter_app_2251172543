import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';

class SeedData {
  static final _db = FirestoreService.instance;

  static Future<void> runQuickSeed() async {
    // Seed customers (5)
    final customers = _db.customers();
    final products = _db.products();
    final orders = _db.orders();

    // Nếu đã có dữ liệu thì bỏ qua cho đỡ trùng
    final existing = await products.limit(1).get();
    if (existing.docs.isNotEmpty) return;

    // 1) Customers
    final customerIds = <String>[];
    for (int i = 1; i <= 5; i++) {
      final doc = customers.doc();
      customerIds.add(doc.id);
      await doc.set({
        'customerId': doc.id,
        'email': 'user$i@mail.com',
        'fullName': 'User $i',
        'phoneNumber': '09000000$i',
        'address': 'Street $i',
        'city': 'City $i',
        'postalCode': '7000$i',
        'createdAt': Timestamp.now(),
        'isActive': true,
      });
    }

    // 2) Products (15) chia category
    final cats = ['Electronics', 'Clothing', 'Food', 'Books', 'Toys'];
    final productIds = <String>[];

    for (int i = 1; i <= 15; i++) {
      final doc = products.doc();
      productIds.add(doc.id);
      final cat = cats[(i - 1) % cats.length];
      await doc.set({
        'productId': doc.id,
        'name': 'Product $i',
        'description': 'Mô tả cho sản phẩm $i ($cat)',
        'price': 10000.0 * i,
        'category': cat,
        'brand': 'Brand ${(i - 1) % 4 + 1}',
        'stock': (i % 4 == 0) ? 0 : (10 + i),
        'imageUrl': '',
        'rating': (i % 5 + 1).toDouble().clamp(0.0, 5.0),
        'reviewCount': i * 3,
        'isAvailable': true,
        'createdAt': Timestamp.now(),
      });
    }

    // 3) Orders (8) nhiều trạng thái
    final statuses = ['pending', 'confirmed', 'processing', 'shipped', 'delivered', 'cancelled'];
    for (int i = 1; i <= 8; i++) {
      final doc = orders.doc();
      final status = statuses[i % statuses.length];
      final cId = customerIds[(i - 1) % customerIds.length];

      final p1 = productIds[(i - 1) % productIds.length];
      final p2 = productIds[(i + 2) % productIds.length];

      // lấy price hiện tại từ products
      final p1Snap = await products.doc(p1).get();
      final p2Snap = await products.doc(p2).get();
      final p1Price = ((p1Snap.data()?['price'] ?? 0) as num).toDouble();
      final p2Price = ((p2Snap.data()?['price'] ?? 0) as num).toDouble();

      final items = [
        {'productId': p1, 'productName': p1Snap.data()?['name'] ?? 'P1', 'quantity': 1, 'price': p1Price, 'subtotal': p1Price},
        {'productId': p2, 'productName': p2Snap.data()?['name'] ?? 'P2', 'quantity': 2, 'price': p2Price, 'subtotal': p2Price * 2},
      ];

      final subtotal = items.fold<double>(0, (s, e) => s + ((e['subtotal'] ?? 0) as num).toDouble());
      const shippingFee = 30000.0;

      await doc.set({
        'orderId': doc.id,
        'customerId': cId,
        'items': items,
        'shippingFee': shippingFee,
        'total': subtotal + shippingFee,
        'orderDate': Timestamp.now(),
        'shippingAddress': 'Seed Address $i',
        'status': status,
        'paymentMethod': (i % 3 == 0) ? 'card' : 'cash',
        'paymentStatus': (status == 'delivered') ? 'paid' : 'pending',
        'notes': (i % 2 == 0) ? 'Ghi chú seed $i' : null,
      });
    }
  }
}
