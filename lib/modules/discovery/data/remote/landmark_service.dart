import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import '../../domain/entities/landmark.dart';

class LandmarkService {
  Interpreter? _interpreter;
  List<String>? _labels;
  static const int _inputSize = 224;

  LandmarkService() {
    _loadModel();
  }

  Future<void> _loadModel() async {
    try {
      final options = InterpreterOptions();
      // Add delegate options here if needed (e.g., GPU, NNAPI)

      _interpreter = await Interpreter.fromAsset(
        'assets/models/landmark_model.tflite',
        options: options,
      );
      debugPrint('LandmarkService: TFLite model loaded successfully.');

      final labelData = await rootBundle.loadString(
        'assets/labels/landmark_labels.txt',
      );
      _labels = labelData.split('\n').where((l) => l.isNotEmpty).toList();
      debugPrint('LandmarkService: Loaded ${_labels?.length} labels.');
    } catch (e) {
      debugPrint('LandmarkService Error: Failed to load model/labels - $e');
    }
  }

  Future<Landmark> identifyLandmark(String imagePath) async {
    debugPrint(
      'LandmarkService: Starting offline identification for: $imagePath',
    );

    if (_interpreter == null || _labels == null) {
      await _loadModel();
      if (_interpreter == null || _labels == null) {
        debugPrint('LandmarkService: Model or labels failed to load!');
        return const Landmark(
          id: 'error-model',
          name: 'Model Error',
          description: 'Offline model not loaded. Please restart the app.',
          imageUrl: null,
        );
      }
    }

    try {
      debugPrint('LandmarkService: Reading image file...');
      // 1. Read and Decode Image
      final imageBytes = await File(imagePath).readAsBytes();
      debugPrint('LandmarkService: Image bytes read: ${imageBytes.length}');

      final decodedImage = img.decodeImage(imageBytes);

      if (decodedImage == null) {
        debugPrint('LandmarkService: Failed to decode image');
        throw Exception('Failed to decode image');
      }

      debugPrint(
        'LandmarkService: Image decoded: ${decodedImage.width}x${decodedImage.height}',
      );

      // 2. Preprocess (Resize & Normalize)
      debugPrint(
        'LandmarkService: Resizing image to ${_inputSize}x$_inputSize...',
      );
      final resizedImage = img.copyResize(
        decodedImage,
        width: _inputSize,
        height: _inputSize,
      );
      debugPrint('LandmarkService: Image resized successfully');

      // Convert to Float32List [1, 224, 224, 3]
      debugPrint('LandmarkService: Converting to tensor input...');
      final input = Float32List(1 * _inputSize * _inputSize * 3);
      var pixelIndex = 0;

      for (var y = 0; y < _inputSize; y++) {
        for (var x = 0; x < _inputSize; x++) {
          final pixel = resizedImage.getPixel(x, y);

          // Extract RGB channels - compatible with image package v4+
          input[pixelIndex++] = (pixel.r.toDouble() - 127.5) / 127.5;
          input[pixelIndex++] = (pixel.g.toDouble() - 127.5) / 127.5;
          input[pixelIndex++] = (pixel.b.toDouble() - 127.5) / 127.5;
        }
      }
      debugPrint('LandmarkService: Tensor conversion complete');

      // Reshape input to [1, 224, 224, 3]
      final inputTensor = input.reshape([1, _inputSize, _inputSize, 3]);
      debugPrint('LandmarkService: Input tensor shape set');

      // 3. Run Inference
      debugPrint('LandmarkService: Running model inference...');
      final outputTensor = List.filled(
        1 * _labels!.length,
        0.0,
      ).reshape([1, _labels!.length]);

      _interpreter!.run(inputTensor, outputTensor);
      debugPrint('LandmarkService: Inference complete!');

      // 4. Parse Output
      final outputList = outputTensor[0] as List<double>;
      var maxScore = 0.0;
      var maxIndex = -1;

      for (var i = 0; i < outputList.length; i++) {
        if (outputList[i] > maxScore) {
          maxScore = outputList[i];
          maxIndex = i;
        }
      }

      debugPrint('LandmarkService: Max score: $maxScore at index $maxIndex');

      if (maxIndex != -1 && maxScore > 0.01) {
        final labelName = _labels![maxIndex];
        final cleanName = labelName.replaceFirst(RegExp(r'^\d+\s+'), '');

        debugPrint(
          'LandmarkService: Identified $cleanName with confidence $maxScore',
        );

        return Landmark(
          id: 'offline-$maxIndex',
          name: cleanName,
          description:
              'Identified offline with ${(maxScore * 100).toStringAsFixed(1)}% confidence.',
          imageUrl: null,
        );
      } else {
        debugPrint('LandmarkService: Low confidence or no detection');
        return const Landmark(
          id: 'unknown',
          name: 'Unknown Landmark',
          description: 'Could not identify this landmark with high confidence.',
          imageUrl: null,
        );
      }
    } on FileSystemException catch (e) {
      debugPrint('LandmarkService FileSystemException: $e');
      return Landmark(
        id: 'error-file',
        name: 'File Error',
        description: 'Could not read image file: ${e.message}',
        imageUrl: null,
      );
    } on Exception catch (e) {
      debugPrint('LandmarkService Exception: $e');
      return Landmark(
        id: 'error',
        name: 'Error',
        description: 'Identification failed: ${e.toString()}',
        imageUrl: null,
      );
    } catch (e, stackTrace) {
      debugPrint('LandmarkService Unexpected Error: $e');
      debugPrint('Stack trace: $stackTrace');
      return Landmark(
        id: 'error-unexpected',
        name: 'Unexpected Error',
        description: 'An unexpected error occurred during identification.',
        imageUrl: null,
      );
    }
  }

  void dispose() {
    _interpreter?.close();
  }
}
