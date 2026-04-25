import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'scan_screen.dart';
import 'chat_screen.dart';

class MainAppRoot extends StatefulWidget {
  final int selectedIndex;

  const MainAppRoot({
    super.key,
    this.selectedIndex = 0,
  });

  @override
  State<MainAppRoot> createState() => _MainAppRootState();
}

class _MainAppRootState extends State<MainAppRoot> {
  late int _index;
  late final List<Widget> _pages;

  static const Color _primary = Color(0xFF00DFA2);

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
      const ScanScreen(),
      const ChatScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      extendBody: true,
      body: IndexedStack(
        index: _index,
        children: _pages,
      ),
      bottomNavigationBar: SizedBox(
        height: 80,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Positioned.fill(
              top: 20,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(26),
                    topRight: Radius.circular(26),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.only(
                  left: 40,
                  right: 40,
                  bottom: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _bottomItem(
                      icon: Icons.home_outlined,
                      activeIcon: Icons.home,
                      label: 'Home',
                      pageIndex: 0,
                    ),
                    const SizedBox(width: 60),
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

            // Hidden on Scan screen to avoid double scan button.
            if (_index != 1)
              Positioned(
                top: 0,
                child: GestureDetector(
                  onTap: () => setState(() => _index = 1),
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _primary.withOpacity(0.4),
                          blurRadius: 18,
                          spreadRadius: 4,
                        ),
                      ],
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF00DFA2),
                          Color(0xFF00E5FF),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    child: const Icon(
                      Icons.center_focus_strong,
                      size: 30,
                      color: Colors.white,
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