import 'package:equatable/equatable.dart';
import '../../domain/entities/document.dart';

class DocumentModel extends Equatable {
  final String id;
  final String filePath;
  final String name;
  final int sizeBytes;
  final DateTime createdAt;
  final bool isFavorite;
  final String mimeType;

  const DocumentModel({
    required this.id,
    required this.filePath,
    required this.name,
    required this.sizeBytes,
    required this.createdAt,
    required this.isFavorite,
    required this.mimeType,
  });

  DocumentModel copyWith({
    String? id,
    String? filePath,
    String? name,
    int? sizeBytes,
    DateTime? createdAt,
    bool? isFavorite,
    String? mimeType,
  }) {
    return DocumentModel(
      id: id ?? this.id,
      filePath: filePath ?? this.filePath,
      name: name ?? this.name,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      createdAt: createdAt ?? this.createdAt,
      isFavorite: isFavorite ?? this.isFavorite,
      mimeType: mimeType ?? this.mimeType,
    );
  }

  factory DocumentModel.fromEntity(Document entity) {
    return DocumentModel(
      id: entity.id,
      filePath: entity.filePath,
      name: entity.name,
      sizeBytes: entity.sizeBytes,
      createdAt: entity.createdAt,
      isFavorite: entity.isFavorite,
      mimeType: entity.mimeType,
    );
  }

  Document toEntity() {
    return Document(
      id: id,
      filePath: filePath,
      name: name,
      sizeBytes: sizeBytes,
      createdAt: createdAt,
      isFavorite: isFavorite,
      mimeType: mimeType,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'filePath': filePath,
    'name': name,
    'sizeBytes': sizeBytes,
    'createdAt': createdAt.toIso8601String(),
    'isFavorite': isFavorite,
    'mimeType': mimeType,
  };

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      id: json['id'] as String,
      filePath: json['filePath'] as String,
      name: json['name'] as String,
      sizeBytes: json['sizeBytes'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isFavorite: json['isFavorite'] as bool,
      mimeType: json['mimeType'] as String,
    );
  }

  @override
  List<Object?> get props => [id];
}