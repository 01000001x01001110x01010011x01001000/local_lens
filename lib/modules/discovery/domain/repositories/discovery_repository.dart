import '../entities/landmark.dart';

abstract class DiscoveryRepository {
  Future<Landmark> identifyLandmark(String imagePath);
}
