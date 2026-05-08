class MarketModel {
  final int id;
  final String label;
  final int pcodeId;
  final String pcodeLabel;
  final String? pcodeCategoryLabel;
  final int? orderedsNumber;

  MarketModel({
    required this.id,
    required this.label,
    required this.pcodeId,
    required this.pcodeLabel,
    this.pcodeCategoryLabel,
    this.orderedsNumber,
  });

  factory MarketModel.fromJson(Map<String, dynamic> json) {
    return MarketModel(
      id: _toInt(json['id']) ?? 0,
      label: json['label']?.toString() ?? '',
      pcodeId: _toInt(json['pcodeId']) ?? 0,
      pcodeLabel: json['pcodeLabel']?.toString() ?? '',
      pcodeCategoryLabel: json['pcodeCategoryLabel']?.toString(),
      orderedsNumber: _toInt(json['orderedsNumber']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'pcodeId': pcodeId,
    'pcodeLabel': pcodeLabel,
    'pcodeCategoryLabel': pcodeCategoryLabel,
  };

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString());
  }
}
