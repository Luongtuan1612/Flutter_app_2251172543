import 'package:flutter/material.dart';

import '../../state/cart_manager.dart';
import 'checkout_sheet.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = CartManager.instance;

    return Scaffold(
      appBar: AppBar(
        title: Text('Giỏ hàng (${cart.totalQuantity}) - 2251172543'),
        actions: [
          AnimatedBuilder(
            animation: cart,
            builder: (_, __) {
              return IconButton(
                tooltip: 'Xoá giỏ hàng',
                onPressed: cart.items.isEmpty
                    ? null
                    : () {
                        cart.clear();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Đã xoá toàn bộ giỏ hàng')),
                        );
                      },
                icon: const Icon(Icons.delete_outline),
              );
            },
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: cart,
        builder: (_, __) {
          if (cart.items.isEmpty) {
            return const Center(child: Text('Giỏ hàng đang trống.'));
          }

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: cart.items.length,
                  separatorBuilder: (_, __) => const Divider(height: 16),
                  itemBuilder: (_, i) {
                    final line = cart.items[i];

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                      title: Text(
                        line.product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        'Giá: ${line.product.price.toStringAsFixed(0)} đ'
                        '  •  Tạm tính: ${line.subtotal.toStringAsFixed(0)} đ',
                      ),
                      leading: const Icon(Icons.shopping_bag_outlined),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => cart.decreaseByKey(line.keyId),
                            icon: const Icon(Icons.remove),
                          ),
                          Text('${line.quantity}'),
                          IconButton(
                            onPressed: () => cart.increaseByKey(line.keyId),
                            icon: const Icon(Icons.add),
                          ),
                          IconButton(
                            tooltip: 'Xoá dòng này',
                            onPressed: () => cart.removeByKey(line.keyId),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Text('Tạm tính:'),
                        const Spacer(),
                        Text('${cart.subtotal.toStringAsFixed(0)} đ'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: cart.items.isEmpty
                            ? null
                            : () => showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  builder: (_) => const CheckoutSheet(),
                                ),
                        child: const Text('Đặt hàng'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
