class Document {
  final String id;
  final String filePath;
  final String name;
  final int sizeBytes;
  final DateTime createdAt;
  final bool isFavorite;
  final String mimeType;

  Document({
    required this.id,
    required this.filePath,
    required this.name,
    required this.sizeBytes,
    required this.createdAt,
    this.isFavorite = false,
    this.mimeType = 'application/pdf',
  });

  Document copyWith({
    String? id,
    String? filePath,
    String? name,
    int? sizeBytes,
    DateTime? createdAt,
    bool? isFavorite,
    String? mimeType,
  }) {
    return Document(
      id: id ?? this.id,
      filePath: filePath ?? this.filePath,
      name: name ?? this.name,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      createdAt: createdAt ?? this.createdAt,
      isFavorite: isFavorite ?? this.isFavorite,
      mimeType: mimeType ?? this.mimeType,
    );
  }
}