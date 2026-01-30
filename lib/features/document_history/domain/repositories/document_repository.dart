import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/document.dart';

abstract class DocumentRepository {
  Future<Either<Failure, List<Document>>> getAllDocuments();
  Future<Either<Failure, Unit>> saveDocument(Document document);
  Future<Either<Failure, Unit>> deleteDocument(String id);
  Future<Either<Failure, Unit>> toggleFavorite(String id);
  Future<Either<Failure, List<Document>>> searchDocuments(String query);
}