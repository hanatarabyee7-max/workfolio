import 'package:flutter/material.dart';
import '../navigation/history_routes.dart';

import '../widgets/common.dart';
import '../data/chat_safety.dart';
import '../data/preview_social_store.dart';
import 'project_workspace_screen.dart';

class _Conversation {
  _Conversation({
    required this.name,
    required this.initials,
    required this.lastActive,
    required this.messages,
  });

  final String name;
  final String initials;
  final String lastActive;
  final List<_ChatMessage> messages;

  String get preview =>
      messages.isEmpty ? 'Start a conversation' : messages.last.text;
}

class _ChatMessage {
  _ChatMessage(this.text, {required this.mine, this.replyTo});
  final String text;
  final bool mine;
  final _ChatMessage? replyTo;
  String? reaction;
}

const _messageReactions = <String, String>{
  '👍': 'Like',
  '❤️': 'Love',
  '😂': 'Laugh',
  '😮': 'Wow',
  '😢': 'Sad',
  '👏': 'Applause',
};

class MessagesPage extends StatefulWidget {
  const MessagesPage({
    super.key, this.onWorkspace, this.initialThread, this.onThreadChanged,
  });
  final int? initialThread;
  final ValueChanged<int?>? onThreadChanged;
  final VoidCallback? onWorkspace;

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage>
    with SearchRefresh<MessagesPage> {
  final _searchController = TextEditingController();
  final _messageController = TextEditingController();
  final _messagesScrollController = ScrollController();
  final _composerFocus = FocusNode();
  final _replyTargets = <int, _ChatMessage>{};
  final _drafts = <int, String>{};
  late final List<_Conversation> _conversations = [
    _Conversation(
      name: 'Mariam Hassan',
      initials: 'MK',
      lastActive: '2m',
      messages: [
        _ChatMessage(
          'Hi Hanna! I saw your latest project in the feed. I’d love to hear more about the product you’re working on.',
          mine: false,
        ),
        _ChatMessage(
          'Hey Mariam! Thanks for reaching out. I’m looking for someone to help with a few screens and a small design system.',
          mine: true,
        ),
        _ChatMessage(
          'That sounds right up my alley ✨ Want to send over a little more detail?',
          mine: false,
        ),
      ],
    ),
    _Conversation(
      name: 'Omar Samir',
      initials: 'OS',
      lastActive: '1h',
      messages: [
        _ChatMessage('Thanks for sharing the brief.', mine: false),
        _ChatMessage('Of course! Let me know what you think.', mine: true),
      ],
    ),
    _Conversation(
      name: 'Layla Nabil',
      initials: 'LN',
      lastActive: '1d',
      messages: [_ChatMessage('That sounds like a fun project!', mine: false)],
    ),
  ];
  late int _selectedIndex = _validThread(widget.initialThread) ?? 0;
  late bool _showThreadOnSmallScreen = _validThread(widget.initialThread) != null;

  int? _validThread(int? index) =>
      index != null && index >= 0 && index < _conversations.length ? index : null;

  @override
  void didUpdateWidget(covariant MessagesPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialThread == oldWidget.initialThread) return;
    final index = _validThread(widget.initialThread);
    if (index == null) {
      _showThreadOnSmallScreen = false;
      _drafts[_selectedIndex] = _messageController.text;
      _selectedIndex = 0;
      _messageController.text = _drafts[0] ?? '';
    } else {
      _selectConversation(index, report: false);
    }
  }

  void _selectConversation(int index, {bool report = true}) {
    if (index != _selectedIndex) {
      _drafts[_selectedIndex] = _messageController.text;
      _messageController.text = _drafts[index] ?? '';
    }
    setState(() {
      _selectedIndex = index;
      _showThreadOnSmallScreen = true;
    });
    if (report) widget.onThreadChanged?.call(index);
  }

  void _closeThread() {
    setState(() => _showThreadOnSmallScreen = false);
    widget.onThreadChanged?.call(null);
  }

  void _replyTo(_ChatMessage message) {
    setState(() => _replyTargets[_selectedIndex] = message);
    _composerFocus.requestFocus();
  }

  void _cancelReply() {
    setState(() => _replyTargets.remove(_selectedIndex));
  }

  void _reactTo(_ChatMessage message, String emoji) {
    setState(() => message.reaction = message.reaction == emoji ? null : emoji);
  }

  // The local preview stores only alert categories, not flagged contact data.
  final _alerts = <int, Set<ChatSafetyReason>>{};
  void _flag(ChatSafetyReason reason) {
    setState(() => (_alerts[_selectedIndex] ??= {}).add(reason));
  }

  Future<void> _reportConversation() async {
    final selected = _selectedIndex;
    final report = await showHistoryDialog<bool>(
      historyName: 'report-conversation',
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('Report conversation'),
        content: const AppText(
          'Report a suspected violation, harassment, payment issue, or project dispute. In the live service, authorized Support staff may review relevant messages only after receiving the report. This preview does not send messages or reports to staff.',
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
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: AppText(
              'Report alert created locally. No report was sent to Support in this preview.',
            ),
          ),
        );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _messageController.dispose();
    _composerFocus.dispose();
    _messagesScrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (PreviewSocialStore.instance.isBlocked(_conversations[_selectedIndex].name)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: AppText('Unblock this user before sending a message.')),
      );
      return;
    }
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    final reason = checkChatMessage(text);
    if (reason != null) {
      _flag(reason);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: AppText(
            'Message blocked. Remove external contact or bank/payment details and use Workfolio’s approved forms. A local safety alert was generated.',
          ),
        ),
      );
      return;
    }
    setState(() {
      _conversations[_selectedIndex].messages.add(
        _ChatMessage(
          text,
          mine: true,
          replyTo: _replyTargets.remove(_selectedIndex),
        ),
      );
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
  }

  @override
  Widget build(BuildContext context) {
    registerHistoryReplayer(context, 'official-offer-draft', (payload) =>
        showOfferDraft(context, payload as String));
    final dark = Theme.of(context).brightness == Brightness.dark;
    final panel = dark
        ? const Color(0xff182536).withValues(alpha: .72)
        : Colors.white.withValues(alpha: .58);
    final field = dark
        ? const Color(0xff202b3a).withValues(alpha: .62)
        : Colors.white.withValues(alpha: .25);

    return PageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            'Messages',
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
            'Pick up where your next great collaboration starts.',
            style: TextStyle(color: dark ? orange : Colors.black54),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => showOfferDraft(
                  context,
                  _conversations[_selectedIndex].name,
                ),
                icon: const Icon(Icons.description_outlined),
                label: const AppText('Official offer draft'),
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
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 620;
                final showList = !compact || !_showThreadOnSmallScreen;
                return GlassSurface(
                  radius: 18,
                  child: Row(
                    children: [
                      if (showList)
                        Flexible(
                          child: SizedBox(
                            width: compact ? double.infinity : 280,
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: TextField(
                                    controller: _searchController,
                                    onChanged: refreshSearch,
                                    decoration: InputDecoration(
                                      prefixIcon: const Icon(Icons.search),
                                      hintText: appString(
                                        context,
                                        'Search messages',
                                      ),
                                      border: const OutlineInputBorder(
                                        borderSide: BorderSide.none,
                                      ),
                                      filled: true,
                                      fillColor: field,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: ListView(
                                    padding: EdgeInsets.zero,
                                    children: [
                                      for (
                                        var i = 0;
                                        i < _conversations.length;
                                        i++
                                      )
                                        if (_conversations[i].name
                                            .toLowerCase()
                                            .contains(
                                              _searchController.text
                                                  .trim()
                                                  .toLowerCase(),
                                            ))
                                          _ConversationTile(
                                            conversation: _conversations[i],
                                            selected: i == _selectedIndex,
                                            dark: dark,
                                            onTap: () => _selectConversation(i),
                                          ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (!compact)
                        VerticalDivider(
                          width: 1,
                          color: dark ? Colors.white24 : null,
                        ),
                      if (!compact || _showThreadOnSmallScreen)
                        Expanded(
                          child: _ChatThread(
                            key: ValueKey(_selectedIndex),
                            conversation: _conversations[_selectedIndex],
                            dark: dark,
                            panel: panel,
                            field: field,
                            controller: _messageController,
                            composerFocus: _composerFocus,
                            replyTarget: _replyTargets[_selectedIndex],
                            onReply: _replyTo,
                            onCancelReply: _cancelReply,
                            onReact: _reactTo,
                            scrollController: _messagesScrollController,
                            showBack: compact,
                            onBack: _closeThread,
                            onSend: _sendMessage,
                            onReport: _reportConversation,
                            hasAlert:
                                _alerts[_selectedIndex]?.isNotEmpty ?? false,
                          ),
                        ),
                    ],
                  ),
                );
              },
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
      trailing: AppText(
        conversation.lastActive,
        style: TextStyle(fontSize: 10, color: dark ? orange : Colors.black45),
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
    required this.hasAlert,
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
  final bool hasAlert;
  final FocusNode composerFocus;
  final _ChatMessage? replyTarget;
  final ValueChanged<_ChatMessage> onReply;
  final VoidCallback onCancelReply;
  final void Function(_ChatMessage message, String emoji) onReact;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ListTile(
        leading: showBack
            ? IconButton(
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
        trailing: IconButton(
          onPressed: onReport,
          tooltip: 'Report conversation',
          icon: const Icon(Icons.flag_outlined),
        ),
        subtitle: AppText(
          'Typically replies within a few hours',
          style: TextStyle(color: dark ? orange : null),
        ),
      ),
      Divider(height: 1, color: dark ? Colors.white24 : null),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Row(
          children: [
            Icon(
              hasAlert ? Icons.warning_amber_rounded : Icons.lock_outline,
              color: hasAlert ? orange : (dark ? sky : navy),
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppText(
                hasAlert
                    ? 'Safety alert recorded in this preview. No staff access is enabled.'
                    : 'Keep chats private: do not share contact, phone or bank details.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: hasAlert ? orange : null),
              ),
            ),
          ],
        ),
      ),
      Expanded(
        child: ListView.builder(
          controller: scrollController,
          padding: const EdgeInsets.all(18),
          itemCount: conversation.messages.length,
          itemBuilder: (context, index) {
            final message = conversation.messages[index];
            return _MessageRow(
              message: message,
              sender: conversation.name,
              index: index,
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
            author: replyTarget!.mine ? 'You' : conversation.name,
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
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: appString(context, 'Write a message...'),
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
              onPressed: onSend,
              tooltip: appString(context, 'Send message'),
              icon: const Icon(Icons.send_rounded),
              style: IconButton.styleFrom(
                backgroundColor: dark ? sky : navy,
                foregroundColor: dark ? const Color(0xff101722) : Colors.white,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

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
          tooltip: 'React to message',
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 156),
          icon: const Icon(Icons.add_reaction_outlined, size: 20),
          onSelected: onReact,
          itemBuilder: (_) => [
            for (final reaction in _messageReactions.entries)
              PopupMenuItem(
                value: reaction.key,
                child: Row(
                  children: [
                    Text(reaction.key, style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 12),
                    Expanded(child: AppText(reaction.value)),
                    if (message.reaction == reaction.key)
                      const Icon(Icons.check, size: 16),
                  ],
                ),
              ),
          ],
        ),
        IconButton(
          key: ValueKey('chat-reply-$index'),
          tooltip: 'Reply to message',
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
                  replyAuthor: message.replyTo == null
                      ? null
                      : (message.replyTo!.mine ? 'You' : sender),
                  replyText: message.replyTo?.text,
                ),
                if (message.reaction != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: ActionChip(
                      key: ValueKey('chat-reaction-$index'),
                      tooltip: 'Remove reaction',
                      label: Text('${message.reaction} 1'),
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
                  onCancel == null ? author : 'Replying to $author',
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
              tooltip: 'Cancel reply',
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
    this.replyAuthor,
    this.replyText,
  });
  final String text;
  final bool mine;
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
          if (replyText != null) ...[
            SizedBox(
              width: 280,
              child: _ReplyPreview(
                author: replyAuthor ?? 'Message',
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
