import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snapbug/features/collections/domain/models/bug_collection.dart';
import 'package:snapbug/features/collections/domain/repositories/collections_repository.dart';
import 'package:snapbug/features/collections/presentation/bloc/collections_state.dart';

class CollectionsCubit extends Cubit<CollectionsState> {
  CollectionsCubit(this._repository) : super(const CollectionsState());

  final CollectionsRepository _repository;

  Future<void> loadCollections() async {
    try {
      final list = await _repository.getCollections();
      emit(state.copyWith(collections: list, loading: false, clearError: true));
    } catch (e) {
      emit(state.copyWith(loading: false, errorMessage: e.toString()));
    }
  }

  Future<BugCollection> createCollection({
    required String name,
    String packageName = '',
    String description = '',
    required int colorValue,
  }) async {
    final created = await _repository.createCollection(
      name: name,
      packageName: packageName,
      description: description,
      colorValue: colorValue,
    );
    await loadCollections();
    return created;
  }

  Future<void> updateCollection(BugCollection collection) async {
    await _repository.updateCollection(collection);
    await loadCollections();
  }

  Future<void> deleteCollection(String id) async {
    await _repository.deleteCollection(id);
    await loadCollections();
  }
}
