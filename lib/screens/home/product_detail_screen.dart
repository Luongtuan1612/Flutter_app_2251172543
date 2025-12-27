import 'package:flutter/material.dart';
import '../../repositories/product_repository.dart';
import '../../state/cart_manager.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _repo = ProductRepository();
  bool _loading = true;
  String? _error;
  dynamic _product;

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final p = await _repo.getProductById(widget.productId);
      if (p == null) {
        setState(() => _error = 'Sản phẩm không tồn tại');
      } else {
        setState(() => _product = p);
      }
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      setState(() => _loading = false);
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
      appBar: AppBar(title: const Text('Chi tiết - 2251172543')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_product.imageUrl.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(_product.imageUrl, height: 220, width: double.infinity, fit: BoxFit.cover),
                        )
                      else
                        Container(
                          height: 220,
                          width: double.infinity,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: Colors.black.withOpacity(0.05),
                          ),
                          child: const Icon(Icons.image, size: 50),
                        ),
                      const SizedBox(height: 12),
                      Text(_product.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text('Giá: ${_product.price.toStringAsFixed(0)} đ'),
                      Text('Danh mục: ${_product.category}'),
                      Text('Thương hiệu: ${_product.brand}'),
                      Text('Đánh giá: ${_product.rating} (${_product.reviewCount})'),
                      const SizedBox(height: 10),
                      Text(_product.description),
                      const Spacer(),
                      Text('Còn lại: ${_product.stock}'),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _product.stock > 0 ? () => CartManager.instance.add(_product) : null,
                          child: const Text('Thêm vào giỏ hàng'),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
