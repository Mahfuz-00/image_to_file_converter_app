part of 'document_bloc.dart';

abstract class DocumentEvent extends Equatable {
  const DocumentEvent();

  @override
  List<Object?> get props => [];
}

class LoadDocuments extends DocumentEvent {}

class AddDocument extends DocumentEvent {
  final Document document;
  const AddDocument(this.document);
  @override
  List<Object?> get props => [document];
}

class DeleteDocumentEvent extends DocumentEvent {
  final String id;
  const DeleteDocumentEvent(this.id);
  @override
  List<Object?> get props => [id];
}

class ToggleFavoriteEvent extends DocumentEvent {
  final String id;
  const ToggleFavoriteEvent(this.id);
  @override
  List<Object?> get props => [id];
}

class SearchDocumentEvent extends DocumentEvent {
  final String query;
  const SearchDocumentEvent(this.query);
  @override
  List<Object?> get props => [query];
}

class SortDocumentsEvent extends DocumentEvent {
  final DocumentSortType sortType;
  final bool ascending;
  const SortDocumentsEvent(this.sortType, {this.ascending = true});

  @override
  List<Object?> get props => [sortType, ascending];
}
