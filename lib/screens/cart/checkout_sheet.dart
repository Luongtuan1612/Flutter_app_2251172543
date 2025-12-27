import 'package:flutter/material.dart';
import '../../repositories/order_repository.dart';
import '../../state/cart_manager.dart';
import '../../state/session_manager.dart';

class CheckoutSheet extends StatefulWidget {
  const CheckoutSheet({super.key});

  @override
  State<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<CheckoutSheet> {
  final _repo = OrderRepository();
  final _addressCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _payment = 'cash';
  bool _loading = false;

  static const double _shippingFee = 30000;

  Future<void> _submit() async {
    final customerId = SessionManager.instance.customerId;
    if (customerId == null) return;

    final address = _addressCtrl.text.trim();
    if (address.isEmpty) {
      _snack('Vui lòng nhập địa chỉ giao hàng');
      return;
    }

    setState(() => _loading = true);
    try {
      final items = CartManager.instance.toOrderItems();
      await _repo.createOrder(
        customerId: customerId,
        items: items,
        shippingAddress: address,
        paymentMethod: _payment,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        shippingFee: _shippingFee,
      );

      CartManager.instance.clear();
      if (!mounted) return;
      Navigator.pop(context);
      _snack('Đặt hàng thành công!');
    } catch (e) {
      _snack('Đặt hàng thất bại: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    final cart = CartManager.instance;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Xác nhận đặt hàng', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          TextField(controller: _addressCtrl, decoration: const InputDecoration(labelText: 'Địa chỉ giao hàng')),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _payment,
            items: const [
              DropdownMenuItem(value: 'cash', child: Text('Tiền mặt')),
              DropdownMenuItem(value: 'card', child: Text('Thẻ')),
              DropdownMenuItem(value: 'bank_transfer', child: Text('Chuyển khoản')),
            ],
            onChanged: (v) => setState(() => _payment = v ?? 'cash'),
            decoration: const InputDecoration(labelText: 'Phương thức thanh toán'),
          ),
          const SizedBox(height: 8),
          TextField(controller: _notesCtrl, decoration: const InputDecoration(labelText: 'Ghi chú (tuỳ chọn)')),
          const SizedBox(height: 10),
          Row(children: [
            const Text('Tạm tính'), const Spacer(), Text('${cart.subtotal.toStringAsFixed(0)} đ'),
          ]),
          Row(children: const [
            Text('Phí vận chuyển'), Spacer(), Text('30000 đ'),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            const Text('Tổng cộng', style: TextStyle(fontWeight: FontWeight.bold)),
            const Spacer(),
            Text('${(cart.subtotal + _shippingFee).toStringAsFixed(0)} đ',
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _loading ? null : _submit,
              child: _loading ? const CircularProgressIndicator() : const Text('Xác nhận'),
            ),
          ),
        ],
      ),
    );
  }
}
