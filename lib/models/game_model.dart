import 'package:cloud_firestore/cloud_firestore.dart';

class Game {
  final String id;
  final String title;
  final String description;
  final double priceDzd;
  final String imageUrl;
  final String category;
  final double rating;
  final DateTime? createdAt;

  Game({
    required this.id,
    required this.title,
    required this.description,
    required this.priceDzd,
    required this.imageUrl,
    required this.category,
    required this.rating,
    this.createdAt,
  });

  factory Game.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Game(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      priceDzd: (data['price_dzd'] ?? 0).toDouble(),
      imageUrl: data['image_url'] ?? '',
      category: data['category'] ?? '',
      rating: (data['rating'] ?? 0).toDouble(),
      createdAt: data['created_at'] != null
          ? (data['created_at'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'price_dzd': priceDzd,
      'image_url': imageUrl,
      'category': category,
      'rating': rating,
      'created_at': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
    };
  }
}
