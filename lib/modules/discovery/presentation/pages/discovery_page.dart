import 'package:ar_flutter_plugin/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_location_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_session_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/discovery_bloc.dart';
import '../bloc/discovery_event.dart';
import '../bloc/discovery_state.dart';
import 'package:ar_flutter_plugin/ar_flutter_plugin.dart';

class DiscoveryPage extends StatelessWidget {
  const DiscoveryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DiscoveryBloc(),
      child: const DiscoveryView(),
    );
  }
}

class DiscoveryView extends StatefulWidget {
  const DiscoveryView({super.key});

  @override
  State<DiscoveryView> createState() => _DiscoveryViewState();
}

class _DiscoveryViewState extends State<DiscoveryView> {
  late ARSessionManager arSessionManager;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Local Lens — Discovery')),
      body: Stack(
        children: [
          ARView(
            onARViewCreated: onARViewCreated,
          ),
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: BlocBuilder<DiscoveryBloc, DiscoveryState>(
              builder: (context, state) {
                String text = 'Tap scan';
                if (state is DiscoveryScanning) text = 'Scanning...';
                if (state is DiscoveryResult) text = 'Found: ${state.name}';
                return ElevatedButton(
                  onPressed: () {
                    context.read<DiscoveryBloc>().add(StartScan());
                    // stub: simulate discovery result after delay
                    Future.delayed(const Duration(seconds: 2), () {
                      context.read<DiscoveryBloc>().add(LandmarkFound('Sample Landmark'));
                    });
                  },
                  child: Text(text),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void onARViewCreated(ARSessionManager sessionManager, ARObjectManager objectManager, ARAnchorManager anchorManager, ARLocationManager locationManager) {
    arSessionManager = sessionManager;
    // Basic setup — enable plane detection, etc.
    arSessionManager.onInitialize(
      showFeaturePoints: false,
      showPlanes: true,
      handleTaps: false,
    );
  }

  @override
  void dispose() {
    arSessionManager.dispose();
    super.dispose();
  }
}
