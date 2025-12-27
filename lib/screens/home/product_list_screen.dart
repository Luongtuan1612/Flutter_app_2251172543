import 'package:flutter/material.dart';
import '../../repositories/product_repository.dart';
import '../../models/product_model.dart';
import '../../state/session_manager.dart';
import '../../state/cart_manager.dart';
import '../auth/login_screen.dart';
import '../cart/cart_screen.dart';
import '../orders/order_list_screen.dart';
import 'product_detail_screen.dart';
import '../../seed/seed_data.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _repo = ProductRepository();

  final _searchCtrl = TextEditingController();
  String _category = 'All';
  double? _minPrice;
  double? _maxPrice;

  List<ProductModel> _applyFilters(List<ProductModel> products) {
    final key = _searchCtrl.text.trim().toLowerCase();

    return products.where((p) {
      if (!p.isAvailable) return false;

      if (_category != 'All' && p.category != _category) return false;

      if (key.isNotEmpty) {
        final ok = p.name.toLowerCase().contains(key) ||
            p.description.toLowerCase().contains(key) ||
            p.brand.toLowerCase().contains(key);
        if (!ok) return false;
      }

      if (_minPrice != null && p.price < _minPrice!) return false;
      if (_maxPrice != null && p.price > _maxPrice!) return false;

      return true;
    }).toList();
  }

  Future<void> _logout() async {
    await SessionManager.instance.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Online Store - 2251172543'), // bắt buộc theo đề
        actions: [
          IconButton(
            tooltip: 'Seed dữ liệu mẫu',
            onPressed: () async {
              await SeedData.runQuickSeed();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã seed dữ liệu mẫu')));
            },
            icon: const Icon(Icons.data_object),
          ),
          IconButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderListScreen())),
            icon: const Icon(Icons.receipt_long),
          ),
          IconButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
            icon: const Icon(Icons.shopping_cart),
          ),
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Tìm theo tên / mô tả / thương hiệu',
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _category,
                        items: const [
                          DropdownMenuItem(value: 'All', child: Text('All')),
                          DropdownMenuItem(value: 'Electronics', child: Text('Electronics')),
                          DropdownMenuItem(value: 'Clothing', child: Text('Clothing')),
                          DropdownMenuItem(value: 'Food', child: Text('Food')),
                          DropdownMenuItem(value: 'Books', child: Text('Books')),
                          DropdownMenuItem(value: 'Toys', child: Text('Toys')),
                        ],
                        onChanged: (v) => setState(() => _category = v ?? 'All'),
                        decoration: const InputDecoration(labelText: 'Category'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 110,
                      child: TextField(
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Min'),
                        onChanged: (v) => setState(() => _minPrice = double.tryParse(v)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 110,
                      child: TextField(
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Max'),
                        onChanged: (v) => setState(() => _maxPrice = double.tryParse(v)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<ProductModel>>(
              stream: _repo.streamAllProducts(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(child: Text('Lỗi: ${snap.error}'));
                }
                final data = snap.data ?? [];
                final filtered = _applyFilters(data);

                if (filtered.isEmpty) {
                  return const Center(child: Text('Không có sản phẩm phù hợp.'));
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final p = filtered[i];
                    final outOfStock = p.stock <= 0;

                    return InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: p.productId)),
                      ),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Container(
                                  width: double.infinity,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: Colors.black.withOpacity(0.05),
                                  ),
                                  child: p.imageUrl.isEmpty
                                      ? const Icon(Icons.image, size: 42)
                                      : ClipRRect(
                                          borderRadius: BorderRadius.circular(12),
                                          child: Image.network(p.imageUrl, fit: BoxFit.cover),
                                        ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                p.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text('${p.price.toStringAsFixed(0)} đ'),
                              Row(
                                children: [
                                  const Icon(Icons.star, size: 16),
                                  const SizedBox(width: 4),
                                  Text('${p.rating} (${p.reviewCount})'),
                                  const Spacer(),
                                  if (outOfStock)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.red.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Text('Hết hàng'),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  onPressed: outOfStock ? null : () => CartManager.instance.add(p),
                                  child: const Text('Thêm'),
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
