import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/chat_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/chat.dart' as model;

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ChatProvider>(context, listen: false).fetchConversations();
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Messages'),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: ext.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.lock_outline, size: 10, color: ext.success),
                  const SizedBox(width: 3),
                  Text('E2EE',
                      style: GoogleFonts.outfit(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: ext.success)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _showNewChatSheet(context, ext),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          labelColor: ext.primary,
          unselectedLabelColor: ext.textSecondary,
          indicatorColor: ext.primary,
          labelStyle: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Groups'),
            Tab(text: 'Broadcasts'),
          ],
        ),
      ),
      body: Consumer<ChatProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final conversations = provider.conversations;

          return Column(
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  style: TextStyle(color: ext.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Search messages...',
                    hintStyle: TextStyle(color: ext.textTertiary),
                    prefixIcon: Icon(Icons.search, color: ext.textTertiary),
                    filled: true,
                    fillColor: ext.surface,
                  ),
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabs,
                  children: [
                    _ChatList(conversations: conversations, ext: ext),
                    _ChatList(conversations: conversations.where((c) => c.type == 'group').toList(), ext: ext),
                    _ChatList(conversations: const [], ext: ext), // Broadcasts placeholder
                  ],
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showNewChatSheet(context, ext),
        backgroundColor: ext.primary,
        child: const Icon(Icons.chat_bubble_outline_rounded, color: Colors.white),
      ),
    );
  }

  void _showNewChatSheet(BuildContext context, AppThemeExtension ext) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ext.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('New Message',
                style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: ext.textPrimary)),
            const SizedBox(height: 16),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: ext.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.person_add_outlined, color: ext.primary),
              ),
              title: Text('Direct Message',
                  style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w600, color: ext.textPrimary)),
              subtitle: Text('Start a 1:1 conversation',
                  style: GoogleFonts.outfit(color: ext.textSecondary, fontSize: 12)),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: ext.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.group_add_outlined, color: ext.success),
              ),
              title: Text('Create Group',
                  style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w600, color: ext.textPrimary)),
              subtitle: Text('Add multiple members',
                  style: GoogleFonts.outfit(color: ext.textSecondary, fontSize: 12)),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: ext.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.campaign_outlined, color: ext.warning),
              ),
              title: Text('Broadcast',
                  style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w600, color: ext.textPrimary)),
              subtitle: Text('HR announcement channel',
                  style: GoogleFonts.outfit(color: ext.textSecondary, fontSize: 12)),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chat {
  final String name, lastMsg, time;
  final int unread;
  final bool isGroup, isOnline;
  _Chat(this.name, this.lastMsg, this.time, this.unread, this.isGroup, this.isOnline);
}

class _ChatList extends StatelessWidget {
  final List<model.Conversation> conversations;
  final AppThemeExtension ext;
  const _ChatList({required this.conversations, required this.ext});

  @override
  Widget build(BuildContext context) {
    if (conversations.isEmpty) {
      return const EmptyState(
        icon: Icons.chat_bubble_outline_rounded,
        title: 'No conversations',
        subtitle: 'Start a new conversation',
      );
    }
    return ListView.builder(
      itemCount: conversations.length,
      itemBuilder: (_, i) => GestureDetector(
        onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => ChatDetailScreen(conversation: conversations[i]))),
        child: _ChatTile(conversation: conversations[i], ext: ext),
      ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  final model.Conversation conversation;
  final AppThemeExtension ext;
  const _ChatTile({required this.conversation, required this.ext});

  @override
  Widget build(BuildContext context) {
    final lastMsg = conversation.lastMessage?.message ?? 'No messages yet';
    final time = conversation.lastMessage != null
        ? DateFormat.jm().format(conversation.lastMessage!.createdAt.toLocal())
        : '';
    final name = conversation.name ?? 'Chat ${conversation.id}';
    final isGroup = conversation.type == 'group';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: ext.background,
        border: Border(bottom: BorderSide(color: ext.border, width: 0.5)),
      ),
      child: Row(
        children: [
          Stack(
            children: [
              isGroup
                  ? Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: ext.primary.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.group_outlined,
                          color: ext.primary, size: 22),
                    )
                  : UserAvatar(name: name, size: 48),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: ext.textPrimary)),
                const SizedBox(height: 2),
                Text(lastMsg,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: ext.textSecondary)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(time,
                  style: GoogleFonts.outfit(
                      fontSize: 11,
                      color: ext.textTertiary)),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Chat Detail Screen ──────────────────────────────────────────────
class ChatDetailScreen extends StatefulWidget {
  final model.Conversation conversation;
  const ChatDetailScreen({super.key, required this.conversation});

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final _msgController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ChatProvider>(context, listen: false).fetchMessages(widget.conversation.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.conversation.name ?? 'Chat';
    final ext = Theme.of(context).extension<AppThemeExtension>()!;

    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            UserAvatar(name: name, size: 36),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: GoogleFonts.outfit(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: ext.textPrimary)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.videocam_outlined), onPressed: () {}),
          IconButton(icon: const Icon(Icons.call_outlined), onPressed: () {}),
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          // E2EE notice
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            color: ext.success.withOpacity(0.06),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock, size: 11, color: ext.success),
                const SizedBox(width: 4),
                Text(
                  'Messages are end-to-end encrypted',
                  style: GoogleFonts.outfit(fontSize: 11, color: ext.success),
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<ChatProvider>(
              builder: (context, provider, _) {
                final messages = provider.getMessages(widget.conversation.id);
                final auth = Provider.of<AuthProvider>(context, listen: false);

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (_, i) => _MessageBubble(
                    msg: messages[i],
                    isMine: messages[i].senderId == (auth.user?.userId  ?? 0),
                    ext: ext,
                  ),
                );
              },
            ),
          ),
          // Input area
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: ext.surface,
              border: Border(top: BorderSide(color: ext.border)),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(Icons.attach_file_rounded,
                      color: ext.textSecondary, size: 22),
                  onPressed: () {},
                ),
                Expanded(
                  child: TextField(
                    controller: _msgController,
                    style: TextStyle(color: ext.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Message...',
                      hintStyle: TextStyle(color: ext.textSecondary),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: ext.surfaceVariant,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () async {
                    if (_msgController.text.isNotEmpty) {
                      final success = await Provider.of<ChatProvider>(context, listen: false)
                          .sendMessage(widget.conversation.id, _msgController.text);
                      if (success) {
                        _msgController.clear();
                        _scrollController.animateTo(
                          _scrollController.position.maxScrollExtent + 100,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        );
                      }
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: ext.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.send_rounded,
                        color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final model.Message msg;
  final bool isMine;
  final AppThemeExtension ext;
  const _MessageBubble({required this.msg, required this.isMine, required this.ext});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.72),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMine ? ext.primary : ext.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMine ? 16 : 4),
            bottomRight: Radius.circular(isMine ? 4 : 16),
          ),
          border: isMine
              ? null
              : Border.all(color: ext.border),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 4,
                offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment:
              isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(msg.message,
                style: GoogleFonts.outfit(
                    fontSize: 14,
                    color: isMine ? Colors.white : ext.textPrimary,
                    height: 1.4)),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(DateFormat.jm().format(msg.createdAt.toLocal()),
                    style: GoogleFonts.outfit(
                        fontSize: 10,
                        color: isMine
                            ? Colors.white60
                            : ext.textTertiary)),
                if (isMine) ...[
                  const SizedBox(width: 4),
                  Icon(msg.isRead ? Icons.done_all_rounded : Icons.done_rounded,
                      size: 14, color: Colors.white70),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
