import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/document_repository.dart';

class DeleteDocument {
  final DocumentRepository repository;

  DeleteDocument(this.repository);

  Future<Either<Failure, Unit>> call(String id) {
    return repository.deleteDocument(id);
  }
}