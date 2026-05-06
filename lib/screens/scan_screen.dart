import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:snutrify/auth/premium_screen.dart';
import 'package:snutrify/screens/meal_log_store.dart';
import 'package:snutrify/screens/snutrify_side_panel.dart';
import 'package:snutrify/services/food_classifier_service.dart';
import 'estimate_weight_screen.dart';
import 'settings_bottom_sheet.dart';

class ScanScreen extends StatefulWidget {
  final ValueChanged<bool>? onCaptureStateChanged;
  final bool showInlineScanButton;

  const ScanScreen({
    super.key,
    this.onCaptureStateChanged,
    this.showInlineScanButton = true,
  });

  @override
  State<ScanScreen> createState() => ScanScreenState();
}

class ScanScreenState extends State<ScanScreen> {
  CameraController? _cameraController;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _profileSub;

  bool _isCameraReady = false;
  bool _isTakingPicture = false;
  bool _isFlashOn = false;
  String _lastDetected = '';
  String _userName = 'User';
  String? _photoUrl;

  @override
  void initState() {
    super.initState();
    _initCamera();
    _listenUserHeader();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        debugPrint('No camera found');
        return;
      }

      _cameraController = CameraController(
        cameras.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      if (!mounted) return;

      setState(() {
        _isCameraReady = true;
      });
    } catch (e) {
      debugPrint('Camera init error: $e');
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _profileSub?.cancel();
    super.dispose();
  }

  void _listenUserHeader() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final fallbackName = user.displayName?.trim();
    final fallbackEmail = user.email?.trim() ?? '';

    setState(() {
      _userName = (fallbackName != null && fallbackName.isNotEmpty)
          ? fallbackName
          : fallbackEmail.contains('@')
          ? fallbackEmail.split('@').first
          : 'User';
      _photoUrl = user.photoURL;
    });

    _profileSub = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .listen((doc) {
          final data = doc.data() ?? {};
          final name =
              (data['displayName'] ?? data['name'] ?? user.displayName ?? '')
                  .toString()
                  .trim();
          final email = (data['email'] ?? user.email ?? '').toString().trim();
          final photo = (data['photoUrl'] ?? user.photoURL ?? '')
              .toString()
              .trim();

          if (!mounted) return;

          setState(() {
            _userName = name.isNotEmpty
                ? name
                : email.contains('@')
                ? email.split('@').first
                : 'User';
            _photoUrl = photo.isEmpty ? null : photo;
          });
        });
  }

  void _openSideDashboard() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return SafeArea(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.82,
              heightFactor: 1,
              child: SnutrifySidePanel(
                userName: _userName,
                photoUrl: _photoUrl,
                onViewSettings: _openSettingsSheet,
              ),
            ),
          ),
        );
      },
    );
  }

  void _openSettingsSheet() {
    Navigator.pop(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const SettingsSheet(),
    );
  }

  Future<void> _toggleFlash() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      final nextFlashState = !_isFlashOn;

      await _cameraController!.setFlashMode(
        nextFlashState ? FlashMode.torch : FlashMode.off,
      );

      if (!mounted) return;
      setState(() {
        _isFlashOn = nextFlashState;
      });
    } catch (e) {
      debugPrint('Flash error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Flash is not available on this device')),
      );
    }
  }

  void _openPremium() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const PremiumBottomSheet(),
    );
  }

  void _showScanTipsDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Scanning Tips',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF3F3F3),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, size: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _tipItem(
                  number: '1',
                  title: 'Good Lighting',
                  body:
                      'Ensure your food is well-lit for accurate detection. Natural light works best.',
                ),
                _tipItem(
                  number: '2',
                  title: 'Clear View',
                  body:
                      'Position the camera directly above the food. Keep the entire dish within the frame.',
                ),
                _tipItem(
                  number: '3',
                  title: 'Sandwiches & Layered Foods',
                  body:
                      'For sandwiches, remove the top bread and place it aside before scanning. This helps detect all ingredients.',
                ),
                _tipItem(
                  number: '4',
                  title: 'Multiple Items',
                  body:
                      'If your meal has multiple components, scan them separately for best results.',
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00DFA2),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                    child: const Text(
                      'Got it!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _tipItem({
    required String number,
    required String title,
    required String body,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFFCFFFF1),
              shape: BoxShape.circle,
            ),
            child: Text(
              number,
              style: const TextStyle(
                color: Color(0xFF00A982),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 10.5,
                    height: 1.3,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickFromGallery() async {
    final picker = ImagePicker();

    final XFile? file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (file == null) return;

    await _classifyAndOpen(File(file.path));
  }

  Future<void> _captureAndScan() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Camera is not ready yet')));
      return;
    }

    if (_isTakingPicture) return;

    _setTakingPicture(true);

    try {
      final XFile file = await _cameraController!.takePicture();

      if (!mounted) return;

      await _classifyAndOpen(File(file.path));
    } catch (e) {
      debugPrint('Capture error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not capture image')));
    } finally {
      if (mounted) {
        _setTakingPicture(false);
      }
    }
  }

  Future<void> captureAndScanFromNav() {
    return _captureAndScan();
  }

  void _setTakingPicture(bool value) {
    if (_isTakingPicture == value) return;

    setState(() {
      _isTakingPicture = value;
    });
    widget.onCaptureStateChanged?.call(value);
  }

  Future<void> _classifyAndOpen(File imageFile) async {
    final classifier = FoodClassifierService();
    final analysis = await classifier.analyzeImage(imageFile);

    if (!mounted) return;

    setState(() {
      _lastDetected = analysis.food.name;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Detected food: ${analysis.food.name}')),
    );

    _openEstimateWeightScreen(imageFile, analysis);
  }

  void _openEstimateWeightScreen(File imageFile, FoodScanAnalysis analysis) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EstimateWeightScreen(
          imageFile: imageFile,
          detectedLabel: analysis.food.name,
          scanConfidence: analysis.confidence,
          initialWeight: analysis.estimatedGrams,
          initialPlate: analysis.selectedPlateIndex,
          portionLabel: analysis.portionLabel,
          analysisSummary: analysis.analysisSummary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBody: true,
      body: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: _isCameraReady && _cameraController != null
                ? CameraPreview(_cameraController!)
                : Container(color: const Color(0xFF151515)),
          ),

          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.center,
                    colors: [Colors.black87, Colors.transparent],
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            top: 16,
            left: 18,
            right: 18,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    _topCircleIcon(icon: Icons.menu, onTap: _openSideDashboard),
                    const SizedBox(width: 8),
                    const Text(
                      'Snutrify',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    _topCircleIcon(
                      icon: Icons.auto_awesome,
                      color: Colors.orange,
                      onTap: _openPremium,
                    ),
                    const SizedBox(width: 10),
                    _topCircleIcon(
                      icon: Icons.info_outline,
                      onTap: _showScanTipsDialog,
                    ),
                    const SizedBox(width: 10),
                    _topCircleIcon(
                      icon: _isFlashOn ? Icons.flash_on : Icons.flash_off,
                      color: _isFlashOn ? Colors.yellow : Colors.white,
                      onTap: _toggleFlash,
                    ),
                  ],
                ),
              ],
            ),
          ),

          Positioned(
            top: 185,
            left: 40,
            right: 40,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Column(
                children: [
                  Text(
                    'Position your food within the frame',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'AI will detect and analyze nutrition instantly',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 10.5),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            top: 210,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFF00DFA2), width: 2),
              ),
            ),
          ),

          Positioned(
            bottom: 132,
            child: GestureDetector(
              onTap: _pickFromGallery,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.image_outlined, color: Colors.white, size: 22),
                    SizedBox(height: 4),
                    Text(
                      'Gallery',
                      style: TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 110,
            left: 32,
            right: 32,
            child: const Text(
              'Use the scan button below to capture food or upload\nfrom gallery',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 11,
                height: 1.35,
              ),
            ),
          ),

          if (_lastDetected.isNotEmpty)
            Positioned(
              bottom: 78,
              left: 32,
              right: 32,
              child: Text(
                'Last detected: $_lastDetected',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

          if (widget.showInlineScanButton)
            Positioned(
              bottom: 34,
              child: GestureDetector(
                onTap: _captureAndScan,
                child: Container(
                  width: 66,
                  height: 66,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00DFA2).withValues(alpha: 0.45),
                        blurRadius: 22,
                        spreadRadius: 6,
                      ),
                    ],
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00DFA2), Color(0xFF00E5FF)],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.65),
                      width: 4,
                    ),
                  ),
                  child: Center(
                    child: _isTakingPicture
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Icon(
                            Icons.center_focus_strong,
                            color: Colors.white,
                            size: 30,
                          ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _topCircleIcon({
    required IconData icon,
    required VoidCallback onTap,
    Color color = Colors.white,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(99),
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.48),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }
}

// ignore: unused_element
class _ScanSidePanel extends StatelessWidget {
  final VoidCallback onViewSettings;

  const _ScanSidePanel({required this.onViewSettings});

  @override
  Widget build(BuildContext context) {
    const brandTeal = Color(0xFF00DFA2);

    return Material(
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            Container(
              height: 54,
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: brandTeal,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.eco, color: Colors.white, size: 17),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Snutrify',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 18,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                child: Column(
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Row(
                        children: [
                          Icon(Icons.history, size: 15, color: Colors.black54),
                          SizedBox(width: 6),
                          Text(
                            'Meal History',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black87,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    ValueListenableBuilder<List>(
                      valueListenable: MealLogStore.meals,
                      builder: (context, meals, _) {
                        if (meals.isEmpty) {
                          return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 26,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8F8F8),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Column(
                              children: [
                                Icon(
                                  Icons.camera_alt_outlined,
                                  size: 34,
                                  color: Colors.black26,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'No meals scanned yet',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.black54,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Start scanning food to build your history',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: Colors.black38,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F8F8),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final meal in meals.take(3))
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.fastfood,
                                        size: 18,
                                        color: Colors.black54,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          '${meal.mealName} • ${meal.calories.toStringAsFixed(0)} kcal',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      InkWell(
                                        borderRadius: BorderRadius.circular(16),
                                        onTap: () =>
                                            MealLogStore.deleteMeal(meal.id),
                                        child: const SizedBox(
                                          width: 28,
                                          height: 28,
                                          child: Icon(
                                            Icons.delete_outline,
                                            size: 17,
                                            color: Colors.redAccent,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (meals.length > 3)
                                Text(
                                  '+${meals.length - 3} more scan(s)',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.black45,
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),

                    const Spacer(),

                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: onViewSettings,
                      child: Container(
                        height: 58,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF00DFA2), Color(0xFF00E5FF)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundImage: AssetImage(
                                'lib/assets/images/profile_image.jpg',
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Sarah Johnson',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'View Settings',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: Colors.white,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
