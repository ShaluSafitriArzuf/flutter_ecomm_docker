import 'package:flutter/material.dart';
import '../models/review_model.dart';
import '../services/review_service.dart';

class AllReviewsPage extends StatefulWidget {
  const AllReviewsPage({super.key});

  @override
  State<AllReviewsPage> createState() => _AllReviewsPageState();
}

class _AllReviewsPageState extends State<AllReviewsPage> {
  bool isLoading = true;
  List<ReviewModel> reviews = [];

  @override
  void initState() {
    super.initState();
    loadAllReviews();
  }

  Future<void> loadAllReviews() async {
    try {
      reviews = await ReviewService.getAllReviews();
    } catch (e) {
      debugPrint("Error load all reviews: $e");
    }
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDEBCF),
      appBar: AppBar(
        title: const Text("Semua Review"),
        backgroundColor: Colors.brown,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : reviews.isEmpty
          ? const Center(
        child: Text(
          "Belum ada review",
          style: TextStyle(fontSize: 16),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: reviews.length,
        itemBuilder: (context, index) {
          final r = reviews[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12.withOpacity(0.1),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: CircleAvatar(
                radius: 22,
                backgroundColor: Colors.amber,
                child: Text(
                  r.rating.toString(),
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                r.review,
                style: const TextStyle(fontSize: 15),
              ),
              subtitle: Text(
                "Product ID: ${r.productId}",
                style: TextStyle(color: Colors.brown[700]),
              ),
            ),
          );
        },
      ),
    );
  }
}
