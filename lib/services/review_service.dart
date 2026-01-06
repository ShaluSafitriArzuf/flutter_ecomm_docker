import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/review_model.dart';

class ReviewService {
  static const String baseUrl = "http://192.168.1.11:5002";

  static Future<List<ReviewModel>> getReviews(int productId) async {
    final res = await http.get(Uri.parse('$baseUrl/reviews/product/$productId'));

    if (res.statusCode == 200) {
      List data = json.decode(res.body);
      return data.map((e) => ReviewModel.fromJson(e)).toList();
    } else {
      throw Exception("Gagal load review");
    }
  }

  static Future<List<ReviewModel>> getAllReviews() async {
    final res = await http.get(Uri.parse('$baseUrl/reviews'));

    if (res.statusCode == 200) {
      List data = json.decode(res.body);
      return data.map((e) => ReviewModel.fromJson(e)).toList();
    } else {
      throw Exception("Gagal load semua review");
    }
  }


  static Future<bool> addReview(
      int productId, int rating, String review) async {
    final res = await http.post(
      Uri.parse('$baseUrl/reviews'),
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        "product_id": productId,
        "rating": rating,
        "review": review,
      }),
    );

    if (res.statusCode == 201) {
      return true;   // ✔ Form kamu expect boolean, bukan model
    } else {
      throw Exception("Gagal tambah review: ${res.body}");
    }
  }
}
