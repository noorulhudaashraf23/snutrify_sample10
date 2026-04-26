import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class ClassificationResult {
  final String label;
  final double confidence;

  ClassificationResult({
    required this.label,
    required this.confidence,
  });
}

class FoodClassifierService {
  Interpreter? _interpreter;
  List<String> _labels = [];

  // Load the model and labels
  Future<void> loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/ml/food_mobilenetv2.tflite');
      
      final labelsRaw = await rootBundle.loadString('assets/ml/labels.txt');
      _labels = labelsRaw.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    } catch (e) {
      print('Error loading model: $e');
    }
  }

  // Classify the image and return the result
  Future<ClassificationResult?> classifyImage(img.Image image) async {
    if (_interpreter == null) return null;

    // Convert the image to input format
    final input = _imageToInput(image, 224);

    // Output array with number of labels
    final output = List.generate(1, (_) => List.filled(_labels.length, 0.0));

    // Run the model on the image
    _interpreter!.run(input, output);

    // Get the highest score
    final scores = output[0];
    int maxIndex = 0;
    double maxScore = scores[0];

    for (int i = 1; i < scores.length; i++) {
      if (scores[i] > maxScore) {
        maxScore = scores[i];
        maxIndex = i;
      }
    }

    // Return the result
    return ClassificationResult(
      label: _labels[maxIndex],
      confidence: maxScore,
    );
  }

  // Convert the image into the format that the model expects
  List<List<List<List<double>>>> _imageToInput(img.Image image, int inputSize) {
    return [
      List.generate(inputSize, (y) {
        return List.generate(inputSize, (x) {
          final pixel = image.getPixel(x, y);

          // Normalize pixel values
          final r = pixel.r.toDouble();
          final g = pixel.g.toDouble();
          final b = pixel.b.toDouble();

          return [
            (r - 127.5) / 127.5,
            (g - 127.5) / 127.5,
            (b - 127.5) / 127.5,
          ];
        });
      }),
    ];
  }

  // Dispose of the interpreter
  void dispose() {
    _interpreter?.close();
  }
}