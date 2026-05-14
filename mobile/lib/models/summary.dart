class AssetSummary {
  const AssetSummary({
    required this.totalAssets,
    required this.totalEmployees,
    required this.activeAssignments,
    required this.totalAssetValue,
  });

  final int totalAssets;
  final int totalEmployees;
  final int activeAssignments;
  final double totalAssetValue;

  factory AssetSummary.fromJson(Map<String, dynamic> json) {
    return AssetSummary(
      totalAssets: _readInt(json, 'totalAssets'),
      totalEmployees: _readInt(json, 'totalEmployees'),
      activeAssignments: _readInt(json, 'activeAssignments'),
      totalAssetValue: (json['totalAssetValue'] as num?)?.toDouble() ?? 0,
    );
  }

  static int _readInt(Map<String, dynamic> json, String key) {
    return (json[key] as num?)?.toInt() ?? 0;
  }
}
