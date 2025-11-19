abstract class DiscoveryState {}
class DiscoveryInitial extends DiscoveryState {}
class DiscoveryScanning extends DiscoveryState {}
class DiscoveryResult extends DiscoveryState {
  final String name;
  DiscoveryResult(this.name);
}
