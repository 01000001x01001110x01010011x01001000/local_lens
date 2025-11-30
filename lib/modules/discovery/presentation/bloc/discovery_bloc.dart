import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import '../../domain/repositories/discovery_repository.dart';
import 'discovery_event.dart';
import 'discovery_state.dart';

class DiscoveryBloc extends Bloc<DiscoveryEvent, DiscoveryState> {
  final DiscoveryRepository _repository;

  DiscoveryBloc(this._repository) : super(DiscoveryInitial()) {
    on<StartScan>(_onStartScan);
    on<ResetScan>(_onResetScan);
  }

  void _onResetScan(ResetScan event, Emitter<DiscoveryState> emit) {
    emit(DiscoveryInitial());
  }

  Future<void> _onStartScan(
    StartScan event,
    Emitter<DiscoveryState> emit,
  ) async {
    debugPrint(
      'DiscoveryBloc: Received StartScan event with path: ${event.imagePath}',
    );
    emit(DiscoveryScanning());
    try {
      // Add timeout to prevent infinite loading
      final landmark = await _repository
          .identifyLandmark(event.imagePath)
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              debugPrint('DiscoveryBloc: Scan timed out after 5 seconds');
              throw TimeoutException(
                'Landmark identification timed out. Please try again.',
              );
            },
          );

      debugPrint('DiscoveryBloc: Landmark identified: ${landmark.name}');
      emit(DiscoveryResult(landmark));
    } on TimeoutException catch (e) {
      debugPrint('DiscoveryBloc: Timeout error: $e');
      emit(DiscoveryError('Scan timed out. Please try again.'));
    } catch (e) {
      debugPrint('DiscoveryBloc: Error identifying landmark: $e');
      emit(DiscoveryError(e.toString()));
    }
  }
}
