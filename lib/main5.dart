import 'package:flutter/material.dart';

class ChatSession {
  ChatSession._({
    required this.id,
    required this.title,
    required this.domainId,
    required this.domainLabel,
    required String? firstQuestion,
  }) {
    final String question = firstQuestion?.trim() ?? '';
    if (question.isNotEmpty) {
      _questions.add(question);
    }
  }

  final String id;
  String title;
  final String? domainId;
  final String? domainLabel;
  final List<String> _questions = [];

  List<String> get questions => List.unmodifiable(_questions);
}

// TODO: Persist and restore chat sessions when storage or backend integration is added.
class ChatHistory extends ChangeNotifier {
  final List<ChatSession> _sessions = [];
  int _nextId = 1;

  List<ChatSession> get sessions => List.unmodifiable(_sessions);

  ChatSession? findSession(String id) {
    for (final ChatSession session in _sessions) {
      if (session.id == id) return session;
    }
    return null;
  }

  ChatSession createSession({
    String? domainId,
    String? domainLabel,
    String? firstQuestion,
  }) {
    final String question = firstQuestion?.trim() ?? '';
    final ChatSession session = ChatSession._(
      id: 'chat-${_nextId++}',
      title: _titleFor(question),
      domainId: domainId,
      domainLabel: domainLabel,
      firstQuestion: question,
    );
    _sessions.insert(0, session);
    notifyListeners();
    return session;
  }

  void addQuestion(ChatSession session, String question) {
    if (!_sessions.contains(session)) {
      throw StateError('Cannot update a chat session outside this history.');
    }

    final String trimmedQuestion = question.trim();
    if (trimmedQuestion.isEmpty) return;

    session._questions.add(trimmedQuestion);
    if (session._questions.length == 1) {
      session.title = _titleFor(trimmedQuestion);
    }
    _sessions.remove(session);
    _sessions.insert(0, session);
    notifyListeners();
  }

  String _titleFor(String question) {
    if (question.isEmpty) return 'New chat';
    const int maxTitleLength = 42;
    if (question.length <= maxTitleLength) return question;
    return '${question.substring(0, maxTitleLength).trimRight()}...';
  }
}

class MonarchDrawer extends StatefulWidget {
  const MonarchDrawer({
    super.key,
    required this.history,
    this.activeChatId,
    this.onClose,
    this.onNewChat,
    this.onSelectChat,
    this.onOpenSettings,
  });

  final ChatHistory history;
  final String? activeChatId;
  final VoidCallback? onClose;
  final VoidCallback? onNewChat;
  final ValueChanged<String>? onSelectChat;
  final VoidCallback? onOpenSettings;

  @override
  State<MonarchDrawer> createState() => _MonarchDrawerState();
}

class _MonarchDrawerState extends State<MonarchDrawer> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double drawerWidth = screenWidth * 0.82 < 300
        ? screenWidth * 0.82
        : 300;

    return AnimatedBuilder(
      animation: widget.history,
      builder: (context, _) {
        final String query = _searchQuery.trim().toLowerCase();
        final List<ChatSession> filteredChats = widget.history.sessions
            .where((chat) => chat.title.toLowerCase().contains(query))
            .toList();

        return Material(
          color: Colors.black.withValues(alpha: 0.5),
          child: Row(
            children: [
              Container(
                width: drawerWidth,
                height: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFF282B2E),
                  border: Border(
                    right: BorderSide(color: Color(0xFF3B3F44), width: 1),
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Monarch',
                              style: TextStyle(
                                fontFamily: 'CormorantGaramond',
                                fontWeight: FontWeight.w600,
                                fontSize: 26,
                                color: Color(0xFFEBEEF1),
                              ),
                            ),
                            SizedBox(
                              width: 44,
                              height: 44,
                              child: OutlinedButton(
                                onPressed: widget.onClose,
                                style: OutlinedButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  side: const BorderSide(
                                    color: Color(0xFF3B3F44),
                                  ),
                                  shape: const CircleBorder(),
                                  foregroundColor: const Color(0xFFEBEEF1),
                                ),
                                child: const Icon(Icons.close, size: 20),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 48,
                        child: InkWell(
                          onTap: widget.onNewChat,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.add,
                                  size: 20,
                                  color: Color(0xFFEBEEF1),
                                ),
                                SizedBox(width: 12),
                                Text(
                                  'New chat',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 15,
                                    color: Color(0xFFEBEEF1),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: SizedBox(
                          height: 44,
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) {
                              setState(() {
                                _searchQuery = value;
                              });
                            },
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w400,
                              fontSize: 14,
                              color: Color(0xFFEBEEF1),
                            ),
                            decoration: InputDecoration(
                              hintText: 'Search chats',
                              hintStyle: const TextStyle(
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w400,
                                fontSize: 14,
                                color: Color(0xFF9BA3AB),
                              ),
                              prefixIcon: const Icon(
                                Icons.search,
                                size: 18,
                                color: Color(0xFF9BA3AB),
                              ),
                              filled: true,
                              fillColor: const Color(0xFF1D1F21),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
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
                      const SizedBox(height: 18),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          'CHATS',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                            letterSpacing: 1.2,
                            color: Color(0xFF9BA3AB),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: filteredChats.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                child: Text(
                                  query.isNotEmpty
                                      ? 'No chats match your search.'
                                      : 'No chats yet. Start one from the home screen.',
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w400,
                                    fontSize: 14,
                                    color: Color(0xFF9BA3AB),
                                  ),
                                ),
                              )
                            : ListView.builder(
                                itemCount: filteredChats.length,
                                itemBuilder: (context, index) {
                                  final ChatSession chat = filteredChats[index];
                                  final bool isActive =
                                      chat.id == widget.activeChatId;
                                  return Material(
                                    color: isActive
                                        ? const Color(0xFF303437)
                                        : Colors.transparent,
                                    child: InkWell(
                                      onTap: () =>
                                          widget.onSelectChat?.call(chat.id),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 10,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              chat.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontFamily: 'Inter',
                                                fontWeight: FontWeight.w400,
                                                fontSize: 15,
                                                color: Color(0xFFEBEEF1),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              chat.domainLabel ??
                                                  'Topic not selected',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontFamily: 'Inter',
                                                fontWeight: FontWeight.w400,
                                                fontSize: 13,
                                                color: Color(0xFF9BA3AB),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: Color(0xFF3B3F44),
                      ),
                      SizedBox(
                        height: 48,
                        child: InkWell(
                          onTap: widget.onOpenSettings,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.settings_outlined,
                                  size: 20,
                                  color: Color(0xFFEBEEF1),
                                ),
                                SizedBox(width: 12),
                                Text(
                                  'Settings',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w400,
                                    fontSize: 15,
                                    color: Color(0xFFEBEEF1),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(20, 8, 20, 16),
                        child: Text(
                          'TODO: Load account profile from the backend.',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w400,
                            fontSize: 12,
                            color: Color(0xFF9BA3AB),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.onClose,
                  child: const SizedBox.expand(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

Future<void> showMonarchDrawer(
  BuildContext context, {
  required ChatHistory history,
  String? activeChatId,
  VoidCallback? onNewChat,
  ValueChanged<String>? onSelectChat,
  VoidCallback? onOpenSettings,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close navigation menu',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      void closeDrawer() => Navigator.of(dialogContext).pop();

      return MonarchDrawer(
        history: history,
        activeChatId: activeChatId,
        onClose: closeDrawer,
        onNewChat: () {
          closeDrawer();
          onNewChat?.call();
        },
        onSelectChat: (chatId) {
          closeDrawer();
          onSelectChat?.call(chatId);
        },
        onOpenSettings: () {
          closeDrawer();
          onOpenSettings?.call();
        },
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final Animation<Offset> position = Tween<Offset>(
        begin: const Offset(-1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
      return SlideTransition(position: position, child: child);
    },
  );
}
