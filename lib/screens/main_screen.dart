import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/material.dart';
import 'package:genui/genui.dart';
import 'package:genui_firebase_ai/genui_firebase_ai.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late final A2uiMessageProcessor _a2uiMessageProcessor;
  late final GenUiConversation _genUiConversation;

  /// Scrolling
  final ScrollController _scrollController = ScrollController();
  final _textController = TextEditingController();
  final _surfaceIds = <String>[];
  bool _isTyping = false;

  final List<String> _suggestions = [
    'Coffee ☕',
    'Programming 💻',
    'Cats 🐈',
    'Space 🚀',
    'Time ⏳',
  ];

  final systemPrompt = '''
        You are an expert Riddle Master. Your goal is to provide a delightful and structured experience.
        
        When given a topic, you MUST generate a beautifully formatted riddle card using Markdown components.
        
        Structure your Markdown exactly like this:
        1.  **## 🏷️ Topic: [Topic Name]**
        2.  A horizontal line: ---
        3.  The Challenge: "> **❓ The Challenge**\\n> [Insert a clever, funny riddle here]"
        4.  A horizontal line: ---
        5.  The Solution: "**💡 Solution:** ||[Insert Answer Here]||" (Use double pipes for a spoiler effect if supported, otherwise just bold it).
        
        Keep it playful and use relevant emojis. Always respond using the UI tools (Markdown).
        ''';

  @override
  void initState() {
    super.initState();

    _a2uiMessageProcessor = A2uiMessageProcessor(
      catalogs: [CoreCatalogItems.asCatalog()],
    );

    final model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-2.5-flash',
    );

    /// Content Generator
    final contentGenerator = FirebaseAiContentGenerator(
      catalog: CoreCatalogItems.asCatalog(),
      systemInstruction: systemPrompt,
    );

    _genUiConversation = GenUiConversation(
      a2uiMessageProcessor: _a2uiMessageProcessor,
      contentGenerator: contentGenerator,
      onSurfaceAdded: _onSurfaceAdded,
      onSurfaceDeleted: _onSurfaceDeleted,
    );
  }

  Future<void> _sendMessage({required String text}) async {
    if (text.trim().isEmpty) return;

    setState(() => _isTyping = true);

    /// send request
    await _genUiConversation.sendRequest(UserMessage.text(text));
    _textController.clear();
    _scrollToBottom();
  }

  /// scroll to bottom
  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutQuart,
        );
      }
    });
  }

  /// on surface added
  void _onSurfaceAdded(SurfaceAdded update) {
    if (mounted) {
      setState(() {
        _surfaceIds.add(update.surfaceId);
        _isTyping = false;
      });
      _scrollToBottom();
    }
  }

  /// on surface deleted
  void _onSurfaceDeleted(SurfaceRemoved update) {
    if (mounted) {
      setState(() {
        _surfaceIds.remove(update.surfaceId);
      });
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _genUiConversation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        title: Text(
          widget.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: theme.colorScheme.surface,
        actions: [
          if (_surfaceIds.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () => setState(() => _surfaceIds.clear()),
              tooltip: 'Clear All',
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _surfaceIds.isEmpty && !_isTyping
                ? _buildEmptyState(theme)
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 24.0,
                    ),
                    itemCount: _surfaceIds.length + (_isTyping ? 1 : 0),
                    itemBuilder: (context, index) {
                      /// build typing indicator
                      if (index == _surfaceIds.length) {
                        return _buildTypingIndicator(theme: theme);
                      }
                      return _buildSurfaceCard(
                        id: _surfaceIds[index],
                        theme: theme,
                      );
                    },
                  ),
          ),
          _buildInputArea(theme),
        ],
      ),
    );
  }

  /// build typing indicator
  Widget _buildTypingIndicator({required ThemeData theme}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24.0),
      child: Center(
        child: Column(
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Crafting your challenge...',
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontStyle: FontStyle.italic,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// build empty state
  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.psychology,
              size: 64,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Challenge the Master!',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ask for a riddle about anything...',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  /// Build Surface Card
  Widget _buildSurfaceCard({required String id, required ThemeData theme}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withOpacity(0.12),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          color: theme.colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: BorderSide(
              color: theme.colorScheme.outlineVariant.withOpacity(0.5),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  theme.colorScheme.primaryContainer.withOpacity(0.15),
                  theme.colorScheme.surface,
                ],
              ),
            ),
            padding: const EdgeInsets.all(24.0),
            child: GenUiSurface(host: _genUiConversation.host, surfaceId: id),
          ),
        ),
      ),
    );
  }

  /// build Input Area
  Widget _buildInputArea(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outlineVariant.withOpacity(0.3),
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          /// Suggestion Option
          if (_surfaceIds.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _suggestions
                      .map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(right: 12.0),
                          child: ActionChip(
                            label: Text(s),
                            // onPressed: () async =>
                            //     await _sendMessage(s.split(' ')[0]),
                            onPressed: () async {
                              await _sendMessage(text: s.split(' ')[0]);
                            },
                            backgroundColor: theme.colorScheme.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            side: BorderSide(
                              color: theme.colorScheme.primary.withOpacity(0.2),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),

          /// Input Field
          Row(
            children: [
              /// Input Field
              Expanded(
                child: TextField(
                  controller: _textController,
                  decoration: InputDecoration(
                    hintText: 'Ask for a riddle...',
                    filled: true,
                    fillColor: theme.colorScheme.surfaceContainerHigh,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(32),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    prefixIcon: const Icon(Icons.auto_awesome, size: 22),
                  ),
                  // onSubmitted: _sendMessage,
                  onSubmitted: (String value) async {
                    await _sendMessage(text: value);
                  },
                ),
              ),

              /// Spacing
              const SizedBox(width: 12),

              /// Send Button
              IconButton.filled(
                // onPressed: () => _sendMessage(_textController.text),
                onPressed: () async {
                  await _sendMessage(text: _textController.text);
                },
                icon: const Icon(Icons.send_rounded),
                padding: const EdgeInsets.all(12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
