import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/utils/file_utils.dart';
import '../models/document_model.dart';

abstract class DocumentLocalDataSource {
  Future<List<DocumentModel>> getAllDocuments();
  Future<void> saveDocument(DocumentModel document);
  Future<void> deleteDocument(String id);
  Future<void> toggleFavorite(String id);
  Future<List<DocumentModel>> searchDocuments(String query);
}

class DocumentLocalDataSourceImpl implements DocumentLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String documentsKey = 'scanned_documents_list';

  DocumentLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<List<DocumentModel>> getAllDocuments() async {
    final jsonString = sharedPreferences.getString(documentsKey);
    if (jsonString == null) return [];

    final List<dynamic> jsonList = jsonDecode(jsonString);
    final docs = jsonList.map((e) => DocumentModel.fromJson(e)).toList();

    final validDocs = <DocumentModel>[];
    for (final doc in docs) {
      if (await fileExists(doc.filePath)) {
        validDocs.add(doc);
      }
    }

    if (validDocs.length != docs.length) {
      await _saveList(validDocs);
    }

    return validDocs;
  }

  @override
  Future<void> saveDocument(DocumentModel document) async {
    final docs = await getAllDocuments();

    if (docs.any((d) => d.filePath == document.filePath)) {
      return;
    }

    docs.add(document);
    await _saveList(docs);
  }

  @override
  Future<void> deleteDocument(String id) async {
    final docs = await getAllDocuments();
    docs.removeWhere((d) => d.id == id);
    await _saveList(docs);
  }

  @override
  Future<void> toggleFavorite(String id) async {
    final docs = await getAllDocuments();
    final index = docs.indexWhere((d) => d.id == id);
    if (index == -1) return;

    final updated = docs[index].copyWith(isFavorite: !docs[index].isFavorite);
    docs[index] = updated;
    await _saveList(docs);
  }

  @override
  Future<List<DocumentModel>> searchDocuments(String query) async {
    final docs = await getAllDocuments();
    final lowerQuery = query.toLowerCase().trim();
    if (lowerQuery.isEmpty) return docs;

    return docs.where((d) => d.name.toLowerCase().contains(lowerQuery)).toList();
  }

  Future<void> _saveList(List<DocumentModel> docs) async {
    final jsonList = docs.map((d) => d.toJson()).toList();
    final jsonString = jsonEncode(jsonList);
    await sharedPreferences.setString(documentsKey, jsonString);
  }
}