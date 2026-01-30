import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/document.dart';
import '../repositories/document_repository.dart';

class GetAllDocuments {
  final DocumentRepository repository;

  GetAllDocuments(this.repository);

  Future<Either<Failure, List<Document>>> call() {
    return repository.getAllDocuments();
  }
}