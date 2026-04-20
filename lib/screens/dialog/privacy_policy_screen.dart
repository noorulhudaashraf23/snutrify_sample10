import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const Color brandTeal = Color(0xFF00DFA2);
  static const Color brandBlue = Color(0xFF00E5FF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [brandTeal, brandBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.20),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Privacy Policy',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 34),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Column(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: const BoxDecoration(
                                color: Color(0xFFDDF8F1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.shield_outlined,
                                size: 30,
                                color: Color(0xFF1BBE9B),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Last updated: April 30, 2026',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      _heading('Our Commitment to Privacy'),
                      _body(
                        'At Snutrify, we take your privacy seriously. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you use our mobile application.',
                      ),

                      _heading('Information We Collect'),
                      _body(
                        'We collect information that you provide directly to us, including:',
                      ),
                      _bullet('Account information (name, email address)'),
                      _bullet('Food and nutrition data you enter or scan'),
                      _bullet('Photos of food you upload'),
                      _bullet('Usage data and preferences'),

                      const SizedBox(height: 14),
                      _heading('How We Use Your Information'),
                      _body('We use the information we collect to:'),
                      _bullet('Provide, maintain, and improve our services'),
                      _bullet('Personalize your experience and provide customized content'),
                      _bullet('Analyze food images and provide nutrition information'),
                      _bullet('Send you technical notices and support messages'),

                      const SizedBox(height: 14),
                      _heading('Data Security'),
                      _body(
                        'We use administrative, technical, and physical security measures to protect your personal information. While we have taken reasonable steps to secure the information you provide, please be aware that no security measures are perfect or impenetrable.',
                      ),

                      const SizedBox(height: 14),
                      _heading('Data Retention'),
                      _body(
                        'We will retain your information for as long as your account is active or as needed to provide you services. You can request deletion of your data at any time through the app settings.',
                      ),

                      const SizedBox(height: 14),
                      _heading('Third-Party Services'),
                      _body(
                        'We may use third-party services for analytics, payment processing, and AI-powered food recognition. These services have their own privacy policies and we encourage you to review them.',
                      ),

                      const SizedBox(height: 14),
                      _heading('Your Rights'),
                      _body('You have the right to:'),
                      _bullet('Access and receive a copy of your personal data'),
                      _bullet('Request correction of inaccurate data'),
                      _bullet('Request deletion of your data'),
                      _bullet('Opt-out of certain data collection'),

                      const SizedBox(height: 14),
                      _heading("Children's Privacy"),
                      _body(
                        'Snutrify is not intended for children under 13 years of age. We do not knowingly collect personal information from children under 13.',
                      ),

                      const SizedBox(height: 14),
                      _heading('Changes to This Policy'),
                      _body(
                        'We may update this privacy policy from time to time. We will notify you of any changes by posting the new policy on this page and updating the "Last updated" date.',
                      ),

                      const SizedBox(height: 14),
                      _heading('Contact Us'),
                      _body(
                        'If you have questions about this Privacy Policy, please contact us at privacy@snutrify.app',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heading(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _body(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13.5,
          height: 1.6,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _bullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 7),
            child: Icon(
              Icons.circle,
              size: 5,
              color: brandTeal,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.5,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}