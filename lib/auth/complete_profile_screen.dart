import 'package:flutter/material.dart';
import 'premium_screen.dart';
import '../screens/main_app_root.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  
  String _gender = 'Female';
  String? _activity;
  String _goal = 'Maintain';
  String? _dietType;

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _ageController = TextEditingController(text: '25');
  final TextEditingController _weightController =
      TextEditingController(text: '70');
  final TextEditingController _heightController =
      TextEditingController(text: '175');
  final TextEditingController _allergyController = TextEditingController();
  final TextEditingController _dislikedController = TextEditingController();

  final List<String> _allergies = [];
  final List<String> _dislikedFoods = [];

  bool _isSaving = false;

  @override
  void dispose() {
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _allergyController.dispose();
    _dislikedController.dispose();
    super.dispose();
  }

  
  void _addAllergy() {
    final text = _allergyController.text.trim();
    if (text.isNotEmpty && !_allergies.contains(text)) {
      setState(() {
        _allergies.add(text);
        _allergyController.clear();
      });
    }
  }

  void _addDisliked() {
    final text = _dislikedController.text.trim();
    if (text.isNotEmpty && !_dislikedFoods.contains(text)) {
      setState(() {
        _dislikedFoods.add(text);
        _dislikedController.clear();
      });
    }
  }

  void _goToRegisteredScan(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainAppRoot()),
    );
  }

  Future<void> _saveProfileToFirestore() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_activity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select Activity Level')),
      );
      return;
    }
    if (_dietType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select Diet Type')),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Not logged in. Please login again.')),
      );
      return;
    }

    final age = int.tryParse(_ageController.text.trim());
    final weight = double.tryParse(_weightController.text.trim());
    final height = double.tryParse(_heightController.text.trim());

    if (age == null || weight == null || height == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid Age/Weight/Height')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final docRef =
          FirebaseFirestore.instance.collection('users').doc(user.uid);

      
      final snap = await docRef.get();
      final hasCreatedAt = snap.exists && (snap.data()?['createdAt'] != null);

      
      final payload = <String, dynamic>{
        'uid': user.uid,
        'email': user.email,
        'name': user.displayName ?? '',

        
        'profileCompleted': true,
        'updatedAt': FieldValue.serverTimestamp(),

        
        'profile': {
          'gender': _gender,
          'age': age,
          'weight': weight,
          'height': height,
          'activityLevel': _activity,
          'goal': _goal,
          'dietType': _dietType,
          'allergies': _allergies,
          'dislikedFoods': _dislikedFoods,
        },
      };

      
      if (!hasCreatedAt) {
        payload['createdAt'] = FieldValue.serverTimestamp();
      }

    
      await docRef.set(payload, SetOptions(merge: true));

      if (!mounted) return;

      
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => PremiumBottomSheet(
          onClosedToScan: () => _goToRegisteredScan(context),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save profile: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  
  @override
  Widget build(BuildContext context) {
    final bg = Colors.grey.shade100;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                  
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 18),
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(28),
                          topRight: Radius.circular(28),
                        ),
                        gradient: LinearGradient(
                          colors: [Color(0xFF00DFA2), Color(0xFF00E5FF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Complete Your Profile',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "We'll personalize your nutrition experience",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                    
                    Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(28),
                          bottomRight: Radius.circular(28),
                        ),
                        gradient: LinearGradient(
                          colors: [Color(0xFFF3FFFB), Color(0xFFFFFFFF)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Basic Information',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),

                            const Text('Gender',
                                style: TextStyle(fontSize: 13)),
                            const SizedBox(height: 8),

                            Row(
                              children: [
                                _choiceChip('Male', _gender == 'Male',
                                    () => setState(() => _gender = 'Male')),
                                const SizedBox(width: 8),
                                _choiceChip('Female', _gender == 'Female',
                                    () => setState(() => _gender = 'Female')),
                                const SizedBox(width: 8),
                                _choiceChip('Other', _gender == 'Other',
                                    () => setState(() => _gender = 'Other')),
                              ],
                            ),

                            const SizedBox(height: 16),

                            Row(
                              children: [
                                Expanded(
                                  child: _textField(
                                    label: 'Age',
                                    controller: _ageController,
                                    keyboardType: TextInputType.number,
                                    validator: (v) {
                                      final n = int.tryParse((v ?? '').trim());
                                      if (n == null || n <= 0) {
                                        return 'Enter valid age';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _textField(
                                    label: 'Weight (kg)',
                                    controller: _weightController,
                                    keyboardType: TextInputType.number,
                                    validator: (v) {
                                      final n =
                                          double.tryParse((v ?? '').trim());
                                      if (n == null || n <= 0) {
                                        return 'Enter valid weight';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),
                            _textField(
                              label: 'Height (cm)',
                              controller: _heightController,
                              keyboardType: TextInputType.number,
                              validator: (v) {
                                final n = double.tryParse((v ?? '').trim());
                                if (n == null || n <= 0) {
                                  return 'Enter valid height';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 18),

                            const Text(
                              'Lifestyle',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),

                            const Text('Activity Level',
                                style: TextStyle(fontSize: 13)),
                            const SizedBox(height: 6),

                            _dropdown(
                              hint: 'Select activity level',
                              value: _activity,
                              items: const [
                                'Sedentary',
                                'Lightly Active',
                                'Moderately Active',
                                'Very Active',
                              ],
                              onChanged: _isSaving
                                  ? (_) {}
                                  : (v) => setState(() => _activity = v),
                            ),

                            const SizedBox(height: 16),

                            const Text('Goal',
                                style: TextStyle(fontSize: 13)),
                            const SizedBox(height: 8),

                            Wrap(
                              spacing: 8,
                              children: [
                                _choiceChip('Lose Weight', _goal == 'Lose Weight',
                                    () => setState(() => _goal = 'Lose Weight')),
                                _choiceChip('Maintain', _goal == 'Maintain',
                                    () => setState(() => _goal = 'Maintain')),
                                _choiceChip('Build Muscle',
                                    _goal == 'Build Muscle',
                                    () => setState(() => _goal = 'Build Muscle')),
                              ],
                            ),

                            const SizedBox(height: 24),

                            const Text(
                              'Dietary Preferences',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),

                            const Text('Diet Type',
                                style: TextStyle(fontSize: 13)),
                            const SizedBox(height: 6),

                            _dropdown(
                              hint: 'Select diet type',
                              value: _dietType,
                              items: const [
                                'Balanced',
                                'High Protein',
                                'Low Carb',
                                'Vegetarian',
                                'Vegan',
                                'Keto',
                              ],
                              onChanged: _isSaving
                                  ? (_) {}
                                  : (v) => setState(() => _dietType = v),
                            ),

                            const SizedBox(height: 18),

                            const Text('Food Allergies',
                                style: TextStyle(fontSize: 13)),
                            const SizedBox(height: 8),

                            Row(
                              children: [
                                Expanded(
                                  child: _textField(
                                    label: '',
                                    hint: 'e.g., Peanuts, Shellfish',
                                    controller: _allergyController,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _addButton(
                                  onTap: _isSaving ? null : _addAllergy,
                                ),
                              ],
                            ),

                            if (_allergies.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: _allergies
                                    .map((a) => Chip(
                                          label: Text(a,
                                              style: const TextStyle(fontSize: 11)),
                                          backgroundColor: Colors.white,
                                          deleteIcon:
                                              const Icon(Icons.close, size: 16),
                                          onDeleted: _isSaving
                                              ? null
                                              : () => setState(
                                                  () => _allergies.remove(a)),
                                        ))
                                    .toList(),
                              ),
                            ],

                            const SizedBox(height: 18),

                            const Text('Disliked Foods (Optional)',
                                style: TextStyle(fontSize: 13)),
                            const SizedBox(height: 8),

                            Row(
                              children: [
                                Expanded(
                                  child: _textField(
                                    label: '',
                                    hint: 'e.g., Broccoli, Mushrooms',
                                    controller: _dislikedController,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _addButton(
                                  onTap: _isSaving ? null : _addDisliked,
                                ),
                              ],
                            ),

                            if (_dislikedFoods.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: _dislikedFoods
                                    .map((f) => Chip(
                                          label: Text(f,
                                              style: const TextStyle(fontSize: 11)),
                                          backgroundColor: Colors.white,
                                          deleteIcon:
                                              const Icon(Icons.close, size: 16),
                                          onDeleted: _isSaving
                                              ? null
                                              : () => setState(
                                                  () => _dislikedFoods.remove(f)),
                                        ))
                                    .toList(),
                              ),
                            ],

                            const SizedBox(height: 24),

                          
                            SizedBox(
                              width: double.infinity,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF00DFA2),
                                      Color(0xFF00E5FF),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: ElevatedButton(
                                  onPressed:
                                      _isSaving ? null : _saveProfileToFirestore,
                                  style: ElevatedButton.styleFrom(
                                    elevation: 0,
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                  ),
                                  child: _isSaving
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                          ),
                                        )
                                      : const Text(
                                          'Save & Continue',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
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
            ),
          ),
        ),
      ),
    );
  }

  

  Widget _choiceChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: _isSaving ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE6FFF7) : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? const Color(0xFF00DFA2) : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: selected ? const Color(0xFF00AF82) : Colors.black87,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _textField({
    required String label,
    TextEditingController? controller,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(label, style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 6),
        ],
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          enabled: !_isSaving,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(14)),
              borderSide: BorderSide(color: Color(0xFF00DFA2)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _dropdown({
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: value,
          hint: Text(
            hint,
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          items: items
              .map((e) => DropdownMenuItem<String>(
                    value: e,
                    child: Text(e, style: const TextStyle(fontSize: 13)),
                  ))
              .toList(),
          onChanged: _isSaving ? null : onChanged,
        ),
      ),
    );
  }

  Widget _addButton({required VoidCallback? onTap}) {
    return SizedBox(
      height: 44,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF00DFA2),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: const Text('Add', style: TextStyle(fontSize: 13)),
      ),
    );
  }
}
