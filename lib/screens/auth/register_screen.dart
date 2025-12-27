import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/customer_model.dart';
import '../../repositories/customer_repository.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _repo = CustomerRepository();
  final _formKey = GlobalKey<FormState>();

  final _email = TextEditingController();
  final _fullName = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _postal = TextEditingController();

  bool _loading = false;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      final existed = await _repo.findByEmail(_email.text.trim());
      if (existed != null) {
        _snack('Email đã tồn tại.');
        return;
      }

      final tmp = CustomerModel(
        customerId: '',
        email: _email.text.trim(),
        fullName: _fullName.text.trim(),
        phoneNumber: _phone.text.trim(),
        address: _address.text.trim(),
        city: _city.text.trim(),
        postalCode: _postal.text.trim(),
        createdAt: Timestamp.now(),
        isActive: true,
      );

      await _repo.addCustomer(tmp);
      if (!mounted) return;
      _snack('Đăng ký thành công! Vui lòng đăng nhập.');
      Navigator.pop(context);
    } catch (e) {
      _snack('Lỗi đăng ký: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register - 2251172543')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _email,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) => (v == null || !v.contains('@')) ? 'Email không hợp lệ' : null,
              ),
              TextFormField(
                controller: _fullName,
                decoration: const InputDecoration(labelText: 'Họ và tên'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Bắt buộc' : null,
              ),
              TextFormField(
                controller: _phone,
                decoration: const InputDecoration(labelText: 'Số điện thoại'),
                validator: (v) => (v == null || v.trim().length < 8) ? 'SĐT không hợp lệ' : null,
              ),
              TextFormField(
                controller: _address,
                decoration: const InputDecoration(labelText: 'Địa chỉ'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Bắt buộc' : null,
              ),
              TextFormField(
                controller: _city,
                decoration: const InputDecoration(labelText: 'Thành phố'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Bắt buộc' : null,
              ),
              TextFormField(
                controller: _postal,
                decoration: const InputDecoration(labelText: 'Mã bưu điện'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Bắt buộc' : null,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _loading ? null : _register,
                  child: _loading ? const CircularProgressIndicator() : const Text('Tạo tài khoản'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
