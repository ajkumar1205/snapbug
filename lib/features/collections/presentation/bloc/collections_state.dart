import 'package:equatable/equatable.dart';
import 'package:snapbug/features/collections/domain/models/bug_collection.dart';

class CollectionsState extends Equatable {
  const CollectionsState({
    this.collections = const [],
    this.loading = true,
    this.errorMessage,
  });

  final List<BugCollection> collections;
  final bool loading;
  final String? errorMessage;

  BugCollection? findByPackage(String packageName) {
    if (packageName.trim().isEmpty) return null;
    final target = packageName.trim().toLowerCase();
    for (final c in collections) {
      if (c.packageName.trim().toLowerCase() == target) return c;
    }
    return null;
  }

  CollectionsState copyWith({
    List<BugCollection>? collections,
    bool? loading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CollectionsState(
      collections: collections ?? this.collections,
      loading: loading ?? this.loading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [collections, loading, errorMessage];
}
