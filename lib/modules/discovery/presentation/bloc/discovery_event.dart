abstract class DiscoveryEvent {}

class StartScan extends DiscoveryEvent {
  final String imagePath;
  StartScan(this.imagePath);
}

class ResetScan extends DiscoveryEvent {}
