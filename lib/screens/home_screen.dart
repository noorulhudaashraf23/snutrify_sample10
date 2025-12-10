import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // <-- NEW

import 'package:snutrify/screens/settings_bottom_sheet.dart';
import '../auth/login_screen.dart';
import 'settings_bottom_sheet.dart';
import '../auth/premium_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _userName = 'Guest';

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  void _loadUserName() {
    final user = FirebaseAuth.instance.currentUser;

    String name = 'Guest';

    if (user != null) {
      if (user.displayName != null && user.displayName!.trim().isNotEmpty) {
        name = user.displayName!.trim();
      } else if (user.email != null && user.email!.contains('@')) {
        name = user.email!.split('@').first;
      } else {
        name = 'User';
      }
    }

    _userName = name; // sync, no need setState in initState for simple assign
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
                userName: _userName, // <-- pass name to side panel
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

  @override
  Widget build(BuildContext context) {
    const brandTeal = Color(0xFF00DFA2);
    const brandBlue = Color(0xFF00E5FF);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // TOP CARD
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
                              _userName, // <-- dynamic name
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const CircleAvatar(
                        radius: 18,
                        backgroundImage: AssetImage(
                          'lib/assets/images/profile_image.jpg',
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
                          value: '1,850',
                          subtitle: 'of 2,200 kcal',
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.fitness_center_outlined,
                          iconColor: Colors.redAccent,
                          title: 'Protein',
                          value: '68g',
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
                          value: '142g',
                          subtitle: 'of 180g',
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.water_drop_outlined,
                          iconColor: Colors.blueAccent,
                          title: 'Fats',
                          value: '52g',
                          subtitle: 'of 70g',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // BODY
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
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: const [
                        _QuickActionButton(
                          icon: Icons.center_focus_strong,
                          label: 'Scan\nFood',
                        ),
                        SizedBox(width: 10),
                        _QuickActionButton(
                          icon: Icons.add,
                          label: 'Add\nMeal',
                        ),
                        SizedBox(width: 10),
                        _QuickActionButton(
                          icon: Icons.view_week_outlined,
                          label: 'View\nPlans',
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      'AI Meal Suggestions',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const _PremiumCardRow(
                      title: 'Unlock AI Meal Suggestions',
                      subtitle:
                          'Get personalized meal recommendations tailored to your goals',
                      buttonText: 'Upgrade to Premium',
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Weekly Analytics',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const _PremiumCardRow(
                      title: 'Unlock Weekly Analytics',
                      subtitle:
                          'Track your progress with detailed charts and insights',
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
  final String userName; // <-- NEW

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
            // ---- TOP BAR ----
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
                    child: const Icon(
                      Icons.bolt_rounded,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Snutrify',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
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
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),

                  const _ChatHistoryItem(
                    title: 'How many calories in biryani?',
                    subtitle: 'Today',
                  ),
                  const _ChatHistoryItem(
                    title: 'Best protein sources for vegans',
                    subtitle: 'Yesterday',
                  ),
                  const _ChatHistoryItem(
                    title: 'Low-carb meal ideas',
                    subtitle: '2 days ago',
                  ),
                  const _ChatHistoryItem(
                    title: 'Protein shake recipe ideas',
                    subtitle: '3 days ago',
                  ),
                  const _ChatHistoryItem(
                    title: 'Daily calorie target help',
                    subtitle: '1 week ago',
                  ),

                  Divider(color: Colors.grey.shade300),

                  const SizedBox(height: 4),
                  const Row(
                    children: [
                      Icon(
                        Icons.photo_camera_back_outlined,
                        size: 16,
                        color: Colors.black54,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Scan History',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  const _ScanHistoryItem(
                    imagePath: 'lib/assets/images/dashboard_image_1.jpg',
                    title: 'Grilled Chicken Salad',
                    calories: '380 kcal',
                    timeLabel: 'Today',
                  ),
                  const _ScanHistoryItem(
                    imagePath: 'lib/assets/images/dashboard_image_2.jpg',
                    title: 'Avocado Toast',
                    calories: '320 kcal',
                    timeLabel: 'Yesterday',
                  ),
                  const _ScanHistoryItem(
                    imagePath: 'lib/assets/images/salmon_image_3.jpg',
                    title: 'Salmon Bowl',
                    calories: '485 kcal',
                    timeLabel: '2 days ago',
                  ),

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
                            backgroundImage: AssetImage(
                              'lib/assets/images/profile_image.jpg',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              userName, // <-- dynamic name here too
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const Text(
                            'View Settings',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.chevron_right,
                            color: Colors.white,
                            size: 18,
                          ),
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

// ------------- other widgets stay same -----------------

class _ChatHistoryItem extends StatelessWidget {
  final String title;
  final String subtitle;

  const _ChatHistoryItem({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: const Icon(
        Icons.radio_button_unchecked,
        color: Colors.black45,
        size: 16,
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 13, color: Colors.black87),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11, color: Colors.black54),
      ),
    );
  }
}

class _ScanHistoryItem extends StatelessWidget {
  final String imagePath;
  final String title;
  final String calories;
  final String timeLabel;

  const _ScanHistoryItem({
    required this.imagePath,
    required this.title,
    required this.calories,
    required this.timeLabel,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.asset(
          imagePath,
          width: 34,
          height: 34,
          fit: BoxFit.cover,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 13, color: Colors.black87),
      ),
      subtitle: Text(
        '$calories • $timeLabel',
        style: const TextStyle(fontSize: 11, color: Colors.black54),
      ),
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
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black45,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;

  const _QuickActionButton({
    required this.icon,
    required this.label,
  });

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
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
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
              Text(
                'Premium',
                style: TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: brandTeal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: Text(
                buttonText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
