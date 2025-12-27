import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer_model.dart';
import '../services/firestore_service.dart';

class CustomerRepository {
  final _db = FirestoreService.instance;

  Future<String> addCustomer(CustomerModel customer) async {
    final doc = _db.customers().doc(); // auto id
    final data = customer.toMap()..['customerId'] = doc.id;
    await doc.set(data);
    return doc.id;
  }

  Future<CustomerModel?> getCustomerById(String id) async {
    final doc = await _db.customers().doc(id).get();
    if (!doc.exists) return null;
    return CustomerModel.fromDoc(doc);
  }

  Future<List<CustomerModel>> getAllCustomers() async {
    final snap = await _db.customers().orderBy('createdAt', descending: true).get();
    return snap.docs.map(CustomerModel.fromDoc).toList();
  }

  Future<void> updateCustomer(CustomerModel customer) async {
    await _db.customers().doc(customer.customerId).update(customer.toMap());
  }

  /// Xóa customer - kiểm tra có đơn đang xử lý không
  Future<void> deleteCustomer(String customerId) async {
    final processingStatuses = ['pending', 'confirmed', 'processing', 'shipped'];
    final ordersSnap = await _db
        .orders()
        .where('customerId', isEqualTo: customerId)
        .where('status', whereIn: processingStatuses)
        .limit(1)
        .get();

    if (ordersSnap.docs.isNotEmpty) {
      throw Exception('Không thể xóa: customer đang có đơn hàng đang xử lý.');
    }

    await _db.customers().doc(customerId).delete();
  }

  Future<CustomerModel?> findByEmail(String email) async {
    final snap = await _db.customers().where('email', isEqualTo: email.trim()).limit(1).get();
    if (snap.docs.isEmpty) return null;
    return CustomerModel.fromDoc(snap.docs.first);
  }
}
