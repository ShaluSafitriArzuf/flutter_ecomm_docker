import 'package:flutter/material.dart';
import '../models/cart_model.dart';
import '../models/cart_item.dart';
import '../services/cart_service.dart';
import 'page_cart_detail.dart';

class PageCartList extends StatefulWidget {
  const PageCartList({super.key});

  @override
  State<PageCartList> createState() => _PageCartListState();
}

class _PageCartListState extends State<PageCartList> {
  final CartService _cartService = CartService();
  late Future<CartModel> _cartFuture;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  void _loadCart() {
    setState(() {
      _cartFuture = _cartService.getCarts();
    });
  }

  Future<void> _refreshCart() async {
    final cart = await _cartService.getCarts();
    setState(() {
      _cartFuture = Future.value(cart);
    });
  }

  Future<void> _confirmDelete(CartItem item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi Hapus"),
        content: Text("Apakah kamu yakin ingin menghapus ${item.name}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Hapus"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await _cartService.deleteCartItem(item.id);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${item.name} dihapus")),
        );
        _refreshCart();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal menghapus item")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: const Color(0xFFFDEBCF),
        child: SafeArea(
          child: Column(
            children: [
              // HEADER
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      "Keranjang",
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                  ],
                ),
              ),

              // BODY
              Expanded(
                child: FutureBuilder<CartModel>(
                  future: _cartFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text("Error: ${snapshot.error}"));
                    }

                    final cart = snapshot.data;
                    if (cart == null || cart.items.isEmpty) {
                      return const Center(
                        child: Text("Keranjang kosong", style: TextStyle(fontSize: 18)),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: _refreshCart,
                      child: Stack(
                        children: [
                          ListView.builder(
                            padding: const EdgeInsets.only(bottom: 100, left: 12, right: 12, top: 8),
                            itemCount: cart.items.length,
                            itemBuilder: (context, index) {
                              final CartItem item = cart.items[index];
                              return Container(
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  gradient: LinearGradient(
                                    colors: [Colors.white, Colors.brown[50]!],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  leading: Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: Colors.brown[100],
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Center(
                                      child: Icon(Icons.shopping_bag_outlined, size: 28, color: Colors.brown),
                                    ),
                                  ),
                                  title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  subtitle: Text("Qty: ${item.quantity} | Price: \$${item.price}", style: const TextStyle(fontSize: 14)),
                                  trailing: InkWell(
                                    onTap: () => _confirmDelete(item),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: Colors.red[100],
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(Icons.delete, color: Colors.red, size: 20),
                                    ),
                                  ),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => PageCartDetail(itemId: item.id)),
                                    );
                                  },
                                ),
                              );
                            },
                          ),

                          // FOOTER TOTAL FLOATING
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                              margin: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.brown[200],
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: FutureBuilder<CartModel>(
                                future: _cartFuture,
                                builder: (context, snapshot) {
                                  final total = snapshot.data?.total ?? 0.0;
                                  return Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        "Total",
                                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                                      ),
                                      Text("\$${total.toStringAsFixed(2)}",
                                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
