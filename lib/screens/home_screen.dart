import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:snutrify/screens/settings_bottom_sheet.dart';
import 'package:snutrify/screens/edit_profile_screen.dart';
import 'package:snutrify/models/profile_data.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _userName = 'Guest';
  String? _photoUrl;
  bool _loadingProfile = false;

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _profileSub;

  
  static const List<String> _activityOptions = [
    'Sedentary (little or no exercise)',
    'Lightly active (1–3 days/week)',
    'Moderately active (3-5 days/week)',
    'Very active (6–7 days/week)',
    'Athlete / intense training',
  ];

  static const List<String> _dietOptions = [
    'Balanced',
    'Vegetarian',
    'Vegan',
    'Keto',
    'Low-carb',
    'Mediterranean',
    'High Protein',
  ];

  static const List<String> _goalOptions = [
    'Lose Weight',
    'Maintain',
    'Build Muscle',
    'Diabetes Mgmt',
  ];

  @override
  void initState() {
    super.initState();
    _listenUserHeader();
  }

  @override
  void dispose() {
    _profileSub?.cancel();
    super.dispose();
  }

  void _listenUserHeader() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      setState(() {
        _userName = 'Guest';
        _photoUrl = null;
      });
      return;
    }

    _profileSub?.cancel();
    _profileSub = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .listen((doc) {
      final data = doc.data() ?? {};
      final nameRaw =
          (data['displayName'] ?? data['name'] ?? user.displayName ?? '')
              .toString()
              .trim();
      final emailRaw = (data['email'] ?? user.email ?? '').toString().trim();
      final photoRaw =
          (data['photoUrl'] ?? user.photoURL ?? '').toString().trim();

      String computedName;
      if (nameRaw.isNotEmpty) {
        computedName = nameRaw;
      } else if (emailRaw.contains('@')) {
        computedName = emailRaw.split('@').first;
      } else {
        computedName = 'User';
      }

      if (!mounted) return;
      setState(() {
        _userName = computedName;
        _photoUrl = photoRaw.isEmpty ? null : photoRaw;
      });
    }, onError: (_) {
      




      final name = (user.displayName ?? '').trim();
      final email = (user.email ?? '').trim();
      if (!mounted) return;
      setState(() {
        _userName =
            name.isNotEmpty ? name : (email.contains('@') ? email.split('@').first : 'User');
        _photoUrl = user.photoURL;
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
              child: _HomeSidePanel(
                onViewSettings: _openSettingsSheet,
                userName: _userName,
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

  
  String _normalize(String value, List<String> options, String fallback) {
    final v = value.trim();
    if (options.contains(v)) return v;

    
    if (v == 'Lightly Active') return 'Lightly active (1–3 days/week)';
    if (v == 'Moderately Active') return 'Moderately active (3-5 days/week)';
    if (v == 'Very Active') return 'Very active (6–7 days/week)';

    return fallback;
  }

  Future<void> _openEditProfile() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to edit profile')),
      );
      return;
    }

    setState(() => _loadingProfile = true);

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final data = doc.data() ?? {};
      final profileMap = (data['profile'] is Map)
          ? Map<String, dynamic>.from(data['profile'] as Map)
          : <String, dynamic>{};

      final initialName =
          (data['displayName'] ?? data['name'] ?? user.displayName ?? '')
              .toString()
              .trim();

      final initialEmail =
          (data['email'] ?? user.email ?? '').toString().trim();

      final gender = (profileMap['gender'] ?? 'Other').toString();

      final age = profileMap['age'] is int
          ? profileMap['age'] as int
          : int.tryParse('${profileMap['age'] ?? ''}');

      final weight = (profileMap['weight'] as num?)?.toDouble() ??
          double.tryParse('${profileMap['weight'] ?? ''}');

      final height = profileMap['height'] is int
          ? profileMap['height'] as int
          : int.tryParse('${profileMap['height'] ?? ''}');

      final activity = _normalize(
        (profileMap['activityLevel'] ?? '').toString(),
        _activityOptions,
        _activityOptions[2],
      );

      final goal = _normalize(
        (profileMap['goal'] ?? '').toString(),
        _goalOptions,
        'Maintain',
      );

      final diet = _normalize(
        (profileMap['dietType'] ?? '').toString(),
        _dietOptions,
        'Balanced',
      );

      final allergies = (profileMap['allergies'] is List)
          ? List<String>.from(
              (profileMap['allergies'] as List).map((e) => e.toString()),
            )
          : <String>[];

      final disliked = (profileMap['dislikedFoods'] is List)
          ? List<String>.from(
              (profileMap['dislikedFoods'] as List).map((e) => e.toString()),
            )
          : <String>[];

      final initial = ProfileData(
        fullName: initialName.isEmpty ? _userName : initialName,
        email: initialEmail,
        gender: gender,
        age: age,
        weightKg: weight,
        heightCm: height,
        activityLevel: activity,
        goal: goal,
        dietType: diet,
        allergies: allergies,
        dislikedFoods: disliked,
        profileImageFile: null,
      );

      if (!mounted) return;

      final updated = await Navigator.push<ProfileData>(
        context,
        MaterialPageRoute(
          builder: (_) => EditProfileScreen(initial: initial),
        ),
      );

      if (updated != null) {
      
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set(
          {
            'displayName': updated.fullName.trim(),
            'email': updated.email.trim(),
            'profile': {
              'gender': updated.gender,
              'age': updated.age,
              'weight': updated.weightKg,
              'height': updated.heightCm,
              'activityLevel': updated.activityLevel,
              'goal': updated.goal,
              'dietType': updated.dietType,
              'allergies': updated.allergies,
              'dislikedFoods': updated.dislikedFoods,
            },
            'profileCompleted': true,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
        
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to open profile: $e')),
      );
    } finally {
      if (mounted) setState(() => _loadingProfile = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const brandTeal = Color(0xFF00DFA2);
    const brandBlue = Color(0xFF00E5FF);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            
            Container(
              margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [brandTeal, brandBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: _openSideDashboard,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.22),
                          ),
                          child: const Icon(
                            Icons.menu,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Good Morning',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              _userName,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),

                      
                      InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: _loadingProfile ? null : _openEditProfile,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: Colors.white.withOpacity(0.25),
                              backgroundImage: (_photoUrl != null && _photoUrl!.isNotEmpty)
                                  ? NetworkImage(_photoUrl!)
                                  : const AssetImage(
                                      'lib/assets/images/profile_image.jpg',
                                    ) as ImageProvider,
                            ),
                            if (_loadingProfile)
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: const [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.local_fire_department_outlined,
                          iconColor: Colors.orange,
                          title: 'Calories',
                          value: '0',
                          subtitle: 'of 2,200 kcal',
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.fitness_center_outlined,
                          iconColor: Colors.redAccent,
                          title: 'Protein',
                          value: '0g',
                          subtitle: 'of 90g',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: const [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.grain_outlined,
                          iconColor: Colors.amber,
                          title: 'Carbs',
                          value: '0g',
                          subtitle: 'of 180g',
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.water_drop_outlined,
                          iconColor: Colors.blueAccent,
                          title: 'Fats',
                          value: '0g',
                          subtitle: 'of 70g',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 130,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        image: const DecorationImage(
                          image: AssetImage('lib/assets/images/home_image.jpg'),
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withOpacity(0.5),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        padding: const EdgeInsets.all(16),
                        alignment: Alignment.bottomLeft,
                        child: const Text(
                          "Stay Consistent!\nYou're 350 cal away from today's goal.",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Quick Actions',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: const [
                        _QuickActionButton(icon: Icons.center_focus_strong, label: 'Scan\nFood'),
                        SizedBox(width: 10),
                        _QuickActionButton(icon: Icons.add, label: 'Add\nMeal'),
                        SizedBox(width: 10),
                        _QuickActionButton(icon: Icons.view_week_outlined, label: 'View\nPlans'),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'AI Meal Suggestions',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    const _PremiumCardRow(
                      title: 'Unlock AI Meal Suggestions',
                      subtitle: 'Get personalized meal recommendations tailored to your goals',
                      buttonText: 'Upgrade to Premium',
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Weekly Analytics',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    const _PremiumCardRow(
                      title: 'Unlock Weekly Analytics',
                      subtitle: 'Track your progress with detailed charts and insights',
                      buttonText: 'Upgrade for \$3',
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


class _HomeSidePanel extends StatelessWidget {
  final VoidCallback onViewSettings;
  final String userName;

  const _HomeSidePanel({
    required this.onViewSettings,
    required this.userName,
  });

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
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              decoration: BoxDecoration(color: Colors.grey.shade100),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(
                      color: brandTeal,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.bolt_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Snutrify',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                children: [
                  const Text(
                    'Chat History',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  const _ChatHistoryItem(title: 'How many calories in biryani?', subtitle: 'Today'),
                  const _ChatHistoryItem(title: 'Best protein sources for vegans', subtitle: 'Yesterday'),
                  Divider(color: Colors.grey.shade300),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: brandTeal,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: onViewSettings,
                      child: Row(
                        children: [
                          const CircleAvatar(
                            radius: 16,
                            backgroundImage: AssetImage('lib/assets/images/profile_image.jpg'),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              userName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const Text(
                            'View Settings',
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right, color: Colors.white, size: 18),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}



class _ChatHistoryItem extends StatelessWidget {
  final String title;
  final String subtitle;

  const _ChatHistoryItem({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: const Icon(Icons.radio_button_unchecked, color: Colors.black45, size: 16),
      title: Text(title, style: const TextStyle(fontSize: 13, color: Colors.black87)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.black54)),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;
  final String subtitle;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.black45)),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;

  const _QuickActionButton({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    const brandTeal = Color(0xFF00DFA2);

    return Expanded(
      child: Container(
        height: 84,
        decoration: BoxDecoration(
          color: const Color(0xFFF3FFFB),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: brandTeal, size: 24),
            const SizedBox(height: 6),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _PremiumCardRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final String buttonText;

  const _PremiumCardRow({
    required this.title,
    required this.subtitle,
    required this.buttonText,
  });

  @override
  Widget build(BuildContext context) {
    const brandTeal = Color(0xFF00DFA2);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.lock_outline, size: 18, color: brandTeal),
              SizedBox(width: 8),
              Text('Premium', style: TextStyle(fontSize: 11, color: Colors.black54)),
            ],
          ),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: brandTeal,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              child: Text(buttonText, style: const TextStyle(color: Colors.white, fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }
}
