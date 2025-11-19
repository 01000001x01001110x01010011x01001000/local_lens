import 'package:bloc/bloc.dart';
import 'discovery_event.dart';
import 'discovery_state.dart';

class DiscoveryBloc extends Bloc<DiscoveryEvent, DiscoveryState> {
  DiscoveryBloc(): super(DiscoveryInitial()) {
    on<StartScan>((e, emit) => emit(DiscoveryScanning()));
    on<LandmarkFound>((e, emit) => emit(DiscoveryResult(e.name)));
  }
}
