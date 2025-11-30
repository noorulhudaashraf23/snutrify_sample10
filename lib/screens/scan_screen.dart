import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'food_detected_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  CameraController? _cameraController;
  bool _isCameraReady = false;
  bool _isTakingPicture = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;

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
    super.dispose();
  }

  // -------- GALLERY PICK ----------
  Future<void> _pickFromGallery() async {
    final picker = ImagePicker();
    final XFile? file =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);

    if (file == null) return;

    _openResultScreen(File(file.path));
  }

  // -------- SCAN (CAPTURE) ----------
  Future<void> _captureAndScan() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    if (_isTakingPicture) return;
    setState(() => _isTakingPicture = true);

    try {
      final XFile file = await _cameraController!.takePicture();
      _openResultScreen(File(file.path));
    } catch (e) {
      debugPrint('Capture error: $e');
    } finally {
      if (mounted) {
        setState(() => _isTakingPicture = false);
      }
    }
  }

  // ------- NAVIGATE TO RESULT SCREEN -------
  void _openResultScreen(File imageFile) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FoodDetectedScreen(imageFile: imageFile),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        alignment: Alignment.center,
        children: [
          // CAMERA PREVIEW
          Positioned.fill(
            child: _isCameraReady && _cameraController != null
                ? CameraPreview(_cameraController!)
                : Container(color: Colors.black),
          ),

          // dim gradient at bottom to match design
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.center,
                    colors: [
                      Colors.black87,
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ---------- TOP BAR -----------
          Positioned(
            top: 40,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
                    Icon(Icons.menu, color: Colors.white, size: 26),
                    SizedBox(width: 10),
                    Text(
                      "Snutrify",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: const [
                    Icon(Icons.auto_awesome, color: Colors.orange, size: 26),
                    SizedBox(width: 16),
                    Icon(Icons.brightness_5, color: Colors.white, size: 26),
                    SizedBox(width: 16),
                    Icon(Icons.flash_on, color: Colors.white, size: 26),
                  ],
                ),
              ],
            ),
          ),

          // ----------- SCAN FRAME + TEXT -------------
          Positioned(
            top: 140,
            child: Column(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    "Position your food within the frame\nAI will detect and analyze nutrition instantly",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  width: 280,
                  height: 280,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white54,
                      width: 2,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ---------- GALLERY BUTTON ----------
          Positioned(
            bottom: 180,
            child: Column(
              children: [
                GestureDetector(
                  onTap: _pickFromGallery,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.image, color: Colors.white),
                        SizedBox(width: 8),
                        Text(
                          "Gallery",
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Use the scan button below to capture food or upload from gallery",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),

          // ---------- FLOATING SCAN BUTTON ----------
          Positioned(
            bottom: 40,
            child: GestureDetector(
              onTap: _captureAndScan,
              child: Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00DFA2).withOpacity(0.5),
                      blurRadius: 22,
                      spreadRadius: 6,
                    ),
                  ],
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF00DFA2),
                      Color(0xFF00E5FF),
                    ],
                  ),
                ),
                child: Center(
                  child: _isTakingPicture
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(
                          Icons.center_focus_strong,
                          color: Colors.white,
                          size: 32,
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
