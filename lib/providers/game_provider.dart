import 'dart:async';
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/game_model.dart';
import '../models/order_model.dart';

class GameProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<Game> _games = [];
  List<Game> _filteredGames = [];
  List<OrderModel> _orders = [];
  List<String> _wishlist = [];
  String _searchQuery = '';
  bool _loading = false;
  String? _error;
  StreamSubscription<List<Game>>? _gamesSubscription;
  StreamSubscription<List<OrderModel>>? _ordersSubscription;
  StreamSubscription? _wishlistSubscription;

  List<Game> get games =>
      _filteredGames.isEmpty && _searchQuery.isEmpty ? _games : _filteredGames;
  List<Game> get featuredGames => _games.take(5).toList();
  List<OrderModel> get orders => _orders;
  List<String> get wishlist => _wishlist;
  bool get loading => _loading;
  String? get error => _error;

  Stream<List<Game>> get gamesStream => _firestoreService.getGames();

  void listenToGames() {
    _gamesSubscription?.cancel();
    _gamesSubscription = _firestoreService.getGames().listen(
      (gamesList) {
        _games = gamesList;
        _applySearch();
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        notifyListeners();
      },
    );
  }

  void listenToOrders(String userId) {
    _ordersSubscription?.cancel();
    _ordersSubscription = _firestoreService
        .getUserOrders(userId)
        .listen(
          (ordersList) {
            _orders = ordersList;
            notifyListeners();
          },
          onError: (error) {
            _error = error.toString();
            notifyListeners();
          },
        );
  }

  void listenToWishlist(String userId) {
    _wishlistSubscription?.cancel();
    _wishlistSubscription = _firestoreService
        .getUserData(userId)
        .listen(
          (userData) {
            if (userData != null) {
              _wishlist = userData.wishlist;
              notifyListeners();
            }
          },
          onError: (error) {
            _error = error.toString();
            notifyListeners();
          },
        );
  }

  void searchGames(String query) {
    _searchQuery = query;
    _applySearch();
    notifyListeners();
  }

  void _applySearch() {
    if (_searchQuery.isEmpty) {
      _filteredGames = [];
      return;
    }
    final lowerQuery = _searchQuery.toLowerCase();
    _filteredGames = _games.where((game) {
      return game.title.toLowerCase().contains(lowerQuery) ||
          game.category.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  Future<void> toggleWishlist(String userId, String gameId) async {
    await _firestoreService.toggleWishlist(userId, gameId);
  }

  bool isInWishlist(String gameId) => _wishlist.contains(gameId);

  Future<OrderModel?> purchaseGame(String userId, Game game) async {
    _loading = true;
    notifyListeners();

    try {
      final order = await _firestoreService.createOrder(
        userId: userId,
        game: game,
      );
      _loading = false;
      notifyListeners();
      return order;
    } catch (e) {
      _loading = false;
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  List<Game> getWishlistGames() {
    return _games.where((game) => _wishlist.contains(game.id)).toList();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _gamesSubscription?.cancel();
    _ordersSubscription?.cancel();
    _wishlistSubscription?.cancel();
    super.dispose();
  }
}
