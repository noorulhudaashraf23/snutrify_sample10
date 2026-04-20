import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:snutrify/auth/premium_screen.dart';
import 'package:snutrify/screens/dialog/privacy_policy_screen.dart';
import 'package:snutrify/screens/dialog/report_bug_screen.dart';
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

  void _openEditEmailDialog() {
    final controller = TextEditingController(text: _email);

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Edit Email',
      barrierColor: Colors.black.withOpacity(0.35),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondaryAnimation) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return SafeArea(
              child: Stack(
                children: [
                  BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                    child: Container(color: Colors.transparent),
                  ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Material(
                        color: Colors.transparent,
                        child: Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(maxWidth: 360),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.12),
                                blurRadius: 30,
                                offset: const Offset(0, 14),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: double.infinity,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                decoration: const BoxDecoration(
                                  gradient: const LinearGradient(
                  colors: [_brandTeal, _brandBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(24),
                                    topRight: Radius.circular(24),
                                  ),
                                ),
                                child: const Center(
                                  child: Text(
                                    'Edit Email',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 16, 16, 16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Email Address',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.black54,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF8F8F8),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: const Color(0xFFE0E0E0),
                                        ),
                                      ),
                                      child: TextField(
                                        controller: controller,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        decoration: const InputDecoration(
                                          border: InputBorder.none,
                                          icon: Icon(
                                            Icons.mail_outline,
                                            size: 18,
                                            color: Colors.black45,
                                          ),
                                          hintText: 'Enter new email',
                                          hintStyle: TextStyle(
                                            fontSize: 14,
                                            color: Colors.black38,
                                          ),
                                        ),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEFF5FF),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: const Color(0xFFB8D4FF),
                                          width: 1,
                                        ),
                                      ),
                                      child: const Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Important',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF2F63D7),
                                            ),
                                          ),
                                          SizedBox(height: 4),
                                          Text(
                                            "You'll need to verify your new email address. We'll\nsend a verification link to the new email.",
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              height: 1.35,
                                              color: Color(0xFF2F63D7),
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: SizedBox(
                                            height: 44,
                                            child: ElevatedButton(
                                              onPressed: () =>
                                                  Navigator.of(context).pop(),
                                              style: ElevatedButton.styleFrom(
                                                elevation: 0,
                                                backgroundColor:
                                                    const Color(0xFFF1F1F1),
                                                foregroundColor:
                                                    Colors.black87,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(14),
                                                ),
                                              ),
                                              child: const Text(
                                                'Cancel',
                                                style: TextStyle(fontSize: 13),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
  child: SizedBox(
    height: 44,
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        setState(() {
          _email = controller.text.trim();
        });
        Navigator.of(context).pop();
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFF00DFA2), // brandTeal
              Color(0xFF00E5FF), // brandBlue
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.center,
        child: const Text(
          'Save',
          style: TextStyle(
            fontSize: 13,
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ),
  ),
),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );

        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
            child: child,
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
                  "If you previously purchased a subscription, you can restore it here. This will check your account for any active purchases.",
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
                  'You have not purchased a subscription. Explore our premium plans to unlock all features.',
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
                        onTap: () {
Navigator.push(context,MaterialPageRoute(builder: (context)=>ReportBugScreen()));

                        },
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
                        onTap: () {
                          Navigator.push(context,MaterialPageRoute(builder: (context)=>PrivacyPolicyScreen(),),);
                        },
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
                            Navigator.of(context).pop();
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