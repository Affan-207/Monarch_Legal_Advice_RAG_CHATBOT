import 'package:flutter/material.dart';

import 'main4.dart';
import 'main5.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.chatHistory,
    this.onOpenDrawer,
    this.onSelectDomain,
    this.onSendQuestion,
  });

  final ChatHistory? chatHistory;
  final VoidCallback? onOpenDrawer;
  final ValueChanged<String>? onSelectDomain;
  final ValueChanged<String>? onSendQuestion;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _questionController = TextEditingController();
  late final ChatHistory _chatHistory;

  @override
  void initState() {
    super.initState();
    _chatHistory = widget.chatHistory ?? ChatHistory();
  }

  @override
  void dispose() {
    _questionController.dispose();
    if (widget.chatHistory == null) {
      _chatHistory.dispose();
    }
    super.dispose();
  }

  void _handleSend() {
    final String text = _questionController.text.trim();
    if (text.isEmpty) return;
    _questionController.clear();
    if (widget.onSendQuestion != null) {
      widget.onSendQuestion!(text);
      return;
    }
    final ChatSession session = _chatHistory.createSession(firstQuestion: text);
    _openChat(session: session, initialQuestion: text);
  }

  void _handleOpenDrawer({String? activeChatId}) {
    if (widget.onOpenDrawer != null) {
      widget.onOpenDrawer!();
      return;
    }

    showMonarchDrawer(
      context,
      history: _chatHistory,
      activeChatId: activeChatId,
      onNewChat: _startNewChat,
      onSelectChat: (chatId) {
        if (chatId == activeChatId) return;
        final ChatSession? session = _chatHistory.findSession(chatId);
        if (session != null) {
          _openChat(session: session, replaceCurrent: activeChatId != null);
        }
      },
      onOpenSettings: () {
        // TODO: Open the settings screen.
      },
    );
  }

  void _startNewChat() {
    _questionController.clear();
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _selectDomain(String domainId, String domainLabel) {
    if (widget.onSelectDomain != null) {
      widget.onSelectDomain!(domainId);
      return;
    }
    final ChatSession session = _chatHistory.createSession(
      domainId: domainId,
      domainLabel: domainLabel,
    );
    _openChat(session: session);
  }

  void _openChat({
    required ChatSession session,
    String? initialQuestion,
    bool replaceCurrent = false,
  }) {
    final Route<void> route = MaterialPageRoute<void>(
      builder: (_) => ChatAnswerScreen(
        history: _chatHistory,
        session: session,
        initialQuestion: initialQuestion,
        onOpenDrawer: () => _handleOpenDrawer(activeChatId: session.id),
      ),
    );
    if (replaceCurrent) {
      Navigator.of(context).pushReplacement(route);
    } else {
      Navigator.of(context).push(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1D1F21),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    SizedBox(
                      width: 44,
                      height: 44,
                      child: OutlinedButton(
                        onPressed: () => _handleOpenDrawer(),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          side: const BorderSide(color: Color(0xFF3B3F44)),
                          shape: const CircleBorder(),
                          foregroundColor: const Color(0xFFEBEEF1),
                        ),
                        child: const Icon(Icons.menu, size: 20),
                      ),
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      'What would you like to know?',
                      style: TextStyle(
                        fontFamily: 'CormorantGaramond',
                        fontWeight: FontWeight.w600,
                        fontSize: 36,
                        color: Color(0xFFEBEEF1),
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Pick a topic to set the context, or type your question below.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w400,
                        fontSize: 16,
                        color: Color(0xFF9BA3AB),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _DomainCard(
                            imageAsset:
                                'assets/Engraved Scales of Family Justice.png',
                            semanticsLabel: 'Family and marriage law emblem',
                            title: 'Family & Marriage Law',
                            subtitle:
                                'Marriage, divorce, maintenance, custody.',
                            onTap: () => _selectDomain(
                              'family_marriage',
                              'Family & Marriage Law',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DomainCard(
                            imageAsset: 'assets/Engraved Labour Law Emblem.png',
                            semanticsLabel: 'Labour and employment law emblem',
                            title: 'Labour & Employment Law',
                            subtitle: 'Workplace rights and employment terms.',
                            onTap: () => _selectDomain(
                              'labour_employment',
                              'Labour & Employment Law',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 52,
                          child: TextField(
                            controller: _questionController,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _handleSend(),
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w400,
                              fontSize: 16,
                              color: Color(0xFFEBEEF1),
                            ),
                            decoration: InputDecoration(
                              hintText: 'Ask about your rights…',
                              hintStyle: const TextStyle(
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w400,
                                fontSize: 16,
                                color: Color(0xFF9BA3AB),
                              ),
                              filled: true,
                              fillColor: const Color(0xFF282B2E),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: Color(0xFF3B3F44),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: Color(0xFFA4ABB3),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 44,
                        height: 44,
                        child: ElevatedButton(
                          onPressed: _handleSend,
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            backgroundColor: const Color(0xFFD9DEE3),
                            foregroundColor: const Color(0xFF1D1F21),
                            elevation: 0,
                            shadowColor: Colors.transparent,
                            shape: const CircleBorder(),
                          ),
                          child: const Icon(Icons.arrow_upward, size: 20),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'General legal information, not legal advice.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w400,
                      fontSize: 12,
                      color: Color(0xFF9BA3AB),
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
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

class _DomainCard extends StatelessWidget {
  const _DomainCard({
    required this.imageAsset,
    required this.semanticsLabel,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String imageAsset;
  final String semanticsLabel;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF282B2E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFF3B3F44)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                label: semanticsLabel,
                image: true,
                child: SizedBox(
                  height: 150,
                  width: double.infinity,
                  child: Center(
                    child: ColorFiltered(
                      colorFilter: const ColorFilter.mode(
                        Color(0xFF282B2E),
                        BlendMode.screen,
                      ),
                      child: Image.asset(
                        imageAsset,
                        height: 150,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                  color: Color(0xFFEBEEF1),
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                  color: Color(0xFF9BA3AB),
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
