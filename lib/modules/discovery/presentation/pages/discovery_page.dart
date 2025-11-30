import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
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
import 'package:local_lens/modules/chat/presentation/pages/chat_page.dart';
import 'package:local_lens/core/di/injection.dart';
import '../widgets/scanning_loader.dart';
import '../widgets/landmark_result_card.dart';
import 'debug_test_screen.dart';

class DiscoveryPage extends StatelessWidget {
  const DiscoveryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<DiscoveryBloc>(),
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
  ARSessionManager? arSessionManager;
  bool _showAR = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Local Lens — Discovery')),
      body: _showAR ? _buildARView() : _buildHomeView(),
    );
  }

  Widget _buildHomeView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.view_in_ar, size: 100, color: Colors.grey),
          const SizedBox(height: 24),
          const Text(
            'Discover Landmarks around you',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _showAR = true;
              });
            },
            icon: const Icon(Icons.camera_alt),
            label: const Text('Open Scanner'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              textStyle: const TextStyle(fontSize: 18),
            ),
          ),
          const SizedBox(height: 16),

          // Debug test button
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DebugTestScreen()),
              );
            },
            icon: const Icon(Icons.science),
            label: const Text('Test Model (Debug)'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),

          const SizedBox(height: 16),
          FloatingActionButton(
            heroTag: 'chat_fab_home',
            child: const Icon(Icons.chat),
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ChatPage()));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildARView() {
    return Stack(
      children: [
        ARView(onARViewCreated: onARViewCreated),

        // Close button
        Positioned(
          top: 16,
          left: 16,
          child: SafeArea(
            child: CircleAvatar(
              backgroundColor: Colors.black54,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: _closeAR,
              ),
            ),
          ),
        ),

        // Scan button & status
        Positioned(
          bottom: 24,
          left: 24,
          right: 24,
          child: BlocBuilder<DiscoveryBloc, DiscoveryState>(
            builder: (context, state) {
              // Show loading overlay when scanning
              if (state is DiscoveryScanning) {
                return const Center(child: ScanningLoader());
              }

              // Show result card when landmark is found
              if (state is DiscoveryResult) {
                return LandmarkResultCard(
                  landmark: state.landmark,
                  onDismiss: () {
                    // Reset to initial state
                    context.read<DiscoveryBloc>().add(ResetScan());
                  },
                  onLearnMore: () {
                    // Navigate to chat with context about the landmark
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder:
                            (_) => ChatPage(
                              initialMessage:
                                  'Tell me more about ${state.landmark.name}',
                            ),
                      ),
                    );
                  },
                );
              }

              // Show error state
              if (state is DiscoveryError) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade900.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.white,
                        size: 40,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        state.message,
                        style: const TextStyle(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          context.read<DiscoveryBloc>().add(ResetScan());
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.red.shade900,
                        ),
                        child: const Text('Try Again'),
                      ),
                    ],
                  ),
                );
              }

              // Default scan button
              return ElevatedButton.icon(
                onPressed: () async {
                  try {
                    var imageProvider = await arSessionManager?.snapshot();

                    if (imageProvider != null) {
                      final file = await _saveImageToFile(
                        context,
                        imageProvider,
                      );
                      if (file != null) {
                        if (context.mounted) {
                          context.read<DiscoveryBloc>().add(
                            StartScan(file.path),
                          );
                        }
                      } else {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Failed to save image file'),
                            ),
                          );
                        }
                      }
                    } else {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Failed to capture snapshot.'),
                          ),
                        );
                      }
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error capturing: $e')),
                      );
                    }
                  }
                },
                icon: const Icon(Icons.camera),
                label: const Text('Scan Landmark'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            },
          ),
        ),

        // Chat FAB
        Positioned(
          bottom: 24,
          right: 24,
          child: FloatingActionButton(
            heroTag: 'chat_fab_ar',
            child: const Icon(Icons.chat),
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ChatPage()));
            },
          ),
        ),
      ],
    );
  }

  Future<File?> _saveImageToFile(
    BuildContext context,
    ImageProvider imageProvider,
  ) async {
    try {
      // 1. Resolve the ImageProvider to an ImageStream
      final ImageStream stream = imageProvider.resolve(
        ImageConfiguration.empty,
      );
      final Completer<ui.Image> completer = Completer<ui.Image>();

      late ImageStreamListener listener;
      listener = ImageStreamListener(
        (ImageInfo info, bool synchronousCall) {
          completer.complete(info.image);
          stream.removeListener(listener);
        },
        onError: (dynamic exception, StackTrace? stackTrace) {
          completer.completeError(exception, stackTrace);
          stream.removeListener(listener);
        },
      );

      stream.addListener(listener);
      final ui.Image image = await completer.future;

      // 2. Convert ui.Image to ByteData (PNG)
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (byteData == null) return null;

      final Uint8List pngBytes = byteData.buffer.asUint8List();

      // 3. Save to temporary file
      final directory = await getTemporaryDirectory();
      final String filePath =
          '${directory.path}/ar_snapshot_${DateTime.now().millisecondsSinceEpoch}.png';
      final File file = File(filePath);
      await file.writeAsBytes(pngBytes);

      return file;
    } catch (e) {
      debugPrint('Error saving image: $e');
      return null;
    }
  }

  void onARViewCreated(
    ARSessionManager sessionManager,
    ARObjectManager objectManager,
    ARAnchorManager anchorManager,
    ARLocationManager locationManager,
  ) {
    arSessionManager = sessionManager;
    // Basic setup — enable plane detection, etc.
    arSessionManager!.onInitialize(
      showFeaturePoints: false,
      showPlanes: false, // Hide planes to suppress the "hand" coaching overlay
      handleTaps: false,
    );
  }

  void _closeAR() {
    arSessionManager?.dispose();
    arSessionManager = null;
    setState(() {
      _showAR = false;
    });
  }

  @override
  void dispose() {
    arSessionManager?.dispose();
    super.dispose();
  }
}
