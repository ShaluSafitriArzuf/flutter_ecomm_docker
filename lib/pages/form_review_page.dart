import 'package:flutter/material.dart';
import '../services/review_service.dart';

class FormReviewPage extends StatefulWidget {
  final int productId;

  const FormReviewPage({
    super.key,
    required this.productId,
  });

  @override
  State<FormReviewPage> createState() => _FormReviewPageState();
}

class _FormReviewPageState extends State<FormReviewPage> {
  final TextEditingController reviewC = TextEditingController();
  int rating = 5;
  bool saving = false;

  Future<void> submit() async {
    if (reviewC.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Review tidak boleh kosong")),
      );
      return;
    }

    setState(() => saving = true);

    try {
      await ReviewService.addReview(
        widget.productId,
        rating,
        reviewC.text.trim(),
      );

      if (!mounted) return;
      setState(() => saving = false);

      // balik ke list + refresh
      Navigator.pop(context, true);

    } catch (e) {
      if (!mounted) return;
      setState(() => saving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal menambah review: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tambah Review"),
        backgroundColor: Colors.brown,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Rating",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),

            Row(
              children: List.generate(
                5,
                    (i) => IconButton(
                  icon: Icon(
                    i < rating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 30,
                  ),
                  onPressed: () => setState(() => rating = i + 1),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "Review",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            TextField(
              controller: reviewC,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: "Tulis review kamu...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: saving ? null : submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.brown,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  saving ? "Menyimpan..." : "Kirim Review",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
