import 'package:flutter/material.dart';
import '../../repositories/order_repository.dart';
import '../../models/order_model.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final _repo = OrderRepository();
  bool _loading = true;
  String? _error;
  OrderModel? _order;

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final o = await _repo.getOrderById(widget.orderId);
      if (o == null) _error = 'Đơn hàng không tồn tại';
      _order = o;
    } catch (e) {
      _error = '$e';
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _cancel() async {
    if (_order == null) return;
    try {
      await _repo.updateOrderStatus(_order!.orderId, 'cancelled');
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã hủy đơn (hoàn stock).')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hủy thất bại: $e')));
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết đơn - 2251172543')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Order ID: ${_order!.orderId}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text('Status: ${_order!.status}'),
                      Text('Payment: ${_order!.paymentMethod} / ${_order!.paymentStatus}'),
                      const SizedBox(height: 6),
                      Text('Địa chỉ: ${_order!.shippingAddress}'),
                      if (_order!.notes != null) Text('Ghi chú: ${_order!.notes}'),
                      const Divider(height: 20),
                      const Text('Sản phẩm:', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.separated(
                          itemCount: _order!.items.length,
                          separatorBuilder: (_, __) => const Divider(),
                          itemBuilder: (_, i) {
                            final it = _order!.items[i];
                            return ListTile(
                              title: Text(it.productName),
                              subtitle: Text('SL: ${it.quantity} x ${it.price.toStringAsFixed(0)}'),
                              trailing: Text('${it.subtotal.toStringAsFixed(0)} đ'),
                            );
                          },
                        ),
                      ),
                      const Divider(height: 16),
                      Row(children: [
                        const Text('Tạm tính'), const Spacer(), Text('${_order!.subtotal.toStringAsFixed(0)} đ'),
                      ]),
                      Row(children: [
                        const Text('Ship'), const Spacer(), Text('${_order!.shippingFee.toStringAsFixed(0)} đ'),
                      ]),
                      Row(children: [
                        const Text('Tổng', style: TextStyle(fontWeight: FontWeight.bold)),
                        const Spacer(),
                        Text('${_order!.total.toStringAsFixed(0)} đ', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ]),
                      const SizedBox(height: 10),
                      if (_order!.status == 'pending')
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: _cancel,
                            child: const Text('Hủy đơn (chỉ pending)'),
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }
}
