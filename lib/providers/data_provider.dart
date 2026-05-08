import 'package:flutter/material.dart';
import '../models/market_model.dart';
import '../models/currency_model.dart';
import '../models/product_model.dart';
import '../models/rate_model.dart';
import '../models/destination_model.dart';
import '../models/order_model.dart';
import '../services/api_service.dart';

class DataProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  // ─── Données référentielles ───────────────────────────
  List<MarketModel> _markets = [];
  List<CurrencyModel> _currencies = [];
  List<ProductModel> _products = [];
  List<RateModel> _rates = [];
  List<DestinationModel> _destinations = [];
  List<OrderModel> _orders = [];
  Map<int, int> _marketOrderCounts = {};

  // ─── Données distributeur ─────────────────────────────
  List<OrderModel> _distributorNotDelivered = [];
  List<OrderModel> _distributorDelivered = [];

  // ─── États ────────────────────────────────────────────
  bool _isLoadingMarkets = false;
  bool _isLoadingProducts = false;
  bool _isLoadingOrders = false;
  bool _isLoadingInitData = false;
  bool _isLoadingDistributorOrders = false;
  bool _isLoadingMarketCounts = false;
  String _errorMessage = '';

  // ─── Getters ──────────────────────────────────────────
  List<MarketModel> get markets => _markets;
  List<CurrencyModel> get currencies => _currencies;
  List<ProductModel> get products => _products;
  List<RateModel> get rates => _rates;
  List<DestinationModel> get destinations => _destinations;
  List<OrderModel> get orders => _orders;
  Map<int, int> get marketOrderCounts => _marketOrderCounts;
  List<OrderModel> get distributorNotDelivered => _distributorNotDelivered;
  List<OrderModel> get distributorDelivered => _distributorDelivered;

  bool get isLoadingMarkets => _isLoadingMarkets;
  bool get isLoadingProducts => _isLoadingProducts;
  bool get isLoadingOrders => _isLoadingOrders;
  bool get isLoadingInitData => _isLoadingInitData;
  bool get isLoadingDistributorOrders => _isLoadingDistributorOrders;
  bool get isLoadingMarketCounts => _isLoadingMarketCounts;
  String get errorMessage => _errorMessage;

  // ─── Initialisation des données ───────────────────────
  Future<bool> initializeData(String login, String password) async {
    _isLoadingInitData = true;
    _errorMessage = '';
    notifyListeners();

    final response = await _apiService.initializeData(login, password);

    if (response.isSuccess && response.data != null) {
      final dataList = response.data as List;
      if (dataList.isNotEmpty) {
        final data = dataList[0] as Map<String, dynamic>;

        // Marchés
        if (data['markets'] != null) {
          _markets = (data['markets'] as List)
              .map((m) => MarketModel.fromJson(m))
              .toList();
        }

        // Monnaies
        if (data['currencies'] != null) {
          _currencies = (data['currencies'] as List)
              .map((c) => CurrencyModel.fromJson(c))
              .toList();
        }

        // Taux
        if (data['rates'] != null) {
          _rates = (data['rates'] as List)
              .map((r) => RateModel.fromJson(r))
              .toList();
        }
      }

      // Charger les compteurs de commandes disponibles par marché (non-bloquant)
      _loadMarketOrderCounts(login, password);

      _isLoadingInitData = false;
      notifyListeners();
      return true;
    } else {
      _errorMessage = response.message;
      _isLoadingInitData = false;
      notifyListeners();
      return false;
    }
  }

  // ─── Compteurs commandes disponibles par marché ────
  Future<void> _loadMarketOrderCounts(String login, String password) async {
    _isLoadingMarketCounts = true;
    notifyListeners();

    final counts = <int, int>{};
    await Future.wait(_markets.map((market) async {
      final response = await _apiService.getMarketOrdersByStatus(
        login, password, market.id.toString(), '1',
      );
      if (response.isSuccess && response.data != null) {
        counts[market.id] = (response.data as List).length;
      } else {
        counts[market.id] = 0;
      }
    }));
    _marketOrderCounts = counts;
    _isLoadingMarketCounts = false;
    notifyListeners();
  }

  // ─── Marchés ──────────────────────────────────────────
  Future<void> loadMarkets(String login, String password) async {
    _isLoadingMarkets = true;
    notifyListeners();

    final response = await _apiService.getMarkets(login, password);

    if (response.isSuccess && response.data != null) {
      _markets = (response.data as List)
          .map((m) => MarketModel.fromJson(m))
          .toList();
    }

    _isLoadingMarkets = false;
    notifyListeners();
  }

  // ─── Produits par marché ──────────────────────────────
  Future<void> loadProductsByMarket(String login, String password, String marketId) async {
    _isLoadingProducts = true;
    _products = [];
    notifyListeners();

    final response = await _apiService.getProductsByMarket(login, password, marketId);

    if (response.isSuccess && response.data != null) {
      _products = (response.data as List)
          .map((p) => ProductModel.fromJson(p))
          .toList();
    }

    _isLoadingProducts = false;
    notifyListeners();
  }

  // ─── Destinations ─────────────────────────────────────
  Future<void> loadDestinations(String login, String password) async {
    final response = await _apiService.getDestinations(login, password);

    if (response.isSuccess && response.data != null) {
      _destinations = (response.data as List)
          .map((d) => DestinationModel.fromJson(d))
          .toList();
    }
    notifyListeners();
  }

  // ─── Commandes client ─────────────────────────────────
  Future<void> loadCustomerOrders(String login, String password) async {
    _isLoadingOrders = true;
    notifyListeners();

    final response = await _apiService.getCustomerOrders(login, password);

    if (response.isSuccess && response.data != null) {
      _orders = (response.data as List)
          .map((o) => OrderModel.fromJson(o))
          .toList();
    }

    _isLoadingOrders = false;
    notifyListeners();
  }

  // ─── Commandes prescripteur ───────────────────────────
  Future<void> loadPrescriptorOrders(String login, String password) async {
    _isLoadingOrders = true;
    notifyListeners();

    final response = await _apiService.getPrescriptorOrders(login, password);

    if (response.isSuccess && response.data != null) {
      _orders = (response.data as List)
          .map((o) => OrderModel.fromJson(o))
          .toList();
    }

    _isLoadingOrders = false;
    notifyListeners();
  }

  // ─── Commandes commercial ─────────────────────────────
  Future<void> loadCommercialOrders(String login, String password) async {
    _isLoadingOrders = true;
    notifyListeners();

    final response = await _apiService.getCommercialOrders(login, password);

    if (response.isSuccess && response.data != null) {
      _orders = (response.data as List)
          .map((o) => OrderModel.fromJson(o))
          .toList();
    }

    _isLoadingOrders = false;
    notifyListeners();
  }

  // ─── Commandes distributeur non livrées ────────────────
  Future<void> loadDistributorNotDelivered(String login, String password) async {
    _isLoadingDistributorOrders = true;
    notifyListeners();

    final response = await _apiService.getDistributorNotDelivered(login, password);

    if (response.isSuccess && response.data != null) {
      _distributorNotDelivered = (response.data as List)
          .map((o) => OrderModel.fromJson(o))
          .toList();
    }

    _isLoadingDistributorOrders = false;
    notifyListeners();
  }

  // ─── Commandes distributeur livrées ────────────────────
  Future<void> loadDistributorDelivered(String login, String password) async {
    _isLoadingDistributorOrders = true;
    notifyListeners();

    final response = await _apiService.getDistributorDelivered(login, password);

    if (response.isSuccess && response.data != null) {
      _distributorDelivered = (response.data as List)
          .map((o) => OrderModel.fromJson(o))
          .toList();
    }

    _isLoadingDistributorOrders = false;
    notifyListeners();
  }

  // ─── Détail commande ──────────────────────────────────
  Future<OrderModel?> getOrderDetail(String login, String password, String orderedId) async {
    final response = await _apiService.getOrderById(login, password, orderedId);

    if (response.isSuccess && response.data != null) {
      final dataList = response.data as List;
      if (dataList.isNotEmpty) {
        return OrderModel.fromJson(dataList[0]);
      }
    }
    return null;
  }

  void clearProducts() {
    _products = [];
    notifyListeners();
  }

  void clearOrders() {
    _orders = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}
