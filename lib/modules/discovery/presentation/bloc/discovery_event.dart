abstract class DiscoveryEvent {}
class StartScan extends DiscoveryEvent {}
class LandmarkFound extends DiscoveryEvent {
  final String name;
  LandmarkFound(this.name);
}
