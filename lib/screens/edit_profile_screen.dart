import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ProfileData {
  String fullName;
  String email;
  String gender;
  int? age;
  double? weightKg;
  int? heightCm;

  String activityLevel;
  String goal;
  String dietType;

  List<String> allergies;
  List<String> dislikedFoods;

  File? profileImageFile;

  ProfileData({
    required this.fullName,
    required this.email,
    this.gender = 'Other',
    this.age,
    this.weightKg,
    this.heightCm,
    this.activityLevel = 'Moderately active (3-5 days/week)',
    this.goal = 'Maintain',
    this.dietType = 'Balanced',
    List<String>? allergies,
    List<String>? dislikedFoods,
    this.profileImageFile,
  })  : allergies = allergies ?? [],
        dislikedFoods = dislikedFoods ?? [];
}

class EditProfileScreen extends StatefulWidget {
  final ProfileData initial;

  const EditProfileScreen({
    super.key,
    required this.initial,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const Color brandTeal = Color(0xFF00DFA2);
  static const Color brandBlue = Color(0xFF00E5FF);

  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _ageCtrl;
  late TextEditingController _weightCtrl;
  late TextEditingController _heightCtrl;

  late String _gender;
  late String _activityLevel;
  late String _goal;
  late String _dietType;

  late List<String> _allergies;
  late List<String> _dislikedFoods;

  final TextEditingController _allergyInputCtrl = TextEditingController();
  final TextEditingController _dislikedInputCtrl = TextEditingController();

  File? _profileImageFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final p = widget.initial;

    _nameCtrl = TextEditingController(text: p.fullName);
    _emailCtrl = TextEditingController(text: p.email);
    _ageCtrl = TextEditingController(text: p.age?.toString() ?? '');
    _weightCtrl =
        TextEditingController(text: p.weightKg?.toStringAsFixed(1) ?? '');
    _heightCtrl =
        TextEditingController(text: p.heightCm?.toString() ?? '');

    _gender = p.gender;
    _activityLevel = p.activityLevel;
    _goal = p.goal;
    _dietType = p.dietType;
    _allergies = List.from(p.allergies);
    _dislikedFoods = List.from(p.dislikedFoods);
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

  Future<void> _pickImage(ImageSource source) async {
    final XFile? picked =
        await _picker.pickImage(source: source, imageQuality: 80);
    if (picked != null) {
      setState(() {
        _profileImageFile = File(picked.path);
      });
    }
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
    setState(() {
      target.add(text);
      c.clear();
    });
  }

  void _removeFromList(List<String> target, String value) {
    setState(() {
      target.remove(value);
    });
  }

  void _save() {
    final updated = ProfileData(
      fullName: _nameCtrl.text.trim().isEmpty
          ? widget.initial.fullName
          : _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      gender: _gender,
      age: int.tryParse(_ageCtrl.text.trim()),
      weightKg: double.tryParse(_weightCtrl.text.trim()),
      heightCm: int.tryParse(_heightCtrl.text.trim()),
      activityLevel: _activityLevel,
      goal: _goal,
      dietType: _dietType,
      allergies: _allergies,
      dislikedFoods: _dislikedFoods,
      profileImageFile: _profileImageFile,
    );

    Navigator.pop(context, updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3FFFB),
      body: SafeArea(
        child: Column(
          children: [
            // top header
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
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
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Edit Profile',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  children: [
                    const SizedBox(height: -40),
                    // avatar
                    GestureDetector(
                      onTap: _showPhotoOptions,
                      child: Column(
                        children: [
                          Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              CircleAvatar(
                                radius: 50,
                                backgroundColor: Colors.white,
                                backgroundImage: _profileImageFile != null
                                    ? FileImage(_profileImageFile!)
                                    : const AssetImage(
                                        'lib/assets/images/profile_image.jpg',
                                      ) as ImageProvider,
                              ),
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.camera_alt,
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
                                fontSize: 12, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    _sectionTitle('Basic Information'),
                    const SizedBox(height: 8),
                    _textField(
                      label: 'Full Name',
                      icon: Icons.person_outline,
                      controller: _nameCtrl,
                    ),
                    const SizedBox(height: 12),
                    _textField(
                      label: 'Email',
                      icon: Icons.email_outlined,
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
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
                            icon: Icons.calendar_today_outlined,
                            controller: _ageCtrl,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _textField(
                            label: 'Weight (kg)',
                            icon: Icons.fitness_center_outlined,
                            controller: _weightCtrl,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                                    decimal: true),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _textField(
                            label: 'Height (cm)',
                            icon: Icons.height,
                            controller: _heightCtrl,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    _sectionTitle('Lifestyle'),
                    const SizedBox(height: 8),
                    _dropdown(
                      label: 'Activity Level',
                      value: _activityLevel,
                      items: const [
                        'Sedentary (little or no exercise)',
                        'Lightly active (1–3 days/week)',
                        'Moderately active (3-5 days/week)',
                        'Very active (6–7 days/week)',
                        'Athlete / intense training',
                      ],
                      onChanged: (v) =>
                          setState(() => _activityLevel = v ?? _activityLevel),
                    ),
                    const SizedBox(height: 16),

                    _sectionTitle('Goal'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        _goalChip('Lose Weight'),
                        _goalChip('Maintain'),
                        _goalChip('Build Muscle'),
                      ],
                    ),

                    const SizedBox(height: 16),

                    _sectionTitle('Dietary Preferences'),
                    const SizedBox(height: 8),
                    _dropdown(
                      label: 'Diet Type',
                      value: _dietType,
                      items: const [
                        'Balanced',
                        'Vegetarian',
                        'Vegan',
                        'Keto',
                        'Low-carb',
                        'Mediterranean',
                      ],
                      onChanged: (v) =>
                          setState(() => _dietType = v ?? _dietType),
                    ),

                    const SizedBox(height: 16),

                    _sectionTitle('Food Allergies'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _simpleInput(
                            hint: 'e.g. Peanuts, Shellfish',
                            controller: _allergyInputCtrl,
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () =>
                              _addToList(_allergyInputCtrl, _allergies),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: brandTeal,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Add',
                            style:
                                TextStyle(fontSize: 12, color: Colors.white),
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
                              onDeleted: () =>
                                  _removeFromList(_allergies, e),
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
                            hint: 'e.g. Broccoli, Mushrooms',
                            controller: _dislikedInputCtrl,
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () =>
                              _addToList(_dislikedInputCtrl, _dislikedFoods),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: brandTeal,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Add',
                            style:
                                TextStyle(fontSize: 12, color: Colors.white),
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
                              onDeleted: () =>
                                  _removeFromList(_dislikedFoods, e),
                            ),
                          )
                          .toList(),
                    ),

                    const SizedBox(height: 28),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: brandTeal,
                          padding: const EdgeInsets.symmetric(
                              vertical: 14, horizontal: 32),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          'Save Changes',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600),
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

  // ---------- helpers ----------

  Widget _sectionTitle(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style:
            const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _textField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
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
  }) {
    return TextField(
      controller: controller,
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
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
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
          .map((e) => DropdownMenuItem(
                value: e,
                child: Text(e, style: const TextStyle(fontSize: 13)),
              ))
          .toList(),
    );
  }

  Widget _genderChip(String value) {
    final selected = _gender == value;
    return ChoiceChip(
      label: Text(value),
      selected: selected,
      onSelected: (_) => setState(() => _gender = value),
      selectedColor: Colors.teal.withOpacity(0.15),
      side: BorderSide(
        color: selected ? Colors.teal : Colors.grey.shade300,
      ),
    );
  }

  Widget _goalChip(String value) {
    final selected = _goal == value;
    return ChoiceChip(
      label: Text(value),
      selected: selected,
      onSelected: (_) => setState(() => _goal = value),
      selectedColor: Colors.teal.withOpacity(0.15),
      side: BorderSide(
        color: selected ? Colors.teal : Colors.grey.shade300,
      ),
    );
  }
}
