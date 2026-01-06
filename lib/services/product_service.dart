import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';
import 'package:flutter/foundation.dart';

class ProductService {
  static const String baseUrl = "http://192.168.1.8:3000";
  // ⚠️ kalau pakai emulator Android:
  // static const String baseUrl = "http://10.0.2.2:3000";

  // ================= GET ALL PRODUCTS =================
  static Future<List<ProductModel>> getProducts() async {
    final res = await http.get(Uri.parse('$baseUrl/products'));

    if (res.statusCode != 200) {
      throw Exception("Gagal mengambil produk");
    }

    final decoded = json.decode(res.body);

    // 🔥 AMBIL FIELD data
    final List data = decoded['data'];

    debugPrint("DATA DARI API: $data");

    return data.map((e) => ProductModel.fromJson(e)).toList();
  }

  // ================= GET PRODUCT BY ID =================
  static Future<ProductModel> getProductById(int id) async {
    final res = await http.get(Uri.parse('$baseUrl/products/$id'));

    if (res.statusCode != 200) {
      throw Exception("Produk tidak ditemukan");
    }

    final decoded = json.decode(res.body);
    return ProductModel.fromJson(decoded['data']);
  }

  // ================= CREATE =================
  static Future<bool> createProduct(ProductModel product) async {
    final res = await http.post(
      Uri.parse('$baseUrl/products'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(product.toJson()),
    );

    return res.statusCode == 200 || res.statusCode == 201;
  }

  // ================= UPDATE =================
  static Future<bool> updateProduct(ProductModel product) async {
    final res = await http.put(
      Uri.parse('$baseUrl/products/${product.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(product.toJson()),
    );

    return res.statusCode == 200;
  }

  // ================= DELETE =================
  static Future<bool> deleteProduct(int id) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/products/$id'),
    );

    return res.statusCode == 200;
  }
}
