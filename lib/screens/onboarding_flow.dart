import 'package:flutter/material.dart';
import 'package:snutrify/auth/register_screen.dart';
import 'guest_root.dart';
import 'package:snutrify/auth/login_screen.dart'; 

// central list so we can tune / reuse it
const _onboardingImagePaths = [
  'lib/assets/images/onboarding_1.jpg',
  'lib/assets/images/photo-1490645935967-10de6ba17061.jpg',
  'lib/assets/images/onboarding2.jpg',
  'lib/assets/images/onboarding_6.jpg',
  'lib/assets/images/onboarding_5.jpg',
  'lib/assets/images/onboarding_10.jpg',
];

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();

    // Preload all onboarding images so they appear faster
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final path in _onboardingImagePaths) {
        precacheImage(AssetImage(path), context);
      }
    });
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _next() {
    const totalPages = 6; // 0..5
    if (_currentPage < totalPages - 1) {
      _goToPage(_currentPage + 1);
    }
  }

  void _skip() {
    const totalPages = 6;
    _goToPage(totalPages - 1);
  }

  @override
  Widget build(BuildContext context) {
    const totalPages = 6;

    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _currentPage = index),
            children: const [
              IntroSnutrifyPage(),
              SmartFoodScanningPage(),
              PersonalizedSuggestionsPage(),
              InsightsTrackingPage(),
              WelcomeSnutrifyPage(),
              ChooseExperiencePage(),
            ],
          ),

          // dots + next button
          if (_currentPage < totalPages - 1)
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(totalPages, (index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentPage == index ? 12 : 8,
                        height: _currentPage == index ? 12 : 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? Colors.white
                              : Colors.white54,
                          shape: BoxShape.circle,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _next,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          backgroundColor: const Color(0xFF00DFA2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: Text(
                          _currentPage == 4 ? 'Get Started' : 'Next',
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // skip
          if (_currentPage < totalPages - 1)
            Positioned(
              top: 50,
              right: 20,
              child: GestureDetector(
                onTap: _skip,
                child: const Text(
                  'Skip',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Background Wrapper (now optimized)
class _OnboardingBackground extends StatelessWidget {
  final String imagePath;
  final Widget child;

  const _OnboardingBackground({
    required this.imagePath,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth.toInt()
            : null;

        return Container(
          color: Colors.black, // shown while image is decoding
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  // downscale image to screen-ish width so decode is cheaper
                  cacheWidth: width != null && width > 0 ? width * 2 : null,
                  filterQuality: FilterQuality.low,
                ),
              ),
              Positioned.fill(
                child: Container(color: Colors.black.withOpacity(0.45)),
              ),
              child,
            ],
          ),
        );
      },
    );
  }
}

/// App Branding Bar
class _TopBrandBar extends StatelessWidget {
  const _TopBrandBar();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 50,
      left: 24,
      right: 24,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              color: Color(0xFF00DFA2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.eco, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 8),
          const Text(
            'Snutrify',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// 0) FIRST PAGE
class IntroSnutrifyPage extends StatelessWidget {
  const IntroSnutrifyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _OnboardingBackground(
      imagePath: 'lib/assets/images/onboarding_1.jpg',
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: Color(0xFF00DFA2),
                      child: Icon(Icons.eco, color: Colors.white, size: 20),
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Snutrify',
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Welcome to Snutrify',
                style: TextStyle(color: Colors.white, fontSize: 15),
              ),
              const SizedBox(height: 12),
              const Text(
                'Your AI-powered nutrition companion.\n'
                'Track meals, get insights, and achieve\n'
                'your health goals effortlessly.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 1) Smart Food Scanning
class SmartFoodScanningPage extends StatelessWidget {
  const SmartFoodScanningPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _OnboardingBackground(
      imagePath: 'lib/assets/images/photo-1490645935967-10de6ba17061.jpg',
      child: const Stack(
        children: [
          _TopBrandBar(),
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.camera_alt_outlined,
                      color: Colors.white, size: 46),
                  SizedBox(height: 20),
                  Text(
                    'Smart Food Scanning',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Point your camera at any food. Our AI instantly detects\n'
                    'ingredients and provides detailed nutrition information.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 2) Personalized Suggestions
class PersonalizedSuggestionsPage extends StatelessWidget {
  const PersonalizedSuggestionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _OnboardingBackground(
      imagePath: 'lib/assets/images/onboarding2.jpg',
      child: const Stack(
        children: [
          _TopBrandBar(),
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lightbulb_outline,
                      color: Colors.white, size: 46),
                  SizedBox(height: 20),
                  Text(
                    'Personalized Suggestions',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Get tailored meal recommendations based on your\n'
                    'diet preferences, allergies, and fitness goals.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 3) Insights & Tracking
class InsightsTrackingPage extends StatelessWidget {
  const InsightsTrackingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _OnboardingBackground(
      imagePath: 'lib/assets/images/onboarding_6.jpg',
      child: const Stack(
        children: [
          _TopBrandBar(),
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.show_chart, color: Colors.white, size: 46),
                  SizedBox(height: 20),
                  Text(
                    'Insights & Tracking',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Visualize your nutrition journey with detailed\n'
                    'analytics and progress charts.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 4) Welcome to Snutrify
class WelcomeSnutrifyPage extends StatelessWidget {
  const WelcomeSnutrifyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _OnboardingBackground(
      imagePath: 'lib/assets/images/onboarding_5.jpg',
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.eco, color: Colors.white, size: 40),
              SizedBox(height: 20),
              Text(
                'Snutrify',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Welcome to Snutrify!\n\n'
                'Your AI-powered nutrition companion.\n'
                'Track meals, get insights, and achieve your goals.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 5) Final Page — Choose Experience
class ChooseExperiencePage extends StatelessWidget {
  const ChooseExperiencePage({super.key});

  @override
  Widget build(BuildContext context) {
    return _OnboardingBackground(
      imagePath: 'lib/assets/images/onboarding_10.jpg',
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Choose Your Experience',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Get started with Snutrify today',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 24),

              // Full Access card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: Color(0xFF00DFA2),
                          child: Icon(Icons.star_rate_rounded,
                              color: Colors.white, size: 18),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Full Access',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Create an account to unlock all premium features.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const _FeatureLine(label: 'Meal Plans'),
                    const SizedBox(height: 6),
                    const _FeatureLine(label: 'AI Chat'),
                    const SizedBox(height: 6),
                    const _FeatureLine(label: 'Analytics'),
                    const SizedBox(height: 6),
                    const _FeatureLine(label: 'History'),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RegisterScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          padding:
                              const EdgeInsets.symmetric(vertical: 12),
                          backgroundColor: const Color(0xFF00DFA2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          'Create Account',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    const Text(
      'Already have an account? ',
      style: TextStyle(fontSize: 13),
    ),
    GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const LoginScreen(),
          ),
        );
      },
      child: const Text(
        'Log In',
        style: TextStyle(
          fontSize: 13,
          color: Color(0xFF00DFA2),
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  ],
),

                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Guest card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: Color(0xFFE0E0E0),
                          child: Icon(Icons.photo_camera_outlined,
                              color: Colors.black87, size: 18),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Continue as Guest',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Scan food and see basic nutrient info only.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const GuestRoot(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          side: const BorderSide(
                            color: Colors.black26,
                            width: 1.2,
                          ),
                        ),
                        child: const Text(
                          'Try as Guest',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              const Text(
                'You can always upgrade later in settings',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// little feature row inside Full Access card
class _FeatureLine extends StatelessWidget {
  final String label;
  const _FeatureLine({required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.check_circle,
            color: Color(0xFF00DFA2), size: 16),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 13),
          ),
        ),
      ],
    );
  }
}
