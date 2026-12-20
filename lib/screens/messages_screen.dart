import 'package:flutter/material.dart';
import '../data/api_client.dart';
import '../data/chat_safety.dart';
import '../widgets/common.dart';
import 'project_workspace_screen.dart';

class _Conversation {
  _Conversation({
    required this.id,
    required this.name,
    required this.initials,
    required this.lastActive,
    required this.messages,
    this.otherUserId = '',
    this.lastMessageText,
  });

  final String id;
  final String name;
  final String otherUserId;
  final String initials;
  final String lastActive;
  final List<_ChatMessage> messages;
  String? lastMessageText;

  String get preview =>
      lastMessageText ??
      (messages.isEmpty ? 'Start a conversation' : messages.last.text);
}

class _ChatMessage {
  const _ChatMessage(this.text, {required this.mine});
  final String text;
  final bool mine;
}

class MessagesPage extends StatefulWidget {
  const MessagesPage({super.key, this.onWorkspace});

  final VoidCallback? onWorkspace;

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  final _searchController = TextEditingController();
  final _messageController = TextEditingController();
  final _messagesScrollController = ScrollController();
  List<_Conversation> _conversations = [];
  int _selectedIndex = 0;
  bool _showThreadOnSmallScreen = false;
  bool _loading = true;
  String? _error;
  final _alerts = <int, Set<ChatSafetyReason>>{};

  void _flag(ChatSafetyReason reason) {
    setState(() => (_alerts[_selectedIndex] ??= {}).add(reason));
  }

  Future<void> _reportConversation() async {
    final selected = _selectedIndex;
    final report = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('Report conversation'),
        content: const AppText(
          'Report a suspected violation, harassment, payment issue, or project dispute.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const AppText('Report'),
          ),
        ],
      ),
    );
    if (report == true && mounted) {
      setState(
        () => (_alerts[selected] ??= {}).add(ChatSafetyReason.userReport),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: AppText('Report alert created locally.'),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    try {
      final data = await ApiClient.instance.conversations();
      final items = (data['data'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>();
      final conversations = <_Conversation>[];
      for (final item in items) {
        final other = item['otherUser'] as Map<String, dynamic>?;
        final last = item['lastMessage'] as Map<String, dynamic>?;
        final name = other?['name'] as String? ?? 'Workfolio user';
        final initials = name
            .trim()
            .split(RegExp(r'\s+'))
            .where((part) => part.isNotEmpty)
            .take(2)
            .map((part) => part[0].toUpperCase())
            .join();
        conversations.add(
          _Conversation(
            id: item['id'] as String,
            name: name,
            otherUserId: other?['id'] as String? ?? '',
            initials: initials.isEmpty ? 'WF' : initials,
            lastActive: _shortTime(
              DateTime.tryParse(item['updatedAt'] as String? ?? ''),
            ),
            messages: [],
            lastMessageText: last?['body'] as String?,
          ),
        );
      }
      if (!mounted) return;
      setState(() {
        _conversations = conversations;
        _loading = false;
        if (_selectedIndex >= _conversations.length) _selectedIndex = 0;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load conversations.';
      });
    }
  }

  String _shortTime(DateTime? time) {
    if (time == null) return '';
    final elapsed = DateTime.now().difference(time);
    if (elapsed.inMinutes < 1) return 'now';
    if (elapsed.inHours < 1) return '${elapsed.inMinutes}m';
    if (elapsed.inDays < 1) return '${elapsed.inHours}h';
    return '${elapsed.inDays}d';
  }

  Future<void> _openConversation(int index) async {
    if (index < 0 || index >= _conversations.length) return;
    final conversation = _conversations[index];
    setState(() {
      _selectedIndex = index;
      _showThreadOnSmallScreen = true;
    });
    try {
      final data = await ApiClient.instance.conversationMessages(
        conversation.id,
      );
      final items = (data['items'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>();
      conversation.messages
        ..clear()
        ..addAll(
          items.map(
            (item) => _ChatMessage(
              item['body'] as String? ?? '',
              mine: item['mine'] as bool? ?? false,
            ),
          ),
        );
      try {
        await ApiClient.instance.readConversation(conversation.id);
      } catch (_) {
        // Thread is readable even if marking it read fails.
      }
      if (mounted) setState(() => _error = null);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not load this conversation.');
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _messageController.dispose();
    _messagesScrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _conversations.isEmpty) return;
    final reason = checkChatMessage(text);
    if (reason != null) {
      _flag(reason);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: AppText(
            'Message blocked. Remove external contact or bank/payment details and use Workfolio approved forms.',
          ),
        ),
      );
      return;
    }
    final conversation = _conversations[_selectedIndex];
    try {
      await ApiClient.instance.sendMessage(conversation.id, text);
      if (!mounted) return;
      setState(() {
        conversation.messages.add(_ChatMessage(text, mine: true));
        conversation.lastMessageText = text;
        _messageController.clear();
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_messagesScrollController.hasClients) {
          _messagesScrollController.animateTo(
            _messagesScrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
          );
        }
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: AppText(error.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: AppText('Could not send the message.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final panel = dark
        ? const Color(0xff182536).withValues(alpha: .72)
        : Colors.white.withValues(alpha: .58);
    final field = dark
        ? const Color(0xff202b3a).withValues(alpha: .62)
        : Colors.white.withValues(alpha: .25);

    return PageFrame(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AppText('Messages',
            style: TextStyle(
                fontSize: 28,
                color: dark ? canvas : navy,
                fontWeight: FontWeight.w800,
                fontFamily: displayFont,
                fontFamilyFallback: const ['Roboto', 'Arial'])),
        const SizedBox(height: 6),
        AppText('Pick up where your next great collaboration starts.',
            style: TextStyle(color: dark ? orange : Colors.black54)),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _conversations.isEmpty
                  ? null
                  : () => showOfferDraft(
                      context,
                      recipientId: _conversations[_selectedIndex].otherUserId,
                      recipientName: _conversations[_selectedIndex].name,
                    ),
              icon: const Icon(Icons.description_outlined),
              label: const AppText('Official offer'),
            ),
            if (widget.onWorkspace != null)
              OutlinedButton.icon(
                onPressed: widget.onWorkspace,
                icon: const Icon(Icons.work_outline),
                label: const AppText('Project workspace'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 490,
          child: LayoutBuilder(builder: (context, constraints) {
            final compact = constraints.maxWidth < 620;
            final showList = !compact || !_showThreadOnSmallScreen;
            return GlassSurface(
              radius: 18,
              child: Row(children: [
                if (showList)
                  SizedBox(
                    width: compact ? constraints.maxWidth : 280,
                    child: Column(children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search),
                            hintText: appString(context, 'Search messages'),
                            border: const OutlineInputBorder(
                                borderSide: BorderSide.none),
                            filled: true,
                            fillColor: field,
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView(
                          padding: EdgeInsets.zero,
                          children: [
                            if (_loading)
                              const Padding(
                                padding: EdgeInsets.all(24),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            else if (_error != null)
                              Padding(
                                padding: const EdgeInsets.all(18),
                                child: AppText(_error!),
                              )
                            else if (_conversations.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(24),
                                child: Center(
                                  child: AppText('No conversations yet.'),
                                ),
                              ),
                            for (var i = 0; i < _conversations.length; i++)
                              if (_conversations[i].name.toLowerCase().contains(
                                  _searchController.text.trim().toLowerCase()))
                                _ConversationTile(
                                  conversation: _conversations[i],
                                  selected: i == _selectedIndex,
                                  dark: dark,
                                  onTap: () => _openConversation(i),
                                ),
                          ],
                        ),
                      ),
                    ]),
                  ),
                if (!compact)
                  VerticalDivider(
                      width: 1, color: dark ? Colors.white24 : null),
                if ((!compact || _showThreadOnSmallScreen) &&
                    _conversations.isNotEmpty)
                  Expanded(
                    child: _ChatThread(
                      key: ValueKey(_conversations[_selectedIndex].id),
                      conversation: _conversations[_selectedIndex],
                      dark: dark,
                      panel: panel,
                      field: field,
                      controller: _messageController,
                      scrollController: _messagesScrollController,
                      showBack: compact,
                      onBack: () =>
                          setState(() => _showThreadOnSmallScreen = false),
                      onSend: _sendMessage,
                      onReport: _reportConversation,
                      hasAlert:
                          _alerts[_selectedIndex]?.isNotEmpty ?? false,
                    ),
                  ),
              ]),
            );
          }),
        ),
      ]),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({
    required this.conversation,
    required this.selected,
    required this.dark,
    required this.onTap,
  });

  final _Conversation conversation;
  final bool selected;
  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: ListTile(
          onTap: onTap,
          selected: selected,
          selectedTileColor: dark
              ? Colors.white.withValues(alpha: .08)
              : navy.withValues(alpha: .07),
          tileColor: Colors.transparent,
          leading: Avatar(initials: conversation.initials, size: 42),
          title: Text(conversation.name,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  fontFamily: displayFont,
                  fontFamilyFallback: ['Roboto', 'Arial'])),
          subtitle: AppText(conversation.preview,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11)),
          trailing: AppText(conversation.lastActive,
              style: TextStyle(
                  fontSize: 10, color: dark ? orange : Colors.black45)),
        ),
      );
}

class _ChatThread extends StatelessWidget {
  const _ChatThread({
    super.key,
    required this.conversation,
    required this.dark,
    required this.panel,
    required this.field,
    required this.controller,
    required this.scrollController,
    required this.showBack,
    required this.onBack,
    required this.onSend,
    required this.onReport,
    required this.hasAlert,
  });

  final _Conversation conversation;
  final bool dark;
  final Color panel;
  final Color field;
  final TextEditingController controller;
  final ScrollController scrollController;
  final bool showBack;
  final VoidCallback onBack;
  final VoidCallback onSend;
  final VoidCallback onReport;
  final bool hasAlert;

  @override
  Widget build(BuildContext context) => Column(children: [
        ListTile(
          leading: showBack
              ? IconButton(
                  onPressed: onBack,
                  icon: Icon(Icons.arrow_back, color: dark ? sky : navy),
                )
              : Avatar(initials: conversation.initials, size: 42),
          title: Text(conversation.name,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontFamily: displayFont,
                  fontFamilyFallback: const ['Roboto', 'Arial'],
                  color: dark ? canvas : navy)),
          subtitle: AppText('Typically replies within a few hours',
              style: TextStyle(color: dark ? orange : null)),
          trailing: IconButton(
            onPressed: onReport,
            tooltip: 'Report conversation',
            icon: const Icon(Icons.flag_outlined),
          ),
        ),
        Divider(height: 1, color: dark ? Colors.white24 : null),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Row(children: [
            Icon(
              hasAlert ? Icons.warning_amber_rounded : Icons.lock_outline,
              color: hasAlert ? orange : (dark ? sky : navy),
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppText(
                hasAlert
                    ? 'Safety alert recorded in this preview.'
                    : 'Keep chats private: do not share contact, phone or bank details.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: hasAlert ? orange : null),
              ),
            ),
          ]),
        ),
        Expanded(
          child: ListView.builder(
            controller: scrollController,
            padding: const EdgeInsets.all(18),
            itemCount: conversation.messages.length,
            itemBuilder: (context, index) {
              final message = conversation.messages[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 13),
                child: Align(
                  alignment: message.mine
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Bubble(message.text, message.mine),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(13),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: appString(context, 'Write a message...'),
                  filled: true,
                  fillColor: field,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 17),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: onSend,
              tooltip: appString(context, 'Send message'),
              icon: const Icon(Icons.send_rounded),
              style: IconButton.styleFrom(
                  backgroundColor: dark ? sky : navy,
                  foregroundColor:
                      dark ? const Color(0xff101722) : Colors.white),
            ),
          ]),
        ),
      ]);
}

class Bubble extends StatelessWidget {
  const Bubble(this.text, this.mine, {super.key});
  final String text;
  final bool mine;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      constraints: const BoxConstraints(maxWidth: 390),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: dark
            ? (mine ? const Color(0xff243b57) : const Color(0xff202b3a))
            : (mine ? const Color(0xffedf3fa) : const Color(0xfff5f6f8)),
        borderRadius: BorderRadius.circular(15),
      ),
      child: AppText(text,
          style: TextStyle(height: 1.45, color: dark ? canvas : ink)),
    );
  }
}
