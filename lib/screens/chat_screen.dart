import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:snutrify/models/saved_meal.dart';
import 'package:snutrify/nutrition/food_database.dart';
import 'package:snutrify/screens/meal_log_store.dart';
import 'package:snutrify/screens/settings_bottom_sheet.dart';
import 'package:snutrify/screens/snutrify_side_panel.dart';

import 'chat_logic.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const brandTeal = Color(0xFF00DFA2);
  static const brandBlue = Color(0xFF00E5FF);

  final TextEditingController controller = TextEditingController();
  final ChatLogic logic = ChatLogic();
  final ScrollController scrollController = ScrollController();

  late final List<_ChatMessage> messages = [
    _ChatMessage(
      text:
          "Hello! I'm your Snutrify AI assistant.\nAsk me anything about food,\nnutrition, diet plans, or health!",
      isUser: false,
      sentAt: DateTime.now(),
    ),
  ];

  final List<String> suggestions = const [
    'How many calories in biryani?',
    'Calories in chai',
    'Make a high-protein diet plan',
    'What are good sources of vitamin D?',
    'Best foods for weight loss',
    'Nutrition facts for chicken roll',
    'Healthy breakfast ideas',
  ];

  String _userName = 'User';
  String? _photoUrl;
  bool _isTyping = false;

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _profileSub;

  @override
  void initState() {
    super.initState();
    controller.addListener(_handleInputChanged);
    _listenUserHeader();
  }

  @override
  void dispose() {
    controller.removeListener(_handleInputChanged);
    controller.dispose();
    scrollController.dispose();
    _profileSub?.cancel();
    super.dispose();
  }

  void _handleInputChanged() {
    if (mounted) setState(() {});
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
      final photo = (data['photoUrl'] ?? user.photoURL ?? '').toString().trim();

      if (!mounted) return;

      setState(() {
        _userName = name.isNotEmpty
            ? name
            : email.contains('@')
                ? email.split('@').first
                : 'User';
        _photoUrl = photo.isEmpty ? null : photo;
      });
    });
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isTyping) return;

    final response = logic.getResponse(trimmed);

    setState(() {
      messages.add(
        _ChatMessage(text: trimmed, isUser: true, sentAt: DateTime.now()),
      );
      _isTyping = true;
    });

    controller.clear();
    _saveToMealHistory(trimmed);
    _scrollToBottom();

    await Future.delayed(const Duration(milliseconds: 650));

    if (!mounted) return;

    setState(() {
      messages.add(
        _ChatMessage(text: response, isUser: false, sentAt: DateTime.now()),
      );
      _isTyping = false;
    });

    _scrollToBottom();
  }

  void _saveToMealHistory(String userMessage) {
    final foodItem = findFoodItem(userMessage);

    final meal = SavedMeal(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      mealName: foodItem?.name ?? userMessage,
      mealType: 'AI Chat',
      createdAt: DateTime.now(),
      ingredients: foodItem == null
          ? []
          : [
              SavedIngredient(
                name: foodItem.name,
                quantity: 1,
                unit: 'serving',
                calories: foodItem.calories.toDouble(),
                protein: foodItem.protein,
                carbs: foodItem.carbs,
                fats: foodItem.fats,
              ),
            ],
      calories: foodItem?.calories.toDouble() ?? 0,
      protein: foodItem?.protein ?? 0,
      carbs: foodItem?.carbs ?? 0,
      fats: foodItem?.fats ?? 0,
    );

    MealLogStore.addMeal(meal);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!scrollController.hasClients) return;

      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    });
  }

  void _openSidebar() {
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
              heightFactor: 1,
              child: SnutrifySidePanel(
                userName: _userName,
                photoUrl: _photoUrl,
                onViewSettings: _openSettingsSheet,
              ),
            ),
          ),
        );
      },
    );
  }

  void _openSettingsSheet() {
    Navigator.pop(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const SettingsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFFAFAFA),
      body: Column(
        children: [
          _header(),
          Expanded(child: _messageList()),
          if (messages.length == 1 && !_isTyping) _suggestionChips(),
          _inputField(),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _header() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [brandTeal, brandBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(26),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 78,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
            child: Row(
              children: [
                _roundHeaderButton(Icons.menu, _openSidebar),
                const SizedBox(width: 20),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.20),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Snutrify AI Assistant',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Powered by ChatGPT',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _roundHeaderButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(99),
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.20),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _messageList() {
    final itemCount = messages.length + (_isTyping ? 1 : 0);

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (_isTyping && index == itemCount - 1) {
          return const _TypingBubble();
        }

        return _MessageBubble(message: messages[index]);
      },
    );
  }

  Widget _suggestionChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        children: suggestions.map((text) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => sendMessage(text),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE8E8E8)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  text,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _inputField() {
    final canSend = controller.text.trim().isNotEmpty && !_isTyping;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Container(
        height: 42,
        padding: const EdgeInsets.only(left: 14, right: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(23),
          border: Border.all(color: const Color(0xFFE4E4E4)),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                enabled: !_isTyping,
                minLines: 1,
                maxLines: 1,
                textInputAction: TextInputAction.send,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: _isTyping
                      ? 'AI is typing...'
                      : 'Ask about chai, biryani, diet...',
                  hintStyle: const TextStyle(
                    fontSize: 12.5,
                    color: Colors.black26,
                    fontWeight: FontWeight.w500,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                onSubmitted: sendMessage,
              ),
            ),
            GestureDetector(
              onTap: canSend ? () => sendMessage(controller.text) : null,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: canSend ? brandTeal : const Color(0xFFEDEDED),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.send,
                  color: canSend ? Colors.white : Colors.black26,
                  size: 17,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isUser;
  final DateTime sentAt;

  const _ChatMessage({
    required this.text,
    required this.isUser,
    required this.sentAt,
  });
}

class _MessageBubble extends StatelessWidget {
  static const brandTeal = Color(0xFF00DFA2);
  static const brandBlue = Color(0xFF00E5FF);

  final _ChatMessage message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final maxWidth = MediaQuery.of(context).size.width * (isUser ? 0.68 : 0.72);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.fromLTRB(14, 11, 14, 9),
          decoration: BoxDecoration(
            gradient: isUser
                ? const LinearGradient(
                    colors: [brandTeal, brandBlue],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: isUser ? null : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(isUser ? 18 : 4),
              bottomRight: Radius.circular(isUser ? 4 : 18),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: isUser ? 0.03 : 0.08,
                ),
                blurRadius: isUser ? 8 : 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.text,
                style: TextStyle(
                  color: isUser ? Colors.white : Colors.black87,
                  fontSize: 12,
                  height: 1.35,
                  fontWeight: isUser ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                _formatTime(message.sentAt),
                style: TextStyle(
                  color: isUser ? Colors.white70 : Colors.black38,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime date) {
    final hour = date.hour == 0
        ? 12
        : date.hour > 12
            ? date.hour - 12
            : date.hour;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: 58,
        height: 32,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            _TypingDot(),
            SizedBox(width: 5),
            _TypingDot(),
            SizedBox(width: 5),
            _TypingDot(),
          ],
        ),
      ),
    );
  }
}

class _TypingDot extends StatelessWidget {
  const _TypingDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: const BoxDecoration(
        color: Colors.black38,
        shape: BoxShape.circle,
      ),
    );
  }
}
