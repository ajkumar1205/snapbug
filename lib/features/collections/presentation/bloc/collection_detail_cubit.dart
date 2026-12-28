import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snapbug/features/collections/domain/models/bug_collection.dart';
import 'package:snapbug/features/collections/domain/models/bug_issue.dart';
import 'package:snapbug/features/collections/domain/models/issue_severity.dart';
import 'package:snapbug/features/collections/domain/repositories/collections_repository.dart';

class CollectionDetailState extends Equatable {
  const CollectionDetailState({
    required this.collection,
    this.issues = const [],
    this.loading = true,
    this.exporting = false,
    this.searchQuery = '',
    this.severityFilter,
    this.errorMessage,
  });

  final BugCollection collection;
  final List<BugIssue> issues;
  final bool loading;
  final bool exporting;
  final String searchQuery;
  final IssueSeverity? severityFilter;
  final String? errorMessage;

  List<BugIssue> get filteredIssues {
    return issues.where((issue) {
      if (severityFilter != null && issue.severity != severityFilter) {
        return false;
      }
      if (searchQuery.trim().isNotEmpty) {
        final q = searchQuery.trim().toLowerCase();
        final matchesTitle = issue.displayTitle.toLowerCase().contains(q);
        final matchesNote = issue.note.toLowerCase().contains(q);
        final matchesPkg = issue.appPackage.toLowerCase().contains(q);
        if (!matchesTitle && !matchesNote && !matchesPkg) return false;
      }
      return true;
    }).toList();
  }

  CollectionDetailState copyWith({
    BugCollection? collection,
    List<BugIssue>? issues,
    bool? loading,
    bool? exporting,
    String? searchQuery,
    IssueSeverity? severityFilter,
    bool clearSeverity = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CollectionDetailState(
      collection: collection ?? this.collection,
      issues: issues ?? this.issues,
      loading: loading ?? this.loading,
      exporting: exporting ?? this.exporting,
      searchQuery: searchQuery ?? this.searchQuery,
      severityFilter:
          clearSeverity ? null : (severityFilter ?? this.severityFilter),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        collection,
        issues,
        loading,
        exporting,
        searchQuery,
        severityFilter,
        errorMessage,
      ];
}

class CollectionDetailCubit extends Cubit<CollectionDetailState> {
  CollectionDetailCubit(this._repository, BugCollection initialCollection)
      : super(CollectionDetailState(collection: initialCollection));

  final CollectionsRepository _repository;

  Future<void> loadIssues() async {
    try {
      final updatedCol =
          await _repository.getCollectionById(state.collection.id);
      final issues =
          await _repository.getIssuesByCollection(state.collection.id);
      emit(
        state.copyWith(
          collection: updatedCol ?? state.collection,
          issues: issues,
          loading: false,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, errorMessage: e.toString()));
    }
  }

  void setSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  void setSeverityFilter(IssueSeverity? severity) {
    if (severity == null) {
      emit(state.copyWith(clearSeverity: true));
    } else {
      emit(state.copyWith(severityFilter: severity));
    }
  }

  Future<void> deleteIssue(BugIssue issue) async {
    await _repository.deleteIssue(issue);
    await loadIssues();
  }

  Future<void> updateIssue(BugIssue issue) async {
    await _repository.updateIssue(issue);
    await loadIssues();
  }

  Future<String?> exportZip() async {
    if (state.issues.isEmpty) return null;
    emit(state.copyWith(exporting: true, clearError: true));
    try {
      final path =
          await _repository.exportCollectionZip(state.collection, state.issues);
      emit(state.copyWith(exporting: false));
      return path;
    } catch (e) {
      emit(state.copyWith(exporting: false, errorMessage: e.toString()));
      return null;
    }
  }
}
