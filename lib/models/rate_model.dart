class RateModel {
  final int id;
  final double value;
  final CurrencyRef fromCurrency;
  final CurrencyRef toCurrency;

  RateModel({
    required this.id,
    required this.value,
    required this.fromCurrency,
    required this.toCurrency,
  });

  factory RateModel.fromJson(Map<String, dynamic> json) {
    return RateModel(
      id: _toInt(json['id']) ?? 0,
      value: double.tryParse(json['value'].toString()) ?? 0.0,
      fromCurrency: CurrencyRef.fromJson(json['fromCurrency'] ?? {}),
      toCurrency: CurrencyRef.fromJson(json['toCurrency'] ?? {}),
    );
  }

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

  CurrencyRef({
    required this.id,
    required this.label,
    required this.acronym,
  });

  factory CurrencyRef.fromJson(Map<String, dynamic> json) {
    return CurrencyRef(
      id: _toInt(json['id']) ?? 0,
      label: json['label']?.toString() ?? '',
      acronym: json['acronym']?.toString() ?? '',
    );
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString());
  }
}
