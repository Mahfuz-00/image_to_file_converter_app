import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/document.dart';
import '../repositories/document_repository.dart';

class SaveDocument {
  final DocumentRepository repository;

  SaveDocument(this.repository);

  Future<Either<Failure, Unit>> call(Document document) {
    return repository.saveDocument(document);
  }
}