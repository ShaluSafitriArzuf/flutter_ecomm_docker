class ReviewModel {
  final int id;
  final int productId;
  final int rating;
  final String review;

  ReviewModel({
    required this.id,
    required this.productId,
    required this.rating,
    required this.review,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'],
      productId: json['product_id'],
      rating: json['rating'],
      review: json['review'],
    );
  }
}
