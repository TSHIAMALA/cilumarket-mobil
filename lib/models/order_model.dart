class OrderModel {
  final int id;
  final String number;
  final int status;
  final String? dateCreate;
  final String? dateDelivery;
  final String? comment;
  final bool isDeliver;
  final bool? isCreatedByPrescriptor;
  final double? totalRegularAmount;
  final double? totalCustomerAmount;
  final double? globalItineraryCost;
  final MarketRef? market;
  final CustomerRef? customer;
  final CustomerRef? prescriptor;
  final DestinationRef? destination;
  final CurrencyRef? regularAmountCurrency;
  final CurrencyRef? customerAmountCurrency;
  final CurrencyRef? itineraryCurrency;
  final List<OrderedProductModel>? products;

  OrderModel({
    required this.id,
    required this.number,
    required this.status,
    this.dateCreate,
    this.dateDelivery,
    this.comment,
    this.isDeliver = false,
    this.isCreatedByPrescriptor,
    this.totalRegularAmount,
    this.totalCustomerAmount,
    this.globalItineraryCost,
    this.market,
    this.customer,
    this.prescriptor,
    this.destination,
    this.regularAmountCurrency,
    this.customerAmountCurrency,
    this.itineraryCurrency,
    this.products,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    List<OrderedProductModel>? prods;
    final productsJson = json['products'] ?? json['productList'];
    if (productsJson != null) {
      prods = (productsJson as List)
          .map((p) => OrderedProductModel.fromJson(p))
          .toList();
    }

    return OrderModel(
      id: _toInt(json['id']) ?? 0,
      number: json['number']?.toString() ?? '',
      status: _toInt(json['status']) ?? 0,
      dateCreate: json['dateCreate']?.toString(),
      dateDelivery: json['dateDelivery']?.toString(),
      comment: json['comment']?.toString(),
      isDeliver: json['isDeliver'] is bool ? json['isDeliver'] : (json['isDeliver']?.toString() == 'true'),
      isCreatedByPrescriptor: json['isCreatedByPrescriptor'] is bool ? json['isCreatedByPrescriptor'] : null,
      totalRegularAmount: _toDouble(json['totalRegularAmount']),
      totalCustomerAmount: _toDouble(json['totalCustomerAmount']),
      globalItineraryCost: _toDouble(json['globalItineraryCost']),
      market: json['market'] != null ? MarketRef.fromJson(json['market']) : null,
      customer: json['customer'] != null ? CustomerRef.fromJson(json['customer']) : null,
      prescriptor: json['prescriptor'] != null ? CustomerRef.fromJson(json['prescriptor']) : null,
      destination: json['destination'] != null ? DestinationRef.fromJson(json['destination']) : null,
      regularAmountCurrency: json['regularAmountCurrency'] != null ? CurrencyRef.fromJson(json['regularAmountCurrency']) : null,
      customerAmountCurrency: json['customerAmountCurrency'] != null ? CurrencyRef.fromJson(json['customerAmountCurrency']) : null,
      itineraryCurrency: json['itineraryCurrency'] != null ? CurrencyRef.fromJson(json['itineraryCurrency']) : null,
      products: prods,
    );
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString());
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString());
  }
}

class OrderedProductModel {
  final int id;
  final String productLabel;
  final int productId;
  final double unitPrice;
  final String unitPriceCurrency;
  final int quantity;
  final double regularAmount;
  final double? customerAmount;
  final String? customerAmountCurrencyLabel;
  final double? itineraryUnitPrice;
  final double? totalProductItineraryCost;

  OrderedProductModel({
    required this.id,
    required this.productLabel,
    required this.productId,
    required this.unitPrice,
    required this.unitPriceCurrency,
    required this.quantity,
    required this.regularAmount,
    this.customerAmount,
    this.customerAmountCurrencyLabel,
    this.itineraryUnitPrice,
    this.totalProductItineraryCost,
  });

  factory OrderedProductModel.fromJson(Map<String, dynamic> json) {
    final productObj = json['product'] as Map<String, dynamic>?;
    
    final unitPriceCurObj = json['unitPriceCurrency'] as Map<String, dynamic>?;
    final customerAmountCurObj = json['customerAmountCurrency'] as Map<String, dynamic>?;
    
    return OrderedProductModel(
      id: OrderModel._toInt(json['id']) ?? 0,
      productLabel: json['productLabel']?.toString() ?? productObj?['label']?.toString() ?? '',
      productId: OrderModel._toInt(json['productId']) ?? OrderModel._toInt(productObj?['id']) ?? 0,
      unitPrice: OrderModel._toDouble(json['unitPrice']) ?? 0.0,
      unitPriceCurrency: json['unitPriceCurrency'] is String ? json['unitPriceCurrency'] : unitPriceCurObj?['acronym']?.toString() ?? unitPriceCurObj?['label']?.toString() ?? '',
      quantity: OrderModel._toInt(json['quantity']) ?? 0,
      regularAmount: OrderModel._toDouble(json['regularAmount']) ?? 0.0,
      customerAmount: OrderModel._toDouble(json['customerAmount']),
      customerAmountCurrencyLabel: json['customerAmountCurrencyLabel'] is String ? json['customerAmountCurrencyLabel'] : customerAmountCurObj?['acronym']?.toString() ?? customerAmountCurObj?['label']?.toString(),
      itineraryUnitPrice: OrderModel._toDouble(json['itineraryUnitPrice']),
      totalProductItineraryCost: OrderModel._toDouble(json['totalProductItineraryCost']),
    );
  }
}

class MarketRef {
  final int id;
  final String label;

  MarketRef({required this.id, required this.label});

  factory MarketRef.fromJson(Map<String, dynamic> json) =>
      MarketRef(id: _toInt(json['id']) ?? 0, label: json['label']?.toString() ?? '');

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString());
  }
}

class CustomerRef {
  final int id;
  final String username;
  final String? telephone;
  final String? email;

  CustomerRef({required this.id, required this.username, this.telephone, this.email});

  factory CustomerRef.fromJson(Map<String, dynamic> json) =>
      CustomerRef(
        id: _toInt(json['id']) ?? 0,
        username: json['username']?.toString() ?? '',
        telephone: json['telephone']?.toString(),
        email: json['email']?.toString() ?? json['mail']?.toString() ?? json['emailAddress']?.toString(),
      );

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString());
  }
}

class DestinationRef {
  final int id;
  final String label;

  DestinationRef({required this.id, required this.label});

  factory DestinationRef.fromJson(Map<String, dynamic> json) =>
      DestinationRef(id: _toInt(json['id']) ?? 0, label: json['label']?.toString() ?? '');

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString());
  }
}

class CurrencyRef {
  final int id;
  final String label;
  final String acronym;

  CurrencyRef({required this.id, required this.label, required this.acronym});

  factory CurrencyRef.fromJson(Map<String, dynamic> json) =>
      CurrencyRef(
        id: _toInt(json['id']) ?? 0,
        label: json['label']?.toString() ?? '',
        acronym: json['acronym']?.toString() ?? '',
      );

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString());
  }
}
