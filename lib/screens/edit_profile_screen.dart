import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:snutrify/models/profile_data.dart';

class EditProfileScreen extends StatefulWidget {
  final ProfileData initial;

  const EditProfileScreen({super.key, required this.initial});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const Color brandTeal = Color(0xFF00DFA2);
  static const Color brandBlue = Color(0xFF00E5FF);

  static const List<String> activityOptions = [
    'Sedentary (little or no exercise)',
    'Lightly active (1–3 days/week)',
    'Moderately active (3-5 days/week)',
    'Very active (6–7 days/week)',
    'Athlete / intense training',
  ];

  static const List<String> dietOptions = [
    'Balanced',
    'High Protein',
    'Low Carb',
    'Vegetarian',
    'Vegan',
    'Keto',
  ];

  static const List<String> goalOptions = [
    'Lose Weight',
    'Maintain',
    'Build Muscle',
    'Diabetes Mgmt',
  ];

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _ageCtrl;
  late final TextEditingController _weightCtrl;
  late final TextEditingController _heightCtrl;

  final TextEditingController _allergyInputCtrl = TextEditingController();
  final TextEditingController _dislikedInputCtrl = TextEditingController();

  late String _gender;
  late String _activityLevel;
  late String _goal;
  late String _dietType;

  late List<String> _allergies;
  late List<String> _dislikedFoods;

  File? _profileImageFile;
  final ImagePicker _picker = ImagePicker();

  bool _saving = false;

  User? get _user => FirebaseAuth.instance.currentUser;
  DocumentReference<Map<String, dynamic>> get _userDoc =>
      FirebaseFirestore.instance.collection('users').doc(_user!.uid);

  @override
  void initState() {
    super.initState();

    final p = widget.initial;

    _nameCtrl = TextEditingController(text: p.fullName);
    _emailCtrl = TextEditingController(text: p.email);
    _ageCtrl = TextEditingController(text: p.age?.toString() ?? '');
    _weightCtrl = TextEditingController(text: p.weightKg?.toString() ?? '');
    _heightCtrl = TextEditingController(text: p.heightCm?.toString() ?? '');

    _gender = p.gender;
    _activityLevel = _safePick(
      p.activityLevel,
      activityOptions,
      activityOptions[2],
    );
    _goal = _safePick(p.goal, goalOptions, 'Maintain');
    _dietType = _safePick(p.dietType, dietOptions, 'Balanced');

    _allergies = List<String>.from(p.allergies);
    _dislikedFoods = List<String>.from(p.dislikedFoods);

    _profileImageFile = p.profileImageFile;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _allergyInputCtrl.dispose();
    _dislikedInputCtrl.dispose();
    super.dispose();
  }

  String _safePick(String value, List<String> options, String fallback) {
    final v = value.trim();
    if (options.contains(v)) return v;

    if (v == 'Lightly Active') return 'Lightly active (1–3 days/week)';
    if (v == 'Moderately Active') return 'Moderately active (3-5 days/week)';
    if (v == 'Very Active') return 'Very active (6–7 days/week)';
    if (v == 'Low-carb') return 'Low Carb';

    return fallback;
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      imageQuality: 80,
    );
    if (picked == null) return;
    setState(() => _profileImageFile = File(picked.path));
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Change Profile Photo',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Take photo'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _addToList(TextEditingController c, List<String> target) {
    final text = c.text.trim();
    if (text.isEmpty) return;
    if (target.contains(text)) {
      c.clear();
      return;
    }
    setState(() {
      target.add(text);
      c.clear();
    });
  }

  void _removeFromList(List<String> target, String value) {
    setState(() => target.remove(value));
  }

  Future<void> _saveChanges() async {
    if (_user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Not logged in')));
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);

    try {
      final name = _nameCtrl.text.trim();
      final email = _emailCtrl.text.trim();

      final age = int.tryParse(_ageCtrl.text.trim());
      final weight = double.tryParse(_weightCtrl.text.trim());

      // ✅ height int
      final height = int.tryParse(_heightCtrl.text.trim());

      if (name.isNotEmpty) {
        await _user!.updateDisplayName(name);
      }

      await _userDoc.set({
        'uid': _user!.uid,
        'displayName': name,
        'email': email,
        'profileCompleted': true,
        'updatedAt': FieldValue.serverTimestamp(),
        'profile': {
          'gender': _gender,
          'age': age,
          'weight': weight,
          'height': height,
          'activityLevel': _activityLevel,
          'goal': _goal,
          'dietType': _dietType,
          'allergies': _allergies,
          'dislikedFoods': _dislikedFoods,
        },
      }, SetOptions(merge: true));

      final updated = ProfileData(
        fullName: name,
        email: email,
        gender: _gender,
        age: age,
        weightKg: weight,
        heightCm: height,
        activityLevel: _activityLevel,
        goal: _goal,
        dietType: _dietType,
        allergies: _allergies,
        dislikedFoods: _dislikedFoods,
        profileImageFile: _profileImageFile,
      );

      if (!mounted) return;
      Navigator.pop(context, updated);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Save failed: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Header sizing like your screenshot
    const double headerHeight = 170;
    const double avatarRadius = 54;

    return Scaffold(
      backgroundColor: const Color(0xFFF3FFFB),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                // ✅ HEADER + OVERLAP AVATAR (matches UI)
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: headerHeight,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [brandTeal, brandBlue],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(40),
                          bottomRight: Radius.circular(40),
                        ),
                      ),
                      child: Stack(
                        children: [
                          // ✅ Back arrow top-left inside header
                          Positioned(
                            left: 10,
                            top: 10,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: _saving
                                  ? null
                                  : () => Navigator.pop(context),
                              child: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.18),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),

                          // ✅ Title centered in header (not near avatar)
                          const Positioned.fill(
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: Padding(
                                padding: EdgeInsets.only(top: 18),
                                child: Text(
                                  'Edit Profile',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ✅ Avatar overlaps header & content
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: -avatarRadius,
                      child: GestureDetector(
                        onTap: _saving ? null : _showPhotoOptions,
                        child: Column(
                          children: [
                            Stack(
                              alignment: Alignment.bottomRight,
                              children: [
                                CircleAvatar(
                                  radius: avatarRadius,
                                  backgroundColor: Colors.white,
                                  child: CircleAvatar(
                                    radius: avatarRadius - 4,
                                    backgroundColor: Colors.white,
                                    backgroundImage: _profileImageFile != null
                                        ? FileImage(_profileImageFile!)
                                        : const AssetImage(
                                                'lib/assets/images/profile_image.jpg',
                                              )
                                              as ImageProvider,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.photo_camera_outlined,
                                    size: 18,
                                    color: brandTeal,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Tap to change profile picture',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // ✅ space for overlap
                const SizedBox(height: avatarRadius + 18),

                // ✅ CONTENT
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Column(
                    children: [
                      _sectionTitle('Basic Information'),
                      const SizedBox(height: 8),
                      _textField(
                        label: 'Full Name',
                        icon: Icons.person_outline,
                        controller: _nameCtrl,
                        enabled: !_saving,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter name'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      _textField(
                        label: 'Email',
                        icon: Icons.email_outlined,
                        controller: _emailCtrl,
                        enabled: false,
                      ),

                      const SizedBox(height: 16),

                      _sectionTitle('Gender'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _genderChip('Male'),
                          const SizedBox(width: 8),
                          _genderChip('Female'),
                          const SizedBox(width: 8),
                          _genderChip('Other'),
                        ],
                      ),

                      const SizedBox(height: 20),

                      _sectionTitle('Age, Weight, Height'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _textField(
                              label: 'Age',
                              // ✅ icon matches UI
                              icon: Icons.calendar_month_outlined,
                              controller: _ageCtrl,
                              enabled: !_saving,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _textField(
                              label: 'Weight (kg)',
                              // ✅ icon matches UI (NOT dumbbell)
                              icon: Icons.monitor_weight_outlined,
                              controller: _weightCtrl,
                              enabled: !_saving,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _textField(
                        label: 'Height (cm)',
                        // ✅ better “height” icon
                        icon: Icons.height_rounded,
                        controller: _heightCtrl,
                        enabled: !_saving,
                        keyboardType: TextInputType.number,
                      ),

                      const SizedBox(height: 24),

                      _sectionTitle('Lifestyle'),
                      const SizedBox(height: 8),
                      _dropdown(
                        label: 'Activity Level',
                        value: activityOptions.contains(_activityLevel)
                            ? _activityLevel
                            : null,
                        items: activityOptions,
                        onChanged: _saving
                            ? null
                            : (v) => setState(
                                () => _activityLevel = v ?? _activityLevel,
                              ),
                      ),

                      const SizedBox(height: 16),

                      _sectionTitle('Goal'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: goalOptions.map(_goalChip).toList(),
                      ),

                      const SizedBox(height: 16),

                      _sectionTitle('Dietary Preferences'),
                      const SizedBox(height: 8),
                      _dropdown(
                        label: 'Diet Type',
                        value: dietOptions.contains(_dietType)
                            ? _dietType
                            : null,
                        items: dietOptions,
                        onChanged: _saving
                            ? null
                            : (v) => setState(() => _dietType = v ?? _dietType),
                      ),

                      const SizedBox(height: 16),

                      _sectionTitle('Food Allergies'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _simpleInput(
                              hint: 'e.g., Peanuts, Shellfish',
                              controller: _allergyInputCtrl,
                              enabled: !_saving,
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: _saving
                                ? null
                                : () =>
                                      _addToList(_allergyInputCtrl, _allergies),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: brandTeal,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text(
                              'Add',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: _allergies
                            .map(
                              (e) => Chip(
                                label: Text(e),
                                backgroundColor: Colors.red.shade50,
                                deleteIcon: const Icon(Icons.close, size: 16),
                                onDeleted: _saving
                                    ? null
                                    : () => _removeFromList(_allergies, e),
                              ),
                            )
                            .toList(),
                      ),

                      const SizedBox(height: 16),

                      _sectionTitle('Disliked Foods (Optional)'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _simpleInput(
                              hint: 'e.g., Broccoli, Mushrooms',
                              controller: _dislikedInputCtrl,
                              enabled: !_saving,
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: _saving
                                ? null
                                : () => _addToList(
                                    _dislikedInputCtrl,
                                    _dislikedFoods,
                                  ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: brandTeal,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text(
                              'Add',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: _dislikedFoods
                            .map(
                              (e) => Chip(
                                label: Text(e),
                                backgroundColor: Colors.green.shade50,
                                deleteIcon: const Icon(Icons.close, size: 16),
                                onDeleted: _saving
                                    ? null
                                    : () => _removeFromList(_dislikedFoods, e),
                              ),
                            )
                            .toList(),
                      ),

                      const SizedBox(height: 28),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _saving ? null : _saveChanges,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: brandTeal,
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                              horizontal: 32,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: _saving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : const Text(
                                  'Save Changes',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _textField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    required bool enabled,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _simpleInput({
    required String hint,
    required TextEditingController controller,
    required bool enabled,
  }) {
    return TextField(
      controller: controller,
      enabled: enabled,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _dropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?>? onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      items: items
          .map(
            (e) => DropdownMenuItem(
              value: e,
              child: Text(e, style: const TextStyle(fontSize: 13)),
            ),
          )
          .toList(),
    );
  }

  Widget _genderChip(String value) {
    final selected = _gender == value;
    return ChoiceChip(
      label: Text(value),
      selected: selected,
      onSelected: _saving ? null : (_) => setState(() => _gender = value),
      selectedColor: Colors.teal.withOpacity(0.15),
      side: BorderSide(color: selected ? Colors.teal : Colors.grey.shade300),
    );
  }

  Widget _goalChip(String value) {
    final selected = _goal == value;
    return ChoiceChip(
      label: Text(value),
      selected: selected,
      onSelected: _saving ? null : (_) => setState(() => _goal = value),
      selectedColor: Colors.teal.withOpacity(0.15),
      side: BorderSide(color: selected ? Colors.teal : Colors.grey.shade300),
    );
  }
}
