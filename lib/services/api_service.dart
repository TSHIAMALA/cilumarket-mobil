import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

/// Réponse API standardisée
class ApiResponse {
  final String status;
  final String message;
  final dynamic data;

  ApiResponse({required this.status, required this.message, this.data});

  bool get isSuccess => status == 'OK';

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse(
      status: json['status'] ?? 'KO',
      message: json['message'] ?? 'Erreur inconnue',
      data: json['data'],
    );
  }

  factory ApiResponse.error(String message) {
    return ApiResponse(status: 'KO', message: message);
  }
}

class ApiService {
  final http.Client _client = http.Client();

  /// Effectue un appel POST avec login/password
  Future<ApiResponse> post(
    String endpoint, {
    required String login,
    required String password,
    Map<String, String>? extraFields,
  }) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');

      final body = <String, String>{
        'login': login,
        'password': password,
      };

      if (extraFields != null) {
        body.addAll(extraFields);
      }

      final response = await _client.post(
        uri,
        body: body,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () => http.Response('{"status":"KO","message":"Délai de connexion dépassé"}', 408),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return ApiResponse.fromJson(jsonData);
      } else {
        return ApiResponse.error('Erreur serveur (${response.statusCode})');
      }
    } catch (e) {
      return ApiResponse.error('Erreur de connexion: ${e.toString()}');
    }
  }

  /// Appel POST sans authentification (inscription, otp, etc.)
  Future<ApiResponse> postPublic(
    String endpoint, {
    Map<String, String>? fields,
  }) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');

      final response = await _client.post(
        uri,
        body: fields,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () => http.Response('{"status":"KO","message":"Délai de connexion dépassé"}', 408),
      );

      if (response.statusCode == 200) {
        // Parfois le backend PHP ajoute des warnings avant le JSON.
        // On tente d'extraire le JSON valide du corps de la réponse.
        String body = response.body;
        try {
          final jsonData = json.decode(body);
          return ApiResponse.fromJson(jsonData);
        } catch (_) {
          // Essayer d'extraire le JSON après les warnings PHP
          final jsonStart = body.indexOf('{');
          if (jsonStart > 0) {
            body = body.substring(jsonStart);
            try {
              final jsonData = json.decode(body);
              return ApiResponse.fromJson(jsonData);
            } catch (_) {
              return ApiResponse.error('Réponse serveur invalide');
            }
          }
          return ApiResponse.error('Réponse serveur invalide');
        }
      } else {
        return ApiResponse.error('Erreur serveur (${response.statusCode})');
      }
    } catch (e) {
      return ApiResponse.error('Erreur de connexion: ${e.toString()}');
    }
  }

  /// ─── Inscription ───────────────────────────────────────
  Future<ApiResponse> register({
    required String name,
    required String login,
    required String mail,
    required String phone,
    required String password,
    required String verificationMode,
  }) {
    return postPublic(ApiConfig.userInscription, fields: {
      'name': name,
      'login': login,
      'mail': mail,
      'phone': phone,
      'password': password,
      'verificationMode': verificationMode,
    });
  }

  /// ─── Vérification OTP ──────────────────────────────────
  Future<ApiResponse> checkOtp({
    required String userId,
    required String otpId,
  }) {
    return postPublic(ApiConfig.otpCheck, fields: {
      'userId': userId,
      'otpId': otpId,
    });
  }

  /// ─── Mot de passe oublié ─────────────────────────────────
  Future<ApiResponse> forgotPassword({
    required String contact,
    required String verificationMode,
  }) {
    final fields = <String, String>{
      'verificationMode': verificationMode,
    };
    if (verificationMode == 'sms') {
      fields['phone'] = contact;
    } else {
      fields['mail'] = contact;
    }
    return postPublic(ApiConfig.userForgotPassword, fields: fields);
  }

  /// ─── Authentification ──────────────────────────────────
  Future<ApiResponse> authenticate(String login, String password) {
    return post(ApiConfig.login, login: login, password: password);
  }

  /// ─── Données initiales ─────────────────────────────────
  Future<ApiResponse> initializeData(String login, String password) {
    return post(ApiConfig.initializeData, login: login, password: password);
  }

  Future<ApiResponse> initializeDataNotItinerary(String login, String password) {
    return post(ApiConfig.initializeDataNotItinerary, login: login, password: password);
  }

  /// ─── Marchés ───────────────────────────────────────────
  Future<ApiResponse> getMarkets(String login, String password) {
    return post(ApiConfig.marketAll, login: login, password: password);
  }

  Future<ApiResponse> getMarketCountOrderedByStatus(String login, String password, String status) {
    return post(ApiConfig.marketCountOrderedByStatus, login: login, password: password, extraFields: {'status': status});
  }

  /// ─── Produits ──────────────────────────────────────────
  Future<ApiResponse> getProducts(String login, String password) {
    return post(ApiConfig.productAll, login: login, password: password);
  }

  Future<ApiResponse> getProductsByMarket(String login, String password, String marketId) {
    return post(ApiConfig.productByMarket, login: login, password: password, extraFields: {'marketId': marketId});
  }

  /// ─── Monnaies ──────────────────────────────────────────
  Future<ApiResponse> getCurrencies(String login, String password) {
    return post(ApiConfig.currencyAll, login: login, password: password);
  }

  /// ─── Taux ──────────────────────────────────────────────
  Future<ApiResponse> getRates(String login, String password) {
    return post(ApiConfig.rateAll, login: login, password: password);
  }

  /// ─── Destinations ──────────────────────────────────────
  Future<ApiResponse> getDestinations(String login, String password) {
    return post(ApiConfig.destinationAll, login: login, password: password);
  }

  /// ─── Itinéraires ───────────────────────────────────────
  Future<ApiResponse> getItineraries(String login, String password) {
    return post(ApiConfig.itineraryAll, login: login, password: password);
  }

  Future<ApiResponse> getItinerariesByMarket(String login, String password, String marketId) {
    return post(ApiConfig.itineraryByMarket, login: login, password: password, extraFields: {'marketId': marketId});
  }

  Future<ApiResponse> getItinerary(String login, String password, String marketId, String productId, String destinationId) {
    return post(ApiConfig.itineraryByMarketProductDestination, login: login, password: password, extraFields: {
      'marketId': marketId,
      'productId': productId,
      'destinationId': destinationId,
    });
  }

  /// ─── Commandes (Client) ────────────────────────────────
  Future<ApiResponse> createOrderCustomer(String login, String password, String jsonData) {
    return post(ApiConfig.orderedCustomerAdd, login: login, password: password, extraFields: {'data': jsonData});
  }

  /// ─── Commandes (Prescripteur) ──────────────────────────
  Future<ApiResponse> createOrderPrescriptor(String login, String password, String jsonData) {
    return post(ApiConfig.orderedPrescriptorAdd, login: login, password: password, extraFields: {'data': jsonData});
  }

  /// ─── Ajout produit à commande ──────────────────────────
  Future<ApiResponse> addProductToOrder(String login, String password, String jsonData) {
    return post(ApiConfig.orderedAddProduct, login: login, password: password, extraFields: {'data': jsonData});
  }

  /// ─── Validation commande ───────────────────────────────
  Future<ApiResponse> validateOrder(String login, String password, String orderedId) {
    return post(ApiConfig.orderedCreationValidate, login: login, password: password, extraFields: {'orderedId': orderedId});
  }

  /// ─── Suppression produit de commande ───────────────────
  Future<ApiResponse> deleteProductFromOrder(String login, String password, String productItemId) {
    return post(ApiConfig.orderedDeleteProduct, login: login, password: password, extraFields: {'orderedProductId': productItemId});
  }

  /// ─── Annulation commande ───────────────────────────────
  Future<ApiResponse> cancelOrder(String login, String password, String orderedId) {
    return post(ApiConfig.orderedCancel, login: login, password: password, extraFields: {'orderedId': orderedId});
  }

  /// ─── Détail commande ───────────────────────────────────
  Future<ApiResponse> getOrderById(String login, String password, String orderedId) {
    return post(ApiConfig.orderedById, login: login, password: password, extraFields: {'orderedId': orderedId});
  }

  /// ─── Liste commandes client ────────────────────────────
  Future<ApiResponse> getCustomerOrders(String login, String password) {
    return post(ApiConfig.customerOrderedRegister, login: login, password: password);
  }

  /// ─── Liste commandes prescripteur ──────────────────────
  Future<ApiResponse> getPrescriptorOrders(String login, String password) {
    return post(ApiConfig.prescriptorOrderedRegister, login: login, password: password);
  }

  /// ─── Liste commandes marché ────────────────────────────
  Future<ApiResponse> getMarketOrders(String login, String password, String marketId) {
    return post(ApiConfig.marketOrderedRegister, login: login, password: password, extraFields: {'marketId': marketId});
  }

  /// ─── Liste commandes commercial ────────────────────────
  Future<ApiResponse> getCommercialOrders(String login, String password) {
    return post(ApiConfig.commercialOrderRegister, login: login, password: password);
  }

  /// ─── Clients du prescripteur ───────────────────────────
  Future<ApiResponse> getPrescriptorCustomers(String login, String password) {
    return post(ApiConfig.prescriptorCustomer, login: login, password: password);
  }

  /// ─── Créer un client pour le prescripteur ──────────────
  Future<ApiResponse> createPrescriptorCustomer(
    String login,
    String password, {
    required String username,
    required String telephone,
    required String mail,
    required String loginName,
    String legalForm = 'Particulier',
  }) {
    final jsonData = jsonEncode({
      'username': username,
      'legalForm': legalForm,
      'mail': mail,
      'telephone': telephone,
      'login': loginName,
    });
    return post(ApiConfig.prescriptorCustomerAdd,
        login: login, password: password, extraFields: {'data': jsonData});
  }

  /// ─── Prise en charge commande ──────────────────────────
  Future<ApiResponse> supportOrder(String login, String password, String orderedId, {String comment = ''}) {
    return post(ApiConfig.orderedSupported, login: login, password: password, extraFields: {'orderedId': orderedId, 'comment': comment});
  }

  /// ─── Relâcher commande (remettre sur le marché) ────────
  Future<ApiResponse> unsupportOrder(String login, String password, String orderedId, {String comment = ''}) {
    return post(ApiConfig.orderedUnsupported, login: login, password: password, extraFields: {'orderedId': orderedId, 'comment': comment});
  }

  /// ─── Commandes d'un marché par statut ──────────────────
  Future<ApiResponse> getMarketOrdersByStatus(String login, String password, String marketId, String status) {
    return post(ApiConfig.marketAndStatusOrderedRegister, login: login, password: password, extraFields: {
      'marketId': marketId,
      'status': status,
    });
  }

  /// ─── Commandes distributeur non livrées ────────────────
  Future<ApiResponse> getDistributorNotDelivered(String login, String password) {
    return post(ApiConfig.distributorOrderedNotDelivered, login: login, password: password);
  }

  /// ─── Commandes distributeur livrées ────────────────────
  Future<ApiResponse> getDistributorDelivered(String login, String password) {
    return post(ApiConfig.distributorOrderedDelivered, login: login, password: password);
  }

  // =========================================================================
  // PAIEMENT MAKUTA
  // =========================================================================

  /// Initie un paiement CTOB via la plateforme Makuta.
  ///
  /// Le backend Symfony orchestre :
  ///  1. Obtention du token OAuth2 auprès de Makuta
  ///  2. Signature RSA du payload (clé privée côté serveur)
  ///  3. Envoi à l'endpoint CTOB Makuta
  Future<ApiResponse> initiateMakutaPayment({
    required String login,
    required String password,
    required int    orderedId,
    required double amount,
    required String currency,
    required String phone,
    required String operator,
  }) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.makutaInitiatePayment}');

      final body = jsonEncode({
        'login':     login,
        'password':  password,
        'orderedId': orderedId,
        'amount':    amount,
        'currency':  currency,
        'phone':     phone,
        'operator':  operator,
      });

      final response = await _client.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: body,
      ).timeout(
        const Duration(seconds: 60),
        onTimeout: () => http.Response(
          '{"status":"KO","message":"Délai dépassé — Makuta ne répond pas."}',
          408,
        ),
      );

      String rawBody = response.body;
      final jsonStart = rawBody.indexOf('{');
      if (jsonStart > 0) rawBody = rawBody.substring(jsonStart);

      final jsonData = jsonDecode(rawBody);
      return ApiResponse(
        status:  jsonData['status']  ?? 'KO',
        message: jsonData['message'] ?? 'Réponse inattendue.',
        data:    jsonData['data'],
      );
    } catch (e) {
      return ApiResponse.error('Erreur de connexion : ${e.toString()}');
    }
  }

  /// Vérifie le statut d'une transaction Makuta par son ID.
  Future<ApiResponse> getMakutaTransactionStatus(String transactionId) async {
    try {
      final uri = Uri.parse(
        '${ApiConfig.baseUrl}${ApiConfig.makutaTransactionStatus}/$transactionId',
      );
      final response = await _client.get(uri).timeout(const Duration(seconds: 30));
      final jsonData = jsonDecode(response.body);
      return ApiResponse(
        status:  jsonData['status'] ?? 'KO',
        message: jsonData['message'] ?? '',
        data:    jsonData['data'],
      );
    } catch (e) {
      return ApiResponse.error('Erreur : ${e.toString()}');
    }
  }

  void dispose() {
    _client.close();
  }
}

