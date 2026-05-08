import 'package:flutter/foundation.dart';

class ApiConfig {
  // Basculer à true pour générer le lien avec le serveur en production
  static const bool isProduction = false;

  static String get baseUrl {
    if (isProduction) {
      return 'https://www.cilumarket.com';
    }

    if (kIsWeb) {
      return 'http://127.0.0.1/cilumarkt/cilumarket/public/index.php';
    }
    // On utilise ADB Reverse pour la connexion physique via USB (port 8080 relai vers 80)
    return 'http://127.0.0.1:8080/cilumarkt/cilumarket/public/index.php';
  }

  // ─── Auth & Init ───────────────────────────────────────
  static const String login = '/api/initialize-mobile';
  static const String initializeData = '/api/initialize-data';
  static const String initializeDataNotItinerary = '/api/initialize-data-not-itinerary';
  static const String userInscription = '/api/user-inscription';
  static const String userForgotPassword = '/api/user-forgot-password';
  static const String changePassword = '/api/change-user-password';
  static const String otpCheck = '/api/otp-check';
  static const String userDeletion = '/api/user-deletion';

  // ─── Marchés ───────────────────────────────────────────
  static const String marketAll = '/api/market-register';
  static const String marketCountOrderedByStatus = '/api/market-count-ordered-by-status';

  // ─── Produits ──────────────────────────────────────────
  static const String productAll = '/api/product-register';
  static const String productByMarket = '/api/market-product-register';

  // ─── Monnaies ──────────────────────────────────────────
  static const String currencyAll = '/api/currency-register';

  // ─── Taux ──────────────────────────────────────────────
  static const String rateAll = '/api/rate-register';

  // ─── Destinations ──────────────────────────────────────
  static const String destinationAll = '/api/destination-register';

  // ─── Itinéraires ───────────────────────────────────────
  static const String itineraryAll = '/api/itinerary-register';
  static const String itineraryByMarket = '/api/market-itinerary-register';
  static const String itineraryByMarketProductDestination = '/api/market-product-destination-itinerary';

  // ─── Commandes ─────────────────────────────────────────
  static const String orderedCustomerAdd = '/api/customer-add-ordered';
  static const String orderedPrescriptorAdd = '/api/prescriptor-add-ordered';
  static const String orderedAddProduct = '/api/ordered-add-product';
  static const String orderedCreationValidate = '/api/ordered-creation-validate';
  static const String orderedDeleteProduct = '/api/ordered-delete-product';
  static const String orderedCancel = '/api/ordered-cancel';
  static const String orderedSupported = '/api/ordered-supported';
  static const String orderedUnsupported = '/api/ordered-unsupported';
  static const String orderedById = '/api/ordered-by-id';
  static const String orderedByStatus = '/api/ordered-by-status';

  // ─── Commandes Registres ───────────────────────────────
  static const String customerOrderedRegister = '/api/customer-ordered-register';
  static const String prescriptorOrderedRegister = '/api/prescriptor-ordered-register';
  static const String marketOrderedRegister = '/api/market-ordered-register';
  static const String marketAndStatusOrderedRegister = '/api/market-status-ordered-register';
  static const String commercialOrderRegister = '/api/commercial-order-register';
  static const String commercialOrderToDeliverRegister = '/api/commercial-order-to-deliver-register';
  static const String commercialOrderToDeliverByMarketRegister = '/api/commercial/order-to-deliver-by-market-register';
  static const String distributorOrderedNotDelivered = '/api/distributor-ordered-not-delivered-register';
  static const String distributorOrderedDelivered = '/api/distributor-ordered-delivered-register';

  // ─── Prescripteur Clients ─────────────────────────────
  static const String prescriptorCustomer = '/api/prescriptor-customer-register';
  static const String prescriptorCustomerAdd = '/api/prescriptor-customer-add';

  // ─── Plaintes ──────────────────────────────────────────
  static const String complaintSubCategoryByParent = '/api/complaint-sub-category-by-parent';

  // ─── Paiement Makuta ───────────────────────────────────
  static const String makutaInitiatePayment  = '/api/makuta/initiate-payment';
  static const String makutaTransactionStatus = '/api/makuta/transaction-status';
  static const String makutaTestSignature    = '/api/makuta/test-signature';
}
