import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/document.dart';
import '../../domain/usecases/get_documents.dart';
import '../../domain/usecases/save_document.dart';
import '../../domain/usecases/delete_document.dart';
import '../../domain/usecases/toggle_favorite.dart';
import '../../domain/usecases/search_documents.dart';

part 'document_event.dart';
part 'document_state.dart';

enum DocumentSortType { name, type, size, time }

class DocumentBloc extends Bloc<DocumentEvent, DocumentState> {
  final GetAllDocuments getAllDocuments;
  final SaveDocument saveDocument;
  final DeleteDocument deleteDocument;
  final ToggleFavorite toggleFavorite;
  final SearchDocuments searchDocuments;

  List<Document> _allDocuments = [];
  DocumentSortType _currentSort = DocumentSortType.time;

  DocumentBloc({
    required this.getAllDocuments,
    required this.saveDocument,
    required this.deleteDocument,
    required this.toggleFavorite,
    required this.searchDocuments,
  }) : super(DocumentInitial()) {
    on<LoadDocuments>(_onLoad);
    on<AddDocument>(_onAdd);
    on<DeleteDocumentEvent>(_onDelete);
    on<ToggleFavoriteEvent>(_onToggle);
    on<SearchDocumentEvent>(_onSearch);
    on<SortDocumentsEvent>(_onSort);
  }

  Future<void> _onLoad(
      LoadDocuments event,
      Emitter<DocumentState> emit,
      ) async {
    emit(DocumentLoading());
    final result = await getAllDocuments();
    result.fold(
          (failure) => emit(DocumentError(failure.message)),
          (docs) async {
        //Where files that no longer exist on disk are handled, Removed files that no longer exist
        final existingDocs = <Document>[];
        for (final d in docs) {
          if (File(d.filePath).existsSync()) {
            existingDocs.add(d);
          } else {
            // Delete file from storage
            await deleteDocument(d.id);
          }
        }

        _allDocuments = _sortDocuments(existingDocs, _currentSort);
        emit(DocumentLoaded(_allDocuments));
      },
    );
  }


  Future<void> _onAdd(
      AddDocument event,
      Emitter<DocumentState> emit,
      ) async {
    // Preventing duplicates.
    final exists = _allDocuments.any((d) => d.filePath == event.document.filePath);
    if (exists) return;

    final result = await saveDocument(event.document);
    if (result.isRight()) {
      add(LoadDocuments());
    }
  }


  Future<void> _onDelete(
      DeleteDocumentEvent event,
      Emitter<DocumentState> emit,
      ) async {
    final result = await deleteDocument(event.id);
    if (result.isRight()) {
      add(LoadDocuments());
    }
  }

  Future<void> _onToggle(ToggleFavoriteEvent event, Emitter<DocumentState> emit) async {
    final index = _allDocuments.indexWhere((d) => d.id == event.id);
    if (index == -1) return;

    final originalDoc = _allDocuments[index];

    _allDocuments[index] = originalDoc.copyWith(
      isFavorite: !originalDoc.isFavorite,
    );

    void emitCurrentState() {
      if (state is DocumentLoaded) {
        final currentState = state as DocumentLoaded;

        if (currentState.documents.length < _allDocuments.length) {
          final updatedFilteredList = currentState.documents.map((doc) {
            return doc.id == event.id ? _allDocuments[index] : doc;
          }).toList();
          emit(DocumentLoaded(updatedFilteredList));
        } else {
          emit(DocumentLoaded(List<Document>.from(_allDocuments)));
        }
      }
    }

    emitCurrentState();

    try {
      final result = await toggleFavorite(event.id);

      result.fold(
            (failure) {
          _allDocuments[index] = originalDoc;
          emitCurrentState();
          _showError(emit, "Failed to update favorite");
        },
            (_) => null,
      );

    } catch (e) {
      _allDocuments[index] = originalDoc;
      emitCurrentState();
    }
  }

  void _showError(Emitter<DocumentState> emit, String message) {
    debugPrint(message);
  }

  void _onSort(SortDocumentsEvent event, Emitter<DocumentState> emit) {
    _currentSort = event.sortType;

    final sorted = _sortDocuments(_allDocuments, _currentSort, ascending: event.ascending);

    _allDocuments = sorted;

    emit(DocumentLoaded(List<Document>.from(_allDocuments)));
  }



  Future<void> _onSearch(
      SearchDocumentEvent event,
      Emitter<DocumentState> emit,
      ) async {
    emit(DocumentLoading());
    final result = await searchDocuments(event.query);
    result.fold(
          (failure) => emit(DocumentError(failure.message)),
          (docs) {
        final sorted = _sortDocuments(docs, _currentSort);
        emit(DocumentLoaded(sorted));
      },
    );
  }

  List<Document> _sortDocuments(
      List<Document> docs,
      DocumentSortType type, {
        bool ascending = true,
      }) {
    final list = List<Document>.from(docs);

    int compare<T extends Comparable>(T a, T b) => ascending ? a.compareTo(b) : b.compareTo(a);

    switch (type) {
      case DocumentSortType.name:
        list.sort((a, b) => compare(a.name.toLowerCase(), b.name.toLowerCase()));
        break;

      case DocumentSortType.type:
        list.sort((a, b) {
          final aExt = a.name.split('.').last.toLowerCase();
          final bExt = b.name.split('.').last.toLowerCase();
          return compare(aExt, bExt);
        });
        break;

      case DocumentSortType.size:
        list.sort((a, b) => compare(a.sizeBytes, b.sizeBytes));
        break;

      case DocumentSortType.time:
        list.sort((a, b) => compare(a.createdAt, b.createdAt));
        break;
    }

    return list;
  }
}
