class ItineraryModel {
  final int id;
  final double price;
  final ItineraryProduct product;
  final ItineraryMarket market;
  final ItineraryDestination destination;
  final ItineraryCurrency currency;

  ItineraryModel({
    required this.id,
    required this.price,
    required this.product,
    required this.market,
    required this.destination,
    required this.currency,
  });

  factory ItineraryModel.fromJson(Map<String, dynamic> json) {
    return ItineraryModel(
      id: _toInt(json['id']) ?? 0,
      price: _toDouble(json['price']) ?? 0.0,
      product: ItineraryProduct.fromJson(json['product'] ?? {}),
      market: ItineraryMarket.fromJson(json['market'] ?? {}),
      destination: ItineraryDestination.fromJson(json['destination'] ?? {}),
      currency: ItineraryCurrency.fromJson(json['currency'] ?? {}),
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

class ItineraryProduct {
  final int id;
  final String label;

  ItineraryProduct({required this.id, required this.label});

  factory ItineraryProduct.fromJson(Map<String, dynamic> json) =>
      ItineraryProduct(id: _toInt(json['id']) ?? 0, label: json['label']?.toString() ?? '');

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString());
  }
}

class ItineraryMarket {
  final int id;
  final String label;

  ItineraryMarket({required this.id, required this.label});

  factory ItineraryMarket.fromJson(Map<String, dynamic> json) =>
      ItineraryMarket(id: _toInt(json['id']) ?? 0, label: json['label']?.toString() ?? '');

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString());
  }
}

class ItineraryDestination {
  final int id;
  final String label;

  ItineraryDestination({required this.id, required this.label});

  factory ItineraryDestination.fromJson(Map<String, dynamic> json) =>
      ItineraryDestination(id: _toInt(json['id']) ?? 0, label: json['label']?.toString() ?? '');

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString());
  }
}

class ItineraryCurrency {
  final int id;
  final String label;
  final String acronym;

  ItineraryCurrency({required this.id, required this.label, required this.acronym});

  factory ItineraryCurrency.fromJson(Map<String, dynamic> json) =>
      ItineraryCurrency(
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
