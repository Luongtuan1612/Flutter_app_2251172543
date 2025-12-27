import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  FirestoreService._();
  static final FirestoreService instance = FirestoreService._();

  final FirebaseFirestore db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> customers() => db.collection('customers');
  CollectionReference<Map<String, dynamic>> products() => db.collection('products');
  CollectionReference<Map<String, dynamic>> orders() => db.collection('orders');
}
