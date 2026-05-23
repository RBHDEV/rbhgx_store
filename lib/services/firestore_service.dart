import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/game_model.dart';
import '../models/order_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<Game>> getGames() {
    return _firestore
        .collection('products')
        .orderBy('created_at', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Game.fromFirestore(doc)).toList(),
        );
  }

  Future<Game?> getGameById(String gameId) async {
    final doc = await _firestore.collection('products').doc(gameId).get();
    if (doc.exists) {
      return Game.fromFirestore(doc);
    }
    return null;
  }

  Stream<UserModel?> getUserData(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .map(
          (doc) => doc.exists ? UserModel.fromMap(doc.data()!, doc.id) : null,
        );
  }

  Future<void> toggleWishlist(String userId, String gameId) async {
    final userRef = _firestore.collection('users').doc(userId);
    final userDoc = await userRef.get();

    if (!userDoc.exists) return;

    List<String> wishlist = List<String>.from(
      userDoc.data()?['wishlist'] ?? [],
    );

    if (wishlist.contains(gameId)) {
      wishlist.remove(gameId);
    } else {
      wishlist.add(gameId);
    }

    await userRef.update({'wishlist': wishlist});
  }

  Stream<List<OrderModel>> getUserOrders(String userId) {
    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('purchasedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => OrderModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<OrderModel> createOrder({
    required String userId,
    required Game game,
  }) async {
    final gameKey = _generateGameKey();

    final orderData = {
      'userId': userId,
      'gameId': game.id,
      'gameTitle': game.title,
      'gameImageUrl': game.imageUrl,
      'price': game.priceDzd,
      'gameKey': gameKey,
      'purchasedAt': FieldValue.serverTimestamp(),
    };

    final docRef = await _firestore.collection('orders').add(orderData);
    final doc = await docRef.get();

    return OrderModel.fromFirestore(doc);
  }

  String _generateGameKey() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random.secure();

    String segment() =>
        List.generate(5, (_) => chars[random.nextInt(chars.length)]).join();

    return '${segment()}-${segment()}-${segment()}';
  }
}
