import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/document_repository.dart';

class ToggleFavorite {
  final DocumentRepository repository;

  ToggleFavorite(this.repository);

  Future<Either<Failure, Unit>> call(String id) {
    return repository.toggleFavorite(id);
  }
}