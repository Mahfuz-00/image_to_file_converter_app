import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/document.dart';
import '../repositories/document_repository.dart';

class SearchDocuments {
  final DocumentRepository repository;

  SearchDocuments(this.repository);

  Future<Either<Failure, List<Document>>> call(String query) {
    return repository.searchDocuments(query);
  }
}