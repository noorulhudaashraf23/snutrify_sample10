import 'dart:io';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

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

  Future<void> loadModel() async {
    _interpreter = await Interpreter.fromAsset(
      'assets/ml/food_mobilenetv2.tflite',
    );

    final labelsRaw = await rootBundle.loadString('assets/ml/labels.txt');
    _labels = labelsRaw
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  Future<ClassificationResult?> classifyImage(File imageFile) async {
    if (_interpreter == null) return null;

    final bytes = await imageFile.readAsBytes();
    final originalImage = img.decodeImage(bytes);

    if (originalImage == null) return null;

    final resizedImage = img.copyResize(
      originalImage,
      width: 224,
      height: 224,
    );

    final input = _imageToInput(resizedImage, 224);
    final output = List.generate(1, (_) => List.filled(_labels.length, 0.0));

    _interpreter!.run(input, output);

    final scores = output[0];
    int maxIndex = 0;
    double maxScore = scores[0];

    for (int i = 1; i < scores.length; i++) {
      if (scores[i] > maxScore) {
        maxScore = scores[i];
        maxIndex = i;
      }
    }

    return ClassificationResult(
      label: _labels[maxIndex],
      confidence: maxScore,
    );
  }

  List<List<List<List<double>>>> _imageToInput(img.Image image, int inputSize) {
    return [
      List.generate(inputSize, (y) {
        return List.generate(inputSize, (x) {
          final pixel = image.getPixel(x, y);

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

  void dispose() {
    _interpreter?.close();
  }
}