class HistoryModel {
  final int? id;
  final String toolType;
  final String toolName;
  final String? inputData;
  final String? outputData;
  final DateTime createdAt;

  HistoryModel({
    this.id,
    required this.toolType,
    required this.toolName,
    this.inputData,
    this.outputData,
    required this.createdAt,
  });

  factory HistoryModel.fromMap(Map<String, dynamic> map) {
    return HistoryModel(
      id: map['id'] as int?,
      toolType: map['tool_type'] as String,
      toolName: map['tool_name'] as String,
      inputData: map['input_data'] as String?,
      outputData: map['output_data'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tool_type': toolType,
      'tool_name': toolName,
      'input_data': inputData,
      'output_data': outputData,
      'created_at': createdAt.toIso8601String(),
    };
  }

  HistoryModel copyWith({
    int? id,
    String? toolType,
    String? toolName,
    String? inputData,
    String? outputData,
    DateTime? createdAt,
  }) {
    return HistoryModel(
      id: id ?? this.id,
      toolType: toolType ?? this.toolType,
      toolName: toolName ?? this.toolName,
      inputData: inputData ?? this.inputData,
      outputData: outputData ?? this.outputData,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
