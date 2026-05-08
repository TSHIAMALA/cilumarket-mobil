class CurrencyModel {
  final int id;
  final String label;
  final String acronym;
  final bool isLocal;

  CurrencyModel({
    required this.id,
    required this.label,
    required this.acronym,
    required this.isLocal,
  });

  factory CurrencyModel.fromJson(Map<String, dynamic> json) {
    return CurrencyModel(
      id: _toInt(json['id']) ?? 0,
      label: json['label']?.toString() ?? '',
      acronym: json['acronym']?.toString() ?? '',
      isLocal: json['isLocal'] is bool ? json['isLocal'] : (json['isLocal']?.toString() == 'true'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'acronym': acronym,
    'isLocal': isLocal,
  };

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString());
  }
}
