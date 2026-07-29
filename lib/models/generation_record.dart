class GenerationRecord {
  const GenerationRecord({
    required this.id,
    required this.categoryId,
    required this.categoryLabel,
    required this.styleLabel,
    required this.beforeImagePath,
    required this.afterImageUrl,
    required this.createdAt,
    this.customStyle,
  });

  final String id;
  final String categoryId;
  final String categoryLabel;
  final String styleLabel;
  final String beforeImagePath;
  final String afterImageUrl;
  final DateTime createdAt;
  final String? customStyle;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'categoryId': categoryId,
      'categoryLabel': categoryLabel,
      'styleLabel': styleLabel,
      'beforeImagePath': beforeImagePath,
      'afterImageUrl': afterImageUrl,
      'createdAt': createdAt.toIso8601String(),
      'customStyle': customStyle,
    };
  }

  factory GenerationRecord.fromJson(Map<String, dynamic> json) {
    return GenerationRecord(
      id: json['id'] as String,
      categoryId: json['categoryId'] as String,
      categoryLabel: json['categoryLabel'] as String,
      styleLabel: json['styleLabel'] as String,
      beforeImagePath: json['beforeImagePath'] as String,
      afterImageUrl: json['afterImageUrl'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      customStyle: json['customStyle'] as String?,
    );
  }
}
