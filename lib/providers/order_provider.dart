import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/market_model.dart';
import '../models/product_model.dart';
import '../models/destination_model.dart';
import '../models/currency_model.dart';
import '../services/api_service.dart';

/// Élément du panier (produit avec quantité et monnaie client)
class CartItem {
  final ProductModel product;
  int quantity;
  double customerAmount;
  CurrencyModel? customerAmountCurrency;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.customerAmount = 0,
    this.customerAmountCurrency,
  });

  double get regularTotal => (product.price ?? 0) * quantity;
}

/// Provider pour gérer le flux complet de création de commande
class OrderProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  // ─── État du wizard ───────────────────────────────────
  int _currentStep = 0;
  bool _isLoading = false;
  String _errorMessage = '';
  String _successMessage = '';

  // ─── Données sélectionnées ────────────────────────────
  MarketModel? _selectedMarket;
  DestinationModel? _selectedDestination;
  bool _isDeliver = false;
  DateTime? _dateDelivery;
  String _comment = '';
  List<CartItem> _cartItems = [];
  int? _prescriptorCustomerId;

  // ─── Commande créée ───────────────────────────────────
  int? _createdOrderId;
  String? _createdOrderNumber;

  // ─── Getters ──────────────────────────────────────────
  int get currentStep => _currentStep;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  String get successMessage => _successMessage;
  MarketModel? get selectedMarket => _selectedMarket;
  DestinationModel? get selectedDestination => _selectedDestination;
  bool get isDeliver => _isDeliver;
  DateTime? get dateDelivery => _dateDelivery;
  String get comment => _comment;
  List<CartItem> get cartItems => _cartItems;
  int? get createdOrderId => _createdOrderId;
  String? get createdOrderNumber => _createdOrderNumber;

  int? get prescriptorCustomerId => _prescriptorCustomerId;
  double get cartTotal => _cartItems.fold(0, (sum, item) => sum + item.regularTotal);
  int get cartItemCount => _cartItems.fold(0, (sum, item) => sum + item.quantity);
  bool get hasItems => _cartItems.isNotEmpty;

  // ─── Navigation wizard ────────────────────────────────
  void setStep(int step) {
    _currentStep = step;
    notifyListeners();
  }

  void nextStep() {
    _currentStep++;
    notifyListeners();
  }

  void previousStep() {
    if (_currentStep > 0) {
      _currentStep--;
      notifyListeners();
    }
  }

  // ─── Sélections ───────────────────────────────────────
  void selectMarket(MarketModel market) {
    _selectedMarket = market;
    // Vider le panier si changement de marché
    _cartItems = [];
    notifyListeners();
  }

  void selectDestination(DestinationModel destination) {
    _selectedDestination = destination;
    notifyListeners();
  }

  void setIsDeliver(bool value) {
    _isDeliver = value;
    notifyListeners();
  }

  void setDateDelivery(DateTime? date) {
    _dateDelivery = date;
    notifyListeners();
  }

  void setComment(String comment) {
    _comment = comment;
    notifyListeners();
  }

  void setPrescriptorCustomerId(int? id) {
    _prescriptorCustomerId = id;
    notifyListeners();
  }

  // ─── Panier ───────────────────────────────────────────
  void addToCart(ProductModel product, {int qty = 1, double customerAmt = 0, CurrencyModel? currency}) {
    // Vérifier si le produit existe déjà
    final existingIndex = _cartItems.indexWhere((item) => item.product.id == product.id);
    if (existingIndex >= 0) {
      _cartItems[existingIndex].quantity += qty;
    } else {
      _cartItems.add(CartItem(
        product: product,
        quantity: qty,
        customerAmount: customerAmt,
        customerAmountCurrency: currency,
      ));
    }
    notifyListeners();
  }

  void removeFromCart(int productId) {
    _cartItems.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  void updateCartItemQuantity(int productId, int newQty) {
    final index = _cartItems.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      if (newQty <= 0) {
        _cartItems.removeAt(index);
      } else {
        _cartItems[index].quantity = newQty;
      }
      notifyListeners();
    }
  }

  void updateCartItemCustomerAmount(int productId, double amount) {
    final index = _cartItems.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      _cartItems[index].customerAmount = amount;
      notifyListeners();
    }
  }

  void clearCart() {
    _cartItems = [];
    notifyListeners();
  }

  // ─── Flux de commande ─────────────────────────────────

  /// Étape 1: Créer la commande (obtenir orderedId)
  Future<bool> createOrder(String login, String password, {int? customerId}) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    final jsonPayload = <String, dynamic>{
      'marketId': _selectedMarket!.id.toString(),
      'destinationId': _selectedDestination!.id.toString(),
      'isDeliver': _isDeliver,
      'comment': _comment,
    };

    if (_isDeliver && _dateDelivery != null) {
      jsonPayload['dateDelivery'] = _dateDelivery!.toIso8601String().substring(0, 10);
    }

    if (customerId != null) {
      jsonPayload['customerId'] = customerId.toString();
    }

    ApiResponse response;
    if (customerId != null) {
      // Commande prescripteur
      response = await _apiService.createOrderPrescriptor(
        login, password, json.encode(jsonPayload),
      );
    } else {
      // Commande client
      response = await _apiService.createOrderCustomer(
        login, password, json.encode(jsonPayload),
      );
    }

    if (response.isSuccess && response.data != null) {
      final dataList = response.data as List;
      if (dataList.isNotEmpty) {
        _createdOrderId = dataList[0]['id'];
        _createdOrderNumber = dataList[0]['number'];
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _errorMessage = response.message;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Étape 2: Ajouter chaque produit du panier à la commande
  Future<bool> addAllProductsToOrder(String login, String password) async {
    if (_createdOrderId == null) {
      _errorMessage = 'Commande non créée';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    for (final item in _cartItems) {
      final jsonPayload = json.encode({
        'orderedId': _createdOrderId.toString(),
        'productId': item.product.id.toString(),
        'cmdQte': item.quantity,
        'customerAmount': item.customerAmount,
        'customerAmountCurrencyId': item.customerAmountCurrency?.id.toString() ?? '',
      });

      final response = await _apiService.addProductToOrder(login, password, jsonPayload);

      if (!response.isSuccess) {
        _errorMessage = 'Erreur pour "${item.product.label}": ${response.message}';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    }

    _isLoading = false;
    notifyListeners();
    return true;
  }

  /// Ajouter un produit individuel à une commande existante
  Future<bool> addSingleProductToOrder(
    String login,
    String password,
    String orderedId,
    ProductModel product,
    int qty,
    double customerAmount,
    CurrencyModel? currency,
  ) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    final jsonPayload = json.encode({
      'orderedId': orderedId,
      'productId': product.id.toString(),
      'cmdQte': qty,
      'customerAmount': customerAmount,
      'customerAmountCurrencyId': currency?.id.toString() ?? '',
    });

    final response = await _apiService.addProductToOrder(login, password, jsonPayload);

    _isLoading = false;
    if (response.isSuccess) {
      notifyListeners();
      return true;
    } else {
      _errorMessage = response.message;
      notifyListeners();
      return false;
    }
  }

  /// Étape 3: Valider la commande
  Future<bool> validateOrder(String login, String password) async {
    if (_createdOrderId == null) {
      _errorMessage = 'Commande non créée';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    final response = await _apiService.validateOrder(
      login, password, _createdOrderId.toString(),
    );

    if (response.isSuccess) {
      _successMessage = 'Commande $_createdOrderNumber validée avec succès !';
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _errorMessage = response.message;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Valider une commande existante
  Future<bool> validateExistingOrder(String login, String password, String orderedId) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    final response = await _apiService.validateOrder(
      login, password, orderedId,
    );

    _isLoading = false;
    if (response.isSuccess) {
      _successMessage = 'Commande validée avec succès !';
      notifyListeners();
      return true;
    } else {
      _errorMessage = response.message;
      notifyListeners();
      return false;
    }
  }

  /// Flux complet : créer → ajouter produits → valider
  Future<bool> submitFullOrder(String login, String password, {int? customerId}) async {
    // Étape 1
    final created = await createOrder(login, password, customerId: customerId);
    if (!created) return false;

    // Étape 2
    final productsAdded = await addAllProductsToOrder(login, password);
    if (!productsAdded) return false;

    // Étape 3
    final validated = await validateOrder(login, password);
    return validated;
  }

  /// Annuler une commande
  Future<bool> cancelOrder(String login, String password, String orderedId) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    final response = await _apiService.cancelOrder(login, password, orderedId);

    _isLoading = false;
    if (response.isSuccess) {
      _successMessage = 'Commande annulée avec succès';
      notifyListeners();
      return true;
    } else {
      _errorMessage = response.message;
      notifyListeners();
      return false;
    }
  }

  /// Supprimer un produit d'une commande
  Future<bool> deleteProductFromOrder(String login, String password, String productItemId) async {
    final response = await _apiService.deleteProductFromOrder(login, password, productItemId);
    return response.isSuccess;
  }

  /// Réinitialiser le wizard
  void reset() {
    _currentStep = 0;
    _selectedMarket = null;
    _selectedDestination = null;
    _isDeliver = false;
    _dateDelivery = null;
    _comment = '';
    _cartItems = [];
    _prescriptorCustomerId = null;
    _createdOrderId = null;
    _createdOrderNumber = null;
    _errorMessage = '';
    _successMessage = '';
    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}
