import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/message.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/property_provider.dart';
import '../themes/app_colors.dart';
import '../widgets/language_toggle_button.dart';

/// Displays real messages stored in SQLite for the active user,
/// with pull-to-refresh and quick reply support.
class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadMessages());
  }

  Future<void> _loadMessages() async {
    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    if (user != null) {
      await context.read<PropertyProvider>().loadMessages(
            userId: user.id,
            isAdmin: user.isAdmin,
          );
    }
  }

  void _showReplyDialog(ChatMessage original) {
    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) return;

    final replyCtrl = TextEditingController();
    final targetId = original.senderId == user.id ? original.receiverId : original.senderId;
    final targetName = original.senderId == user.id ? original.receiverName : original.senderName;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('رد على: $targetName'),
        content: TextField(
          controller: replyCtrl,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'اكتب ردك هنا...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () async {
              final text = replyCtrl.text.trim();
              if (text.isEmpty) return;
              await context.read<PropertyProvider>().sendMessage(
                    ChatMessage(
                      id: 0,
                      propertyId: original.propertyId,
                      propertyTitle: original.propertyTitle,
                      senderId: user.id,
                      senderName: user.name,
                      receiverId: targetId,
                      receiverName: targetName,
                      content: text,
                      createdAt: DateTime.now(),
                    ),
                  );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('إرسال'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final propProvider = context.watch<PropertyProvider>();
    final locale = context.watch<LocaleProvider>();
    final messages = propProvider.messages;
    final userId = auth.currentUser?.id;

    return Scaffold(
      backgroundColor: AppColors.beigeLight,
      appBar: AppBar(
        title: Text(locale.tr('nav_messages')),
        actions: [
          const LanguageToggleButton(),
          IconButton(
            icon: const Icon(Icons.mark_chat_read_outlined),
            tooltip: locale.tr('mark_all_read'),
            onPressed: userId == null
                ? null
                : () => propProvider.markAllMessagesRead(userId),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadMessages,
        child: messages.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 120),
                  Center(
                    child: Column(
                      children: [
                        const Icon(Icons.chat_bubble_outline_rounded, size: 60, color: AppColors.grayMedium),
                        const SizedBox(height: 12),
                        Text(locale.tr('no_messages'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 6),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Text(
                            locale.tr('no_messages_sub'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 12),
                itemCount: messages.length,
                separatorBuilder: (_, __) => const Divider(height: 1, indent: 70, endIndent: 16),
                itemBuilder: (context, index) {
                  final msg = messages[index];
                  final isMine = msg.senderId == userId;
                  final partnerName = isMine ? msg.receiverName : msg.senderName;

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    leading: CircleAvatar(
                      radius: 24,
                      backgroundColor: !msg.isRead && !isMine ? AppColors.navy : AppColors.warmBeige,
                      child: Icon(
                        isMine ? Icons.call_made_rounded : Icons.person_outline,
                        color: !msg.isRead && !isMine ? AppColors.softGold : AppColors.navy,
                      ),
                    ),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            partnerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${msg.createdAt.hour.toString().padLeft(2, '0')}:${msg.createdAt.minute.toString().padLeft(2, '0')}',
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (msg.propertyTitle.isNotEmpty)
                          Text(
                            msg.propertyTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, color: AppColors.goldDark, fontWeight: FontWeight.w600),
                          ),
                        const SizedBox(height: 2),
                        Text(
                          msg.content,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    onTap: () => _showReplyDialog(msg),
                  );
                },
              ),
      ),
    );
  }
}
