import 'package:flutter/material.dart';
import '../../widgets/campusmart_drawer.dart';

import '../../core/theme/app_colors.dart';
import '../../data/auth_store.dart';
import '../../data/chat_store.dart';
import '../../widgets/unread_messages_badge.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key, this.conversationId});
  final String? conversationId;

  @override
  Widget build(BuildContext context) {
    final id = conversationId;
    if (id != null) return _ConversationPage(conversationId: id);

    return Scaffold(
      drawer: const CampusMartDrawer(activePage: CampusMartPage.messages),
      appBar: AppBar(title: const Text('Messages')),
      body: AnimatedBuilder(
        animation: ChatStore.instance,
        builder: (context, _) {
          final chats = ChatStore.instance.forAccount(AuthStore.instance.email);
          if (chats.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.chat_bubble_outline,
                        size: 48, color: AppColors.primary),
                    SizedBox(height: 14),
                    Text('No conversations yet',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    SizedBox(height: 8),
                    Text('Open an item and message the seller to start a conversation.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.muted)),
                  ],
                ),
              ),
            );
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 740),
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: chats.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final chat = chats[index];
                  final isBuyer = AuthStore.instance.email == chat.buyerId;
                  final otherName = isBuyer ? chat.sellerName : chat.buyerName;
                  final unread = ChatStore.instance.unreadForThread(
                      chat, AuthStore.instance.email);
                  final preview = chat.messages.isEmpty
                      ? 'Start a conversation'
                      : chat.messages.last.text;
                  return Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(13),
                    child: InkWell(
                      onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) =>
                            MessagesScreen(conversationId: chat.id))),
                      borderRadius: BorderRadius.circular(13),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(children: [
                          CircleAvatar(
                            backgroundColor: AppColors.lightGreen,
                            child: Text(otherName.isEmpty ? '?' : otherName[0].toUpperCase(),
                              style: const TextStyle(color: AppColors.primary,
                                  fontWeight: FontWeight.w700)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(otherName,
                                  maxLines: 1, overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 3),
                              Text(chat.itemName,
                                  style: const TextStyle(
                                      color: AppColors.primary, fontSize: 12)),
                              const SizedBox(height: 4),
                              Text(preview, maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: AppColors.muted, fontSize: 12)),
                            ],
                          )),
                          if (unread > 0) ...[
                            UnreadMessagesBadge(count: unread),
                            const SizedBox(width: 8),
                          ],
                          const Icon(Icons.chevron_right,
                              color: AppColors.muted),
                        ]),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ConversationPage extends StatefulWidget {
  const _ConversationPage({required this.conversationId});
  final String conversationId;

  @override
  State<_ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<_ConversationPage> {
  final _message = TextEditingController();
  final _scroll = ScrollController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ChatStore.instance.markRead(widget.conversationId);
      }
    });
  }

  @override
  void dispose() {
    _message.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _message.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    final saved = await ChatStore.instance.send(
      widget.conversationId,
      text,
      TimeOfDay.now().format(context),
    );
    if (!mounted) return;
    setState(() => _sending = false);
    if (saved) {
      _message.clear();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to save your message.')),
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Messages')),
    body: AnimatedBuilder(
      animation: ChatStore.instance,
      builder: (context, _) {
        final chat = ChatStore.instance.find(widget.conversationId);
        final currentUser = AuthStore.instance.email;
        if (chat == null || (chat.buyerId != currentUser &&
            chat.sellerId != currentUser)) {
          return const Center(child: Text('Conversation unavailable.'));
        }
        final otherName = currentUser == chat.buyerId
            ? chat.sellerName : chat.buyerName;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 14),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                ),
                child: Row(children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.lightGreen,
                    child: Text(otherName.isEmpty ? '?' : otherName[0].toUpperCase(),
                        style: const TextStyle(color: AppColors.primary)),
                  ),
                  const SizedBox(width: 11),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(otherName,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(chat.itemName,
                          style: const TextStyle(color: AppColors.muted,
                              fontSize: 12)),
                    ],
                  )),
                ]),
              ),
              Expanded(
                child: ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                  itemCount: chat.messages.length,
                  itemBuilder: (context, index) {
                    final message = chat.messages[index];
                    return _Bubble(
                      message: message,
                      mine: message.senderId == currentUser,
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 13),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Row(children: [
                  Expanded(child: TextField(
                    controller: _message,
                    minLines: 1,
                    maxLines: 3,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: const InputDecoration(
                        hintText: 'Type a message...'),
                  )),
                  const SizedBox(width: 9),
                  SizedBox(width: 46, height: 46,
                    child: IconButton.filled(
                      onPressed: _sending ? null : _send,
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.send_rounded, size: 19),
                    ),
                  ),
                ]),
              ),
            ]),
          ),
        );
      },
    ),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.mine});
  final ConversationMessage message;
  final bool mine;

  @override
  Widget build(BuildContext context) => Align(
    alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 290),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      decoration: BoxDecoration(
        color: mine ? AppColors.lightGreen : Colors.white,
        border: Border.all(color: mine ? AppColors.lightGreen : AppColors.border),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(message.text,
              style: const TextStyle(fontSize: 13, height: 1.3)),
          const SizedBox(height: 7),
          Text(message.time,
              style: const TextStyle(fontSize: 10, color: AppColors.muted)),
        ],
      ),
    ),
  );
}
