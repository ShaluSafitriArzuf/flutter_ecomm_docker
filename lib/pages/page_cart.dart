import 'package:flutter/material.dart';
import '../models/cart_model.dart';
import '../models/cart_item.dart';
import '../services/cart_service.dart';

class PageCartFinal extends StatefulWidget {
  const PageCartFinal({super.key});

  @override
  State<PageCartFinal> createState() => _PageCartFinalState();
}

class _PageCartFinalState extends State<PageCartFinal> {
  final CartService _cartService = CartService();
  late Future<CartModel> _cartFuture;

  @override
  void initState() {
    super.initState();
    _refreshCart();
  }

  void _refreshCart() {
    setState(() {
      _cartFuture = _cartService.getCarts();
    });
  }

  void increaseQuantity(CartItem item) async {
    item.quantity++;
    setState(() {});
    // Optional: update backend if needed
  }

  void decreaseQuantity(CartItem item) async {
    if (item.quantity > 1) {
      item.quantity--;
    } else {
      await _cartService.deleteCartItem(item.id);
      _refreshCart();
      return;
    }
    setState(() {});
    // Optional: update backend if needed
  }

  void removeItem(CartItem item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hapus item?"),
        content: const Text("Apakah kamu yakin ingin menghapus item ini dari keranjang?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Batal")),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Hapus")),
        ],
      ),
    );

    if (confirm == true) {
      await _cartService.deleteCartItem(item.id);
      _refreshCart();
    }
  }

  int getTotal(List<CartItem> items) {
    double total = 0;
    for (var item in items) {
      total += item.price * item.quantity;
    }
    return total.toInt();
  }

  Widget buildPlaceholderImage(double height) {
    return Container(
      height: height,
      width: 80,
      color: Colors.brown[100],
      child: const Icon(Icons.shopping_bag_outlined, size: 40, color: Colors.brown),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Keranjang"),
        backgroundColor: Colors.brown[400],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFDEBCF), Color(0xFFFADCD9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: FutureBuilder<CartModel>(
          future: _cartFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text("Error: ${snapshot.error}"));
            }

            final items = snapshot.data?.items ?? [];

            if (items.isEmpty) {
              return const Center(child: Text("Keranjang kosong", style: TextStyle(fontSize: 18)));
            }

            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            children: [
                              buildPlaceholderImage(80),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontSize: 16, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "\$${item.price}",
                                      style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.brown,
                                          fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        InkWell(
                                          onTap: () => decreaseQuantity(item),
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              color: Colors.brown[200],
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: const Icon(Icons.remove, size: 16),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(item.quantity.toString(),
                                            style: const TextStyle(fontSize: 14)),
                                        const SizedBox(width: 6),
                                        InkWell(
                                          onTap: () => increaseQuantity(item),
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              color: Colors.brown[200],
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: const Icon(Icons.add, size: 16),
                                          ),
                                        ),
                                        const Spacer(),
                                        InkWell(
                                          onTap: () => removeItem(item),
                                          child: const Icon(Icons.delete_outline, color: Colors.red),
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black26.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, -2)),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Total: \$${getTotal(items)}",
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.brown[400],
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(const SnackBar(content: Text("Checkout dummy")));
                        },
                        child: const Text(
                          "Checkout",
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            );
          },
        ),
      ),
    );
  }
}
