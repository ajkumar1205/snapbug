import 'package:get_it/get_it.dart';
import 'package:snapbug/features/assistive/data/datasources/assistive_native_datasource.dart';
import 'package:snapbug/features/assistive/data/repositories/assistive_repository_impl.dart';
import 'package:snapbug/features/assistive/domain/repositories/assistive_repository.dart';
import 'package:snapbug/features/assistive/presentation/bloc/assistive_cubit.dart';

void registerAssistiveDependencies(GetIt sl) {
  sl.registerLazySingleton<AssistiveNativeDataSource>(
    () => AssistiveNativeDataSource(),
  );
  sl.registerLazySingleton<AssistiveRepository>(
    () => AssistiveRepositoryImpl(sl<AssistiveNativeDataSource>()),
  );
  sl.registerLazySingleton<AssistiveCubit>(
    () => AssistiveCubit(sl<AssistiveRepository>()),
  );
}
