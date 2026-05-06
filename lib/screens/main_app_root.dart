import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'scan_screen.dart';
import 'chat_screen.dart';

class MainAppRoot extends StatefulWidget {
  final int selectedIndex;

  const MainAppRoot({super.key, this.selectedIndex = 0});

  @override
  State<MainAppRoot> createState() => _MainAppRootState();
}

class _MainAppRootState extends State<MainAppRoot> {
  late int _index;
  late final List<Widget> _pages;
  final GlobalKey<ScanScreenState> _scanKey = GlobalKey<ScanScreenState>();
  bool _isScanCapturing = false;

  static const Color _primary = Color(0xFF00DFA2);
  static const Color _secondary = Color(0xFF00E5FF);

  @override
  void initState() {
    super.initState();
    _index = widget.selectedIndex;

    _pages = [
      HomeScreen(
        onScanTap: () {
          setState(() => _index = 1);
        },
      ),
      ScanScreen(
        key: _scanKey,
        showInlineScanButton: false,
        onCaptureStateChanged: _handleScanCaptureStateChanged,
      ),
      const ChatScreen(),
    ];
  }

  void _handleScanCaptureStateChanged(bool isCapturing) {
    if (!mounted || _isScanCapturing == isCapturing) return;

    setState(() {
      _isScanCapturing = isCapturing;
    });
  }

  void _handleCenterScanTap() {
    if (_index != 1) {
      setState(() => _index = 1);
      return;
    }

    _scanKey.currentState?.captureAndScanFromNav();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      extendBody: true,
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: SizedBox(
        height: 92,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Positioned.fill(
              top: 28,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: Color(0xFFEAEAEA), width: 1),
                  ),
                ),
                padding: const EdgeInsets.only(left: 42, right: 42, bottom: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _bottomItem(
                      icon: Icons.home_outlined,
                      activeIcon: Icons.home,
                      label: 'Home',
                      pageIndex: 0,
                    ),
                    const SizedBox(width: 78),
                    _bottomItem(
                      icon: Icons.chat_bubble_outline,
                      activeIcon: Icons.chat_bubble,
                      label: 'Chat',
                      pageIndex: 2,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 0,
              child: GestureDetector(
                onTap: _isScanCapturing ? null : _handleCenterScanTap,
                child: Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [_primary, _secondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _primary.withValues(alpha: 0.35),
                        blurRadius: 30,
                        spreadRadius: 10,
                      ),
                    ],
                    border: Border.all(color: Colors.white, width: 5),
                  ),
                  child: Center(
                    child: _isScanCapturing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Icon(
                            Icons.center_focus_strong,
                            size: 28,
                            color: Colors.white,
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int pageIndex,
  }) {
    final bool isSelected = _index == pageIndex;

    return GestureDetector(
      onTap: () => setState(() => _index = pageIndex),
      child: SizedBox(
        width: 70,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              size: 24,
              color: isSelected ? _primary : Colors.grey,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? _primary : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
