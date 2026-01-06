import 'package:flutter/material.dart';
import '../models/review_model.dart';
import '../services/review_service.dart';
import 'form_review_page.dart';

class PageReviewProduct extends StatefulWidget {
  final int productId;
  final String productName;

  const PageReviewProduct({
    super.key,
    required this.productId,
    required this.productName,
  });

  @override
  State<PageReviewProduct> createState() => _PageReviewProductState();
}

class _PageReviewProductState extends State<PageReviewProduct> {
  List<ReviewModel> reviews = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadReviews();
  }

  Future<void> loadReviews() async {
    try {
      reviews = await ReviewService.getReviews(widget.productId);
    } catch (e) {
      print("Error load reviews: $e");
    }
    setState(() => loading = false);
  }

  openForm() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormReviewPage(productId: widget.productId),
      ),
    );

    if (result == true) {
      loadReviews(); // refresh
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Review ${widget.productName}"),
      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : reviews.isEmpty
          ? Center(child: Text("Belum ada review"))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: reviews.length,
        itemBuilder: (_, i) {
          final r = reviews[i];
          return Card(
            child: ListTile(
              title: Text(r.review),
              subtitle: Text("Rating: ${r.rating} ⭐"),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: openForm,
        child: Icon(Icons.add),
      ),
    );
  }
}
