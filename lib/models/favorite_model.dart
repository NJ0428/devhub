class FavoriteModel {
  final int? id;
  final String toolType;
  final String toolName;
  final String? data;
  final String? title;
  final DateTime createdAt;

  FavoriteModel({
    this.id,
    required this.toolType,
    required this.toolName,
    this.data,
    this.title,
    required this.createdAt,
  });

  factory FavoriteModel.fromMap(Map<String, dynamic> map) {
    return FavoriteModel(
      id: map['id'] as int?,
      toolType: map['tool_type'] as String,
      toolName: map['tool_name'] as String,
      data: map['data'] as String?,
      title: map['title'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tool_type': toolType,
      'tool_name': toolName,
      'data': data,
      'title': title,
      'created_at': createdAt.toIso8601String(),
    };
  }

  FavoriteModel copyWith({
    int? id,
    String? toolType,
    String? toolName,
    String? data,
    String? title,
    DateTime? createdAt,
  }) {
    return FavoriteModel(
      id: id ?? this.id,
      toolType: toolType ?? this.toolType,
      toolName: toolName ?? this.toolName,
      data: data ?? this.data,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
