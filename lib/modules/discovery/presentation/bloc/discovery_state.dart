import '../../domain/entities/landmark.dart';

abstract class DiscoveryState {}

class DiscoveryInitial extends DiscoveryState {}

class DiscoveryScanning extends DiscoveryState {}

class DiscoveryResult extends DiscoveryState {
  final Landmark landmark;
  DiscoveryResult(this.landmark);
}

class DiscoveryError extends DiscoveryState {
  final String message;
  DiscoveryError(this.message);
}
