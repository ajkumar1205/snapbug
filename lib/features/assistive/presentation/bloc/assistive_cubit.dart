import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snapbug/features/assistive/domain/repositories/assistive_repository.dart';
import 'package:snapbug/features/assistive/presentation/bloc/assistive_state.dart';

class AssistiveCubit extends Cubit<AssistiveState> {
  AssistiveCubit(this._repository) : super(const AssistiveState()) {
    _eventSub = _repository.nativeEvents.listen((event) {
      if (event['type'] == 'ballState') {
        final running = event['ballRunning'] as bool? ?? false;
        emit(state.copyWith(status: state.status.copyWith(ballRunning: running)));
      }
    });
  }

  final AssistiveRepository _repository;
  StreamSubscription<Map<String, dynamic>>? _eventSub;

  Future<void> refreshStatus() async {
    try {
      final status = await _repository.getStatus();
      emit(state.copyWith(status: status, loading: false, clearError: true));
    } catch (e) {
      emit(state.copyWith(loading: false, errorMessage: e.toString()));
    }
  }

  Future<void> requestOverlay() async {
    await _repository.requestOverlayPermission();
  }

  Future<void> openAccessibility() async {
    await _repository.openAccessibilitySettings();
  }

  Future<void> openAppInfo() async {
    await _repository.openAppInfo();
  }

  Future<void> requestBatteryOptimization() async {
    await _repository.requestIgnoreBatteryOptimization();
  }

  Future<void> requestMic() async {
    await _repository.requestMicrophonePermission();
    await refreshStatus();
  }

  Future<void> requestNotifications() async {
    await _repository.requestNotificationPermission();
    await refreshStatus();
  }

  Future<bool> toggleBall() async {
    if (state.status.ballRunning) {
      await _repository.stopBall();
      emit(state.copyWith(status: state.status.copyWith(ballRunning: false)));
      return false;
    }

    if (!state.status.overlayGranted) {
      await requestOverlay();
      return false;
    }

    if (!state.status.notificationsGranted) {
      await _repository.requestNotificationPermission();
    }

    final started = await _repository.startBall();
    await refreshStatus();
    return started;
  }

  @override
  Future<void> close() {
    _eventSub?.cancel();
    return super.close();
  }
}
