import 'package:get_it/get_it.dart';
import 'package:snapbug/features/assistive/di.dart';
import 'package:snapbug/features/collections/di.dart';

final GetIt sl = GetIt.instance;

void setupServiceLocator() {
  registerAssistiveDependencies(sl);
  registerCollectionsDependencies(sl);
}
