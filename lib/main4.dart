import 'package:flutter/material.dart';

import 'main5.dart';

class ChatAnswerScreen extends StatefulWidget {
  const ChatAnswerScreen({
    super.key,
    required this.history,
    required this.session,
    this.initialQuestion,
    this.onOpenDrawer,
    this.onSend,
  });

  final ChatHistory history;
  final ChatSession session;
  final String? initialQuestion;
  final VoidCallback? onOpenDrawer;
  final ValueChanged<String>? onSend;

  @override
  State<ChatAnswerScreen> createState() => _ChatAnswerScreenState();
}

class _ChatAnswerScreenState extends State<ChatAnswerScreen> {
  final TextEditingController _questionController = TextEditingController();
  final ScrollController _conversationController = ScrollController();

  @override
  void initState() {
    super.initState();
    final String initialQuestion = widget.initialQuestion?.trim() ?? '';
    if (initialQuestion.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _requestResponse(initialQuestion);
      });
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    _conversationController.dispose();
    super.dispose();
  }

  void _sendQuestion([String? submittedText]) {
    final String question = (submittedText ?? _questionController.text).trim();
    if (question.isEmpty) return;

    _questionController.clear();
    widget.history.addQuestion(widget.session, question);
    _requestResponse(question);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_conversationController.hasClients) {
        _conversationController.animateTo(
          _conversationController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _requestResponse(String question) {
    widget.onSend?.call(question);
    // TODO: Send the question and selected domain to the backend and display its response.
  }

  @override
  Widget build(BuildContext context) {
    final bool hasDomain =
        widget.session.domainId == 'family_marriage' ||
        widget.session.domainId == 'labour_employment';
    final String? badgeAsset = switch (widget.session.domainId) {
      'family_marriage' => 'assets/Engraved Scales of Family Justice.png',
      'labour_employment' => 'assets/Engraved Labour Law Emblem.png',
      _ => null,
    };
    final String? badgeSemantics = switch (widget.session.domainId) {
      'family_marriage' => 'Family and marriage law emblem',
      'labour_employment' => 'Labour and employment law emblem',
      _ => null,
    };
    final String topicLabel =
        widget.session.domainLabel ??
        switch (widget.session.domainId) {
          'family_marriage' => 'Family & Marriage Law',
          'labour_employment' => 'Labour & Employment Law',
          _ => 'Topic not selected',
        };

    return Scaffold(
      backgroundColor: const Color(0xFF1D1F21),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: OutlinedButton(
                      onPressed: widget.onOpenDrawer,
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        side: const BorderSide(color: Color(0xFF3B3F44)),
                        shape: const CircleBorder(),
                        foregroundColor: const Color(0xFFEBEEF1),
                      ),
                      child: const Icon(Icons.menu, size: 20),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          widget.session.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                            color: Color(0xFFEBEEF1),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          hasDomain ? topicLabel : 'Topic not selected',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w400,
                            fontSize: 12,
                            color: Color(0xFF9BA3AB),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (badgeAsset != null && badgeSemantics != null)
                    Semantics(
                      label: badgeSemantics,
                      image: true,
                      child: Container(
                        width: 36,
                        height: 36,
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF282B2E),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFF3B3F44)),
                        ),
                        child: ColorFiltered(
                          colorFilter: const ColorFilter.mode(
                            Color(0xFF282B2E),
                            BlendMode.screen,
                          ),
                          child: Image.asset(badgeAsset, fit: BoxFit.contain),
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 44, height: 44),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFF3B3F44)),
            Expanded(
              child: AnimatedBuilder(
                animation: widget.history,
                builder: (context, _) {
                  final List<String> questions = widget.session.questions;
                  if (questions.isEmpty) {
                    return const Center(
                      child: Text(
                        'Ask a question to start the conversation.',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w400,
                          fontSize: 15,
                          color: Color(0xFF9BA3AB),
                        ),
                      ),
                    );
                  }
                  return ListView.builder(
                    controller: _conversationController,
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                    itemCount: questions.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: Alignment.centerRight,
                              child: Container(
                                constraints: const BoxConstraints(
                                  maxWidth: 300,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF282B2E),
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(20),
                                    topRight: Radius.circular(20),
                                    bottomLeft: Radius.circular(20),
                                    bottomRight: Radius.circular(4),
                                  ),
                                ),
                                child: Text(
                                  questions[index],
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w400,
                                    fontSize: 15,
                                    color: Color(0xFFEBEEF1),
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: const Color(0xFF282B2E),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: const Color(0xFF3B3F44),
                                ),
                              ),
                              child: const Text(
                                'TODO: Display the response returned by the backend here.',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w400,
                                  fontSize: 15,
                                  color: Color(0xFF9BA3AB),
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Column(
                children: [
                  const Text(
                    'General legal information, not legal advice.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w400,
                      fontSize: 12,
                      color: Color(0xFF9BA3AB),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 52,
                          child: TextField(
                            controller: _questionController,
                            textInputAction: TextInputAction.send,
                            onSubmitted: _sendQuestion,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w400,
                              fontSize: 16,
                              color: Color(0xFFEBEEF1),
                            ),
                            decoration: InputDecoration(
                              hintText: 'Ask about your rights...',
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
                          onPressed: _sendQuestion,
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
