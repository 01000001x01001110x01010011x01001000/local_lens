import '../../domain/entities/landmark.dart';
import '../../domain/repositories/discovery_repository.dart';
import '../remote/landmark_service.dart';

class DiscoveryRepositoryImpl implements DiscoveryRepository {
  final LandmarkService _service;

  DiscoveryRepositoryImpl(this._service);

  @override
  Future<Landmark> identifyLandmark(String imagePath) async {
    return await _service.identifyLandmark(imagePath);
  }
}
