import 'dart:ui';
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:snutrify/auth/premium_screen.dart';
import 'package:snutrify/screens/dialog/app_language_screen.dart';
import 'package:snutrify/screens/dialog/help_center_screen.dart';
import 'package:snutrify/screens/dialog/privacy_policy_screen.dart';
import 'package:snutrify/screens/dialog/report_bug_screen.dart';
import 'package:snutrify/screens/dialog/terms_of_use_screen.dart';
import 'package:snutrify/services/premium_store.dart';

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
  String _userName = 'User';
  String? _photoUrl;
  bool _isPremium = false;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _profileSub;

  @override
  void initState() {
    super.initState();
    _isPremium = PremiumStore.isPremium.value;
    PremiumStore.isPremium.addListener(_handlePremiumChanged);
    _listenUserHeader();
  }

  @override
  void dispose() {
    PremiumStore.isPremium.removeListener(_handlePremiumChanged);
    _profileSub?.cancel();
    super.dispose();
  }

  void _handlePremiumChanged() {
    if (!mounted) return;
    setState(() {
      _isPremium = PremiumStore.isPremium.value;
    });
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
      _email = fallbackEmail;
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
            _email = email;
            _photoUrl = photo.isEmpty ? null : photo;
          });
        });
  }

  void _openEditEmailDialog() {
    final controller = TextEditingController(text: _email);

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Edit Email',
      barrierColor: Colors.black.withValues(alpha: 0.35),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondaryAnimation) {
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
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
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
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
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
                                    keyboardType: TextInputType.emailAddress,
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      icon: Icon(
                                        Icons.mail_outline,
                                        size: 18,
                                        color: Colors.black45,
                                      ),
                                      hintText: 'Enter new email',
                                    ),
                                    style: const TextStyle(fontSize: 14),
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
                                            backgroundColor: const Color(
                                              0xFFF1F1F1,
                                            ),
                                            foregroundColor: Colors.black87,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                          ),
                                          child: const Text('Cancel'),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: SizedBox(
                                        height: 44,
                                        child: InkWell(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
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
                                                  _brandTeal,
                                                  _brandBlue,
                                                ],
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(14),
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
  }

  void _openPremiumSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const PremiumBottomSheet(),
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
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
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
                const Icon(Icons.info_outline, size: 40, color: Colors.black87),
                const SizedBox(height: 14),
                const Text(
                  'No Purchases Found',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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

  void _openTransparentPage(Widget screen) {
    Navigator.push(
      context,
      PageRouteBuilder(opaque: false, pageBuilder: (_, __, ___) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    const sheetBg = Colors.white;
    const cardBg = Color(0xFFF7F7F7);
    const primaryText = Colors.black87;
    const secondaryText = Colors.black54;

    const headerBg = LinearGradient(
      colors: [_brandTeal, _brandBlue],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Center(
      child: FractionallySizedBox(
        heightFactor: 0.82,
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
                decoration: const BoxDecoration(gradient: headerBg),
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
                            CircleAvatar(
                              radius: 26,
                              backgroundImage:
                                  (_photoUrl != null && _photoUrl!.isNotEmpty)
                                  ? NetworkImage(_photoUrl!)
                                  : const AssetImage(
                                          'lib/assets/images/profile_image.jpg',
                                        )
                                        as ImageProvider,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _userName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: primaryText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _email,
                              style: const TextStyle(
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
                        onTap: () =>
                            _openTransparentPage(const AppLanguageScreen()),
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
                        onTap: () =>
                            _openTransparentPage(const ReportBugScreen()),
                      ),
                      const SizedBox(height: 8),

                      _settingsTile(
                        cardBg: cardBg,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        icon: Icons.help_outline,
                        title: 'Help Center',
                        trailingText: '',
                        onTap: () =>
                            _openTransparentPage(const HelpCenterScreen()),
                      ),
                      const SizedBox(height: 8),

                      _settingsTile(
                        cardBg: cardBg,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        icon: Icons.description_outlined,
                        title: 'Terms of Use',
                        trailingText: '',
                        onTap: () =>
                            _openTransparentPage(const TermsOfUseScreen()),
                      ),
                      const SizedBox(height: 8),

                      _settingsTile(
                        cardBg: cardBg,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        icon: Icons.privacy_tip_outlined,
                        title: 'Privacy Policy',
                        trailingText: '',
                        onTap: () =>
                            _openTransparentPage(const PrivacyPolicyScreen()),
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
              Flexible(
                child: Text(
                  trailingText,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: secondaryText),
                ),
              ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right, size: 18),
          ],
        ),
      ),
    );
  }
}
