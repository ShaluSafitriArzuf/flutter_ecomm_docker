import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class PageEditProduct extends StatefulWidget {
  final ProductModel product;

  const PageEditProduct({super.key, required this.product});

  @override
  State<PageEditProduct> createState() => _PageEditProductState();
}

class _PageEditProductState extends State<PageEditProduct> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController priceController;
  late TextEditingController descController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.product.name);
    priceController =
        TextEditingController(text: widget.product.price.toString());
    descController =
        TextEditingController(text: widget.product.description);
  }

  Future<void> _updateProduct() async {
    if (!_formKey.currentState!.validate()) return;

    final updated = ProductModel(
      id: widget.product.id,
      name: nameController.text,
      price: double.parse(priceController.text),
      description: descController.text,
    );

    await ProductService.updateProduct(updated);
    Navigator.pop(context);
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.brown),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDEBCF),
      appBar: AppBar(
        title: const Text("Edit Produk"),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // === CARD FORM ===
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12.withOpacity(0.08),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration:
                        _inputDecoration("Nama Produk", Icons.inventory_2),
                        validator: (v) =>
                        v!.isEmpty ? "Nama produk wajib diisi" : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        decoration:
                        _inputDecoration("Harga", Icons.attach_money),
                        validator: (v) =>
                        v!.isEmpty ? "Harga wajib diisi" : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: descController,
                        maxLines: 3,
                        decoration:
                        _inputDecoration("Deskripsi", Icons.description),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // === BUTTON UPDATE ===
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.brown,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _updateProduct,
                  child: const Text(
                    "Update Produk",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
