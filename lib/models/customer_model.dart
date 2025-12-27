import 'package:cloud_firestore/cloud_firestore.dart';

class CustomerModel {
  final String customerId; // doc id
  final String email;
  final String fullName;
  final String phoneNumber;
  final String address;
  final String city;
  final String postalCode;
  final Timestamp createdAt;
  final bool isActive;

  CustomerModel({
    required this.customerId,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    required this.address,
    required this.city,
    required this.postalCode,
    required this.createdAt,
    required this.isActive,
  });

  Map<String, dynamic> toMap() => {
        'customerId': customerId,
        'email': email,
        'fullName': fullName,
        'phoneNumber': phoneNumber,
        'address': address,
        'city': city,
        'postalCode': postalCode,
        'createdAt': createdAt,
        'isActive': isActive,
      };

  factory CustomerModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return CustomerModel(
      customerId: doc.id,
      email: (data['email'] ?? '') as String,
      fullName: (data['fullName'] ?? '') as String,
      phoneNumber: (data['phoneNumber'] ?? '') as String,
      address: (data['address'] ?? '') as String,
      city: (data['city'] ?? '') as String,
      postalCode: (data['postalCode'] ?? '') as String,
      createdAt: (data['createdAt'] ?? Timestamp.now()) as Timestamp,
      isActive: (data['isActive'] ?? true) as bool,
    );
  }
}
