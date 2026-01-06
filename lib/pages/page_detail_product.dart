import 'package:flutter/material.dart';
import 'package:flutter_ecommerce_docker/pages/page_review_product.dart';
import '../models/cart_item.dart';
import '../models/product_model.dart';
import '../models/review_model.dart';
import '../services/review_service.dart';

class PageDetailProduct extends StatefulWidget {
  final ProductModel product;
  final List<CartItem> cart;
  final Function(ProductModel, int) addToCartCallback;

  const PageDetailProduct({
    super.key,
    required this.product,
    required this.cart,
    required this.addToCartCallback,
  });

  @override
  State<PageDetailProduct> createState() => _PageDetailProductState();
}

class _PageDetailProductState extends State<PageDetailProduct> {
  int quantity = 1;
  List<ReviewModel> reviews = [];

  @override
  void initState() {
    super.initState();
    loadReviews();
  }

  void loadReviews() async {
    try {
      reviews = await ReviewService.getReviews(widget.product.id);
      setState(() {}); // refresh UI
    } catch (e) {
      print("Error loading reviews: $e");
    }
  }

  void addToCart() {
    widget.addToCartCallback(widget.product, quantity);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("${widget.product.name} x$quantity ditambahkan ke keranjang")),
    );
    setState(() => quantity = 1);
  }

  void showAddReviewDialog() async {
    int rating = 5;
    TextEditingController reviewController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) => AlertDialog(
            title: const Text("Tambah Review"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: reviewController,
                  decoration: const InputDecoration(labelText: "Review"),
                ),
                const SizedBox(height: 12),
                DropdownButton<int>(
                  value: rating,
                  items: List.generate(5, (index) => index + 1)
                      .map((e) => DropdownMenuItem(value: e, child: Text("$e ⭐")))
                      .toList(),
                  onChanged: (val) {
                    setStateDialog(() {
                      rating = val ?? 5;
                    });
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Batal"),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (reviewController.text.isEmpty) return;
                  try {
                    await ReviewService.addReview(
                      widget.product.id,
                      rating,
                      reviewController.text,
                    );
                    Navigator.pop(context, true);
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Gagal tambah review: $e")),
                    );
                  }
                },
                child: const Text("Kirim"),
              ),
            ],
          ),
        );
      },
    );

    if (result == true) {
      loadReviews(); // refresh list setelah tambah review
    }
  }

  Widget buildPlaceholderImage(double height) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.brown[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(
        child: Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.brown),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double price = widget.product.price.toDouble();
    double subtotal = price * quantity;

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
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black87),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      "Detail Produk",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                  ],
                ),
              ),

              // BODY
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildPlaceholderImage(220),
                      const SizedBox(height: 16),

                      Text(
                        widget.product.name,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),

                      Text(
                        "\$${price.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 16),

                      const Divider(color: Colors.brown, thickness: 1),
                      const SizedBox(height: 16),

                      const Text(
                        "Deskripsi Produk",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.product.description,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black87,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Review Produk
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Review Produk",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black87),
                          ),
                          ElevatedButton(
                            onPressed: showAddReviewDialog,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange[400],
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            ),
                            child: const Text("Tambah Review"),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      reviews.isEmpty
                          ? const Text(
                        "Belum ada review.",
                        style: TextStyle(fontSize: 16, color: Colors.black54),
                      )
                          : Column(
                        children: reviews.map((r) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.brown[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.review,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "Rating: ${r.rating} ⭐",
                                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 24),

                      // Rincian Pesanan
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.brown[200],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Rincian Pesanan",
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text("Jumlah"),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove_circle_outline),
                                      onPressed: () {
                                        if (quantity > 1) setState(() => quantity--);
                                      },
                                    ),
                                    Text(quantity.toString(),
                                        style: const TextStyle(
                                            fontSize: 16, fontWeight: FontWeight.bold)),
                                    IconButton(
                                      icon: const Icon(Icons.add_circle_outline),
                                      onPressed: () => setState(() => quantity++),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text("Harga per item"),
                                Text("\$${price.toStringAsFixed(2)}"),
                              ],
                            ),
                            const SizedBox(height: 8),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text("Subtotal", style: TextStyle(fontWeight: FontWeight.bold)),
                                Text("\$${subtotal.toStringAsFixed(2)}",
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Tombol Add to Cart
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: addToCart,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.brown[400],
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
                          label: const Text(
                            "Tambah ke Keranjang",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Tombol Lihat Review
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange[400],
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PageReviewProduct(
                                  productId: widget.product.id,
                                  productName: widget.product.name,
                                ),
                              ),
                            );
                          },
                          child: const Text(
                            "Lihat Review",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
