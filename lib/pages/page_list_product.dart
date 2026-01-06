import 'package:flutter/material.dart';
import 'package:flutter_ecommerce_docker/pages/all_review_page.dart';
import 'package:flutter_ecommerce_docker/pages/page_cart_list.dart';
import 'package:flutter_ecommerce_docker/pages/page_user_list.dart';
import '../models/product_model.dart';
import '../models/cart_item.dart';
import '../services/product_service.dart';
import '../services/cart_service.dart';
import 'page_detail_product.dart';
import 'page_review_list.dart';
import 'page_add_product.dart';
import 'page_edit_product.dart';

class PageListProduct extends StatefulWidget {
  const PageListProduct({super.key});

  @override
  State<PageListProduct> createState() => _PageListProductState();
}

class _PageListProductState extends State<PageListProduct> {
  List<ProductModel> products = [];
  int cartCount = 0;
  bool isLoading = true;

  final CartService _cartService = CartService();

  @override
  void initState() {
    super.initState();
    loadProducts();
    _loadCartCount();
  }

  Future<void> loadProducts() async {
    try {
      final result = await ProductService.getProducts();
      setState(() {
        products = result;
        isLoading = false;
      });
    } catch (_) {
      setState(() => isLoading = false);
    }
  }

  Future<void> _loadCartCount() async {
    try {
      final cart = await _cartService.getCarts();
      setState(() => cartCount = cart.items.length);
    } catch (_) {
      setState(() => cartCount = 0);
    }
  }

  void addToCart(ProductModel product, int quantity) async {
    final cartItem = CartItem(
      id: product.id,
      name: product.name,
      price: product.price,
      quantity: quantity,
    );

    final success = await _cartService.addToCart(cartItem);
    if (success) {
      _loadCartCount();
    }
  }

  Future<void> _deleteProduct(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Hapus Produk"),
        content: const Text("Yakin mau hapus produk ini?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Hapus"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ProductService.deleteProduct(id);
      loadProducts();
    }
  }

  Widget buildPlaceholderImage(double height) {
    return Container(
      height: height,
      width: double.infinity,
      color: Colors.brown[100],
      child: const Icon(
        Icons.shopping_bag_outlined,
        size: 48,
        color: Colors.brown,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDEBCF),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.brown, // kotak coklat
        child: const Icon(
          Icons.add,
          color: Colors.white, // ikon + putih
        ),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PageAddProduct()),
          );
          loadProducts();
        },
      ),


      body: SafeArea(
        child: Column(
          children: [
            // ================= HEADER =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Daftar Produk",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.star_border_outlined),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const AllReviewsPage()),
                          );
                        },
                      ),
                      Stack(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.shopping_cart_outlined),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const PageCartList()),
                              ).then((_) => _loadCartCount());
                            },
                          ),
                          if (cartCount > 0)
                            Positioned(
                              right: 6,
                              top: 6,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  cartCount.toString(),
                                  style: const TextStyle(
                                      fontSize: 10, color: Colors.white),
                                ),
                              ),
                            ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.people_outline),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const PageUserList()),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ================= GRID =================
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : GridView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: products.length,
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.60, // 🔥 FIX OVERFLOW
                ),
                itemBuilder: (context, index) {
                  final p = products[index];

                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(16)),
                          child: buildPlaceholderImage(120),
                        ),

                        // === NAME + DETAIL ===
                        Padding(
                          padding:
                          const EdgeInsets.fromLTRB(8, 8, 4, 4),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  p.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          PageDetailProduct(
                                            product: p,
                                            cart: const [],
                                            addToCartCallback: addToCart,
                                          ),
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.orange[100],
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.info_outline,
                                    size: 14,
                                    color: Colors.orange,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // PRICE
                        Padding(
                          padding:
                          const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            "\$${p.price}",
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.brown,
                            ),
                          ),
                        ),

                        // EDIT & DELETE
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              InkWell(
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => PageEditProduct(product: p),
                                    ),
                                  );
                                  loadProducts();
                                },
                                child: const Icon(
                                  Icons.edit,
                                  size: 16,
                                  color: Colors.brown,
                                ),
                              ),
                              const SizedBox(width: 4), // 👈 jarak super kecil
                              InkWell(
                                onTap: () => _deleteProduct(p.id),
                                child: const Icon(
                                  Icons.delete,
                                  size: 16,
                                  color: Colors.brown,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Spacer(),

                        // ADD TO CART & REVIEW
                        Padding(
                          padding:
                          const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6),
                          child: Row(
                            children: [
                              Expanded(
                                child:
                                ElevatedButton.icon(
                                  style: ElevatedButton
                                      .styleFrom(
                                    backgroundColor:
                                    Colors.amber[300],
                                    padding:
                                    const EdgeInsets
                                        .symmetric(
                                        vertical: 6),
                                    shape:
                                    RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius
                                          .circular(
                                          10),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.star,
                                    size: 14,
                                    color: Colors.black,
                                  ),
                                  label: const Text(
                                    "Review",
                                    style: TextStyle(
                                        fontSize: 13,
                                        color:
                                        Colors.black),
                                  ),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            PageReviewList(
                                              productId:
                                              p.id,
                                              productName:
                                              p.name,
                                            ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton
                                      .styleFrom(
                                    backgroundColor:
                                    Colors.brown[400],
                                    padding:
                                    const EdgeInsets
                                        .symmetric(
                                        vertical: 6),
                                    shape:
                                    RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius
                                          .circular(
                                          10),
                                    ),
                                  ),
                                  onPressed: () =>
                                      addToCart(p, 1),
                                  child: const Text(
                                    "Tambah",
                                    style: TextStyle(
                                        fontSize: 13,
                                        color:
                                        Colors.white),
                                  ),
                                ),
                              ),
                            ],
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
    );
  }
}