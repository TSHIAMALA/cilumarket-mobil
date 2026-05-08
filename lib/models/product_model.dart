class ProductModel {
  final int id;
  final String label;
  final double? price;
  final CurrencyInfo? currency;

  ProductModel({
    required this.id,
    required this.label,
    this.price,
    this.currency,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: _toInt(json['id']) ?? 0,
      label: json['label']?.toString() ?? '',
      price: json['price'] != null ? double.tryParse(json['price'].toString()) : null,
      currency: json['currency'] != null ? CurrencyInfo.fromJson(json['currency']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'price': price,
    'currency': currency?.toJson(),
  };

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString());
  }
}

class CurrencyInfo {
  final int id;
  final String label;
  final String acronym;

  CurrencyInfo({
    required this.id,
    required this.label,
    required this.acronym,
  });

  factory CurrencyInfo.fromJson(Map<String, dynamic> json) {
    return CurrencyInfo(
      id: _toInt(json['id']) ?? 0,
      label: json['label']?.toString() ?? '',
      acronym: json['acronym']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'acronym': acronym,
  };

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString());
  }
}
