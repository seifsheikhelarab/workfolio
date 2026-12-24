import 'package:material_ui/material_ui.dart';

import '../data/api_client.dart';
import '../data/chat_safety.dart';
import '../data/message_store.dart';
import '../widgets/common.dart';
import 'project_workspace_screen.dart';

class _ChatMessage {
  _ChatMessage(
    this.text, {
    required this.mine,
    this.kind = 'text',
    this.offerId,
    this.replyTo,
  });

  final String text;
  final bool mine;
  final String kind;
  final String? offerId;
  final _ChatMessage? replyTo;
  String? reaction;

  factory _ChatMessage.fromJson(
    Map<String, dynamic> json, {
    _ChatMessage? replyTo,
  }) => _ChatMessage(
    json['body'] as String? ?? '',
    mine: json['mine'] as bool? ?? false,
    kind: json['kind'] as String? ?? 'text',
    offerId: json['offerId'] as String?,
    replyTo: replyTo,
  );
}

class _Conversation {
  _Conversation({
    required this.id,
    required this.name,
    required this.otherUserId,
    required this.initials,
    required this.lastActive,
    this.lastMessageText,
    this.unread = 0,
  });

  final String id;
  final String name;
  final String otherUserId;
  final String initials;
  String lastActive;
  String? lastMessageText;
  int unread;
  final List<_ChatMessage> messages = [];
  String? nextCursor;
  bool threadLoading = false;
  bool blocked = false;
  String? blockedNotice;
  String? error;

  String get preview =>
      lastMessageText ??
      (messages.isEmpty ? 'Start a conversation' : messages.last.text);
}

class MessagesPage extends StatefulWidget {
  const MessagesPage({
    super.key,
    this.onWorkspace,
    this.initialConversationId,
    this.onInitialConversationOpened,
  });

  final VoidCallback? onWorkspace;
  final String? initialConversationId;
  final VoidCallback? onInitialConversationOpened;

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage>
    with SearchRefresh<MessagesPage> {
  final _searchController = TextEditingController();
  final _messageController = TextEditingController();
  final _messagesScrollController = ScrollController();
  final _composerFocus = FocusNode();
  final _replyTargets = <String, _ChatMessage>{};
  final _drafts = <String, String>{};
  List<_Conversation> _conversations = [];
  String? _conversationsNextCursor;
  int _selectedIndex = 0;
  bool _showThreadOnSmallScreen = false;
  bool _loading = true;
  bool _loadingMoreConversations = false;
  String? _error;
  ChatSafetyReason? _previewReason;
  final _alerts = <String, Set<ChatSafetyReason>>{};

  @override
  void initState() {
    super.initState();
    MessageInboxStore.instance.lastMessage.addListener(_onRealtimeMessage);
    _loadConversations();
  }

  @override
  void dispose() {
    MessageInboxStore.instance.lastMessage.removeListener(_onRealtimeMessage);
    _searchController.dispose();
    _messageController.dispose();
    _composerFocus.dispose();
    _messagesScrollController.dispose();
    super.dispose();
  }

  _Conversation? get _selected =>
      _conversations.isEmpty ? null : _conversations[_selectedIndex];

  // shortcut: reactions and replies stay client-local; persist them when the
  // messages API accepts message metadata.
  void _replyTo(_ChatMessage message) {
    final id = _selected?.id;
    if (id == null) return;
    setState(() => _replyTargets[id] = message);
    _composerFocus.requestFocus();
  }

  void _cancelReply() {
    final id = _selected?.id;
    if (id == null) return;
    setState(() => _replyTargets.remove(id));
  }

  void _reactTo(_ChatMessage message, String emoji) {
    setState(() => message.reaction = message.reaction == emoji ? null : emoji);
  }

  _Conversation _fromJson(Map<String, dynamic> item) {
    final other = item['otherUser'] as Map<String, dynamic>?;
    final last = item['lastMessage'] as Map<String, dynamic>?;
    final name = other?['name'] as String? ?? 'Workfolio user';
    return _Conversation(
      id: item['id'] as String? ?? '',
      name: name,
      otherUserId: other?['id'] as String? ?? '',
      initials: _initialsOf(name),
      lastActive: _shortTime(
        DateTime.tryParse(item['updatedAt'] as String? ?? ''),
      ),
      lastMessageText: last?['body'] as String?,
      unread: (item['unread'] as num?)?.toInt() ?? 0,
    );
  }

  Future<void> _loadConversations({String? cursor, bool append = false}) async {
    setState(() {
      if (append) {
        _loadingMoreConversations = true;
      } else {
        _loading = true;
        _error = null;
      }
    });
    try {
      final data = await ApiClient.instance.conversations(cursor: cursor);
      final raw = data['data'] ?? data['items'];
      final items = raw is List
          ? raw.cast<Map<String, dynamic>>()
          : <Map<String, dynamic>>[];
      final existing = {for (final item in _conversations) item.id: item};
      final parsed = <_Conversation>[];
      for (final item in items) {
        final conversation = _fromJson(item);
        final old = existing[conversation.id];
        if (old == null) {
          parsed.add(conversation);
        } else {
          old
            ..lastActive = conversation.lastActive
            ..lastMessageText = conversation.lastMessageText
            ..unread = conversation.unread;
          parsed.add(old);
        }
      }
      if (!mounted) return;
      setState(() {
        _conversations = append ? [..._conversations, ...parsed] : parsed;
        _conversationsNextCursor = data['nextCursor'] as String?;
        if (_selectedIndex >= _conversations.length) _selectedIndex = 0;
        _loading = false;
        _loadingMoreConversations = false;
      });
      if (!append) _maybeOpenInitialConversation();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadingMoreConversations = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadingMoreConversations = false;
        _error = context.l10n.noticeCouldNotLoadConversations;
      });
    }
  }

  void _maybeOpenInitialConversation() {
    final id = widget.initialConversationId;
    if (id == null) return;
    final index = _conversations.indexWhere((item) => item.id == id);
    if (index < 0) return;
    widget.onInitialConversationOpened?.call();
    _openConversation(index);
  }

  String _shortTime(DateTime? time) {
    if (time == null) return '';
    final elapsed = DateTime.now().difference(time);
    if (elapsed.inMinutes < 1) return context.l10n.timeJustNow;
    if (elapsed.inHours < 1) {
      return context.l10n.timeShortMinutes(elapsed.inMinutes);
    }
    if (elapsed.inDays < 1) {
      return context.l10n.timeShortHours(elapsed.inHours);
    }
    return context.l10n.timeShortDays(elapsed.inDays);
  }

  Future<void> _openConversation(int index) async {
    if (index < 0 || index >= _conversations.length) return;
    final previous = _selected;
    final conversation = _conversations[index];
    if (previous != null && previous.id != conversation.id) {
      _drafts[previous.id] = _messageController.text;
      _messageController.text = _drafts[conversation.id] ?? '';
    }
    setState(() {
      _selectedIndex = index;
      _showThreadOnSmallScreen = true;
      _previewReason = null;
    });
    if (conversation.messages.isEmpty && !conversation.threadLoading) {
      await _loadThread(conversation);
    } else {
      _markRead(conversation);
    }
  }

  Future<void> _loadThread(
    _Conversation conversation, {
    String? cursor,
    bool older = false,
  }) async {
    if (conversation.threadLoading) return;
    setState(() => conversation.threadLoading = true);
    try {
      final data = await ApiClient.instance.conversationMessages(
        conversation.id,
        cursor: cursor,
      );
      final items = (data['items'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(_ChatMessage.fromJson)
          .toList();
      if (!mounted) return;
      setState(() {
        if (older) {
          conversation.messages.insertAll(0, items);
        } else {
          conversation.messages
            ..clear()
            ..addAll(items);
        }
        conversation.nextCursor = data['nextCursor'] as String?;
        conversation.error = null;
        conversation.blocked = false;
        conversation.blockedNotice = null;
        conversation.threadLoading = false;
      });
      _markRead(conversation);
      if (!older) _scrollToBottom();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        conversation.threadLoading = false;
        if (error.code == 'user_blocked') {
          conversation.blocked = true;
          conversation.blockedNotice = context.l10n.messagesConversationBlocked;
        } else {
          conversation.error = error.message;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        conversation.threadLoading = false;
        conversation.error = context.l10n.noticeCouldNotLoadConversation;
      });
    }
  }

  Future<void> _markRead(_Conversation conversation) async {
    try {
      await ApiClient.instance.readConversation(conversation.id);
      if (mounted) setState(() => conversation.unread = 0);
    } catch (_) {
      // The thread is readable even if marking it read fails.
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_messagesScrollController.hasClients) {
        _messagesScrollController.animateTo(
          _messagesScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _onRealtimeMessage() {
    final data = MessageInboxStore.instance.lastMessage.value;
    if (data == null || !mounted) return;
    final conversationId = data['conversationId'] as String?;
    if (conversationId == null) return;
    final index = _conversations.indexWhere(
      (item) => item.id == conversationId,
    );
    if (index < 0) {
      _loadConversations();
      return;
    }
    final conversation = _conversations[index];
    final body = data['body'] as String? ?? '';
    setState(() {
      conversation.lastMessageText = body;
      conversation.lastActive = 'now';
      conversation.messages.add(_ChatMessage(body, mine: false));
      if (index != _selectedIndex) conversation.unread++;
    });
    if (index == _selectedIndex) {
      _markRead(conversation);
      _scrollToBottom();
    }
  }

  String _reasonLabel(ChatSafetyReason? reason) => switch (reason) {
    ChatSafetyReason.externalContact => context.l10n.messagesNoExternalContacts,
    ChatSafetyReason.paymentDetails => context.l10n.messagesNoPaymentDetails,
    ChatSafetyReason.userReport => context.l10n.messagesConversationReported,
    null => context.l10n.messagesRejectedBySafety,
  };

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    final conversation = _selected;
    if (text.isEmpty || conversation == null || conversation.blocked) return;
    final replyTo = _replyTargets[conversation.id];
    // Preview only: the server scans and is the authority.
    final preview = checkChatMessage(text);
    setState(() => _previewReason = preview);
    try {
      final sent = await ApiClient.instance.sendMessage(
        conversation.id,
        body: text,
      );
      if (!mounted) return;
      setState(() {
        conversation.messages.add(
          _ChatMessage.fromJson(sent, replyTo: replyTo),
        );
        conversation.lastMessageText = text;
        conversation.blockedNotice = null;
        _messageController.clear();
        _drafts.remove(conversation.id);
        _replyTargets.remove(conversation.id);
        _previewReason = null;
      });
      _scrollToBottom();
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 422 && error.code == 'unsafe_content') {
        final reason = preview;
        setState(() {
          _alerts
              .putIfAbsent(conversation.id, () => <ChatSafetyReason>{})
              .add(reason ?? ChatSafetyReason.externalContact);
          conversation.blockedNotice = context.l10n.messagesMessageBlocked(
            reason == null ? error.message : _reasonLabel(reason),
          );
        });
      } else if (error.code == 'user_blocked') {
        setState(() {
          conversation.blocked = true;
          conversation.blockedNotice = context.l10n.messagesConversationBlocked;
        });
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: AppText(error.message)));
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: AppText(context.l10n.messagescouldNotSendTheMessage)),
      );
    }
  }

  Future<void> _sendOffer() async {
    final conversation = _selected;
    if (conversation == null) return;
    final offer = await showOfferDraft(
      context,
      recipientId: conversation.otherUserId,
      recipientName: conversation.name,
    );
    if (offer == null || !mounted) return;
    final offerId = offer['id'] as String?;
    if (offerId == null) return;
    try {
      final sent = await ApiClient.instance.sendMessage(
        conversation.id,
        body: offer['title'] as String? ?? 'Official offer',
        kind: 'offer',
        offerId: offerId,
      );
      if (!mounted) return;
      setState(() {
        conversation.messages.add(_ChatMessage.fromJson(sent));
        conversation.lastMessageText =
            sent['body'] as String? ?? 'Official offer';
      });
      _scrollToBottom();
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText(error.message)));
    }
  }

  Future<void> _reportConversation() async {
    final conversation = _selected;
    if (conversation == null) return;
    var reason = '';
    final report = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: AppText(context.l10n.messagesreportConversation),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(context.l10n.messagesreportASuspectedViolationHarassment),
              const SizedBox(height: 12),
              TextField(
                onChanged: (value) => reason = value,
                maxLength: 500,
                minLines: 2,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: context.l10n.messagesWhatHappenedOptional,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: AppText(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: AppText(context.l10n.messagesreport),
          ),
        ],
      ),
    );
    if (report != true || !mounted) return;
    try {
      final result = await ApiClient.instance.reportConversation(
        conversation.id,
        reason: reason.trim(),
      );
      if (!mounted) return;
      setState(
        () => _alerts
            .putIfAbsent(conversation.id, () => <ChatSafetyReason>{})
            .add(ChatSafetyReason.userReport),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText(
            context.l10n.messagesReportReference('${result['id']}'),
          ),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText(error.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText(context.l10n.messagescouldNotSubmitTheReport),
        ),
      );
    }
  }

  Future<void> _newConversation() async {
    final picked = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => const _NewConversationDialog(),
    );
    if (picked == null || !mounted) return;
    try {
      final created = await ApiClient.instance.createConversation(
        picked['id'] as String,
      );
      await _loadConversations();
      final index = _conversations.indexWhere(
        (item) => item.id == created['id'],
      );
      if (index >= 0) await _openConversation(index);
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText(error.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText(context.l10n.messagescouldNotStartTheConversation),
        ),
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
    final query = _searchController.text.trim().toLowerCase();
    final visibleConversations = <int>[
      for (var i = 0; i < _conversations.length; i++)
        if (_conversations[i].name.toLowerCase().contains(query)) i,
    ];
    final Widget? conversationStatus = _loading
        ? const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        : _error != null
        ? Padding(padding: const EdgeInsets.all(18), child: AppText(_error!))
        : _conversations.isEmpty
        ? Padding(
            padding: const EdgeInsets.all(24),
            child: Center(child: AppText(context.l10n.emptyNoConversations)),
          )
        : null;
    final showLoadMore = _conversationsNextCursor != null;

    return PageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            context.l10n.navMessages,
            style: TextStyle(
              fontSize: 28,
              color: dark ? canvas : navy,
              fontWeight: FontWeight.w800,
              fontFamily: displayFont,
              fontFamilyFallback: const ['Roboto', 'Arial'],
            ),
          ),
          const SizedBox(height: 6),
          AppText(
            context.l10n.messagespickUpWhereYourNext,
            style: TextStyle(color: dark ? orange : Colors.black54),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _selected == null ? null : _sendOffer,
                icon: const Icon(Icons.description_outlined),
                label: AppText(context.l10n.messagesofficialOffer),
              ),
              if (widget.onWorkspace != null)
                OutlinedButton.icon(
                  onPressed: widget.onWorkspace,
                  icon: const Icon(Icons.work_outline),
                  label: AppText(context.l10n.messagesprojectWorkspace),
                ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 490,
            child: GlassSurface(
              radius: 18,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 620;
                  final showList = !compact || !_showThreadOnSmallScreen;
                  return Row(
                    children: [
                      if (showList)
                        SizedBox(
                          width: compact ? constraints.maxWidth : 280,
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  16,
                                  8,
                                  16,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _searchController,
                                        onChanged: refreshSearch,
                                        decoration: InputDecoration(
                                          prefixIcon: const Icon(Icons.search),
                                          hintText: context
                                              .l10n
                                              .messagesSearchMessages,
                                          border: const OutlineInputBorder(
                                            borderSide: BorderSide.none,
                                          ),
                                          filled: true,
                                          fillColor: field,
                                        ),
                                      ),
                                    ),
                                    IconButton.filledTonal(
                                      onPressed: _newConversation,
                                      tooltip:
                                          context.l10n.messagesnewConversation,
                                      icon: const Icon(
                                        Icons.add_comment_outlined,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: ListView.builder(
                                  padding: EdgeInsets.zero,
                                  itemCount:
                                      (conversationStatus == null ? 0 : 1) +
                                      visibleConversations.length +
                                      (showLoadMore ? 1 : 0),
                                  itemBuilder: (context, index) {
                                    if (conversationStatus != null &&
                                        index == 0) {
                                      return conversationStatus;
                                    }
                                    final position =
                                        index -
                                        (conversationStatus == null ? 0 : 1);
                                    if (position >=
                                        visibleConversations.length) {
                                      return Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: TextButton(
                                          onPressed: _loadingMoreConversations
                                              ? null
                                              : () => _loadConversations(
                                                  cursor:
                                                      _conversationsNextCursor,
                                                  append: true,
                                                ),
                                          child: AppText(
                                            _loadingMoreConversations
                                                ? 'Loading...'
                                                : 'Load more conversations',
                                          ),
                                        ),
                                      );
                                    }
                                    final i = visibleConversations[position];
                                    return _ConversationTile(
                                      conversation: _conversations[i],
                                      selected: i == _selectedIndex,
                                      dark: dark,
                                      onTap: () => _openConversation(i),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (!compact)
                        VerticalDivider(
                          width: 1,
                          color: dark ? Colors.white24 : null,
                        ),
                      if ((!compact || _showThreadOnSmallScreen) &&
                          _selected != null)
                        Expanded(
                          child: _ChatThread(
                            key: ValueKey(_selected!.id),
                            conversation: _selected!,
                            dark: dark,
                            panel: panel,
                            field: field,
                            controller: _messageController,
                            composerFocus: _composerFocus,
                            replyTarget: _replyTargets[_selected!.id],
                            onReply: _replyTo,
                            onCancelReply: _cancelReply,
                            onReact: _reactTo,
                            scrollController: _messagesScrollController,
                            showBack: compact,
                            onBack: () => setState(
                              () => _showThreadOnSmallScreen = false,
                            ),
                            onSend: _sendMessage,
                            onReport: _reportConversation,
                            onLoadOlder: () => _loadThread(
                              _selected!,
                              cursor: _selected!.nextCursor,
                              older: true,
                            ),
                            hasAlert:
                                _alerts[_selected!.id]?.isNotEmpty ?? false,
                            previewReason: _previewReason,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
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
      title: Text(
        conversation.name,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          fontFamily: displayFont,
          fontFamilyFallback: ['Roboto', 'Arial'],
        ),
      ),
      subtitle: AppText(
        conversation.preview,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 11),
      ),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          AppText(
            conversation.lastActive,
            style: TextStyle(
              fontSize: 10,
              color: dark ? orange : Colors.black45,
            ),
          ),
          if (conversation.unread > 0)
            Container(
              margin: const EdgeInsets.only(top: 3),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: orange,
                borderRadius: BorderRadius.circular(9),
              ),
              child: AppText(
                '${conversation.unread}',
                style: const TextStyle(fontSize: 10, color: Colors.white),
              ),
            ),
        ],
      ),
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
    required this.onLoadOlder,
    required this.hasAlert,
    required this.previewReason,
    required this.composerFocus,
    required this.replyTarget,
    required this.onReply,
    required this.onCancelReply,
    required this.onReact,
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
  final VoidCallback onLoadOlder;
  final bool hasAlert;
  final ChatSafetyReason? previewReason;
  final FocusNode composerFocus;
  final _ChatMessage? replyTarget;
  final ValueChanged<_ChatMessage> onReply;
  final VoidCallback onCancelReply;
  final void Function(_ChatMessage message, String emoji) onReact;

  @override
  Widget build(BuildContext context) {
    final blocked = conversation.blocked;
    final hasOlder = conversation.nextCursor != null;
    return Column(
      children: [
        ListTile(
          leading: showBack
              ? IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: onBack,
                  icon: Icon(Icons.arrow_back, color: dark ? sky : navy),
                )
              : Avatar(initials: conversation.initials, size: 42),
          title: Text(
            conversation.name,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontFamily: displayFont,
              fontFamilyFallback: const ['Roboto', 'Arial'],
              color: dark ? canvas : navy,
            ),
          ),
          subtitle: AppText(
            blocked
                ? 'Conversation unavailable'
                : 'Private Workfolio conversation',
            style: TextStyle(color: blocked ? orange : (dark ? orange : null)),
          ),
          trailing: IconButton(
            onPressed: onReport,
            tooltip: context.l10n.messagesreportConversation,
            icon: const Icon(Icons.flag_outlined),
          ),
        ),
        Divider(height: 1, color: dark ? Colors.white24 : null),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Row(
            children: [
              Icon(
                blocked || hasAlert
                    ? Icons.warning_amber_rounded
                    : Icons.lock_outline,
                color: blocked || hasAlert ? orange : (dark ? sky : navy),
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppText(
                  blocked
                      ? context.l10n.messagesUnavailableConversation
                      : hasAlert
                      ? context.l10n.messagesSafetyAlertRecorded
                      : context.l10n.messagesKeepChatsPrivate,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: blocked || hasAlert ? orange : null,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (conversation.blockedNotice != null)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 6),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: orange.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: orange.withValues(alpha: .5)),
            ),
            child: Row(
              children: [
                const Icon(Icons.gpp_bad_outlined, color: orange, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: AppText(
                    conversation.blockedNotice!,
                    style: const TextStyle(fontSize: 12, color: orange),
                  ),
                ),
              ],
            ),
          ),
        if (previewReason != null)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 6),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: AppText(
              context.l10n.messagespreviewThisLooksLikeIt,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        Expanded(
          child: conversation.threadLoading && conversation.messages.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : conversation.error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: AppText(conversation.error!),
                  ),
                )
              : ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.all(18),
                  itemCount: conversation.messages.length + (hasOlder ? 1 : 0),
                  itemBuilder: (context, index) {
                    final offset = hasOlder ? 1 : 0;
                    if (hasOlder && index == 0) {
                      return Center(
                        child: TextButton(
                          onPressed: conversation.threadLoading
                              ? null
                              : onLoadOlder,
                          child: AppText(
                            conversation.threadLoading
                                ? 'Loading...'
                                : 'Load earlier messages',
                          ),
                        ),
                      );
                    }
                    final messageIndex = index - offset;
                    final message = conversation.messages[messageIndex];
                    return _MessageRow(
                      message: message,
                      sender: conversation.name,
                      index: messageIndex,
                      onReply: () => onReply(message),
                      onReact: (emoji) => onReact(message, emoji),
                    );
                  },
                ),
        ),
        if (replyTarget != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(13, 0, 13, 0),
            child: _ReplyPreview(
              key: const ValueKey('chat-reply-preview'),
              author: replyTarget!.mine
                  ? context.l10n.chatYou
                  : conversation.name,
              text: replyTarget!.text,
              onCancel: onCancelReply,
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: composerFocus,
                  enabled: !blocked,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  decoration: InputDecoration(
                    hintText: blocked
                        ? 'Conversation unavailable'
                        : context.l10n.messagesWriteMessage,
                    filled: true,
                    fillColor: field,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 17),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: blocked ? null : onSend,
                tooltip: context.l10n.sendMessage,
                icon: const Icon(Icons.send_rounded),
                style: IconButton.styleFrom(
                  backgroundColor: dark ? sky : navy,
                  foregroundColor: dark
                      ? const Color(0xff101722)
                      : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NewConversationDialog extends StatefulWidget {
  const _NewConversationDialog();

  @override
  State<_NewConversationDialog> createState() => _NewConversationDialogState();
}

class _NewConversationDialogState extends State<_NewConversationDialog> {
  final _search = TextEditingController();
  List<Map<String, dynamic>> _results = const [];
  bool _loading = true;
  String? _error;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _runSearch();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _runSearch() async {
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ApiClient.instance.search(
        q: _search.text.trim(),
        category: 'professionals',
      );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _results = (data['professionals'] as List<dynamic>? ?? const [])
            .cast<Map<String, dynamic>>();
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _error = context.l10n.noticeCouldNotSearchPeople;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: AppText(context.l10n.messagesnewConversation),
    content: SizedBox(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _search,
            autofocus: true,
            onSubmitted: (_) => _runSearch(),
            decoration: InputDecoration(
              hintText: context.l10n.messagesSearchPeople,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                tooltip: context.l10n.navSearch,
                onPressed: _runSearch,
                icon: const Icon(Icons.arrow_forward),
              ),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(18),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            Padding(padding: const EdgeInsets.all(8), child: AppText(_error!))
          else if (_results.isEmpty)
            Padding(
              padding: const EdgeInsets.all(8),
              child: AppText(context.l10n.emptyNoPeople),
            )
          else
            SizedBox(
              height: 280,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _results.length,
                itemBuilder: (context, index) => _resultTile(_results[index]),
              ),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: AppText(context.l10n.commonCancel),
      ),
    ],
  );

  Widget _resultTile(Map<String, dynamic> item) {
    final person = item['user'] as Map<String, dynamic>? ?? const {};
    final profile = item['profile'] as Map<String, dynamic>? ?? const {};
    final id = person['id'] as String? ?? '';
    final name = person['name'] as String? ?? 'Workfolio user';
    return ListTile(
      leading: Avatar(initials: _initialsOf(name), size: 38),
      title: AppText(name),
      subtitle: AppText(profile['headline'] as String? ?? ''),
      onTap: id.isEmpty
          ? null
          : () => Navigator.pop(context, {'id': id, 'name': name}),
    );
  }
}

String _initialsOf(String name) {
  final initials = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();
  return initials.isEmpty ? 'WF' : initials;
}

const _messageReactions = ['👍', '❤️', '😂', '😮', '😢', '👏'];

String _reactionLabel(BuildContext context, String emoji) => switch (emoji) {
  '👍' => context.l10n.enumLike,
  '❤️' => context.l10n.enumLove,
  '😂' => context.l10n.enumLaugh,
  '😮' => context.l10n.chatReactionWow,
  '😢' => context.l10n.chatReactionSad,
  '👏' => context.l10n.chatReactionApplause,
  _ => emoji,
};

class _MessageRow extends StatelessWidget {
  const _MessageRow({
    required this.message,
    required this.sender,
    required this.index,
    required this.onReply,
    required this.onReact,
  });

  final _ChatMessage message;
  final String sender;
  final int index;
  final VoidCallback onReply;
  final ValueChanged<String> onReact;

  @override
  Widget build(BuildContext context) {
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PopupMenuButton<String>(
          key: ValueKey('chat-react-$index'),
          tooltip: context.l10n.chatReactToMessage,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 156),
          icon: const Icon(Icons.add_reaction_outlined, size: 20),
          onSelected: onReact,
          itemBuilder: (_) => [
            for (final emoji in _messageReactions)
              PopupMenuItem(
                value: emoji,
                child: Row(
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 12),
                    Expanded(child: AppText(_reactionLabel(context, emoji))),
                    if (message.reaction == emoji)
                      const Icon(Icons.check, size: 16),
                  ],
                ),
              ),
          ],
        ),
        IconButton(
          key: ValueKey('chat-reply-$index'),
          tooltip: context.l10n.chatReplyToMessage,
          onPressed: onReply,
          icon: const Icon(Icons.reply_rounded, size: 20),
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          padding: EdgeInsets.zero,
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: message.mine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (message.mine) actions,
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: message.mine
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Bubble(
                  message.text,
                  message.mine,
                  kind: message.kind,
                  replyAuthor: message.replyTo == null
                      ? null
                      : (message.replyTo!.mine ? context.l10n.chatYou : sender),
                  replyText: message.replyTo?.text,
                ),
                if (message.reaction != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: ActionChip(
                      key: ValueKey('chat-reaction-$index'),
                      tooltip: context.l10n.chatRemoveReaction,
                      label: Text(
                        context.l10n.chatReactionCount(message.reaction!, 1),
                      ),
                      onPressed: () => onReact(message.reaction!),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                    ),
                  ),
              ],
            ),
          ),
          if (!message.mine) actions,
        ],
      ),
    );
  }
}

class _ReplyPreview extends StatelessWidget {
  const _ReplyPreview({
    super.key,
    required this.author,
    required this.text,
    this.onCancel,
  });

  final String author;
  final String text;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = dark ? sky : navy;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: .10),
        border: Border(left: BorderSide(color: accent, width: 3)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AppText(
                  onCancel == null ? author : context.l10n.replyingTo(author),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
                AppText(
                  text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          if (onCancel != null)
            IconButton(
              tooltip: context.l10n.cancelReply,
              onPressed: onCancel,
              icon: const Icon(Icons.close, size: 18),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    );
  }
}

class Bubble extends StatelessWidget {
  const Bubble(
    this.text,
    this.mine, {
    super.key,
    this.kind = 'text',
    this.replyAuthor,
    this.replyText,
  });

  final String text;
  final bool mine;
  final String kind;
  final String? replyAuthor;
  final String? replyText;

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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (kind == 'offer') ...[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.description_outlined,
                  size: 14,
                  color: dark ? sky : navy,
                ),
                const SizedBox(width: 4),
                AppText(
                  context.l10n.messagesofficialOffer,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: dark ? sky : navy,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
          ],
          if (replyText != null) ...[
            SizedBox(
              width: 280,
              child: _ReplyPreview(
                author: replyAuthor ?? context.l10n.message,
                text: replyText!,
              ),
            ),
            const SizedBox(height: 7),
          ],
          AppText(
            text,
            style: TextStyle(height: 1.45, color: dark ? canvas : ink),
          ),
        ],
      ),
    );
  }
}
