import '../../domain/entities/trip.dart';
import '../../domain/repositories/trip_repository.dart';

class TripRepositoryImpl implements TripRepository {
  final List<Trip> _mockTrips = [
    Trip(
      id: '1',
      title: 'Paris Adventure',
      date: DateTime.now().subtract(const Duration(days: 10)),
      landmarkIds: ['1'],
    ),
    Trip(
      id: '2',
      title: 'Tokyo Drift',
      date: DateTime.now().subtract(const Duration(days: 30)),
      landmarkIds: [],
    ),
  ];

  @override
  Future<List<Trip>> getTrips() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockTrips;
  }

  @override
  Future<void> addTrip(Trip trip) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mockTrips.add(trip);
  }
}
