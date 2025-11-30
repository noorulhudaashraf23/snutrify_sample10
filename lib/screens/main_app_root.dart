import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'scan_screen.dart';
import 'chat_screen.dart';

class MainAppRoot extends StatefulWidget {
  /// 0 = Home, 1 = Scan, 2 = Chat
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

  final List<Widget> _pages = const [
    HomeScreen(),
    ScanScreen(),
    ChatScreen(),
  ];

  static const Color _primary = Color(0xFF00DFA2);

  @override
  void initState() {
    super.initState();
    _index = widget.selectedIndex; // start on requested tab (e.g. 1 = Scan)
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: IndexedStack(
        index: _index,
        children: _pages,
      ),

      // ------- CUSTOM BOTTOM NAV -------
      bottomNavigationBar: SizedBox(
        height: 80,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            // White rounded bar
            Positioned.fill(
              top: 20, // leave space for floating scan button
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
                padding:
                    const EdgeInsets.only(left: 40, right: 40, bottom: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _bottomItem(
                      icon: Icons.home,
                      label: 'Home',
                      pageIndex: 0,
                    ),
                    const SizedBox(width: 60), // gap under center button
                    _bottomItem(
                      icon: Icons.chat_bubble_outline,
                      label: 'Chat',
                      pageIndex: 2,
                    ),
                  ],
                ),
              ),
            ),

            // Floating Scan button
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
                  ),
                  child: Icon(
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

  // ---------- bottom item for Home / Chat ----------
  Widget _bottomItem({
    required IconData icon,
    required String label,
    required int pageIndex,
  }) {
    final bool isSelected = _index == pageIndex;

    return GestureDetector(
      onTap: () => setState(() => _index = pageIndex),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 24,
            color: isSelected ? _primary : Colors.grey,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isSelected ? _primary : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
