/// Represents a customer review for a completed service order.
class ProviderReview {
  final String id;
  final String providerId;
  final String orderId;
  final String authorName;
  final int rating;
  final String comment;
  final DateTime createdAt;

  const ProviderReview({
    required this.id,
    required this.providerId,
    required this.orderId,
    required this.authorName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'providerId': providerId,
      'orderId': orderId,
      'authorName': authorName,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ProviderReview.fromMap(Map<String, dynamic> map) {
    return ProviderReview(
      id: map['id'] as String,
      providerId: map['providerId'] as String,
      orderId: map['orderId'] as String,
      authorName: map['authorName'] as String,
      rating: (map['rating'] as num).toInt(),
      comment: map['comment'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
