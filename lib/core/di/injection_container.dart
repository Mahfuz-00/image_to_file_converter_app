import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/document_history/data/repositories/document_repository_impl.dart';
import '../../features/document_history/data/sources/document_local_datasource.dart';
import '../../features/document_history/domain/repositories/document_repository.dart';
import '../../features/document_history/domain/usecases/delete_document.dart';
import '../../features/document_history/domain/usecases/get_documents.dart';
import '../../features/document_history/domain/usecases/save_document.dart';
import '../../features/document_history/domain/usecases/search_documents.dart';
import '../../features/document_history/domain/usecases/toggle_favorite.dart';
import '../../features/document_history/presentation/bloc/document_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Bloc
  sl.registerFactory(
        () => DocumentBloc(
      getAllDocuments: sl(),
      saveDocument: sl(),
      deleteDocument: sl(),
      toggleFavorite: sl(),
      searchDocuments: sl(),
    ),
  );

  // Usecases
  sl.registerLazySingleton(() => GetAllDocuments(sl()));
  sl.registerLazySingleton(() => SaveDocument(sl()));
  sl.registerLazySingleton(() => DeleteDocument(sl()));
  sl.registerLazySingleton(() => ToggleFavorite(sl()));
  sl.registerLazySingleton(() => SearchDocuments(sl()));

  // Repository
  sl.registerLazySingleton<DocumentRepository>(
        () => DocumentRepositoryImpl(localDataSource: sl()),
  );

  // Data sources
  sl.registerLazySingleton<DocumentLocalDataSource>(
        () => DocumentLocalDataSourceImpl(sharedPreferences: sl()),
  );

  // External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
}