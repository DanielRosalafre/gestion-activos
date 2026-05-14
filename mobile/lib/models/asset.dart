enum AssetStatus {
  available('AVAILABLE', 'Disponible'),
  assigned('ASSIGNED', 'Asignado'),
  maintenance('MAINTENANCE', 'Mantenimiento'),
  retired('RETIRED', 'Retirado');

  const AssetStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static AssetStatus fromApi(String? value) {
    return AssetStatus.values.firstWhere(
      (status) => status.apiValue == value,
      orElse: () => AssetStatus.available,
    );
  }
}

class Asset {
  const Asset({
    this.id,
    required this.code,
    required this.name,
    required this.category,
    this.serialNumber,
    this.location,
    this.purchaseDate,
    this.purchaseValue,
    required this.status,
  });

  final int? id;
  final String code;
  final String name;
  final String category;
  final String? serialNumber;
  final String? location;
  final String? purchaseDate;
  final double? purchaseValue;
  final AssetStatus status;

  factory Asset.fromJson(Map<String, dynamic> json) {
    return Asset(
      id: json['id'] as int?,
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? '',
      serialNumber: json['serialNumber'] as String?,
      location: json['location'] as String?,
      purchaseDate: json['purchaseDate'] as String?,
      purchaseValue: (json['purchaseValue'] as num?)?.toDouble(),
      status: AssetStatus.fromApi(json['status'] as String?),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'category': category,
      'serialNumber': serialNumber,
      'location': location,
      'purchaseDate': purchaseDate,
      'purchaseValue': purchaseValue,
      'status': status.apiValue,
    };
  }
}
