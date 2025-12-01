import 'package:flutter/material.dart';
import 'package:snutrify/screens/settings_bottom_sheet.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();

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
              child: _ChatSidePanel(
                onViewSettings: _openSettingsSheet,
              ),
            ),
          ),
        );
      },
    );
  }

  void _openSettingsSheet() {
    Navigator.pop(context); // close side panel first

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const SettingsSheet(),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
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
            // ---------- HEADER (teal card like Figma) ----------
            Container(
              margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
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
                    color: Colors.black.withOpacity(0.18),
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Hamburger (opens same dashboard as Home)
                      InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: _openSideDashboard,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.25),
                          ),
                          child: const Icon(
                            Icons.menu,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Snutrify AI Assistant',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Powered by ChatGPT',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // search icon
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.25),
                        ),
                        child: const Icon(
                          Icons.search,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Search bar under header text
                  Container(
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: const [
                        Icon(Icons.search,
                            size: 18, color: Colors.white70),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Search messages...',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ---------- CHAT BODY ----------
            Expanded(
              child: Container(
                color: Colors.white,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  children: [
                    // Bot greeting bubble
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                        margin: const EdgeInsets.only(right: 40),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F7F7),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Text(
                          "Hello! I'm your Snutrify AI assistant.\n"
                          "Ask me anything about food, nutrition, diet plans, or health!",
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Padding(
                      padding: EdgeInsets.only(left: 6),
                      child: Text(
                        '06:23 PM',
                        style:
                            TextStyle(fontSize: 10, color: Colors.black45),
                      ),
                    ),
                    const SizedBox(height: 24),

                    const Text(
                      'Try asking:',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: const [
                        _SuggestionChip(
                          label: 'How many calories in biryani?',
                        ),
                        _SuggestionChip(
                          label: 'Make a high-protein diet plan',
                        ),
                        _SuggestionChip(
                          label: 'What are good sources of vitamin D?',
                        ),
                        _SuggestionChip(
                          label: 'Best foods for weight loss',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ---------- INPUT BAR ----------
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 10,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F5F7),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: TextField(
                            controller: _messageController,
                            minLines: 1,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              hintText:
                                  'Ask anything about food, diet, health...',
                              hintStyle: TextStyle(
                                fontSize: 13,
                                color: Colors.black38,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: brandTeal,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: brandTeal.withOpacity(0.4),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.send_rounded,
                              size: 18, color: Colors.white),
                          onPressed: () {
                            // TODO: connect to real chat backend
                            _messageController.clear();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Ask about calories, meals, diet plans, recipes & more',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.black45,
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

// ----------------- SIDE DASHBOARD FOR CHAT -----------------

class _ChatSidePanel extends StatelessWidget {
  final VoidCallback onViewSettings;

  const _ChatSidePanel({required this.onViewSettings});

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
            // Header row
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
                      size: 18,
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
                    icon: const Icon(Icons.close, size: 20),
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

                  const SizedBox(height: 10),
                  Divider(color: Colors.grey.shade300, height: 24),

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

                  // Profile + View Settings (opens same SettingsSheet)
                  Container(
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                    decoration: BoxDecoration(
                      color: brandTeal,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: onViewSettings,
                      child: Row(
                        children: const [
                          CircleAvatar(
                            radius: 16,
                            backgroundImage: AssetImage(
                              'lib/assets/images/profile_image.jpg',
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'N_ashraf',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Text(
                            'View Settings',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.chevron_right,
                            size: 18,
                            color: Colors.white,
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

// Re-used small tiles (same style as Home dashboard)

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
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: const Icon(
        Icons.radio_button_unchecked,
        size: 18,
        color: Colors.black45,
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 13, color: Colors.black87),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11, color: Colors.black54),
      ),
      onTap: () {},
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
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(16),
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
        '$calories  •  $timeLabel',
        style: const TextStyle(fontSize: 11, color: Colors.black54),
      ),
      onTap: () {},
    );
  }
}

// suggestion pill under chat greeting
class _SuggestionChip extends StatelessWidget {
  final String label;
  const _SuggestionChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F5F7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, color: Colors.black87),
      ),
    );
  }
}
