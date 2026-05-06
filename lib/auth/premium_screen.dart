import 'package:flutter/material.dart';
import 'package:snutrify/screens/dialog/payment_dialog.dart';

class PremiumBottomSheet extends StatelessWidget {
  /// Called when user closes (X) or taps "Not Now"
  final VoidCallback? onClosedToScan;

  const PremiumBottomSheet({super.key, this.onClosedToScan});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return FractionallySizedBox(
      heightFactor: 0.9,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: Material(
          color: Colors.white,
          child: Column(
            children: [
              // ---------- TOP GRADIENT ----------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(
                  top: 24,
                  left: 24,
                  right: 16,
                  bottom: 24,
                ),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF00DFA2), Color(0xFF00E5FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        SizedBox(height: 8),
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: Colors.white,
                          child: Icon(
                            Icons.bolt_rounded,
                            size: 30,
                            color: Color(0xFF00DFA2),
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Unlock Snutrify Premium',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Advanced tools to improve your nutrition.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        SizedBox(height: 14),
                        Text(
                          'One-time upgrade',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        SizedBox(height: 6),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '\$3',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              TextSpan(
                                text: '  Premium',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),

                    // CLOSE BUTTON
                    Positioned(
                      top: 0,
                      right: 0,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () {
                          Navigator.of(context).pop();
                          if (onClosedToScan != null) onClosedToScan!();
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // ---------- SCROLL CONTENT ----------
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "What you'll get:",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),

                      const _PremiumFeatureRow(
                        icon: Icons.restaurant_menu_outlined,
                        label: 'AI-generated personalized meal suggestions',
                      ),
                      const SizedBox(height: 10),
                      const _PremiumFeatureRow(
                        icon: Icons.insights_outlined,
                        label: 'Weekly nutrition analytics',
                      ),
                      const SizedBox(height: 10),
                      const _PremiumFeatureRow(
                        icon: Icons.favorite_border,
                        label: 'Smart diet insights',
                      ),
                      const SizedBox(height: 10),
                      const _PremiumFeatureRow(
                        icon: Icons.history,
                        label: 'Save unlimited scan history',
                      ),
                      const SizedBox(height: 10),
                      const _PremiumFeatureRow(
                        icon: Icons.bolt_outlined,
                        label: 'Priority AI responses',
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Exclusive Premium Features:',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),

                      SizedBox(
                        height: size.height * 0.18,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: const [
                            _PremiumCard(
                              title: 'Diet Plans',
                              tag: 'Premium',
                              imagePath:
                                  'lib/assets/images/premium image 1.jpg',
                            ),
                            _PremiumCard(
                              title: 'Analytics',
                              tag: 'Premium',
                              imagePath:
                                  'lib/assets/images/premium image 2.jpg',
                            ),
                            _PremiumCard(
                              title: 'Meal Recs',
                              tag: 'Premium',
                              imagePath:
                                  'lib/assets/images/premium image 3.jpg',
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              PageRouteBuilder(
                                opaque: false,
                                pageBuilder: (_, __, ___) => PaymentDialog(
                                  onPaymentSuccess: () {
                                    Navigator.of(context).pop();
                                  },
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: const Color(0xFF00DFA2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: const Text(
                            'Upgrade for \$3',
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),
                      Center(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.of(context).pop();
                            if (onClosedToScan != null) onClosedToScan!();
                          },
                          child: const Text(
                            'Not Now',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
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
    );
  }
}

// --- helpers ---

class _PremiumFeatureRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _PremiumFeatureRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: const BoxDecoration(
            color: Color(0xFFE6FFF7),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: const Color(0xFF00DFA2)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: Colors.black87),
          ),
        ),
      ],
    );
  }
}

class _PremiumCard extends StatelessWidget {
  final String title;
  final String tag;
  final String imagePath;

  const _PremiumCard({
    required this.title,
    required this.tag,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        image: DecorationImage(image: AssetImage(imagePath), fit: BoxFit.cover),
      ),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.black.withValues(alpha: 0.6), Colors.transparent],
          ),
        ),
        child: Align(
          alignment: Alignment.bottomLeft,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                tag,
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
