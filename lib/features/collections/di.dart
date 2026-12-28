import 'package:get_it/get_it.dart';
import 'package:snapbug/features/collections/data/datasources/collections_local_datasource.dart';
import 'package:snapbug/features/collections/data/repositories/collections_repository_impl.dart';
import 'package:snapbug/features/collections/data/services/collection_export_service.dart';
import 'package:snapbug/features/collections/domain/repositories/collections_repository.dart';
import 'package:snapbug/features/collections/presentation/bloc/collections_cubit.dart';

void registerCollectionsDependencies(GetIt sl) {
  sl.registerLazySingleton<CollectionsLocalDataSource>(
    () => CollectionsLocalDataSource(),
  );
  sl.registerLazySingleton<CollectionExportService>(
    () => CollectionExportService(),
  );
  sl.registerLazySingleton<CollectionsRepository>(
    () => CollectionsRepositoryImpl(
      sl<CollectionsLocalDataSource>(),
      sl<CollectionExportService>(),
    ),
  );
  sl.registerLazySingleton<CollectionsCubit>(
    () => CollectionsCubit(sl<CollectionsRepository>()),
  );
}
