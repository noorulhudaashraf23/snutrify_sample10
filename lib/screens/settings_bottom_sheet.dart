import 'package:flutter/material.dart';
import 'package:snutrify/auth/premium_screen.dart';
import '../auth/login_screen.dart';
class SettingsSheet extends StatefulWidget {
  const SettingsSheet({super.key});

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  static const _brandTeal = Color(0xFF00DFA2);
  static const _brandBlue = Color(0xFF00E5FF);

  String _email = 'sarah@example.com';
  bool _isPremium = false;

  ThemeMode _appearance = ThemeMode.light;
  bool _accentEnabled = true;

  bool _autocomplete = true;
  bool _trending = false;
  bool _followups = true;

  bool get _isDark => _appearance == ThemeMode.dark;

  // ----------------- DIALOGS / POPUPS -----------------

  void _openEditEmailDialog() {
    final controller = TextEditingController(text: _email);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Edit Email',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: controller,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email Address',
                    prefixIcon: const Icon(Icons.email_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9F2FF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    "Important\nYou'll need to verify your new email address. "
                    "We'll send a verification link to the new email.",
                    style: TextStyle(fontSize: 12, color: Colors.black87),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _email = controller.text.trim();
                          });
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _brandTeal,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text(
                          'Save',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openPremiumSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PremiumBottomSheet(
        onClosedToScan: () {
          // In settings we only update subscription flag.
          setState(() {
            _isPremium = true;
          });
        },
      ),
    );
  }

  void _openRestorePurchasesDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 70,
                  width: 70,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE6FFF7),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.refresh_rounded,
                    color: _brandTeal,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Restore Your Purchases',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                const Text(
                  "If you previously purchased a subscription, you can "
                  "restore it here. This will check your account for any "
                  "active purchases.",
                  style: TextStyle(fontSize: 12, color: Colors.black87),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'What happens when you restore?',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '• We\'ll check for active subscriptions linked to your account\n'
                    '• Your premium features will be restored if found\n'
                    '• All saved data and preferences remain intact',
                    style: TextStyle(fontSize: 11.5, color: Colors.black87),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          _openNoPurchasesDialog();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _brandTeal,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text(
                          'Restore',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openNoPurchasesDialog() {
    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 40,
                  color: Colors.black87,
                ),
                const SizedBox(height: 14),
                const Text(
                  'No Purchases Found',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'You have not purchased a subscription. Explore our premium '
                  'plans to unlock all features.',
                  style: TextStyle(fontSize: 12, color: Colors.black87),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      'Done',
                      style: TextStyle(color: Colors.white),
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

  void _openAppearanceDialog() {
    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Appearance',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                _appearanceOption(
                  label: 'Light',
                  icon: Icons.wb_sunny_outlined,
                  selected: _appearance == ThemeMode.light,
                  onTap: () {
                    setState(() => _appearance = ThemeMode.light);
                    Navigator.of(context).pop();
                  },
                ),
                const SizedBox(height: 8),
                _appearanceOption(
                  label: 'Dark',
                  icon: Icons.nights_stay_outlined,
                  selected: _appearance == ThemeMode.dark,
                  onTap: () {
                    setState(() => _appearance = ThemeMode.dark);
                    Navigator.of(context).pop();
                  },
                ),
                const SizedBox(height: 8),
                _appearanceOption(
                  label: 'System',
                  icon: Icons.desktop_windows_outlined,
                  selected: _appearance == ThemeMode.system,
                  onTap: () {
                    setState(() => _appearance = ThemeMode.system);
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _appearanceOption({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: selected ? const Color(0xFFE6FFF7) : Colors.white,
          border: Border.all(
            color: selected ? _brandTeal : Colors.grey.shade300,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 13),
              ),
            ),
            if (selected)
              const Icon(Icons.check, size: 18, color: _brandTeal),
          ],
        ),
      ),
    );
  }

  // ----------------- BUILD SHEET -----------------

  @override
  Widget build(BuildContext context) {
    final isDark = _isDark;
    final sheetBg = isDark ? const Color(0xFF101010) : Colors.white;
    final headerBg = const LinearGradient(
      colors: [_brandTeal, _brandBlue],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
    final cardBg = isDark ? const Color(0xFF1C1C1C) : const Color(0xFFF7F7F7);
    final primaryText = isDark ? Colors.white : Colors.black87;
    final secondaryText = isDark ? Colors.white70 : Colors.black54;

    String appearanceLabel;
    switch (_appearance) {
      case ThemeMode.dark:
        appearanceLabel = 'Dark';
        break;
      case ThemeMode.system:
        appearanceLabel = 'System';
        break;
      default:
        appearanceLabel = 'Light';
    }

    return Center(
      child: FractionallySizedBox(
        heightFactor: 0.9,
        widthFactor: 0.9,
        child: Material(
          color: sheetBg,
          borderRadius: BorderRadius.circular(26),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              // Header bar
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                decoration: BoxDecoration(
                  gradient: headerBg,
                ),
                child: Row(
                  children: [
                    const Spacer(),
                    const Text(
                      'Settings',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Profile
                      Center(
                        child: Column(
                          children: [
                            const CircleAvatar(
                              radius: 26,
                              backgroundImage: AssetImage(
                                'lib/assets/images/profile_image.jpg',
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Sarah Johnson',
                              style: TextStyle(
                                color: primaryText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _email,
                              style: TextStyle(
                                color: secondaryText,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      _sectionTitle('ACCOUNT', secondaryText),
                      const SizedBox(height: 8),

                      _settingsTile(
                        cardBg: cardBg,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        icon: Icons.email_outlined,
                        title: 'Email',
                        trailingText: _email,
                        onTap: _openEditEmailDialog,
                      ),
                      const SizedBox(height: 8),
                      _settingsTile(
                        cardBg: cardBg,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        icon: Icons.subscriptions_outlined,
                        title: 'Subscription',
                        trailingText: _isPremium ? 'Premium' : 'Freemium',
                        onTap: _openPremiumSheet,
                      ),
                      const SizedBox(height: 8),
                      _settingsTile(
                        cardBg: cardBg,
                        primaryText: primaryText,
                        secondaryText: const Color(0xFFFFB74D),
                        icon: Icons.workspace_premium_outlined,
                        title: 'Upgrade to Premium',
                        trailingText: '',
                        onTap: _openPremiumSheet,
                      ),
                      const SizedBox(height: 8),
                      _settingsTile(
                        cardBg: cardBg,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        icon: Icons.refresh_rounded,
                        title: 'Restore purchases',
                        trailingText: '',
                        onTap: _openRestorePurchasesDialog,
                      ),

                      const SizedBox(height: 18),
                      _sectionTitle('APP', secondaryText),
                      const SizedBox(height: 8),

                      _settingsTile(
                        cardBg: cardBg,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        icon: Icons.language_outlined,
                        title: 'App language',
                        trailingText: 'English',
                        onTap: () {},
                      ),
                      const SizedBox(height: 8),
                      _settingsTile(
                        cardBg: cardBg,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        icon: Icons.brightness_6_outlined,
                        title: 'Appearance',
                        trailingText: appearanceLabel,
                        onTap: _openAppearanceDialog,
                      ),
                      const SizedBox(height: 8),
                      _settingsToggleTile(
                        cardBg: cardBg,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        icon: Icons.color_lens_outlined,
                        title: 'Accent color',
                        value: _accentEnabled,
                        onChanged: (v) =>
                            setState(() => _accentEnabled = v ?? true),
                      ),

                      const SizedBox(height: 18),
                      _sectionTitle('SUGGESTIONS', secondaryText),
                      const SizedBox(height: 8),
                      _settingsToggleTile(
                        cardBg: cardBg,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        icon: Icons.brightness_auto_outlined,
                        title: 'Autocomplete',
                        value: _autocomplete,
                        onChanged: (v) =>
                            setState(() => _autocomplete = v ?? true),
                      ),
                      const SizedBox(height: 8),
                      _settingsToggleTile(
                        cardBg: cardBg,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        icon: Icons.trending_up_outlined,
                        title: 'Trending searches',
                        value: _trending,
                        onChanged: (v) =>
                            setState(() => _trending = v ?? false),
                      ),
                      const SizedBox(height: 8),
                      _settingsToggleTile(
                        cardBg: cardBg,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        icon: Icons.forum_outlined,
                        title: 'Follow-up suggestions',
                        value: _followups,
                        onChanged: (v) =>
                            setState(() => _followups = v ?? true),
                      ),

                      const SizedBox(height: 18),
                      _sectionTitle('ABOUT', secondaryText),
                      const SizedBox(height: 8),
                      _settingsTile(
                        cardBg: cardBg,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        icon: Icons.bug_report_outlined,
                        title: 'Report bug',
                        trailingText: '',
                        onTap: () {},
                      ),
                      const SizedBox(height: 8),
                      _settingsTile(
                        cardBg: cardBg,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        icon: Icons.help_outline,
                        title: 'Help Center',
                        trailingText: '',
                        onTap: () {},
                      ),
                      const SizedBox(height: 8),
                      _settingsTile(
                        cardBg: cardBg,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        icon: Icons.description_outlined,
                        title: 'Terms of Use',
                        trailingText: '',
                        onTap: () {},
                      ),
                      const SizedBox(height: 8),
                      _settingsTile(
                        cardBg: cardBg,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        icon: Icons.privacy_tip_outlined,
                        title: 'Privacy Policy',
                        trailingText: '',
                        onTap: () {},
                      ),
                      const SizedBox(height: 8),
                      _settingsTile(
                        cardBg: cardBg,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        icon: Icons.info_outline,
                        title: 'App version',
                        trailingText: '1.0.0',
                        onTap: () {},
                      ),

                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop(); // close settings
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (_) => const LoginScreen(),
                              ),
                              (route) => false,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF3B30),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                          icon: const Icon(Icons.logout, color: Colors.white),
                          label: const Text(
                            'Log out',
                            style: TextStyle(color: Colors.white),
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
    );
  }

  Widget _sectionTitle(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: color,
      ),
    );
  }

  Widget _settingsTile({
    required Color cardBg,
    required Color primaryText,
    required Color secondaryText,
    required IconData icon,
    required String title,
    required String trailingText,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: primaryText),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: TextStyle(fontSize: 13, color: primaryText),
              ),
            ),
            if (trailingText.isNotEmpty)
              Text(
                trailingText,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: secondaryText),
              ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _settingsToggleTile({
    required Color cardBg,
    required Color primaryText,
    required Color secondaryText,
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: primaryText),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(fontSize: 13, color: primaryText),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: _brandTeal,
          ),
        ],
      ),
    );
  }
}

