import 'package:equatable/equatable.dart';
import 'package:snapbug/features/assistive/domain/models/assistive_status.dart';

class AssistiveState extends Equatable {
  const AssistiveState({
    this.status = const AssistiveStatus(),
    this.loading = true,
    this.errorMessage,
  });

  final AssistiveStatus status;
  final bool loading;
  final String? errorMessage;

  AssistiveState copyWith({
    AssistiveStatus? status,
    bool? loading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AssistiveState(
      status: status ?? this.status,
      loading: loading ?? this.loading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, loading, errorMessage];
}
