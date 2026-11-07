import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../data/sample_data.dart';
import '../../models/chat_message.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});
  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final controller = TextEditingController();
  final messages = List<ChatMessage>.of(sampleMessages);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void send() {
    final value = controller.text.trim();
    if (value.isEmpty) return;
    setState(() => messages.add(ChatMessage(text: value, time: 'Now', isMe: true)));
    controller.clear();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Messages')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Column(children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
            decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: AppColors.border))),
            child: const Row(children: [
              CircleAvatar(backgroundColor: AppColors.lightGreen, foregroundColor: AppColors.primary, child: Text('K')),
              SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Kyle', style: TextStyle(fontWeight: FontWeight.w700)),
                Text('P.E. Uniform', style: TextStyle(fontSize: 12, color: AppColors.muted)),
              ]),
            ]),
          ),
          Expanded(child: ListView.builder(
            padding: const EdgeInsets.all(18),
            itemCount: messages.length,
            itemBuilder: (context, index) => _Bubble(message: messages[index]),
          )),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
            decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.border))),
            child: Row(children: [
              Expanded(child: TextField(controller: controller, onSubmitted: (_) => send(), decoration: const InputDecoration(hintText: 'Type a message...'))),
              const SizedBox(width: 9),
              IconButton.filled(
                onPressed: send,
                style: IconButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, minimumSize: const Size(48, 48)),
                icon: const Icon(Icons.send_rounded, size: 19),
              ),
            ]),
          ),
        ]),
      ),
    ),
  );
}

class _Bubble extends StatelessWidget {
  final ChatMessage message;
  const _Bubble({required this.message});
  @override
  Widget build(BuildContext context) => Align(
    alignment: message.isMe ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 310),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: message.isMe
          ? AppColors.primary
          : Colors.white,
        border: Border.all(color: message.isMe ? AppColors.lightGreen : AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(
          message.text,
          style: TextStyle(
            color: message.isMe
                ? Colors.white70
                : AppColors.muted,
          ),
        ),
        const SizedBox(height: 5),
        Text(message.time, style: const TextStyle(fontSize: 10, color: AppColors.muted)),
      ]),
    ),
  );
}
