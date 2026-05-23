import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final String userId;
  final String gameId;
  final String gameTitle;
  final String gameImageUrl;
  final double price;
  final String gameKey;
  final DateTime purchasedAt;

  OrderModel({
    required this.id,
    required this.userId,
    required this.gameId,
    required this.gameTitle,
    required this.gameImageUrl,
    required this.price,
    required this.gameKey,
    required this.purchasedAt,
  });

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return OrderModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      gameId: data['gameId'] ?? '',
      gameTitle: data['gameTitle'] ?? '',
      gameImageUrl: data['gameImageUrl'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      gameKey: data['gameKey'] ?? '',
      purchasedAt: data['purchasedAt'] != null
          ? (data['purchasedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'gameId': gameId,
      'gameTitle': gameTitle,
      'gameImageUrl': gameImageUrl,
      'price': price,
      'gameKey': gameKey,
      'purchasedAt': Timestamp.fromDate(purchasedAt),
    };
  }
}
