import 'package:flutter/material.dart';
import '../../repositories/order_repository.dart';
import '../../state/session_manager.dart';
import '../../models/order_model.dart';
import 'order_detail_screen.dart';

class OrderListScreen extends StatelessWidget {
  const OrderListScreen({super.key});

  Color _statusColor(String s) {
    switch (s) {
      case 'pending': return Colors.orange;
      case 'confirmed': return Colors.blue;
      case 'processing': return Colors.indigo;
      case 'shipped': return Colors.purple;
      case 'delivered': return Colors.green;
      case 'cancelled': return Colors.red;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final customerId = SessionManager.instance.customerId!;
    final repo = OrderRepository();

    return Scaffold(
      appBar: AppBar(title: const Text('Đơn hàng - 2251172543')),
      body: StreamBuilder<List<OrderModel>>(
        stream: repo.streamOrdersByCustomer(customerId),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Lỗi: ${snap.error}'));
          }
          final orders = snap.data ?? [];
          if (orders.isEmpty) return const Center(child: Text('Chưa có đơn hàng.'));

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (_, i) {
              final o = orders[i];
              return ListTile(
                title: Text('Order: ${o.orderId}'),
                subtitle: Text('Tổng: ${o.total.toStringAsFixed(0)} đ'),
                trailing: Chip(
                  label: Text(o.status),
                  backgroundColor: _statusColor(o.status).withOpacity(0.15),
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: o.orderId)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
