import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/trip_repository.dart';
import 'trips_event.dart';
import 'trips_state.dart';

class TripsBloc extends Bloc<TripsEvent, TripsState> {
  final TripRepository _repository;

  TripsBloc(this._repository) : super(TripsInitial()) {
    on<LoadTrips>(_onLoadTrips);
  }

  Future<void> _onLoadTrips(LoadTrips event, Emitter<TripsState> emit) async {
    emit(TripsLoading());
    try {
      final trips = await _repository.getTrips();
      emit(TripsLoaded(trips));
    } catch (e) {
      emit(TripsError(e.toString()));
    }
  }
}
