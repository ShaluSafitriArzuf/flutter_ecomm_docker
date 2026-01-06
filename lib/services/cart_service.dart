import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/cart_item.dart';
import '../models/cart_model.dart';

class CartService {
  static const String baseUrl = "http://192.168.1.11:8000";

  // GET semua cart
  Future<CartModel> getCarts() async {
    final url = Uri.parse("$baseUrl/carts");
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      return CartModel.fromJson(data);
    } else {
      throw Exception("Gagal mengambil cart");
    }
  }

  // GET detail cart
  Future<CartItem> getCartById(int id) async {
    final url = Uri.parse("$baseUrl/carts/$id");
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      return CartItem.fromJson(data);
    } else {
      throw Exception("Item tidak ditemukan");
    }
  }

  // DELETE cart item
  Future<bool> deleteCartItem(int id) async {
    final url = Uri.parse("$baseUrl/carts/$id");
    final res = await http.delete(url);
    return res.statusCode == 200;
  }

  // POST add item → dummy backend pakai memory jadi ini contoh
  Future<bool> addToCart(CartItem item) async {
    final url = Uri.parse("$baseUrl/carts");
    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode(item.toJson()),
    );
    return res.statusCode == 200 || res.statusCode == 201;
  }
}
