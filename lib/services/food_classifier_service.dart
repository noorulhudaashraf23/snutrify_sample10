import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

import '../nutrition/food_database.dart';

class ClassificationResult {
  final String label;
  final double confidence;

  ClassificationResult({required this.label, required this.confidence});
}

class FoodScanAnalysis {
  final FoodItem food;
  final double confidence;
  final int estimatedGrams;
  final int selectedPlateIndex;
  final String portionLabel;
  final String analysisSummary;

  const FoodScanAnalysis({
    required this.food,
    required this.confidence,
    required this.estimatedGrams,
    required this.selectedPlateIndex,
    required this.portionLabel,
    required this.analysisSummary,
  });
}

class FoodClassifierService {
  Future<FoodItem> classifyImage(File imageFile) async {
    final analysis = await analyzeImage(imageFile);
    return analysis.food;
  }

  Future<FoodScanAnalysis> analyzeImage(File imageFile) async {
    final pathMatch = _matchFromPath(imageFile.path);
    if (pathMatch != null) {
      final plateIndex = 1;
      return FoodScanAnalysis(
        food: pathMatch,
        confidence: 0.96,
        estimatedGrams: estimateGramsFor(pathMatch, plateIndex),
        selectedPlateIndex: plateIndex,
        portionLabel: _portionLabel(pathMatch, plateIndex),
        analysisSummary: 'Matched locally from the selected image name.',
      );
    }

    final features = await _readImageFeatures(imageFile);
    if (features == null) {
      final fallback = findFoodItem('mixed meal') ?? foodDB.values.first;
      return FoodScanAnalysis(
        food: fallback,
        confidence: 0.42,
        estimatedGrams: estimateGramsFor(fallback, 1),
        selectedPlateIndex: 1,
        portionLabel: _portionLabel(fallback, 1),
        analysisSummary:
            'Image could not be decoded locally, so a generic meal estimate was used.',
      );
    }

    final scoredFood = _classifyFromFeatures(features);
    final plateIndex = _estimatePlateIndex(scoredFood.food, features);

    return FoodScanAnalysis(
      food: scoredFood.food,
      confidence: scoredFood.confidence,
      estimatedGrams: estimateGramsFor(scoredFood.food, plateIndex),
      selectedPlateIndex: plateIndex,
      portionLabel: _portionLabel(scoredFood.food, plateIndex),
      analysisSummary: _summaryFor(scoredFood.food, features),
    );
  }

  static int estimateGramsFor(FoodItem food, int plateIndex) {
    final index = plateIndex.clamp(0, 2).toInt();
    final name = food.name.toLowerCase();

    if (name.contains('chai') || name.contains('tea')) {
      return const [120, 180, 240][index];
    }
    if (name.contains('coffee')) {
      return const [120, 180, 240][index];
    }
    if (name.contains('juice')) {
      return const [180, 250, 350][index];
    }
    if (name.contains('shake')) {
      return const [220, 300, 420][index];
    }
    if (name.contains('biryani')) {
      return const [180, 300, 450][index];
    }
    if (name.contains('pulao') || name.contains('rice')) {
      return const [170, 280, 420][index];
    }
    if (name.contains('samosa')) {
      return const [80, 120, 180][index];
    }
    if (name.contains('fries')) {
      return const [90, 150, 240][index];
    }
    if (name.contains('paratha')) {
      return const [80, 120, 180][index];
    }

    if (food.isDrink) {
      return const [150, 250, 350][index];
    }

    return const [180, 300, 450][index];
  }

  FoodItem? _matchFromPath(String path) {
    final normalized = path
        .toLowerCase()
        .replaceAll(RegExp(r'[_\-.]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ');
    return findFoodItem(normalized);
  }

  Future<_ImageFoodFeatures?> _readImageFeatures(File file) async {
    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;

    final resized = img.copyResize(decoded, width: 96);
    final width = resized.width;
    final height = resized.height;

    var sampled = 0;
    var foreground = 0;
    var orange = 0;
    var yellow = 0;
    var paleRice = 0;
    var brown = 0;
    var green = 0;
    var dark = 0;
    var textureTotal = 0.0;
    var textureSamples = 0;

    double luminanceAt(int x, int y) {
      final p = resized.getPixel(x, y);
      return 0.299 * p.r + 0.587 * p.g + 0.114 * p.b;
    }

    for (var y = 0; y < height; y += 2) {
      for (var x = 0; x < width; x += 2) {
        sampled++;
        final pixel = resized.getPixel(x, y);
        final r = pixel.r.toDouble();
        final g = pixel.g.toDouble();
        final b = pixel.b.toDouble();
        final maxChannel = math.max(r, math.max(g, b));
        final minChannel = math.min(r, math.min(g, b));
        final brightness = (r + g + b) / 3;
        final saturation = maxChannel == 0
            ? 0.0
            : (maxChannel - minChannel) / maxChannel;

        final isPlateOrBackground = saturation < 0.14 && brightness > 185;
        final isVeryDark = brightness < 35;
        final isForeground = !isPlateOrBackground && !isVeryDark;

        if (isForeground) foreground++;
        if (isVeryDark) dark++;

        if (isForeground && r > 125 && g > 62 && g < 180 && b < 125) {
          orange++;
        }
        if (isForeground &&
            r > 145 &&
            g > 118 &&
            b < 140 &&
            saturation > 0.16) {
          yellow++;
        }
        if (isForeground && brightness > 135 && saturation < 0.28) {
          paleRice++;
        }
        if (isForeground && r > 70 && g > 42 && b < 112 && r >= g && g >= b) {
          brown++;
        }
        if (isForeground && g > r * 1.08 && g > b * 1.08 && saturation > 0.18) {
          green++;
        }

        if (x > 0 && y > 0) {
          final luma = luminanceAt(x, y);
          final left = luminanceAt(x - 1, y);
          final up = luminanceAt(x, y - 1);
          textureTotal += ((luma - left).abs() + (luma - up).abs()) / 2;
          textureSamples++;
        }
      }
    }

    double ratio(int count) => sampled == 0 ? 0 : count / sampled;

    return _ImageFoodFeatures(
      foregroundRatio: ratio(foreground),
      orangeRatio: ratio(orange),
      yellowRatio: ratio(yellow),
      paleRiceRatio: ratio(paleRice),
      brownRatio: ratio(brown),
      greenRatio: ratio(green),
      darkRatio: ratio(dark),
      texture: textureSamples == 0 ? 0 : textureTotal / textureSamples,
    );
  }

  _ScoredFood _classifyFromFeatures(_ImageFoodFeatures features) {
    final texture = (features.texture / 42).clamp(0.0, 1.0);
    final smooth = 1 - texture;

    final scores = <String, double>{
      'chai':
          features.brownRatio * 1.2 +
          smooth * 0.34 +
          features.foregroundRatio * 0.16 -
          features.paleRiceRatio * 0.2,
      'biryani':
          features.orangeRatio * 1.08 +
          features.brownRatio * 0.38 +
          features.yellowRatio * 0.24 +
          texture * 0.34 +
          features.darkRatio * 0.12,
      'pulao':
          features.paleRiceRatio * 0.72 +
          features.yellowRatio * 0.38 +
          features.greenRatio * 0.32 +
          texture * 0.16 -
          features.brownRatio * 0.15,
    };

    final sorted = scores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final winner = sorted.first;
    final second = sorted.length > 1 ? sorted[1].value : 0.0;

    final isWeakSignal = winner.value < 0.30 || features.foregroundRatio < 0.08;
    final food =
        findFoodItem(isWeakSignal ? 'mixed meal' : winner.key) ??
        foodDB.values.first;
    final confidence = isWeakSignal
        ? 0.45
        : (0.54 +
                  (winner.value - second).clamp(0.0, 0.35) +
                  features.foregroundRatio.clamp(0.0, 0.25))
              .clamp(0.54, 0.93);

    return _ScoredFood(food: food, confidence: confidence);
  }

  int _estimatePlateIndex(FoodItem food, _ImageFoodFeatures features) {
    final ratio = features.foregroundRatio;
    if (food.isDrink) {
      if (ratio < 0.16) return 0;
      if (ratio < 0.32) return 1;
      return 2;
    }

    if (ratio < 0.22) return 0;
    if (ratio < 0.44) return 1;
    return 2;
  }

  String _portionLabel(FoodItem food, int plateIndex) {
    final size = const [
      'small',
      'medium',
      'large',
    ][plateIndex.clamp(0, 2).toInt()];
    return food.isDrink ? '$size cup/glass' : '$size plate';
  }

  String _summaryFor(FoodItem food, _ImageFoodFeatures features) {
    final textureLabel = features.texture > 28 ? 'textured' : 'smooth';
    final portionPercent = (features.foregroundRatio * 100).toStringAsFixed(0);

    return 'Local image analysis detected ${food.name.toLowerCase()} from color, texture, and visible food area. Visible portion: about $portionPercent% of the image, $textureLabel surface.';
  }
}

class _ScoredFood {
  final FoodItem food;
  final double confidence;

  const _ScoredFood({required this.food, required this.confidence});
}

class _ImageFoodFeatures {
  final double foregroundRatio;
  final double orangeRatio;
  final double yellowRatio;
  final double paleRiceRatio;
  final double brownRatio;
  final double greenRatio;
  final double darkRatio;
  final double texture;

  const _ImageFoodFeatures({
    required this.foregroundRatio,
    required this.orangeRatio,
    required this.yellowRatio,
    required this.paleRiceRatio,
    required this.brownRatio,
    required this.greenRatio,
    required this.darkRatio,
    required this.texture,
  });
}
