import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/colors.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../models/message.dart';
import '../models/user.dart' show UserModel;

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  List<Message> _inbox = [];
  List<Message> _sent = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _loadMessages();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    final auth = context.read<AuthService>();
    final user = auth.currentUser;
    if (user == null) return;

    final db = DatabaseService.instance;
    final inbox = await db.getMessagesForUser(user.id!);
    final sent = await db.getSentMessages(user.id!);

    if (!mounted) return;
    setState(() {
      _inbox = inbox;
      _sent = sent;
      _loading = false;
    });
  }

  void _composeMessage() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => const _ComposeMessageSheet(),
    ).then((_) => _loadMessages());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.gray500,
          indicatorColor: AppColors.primary,
          tabs: [
            Tab(text: 'Boîte de réception (${_inbox.length})'),
            Tab(text: 'Envoyés (${_sent.length})'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _composeMessage,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.edit, color: AppColors.white),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabCtrl,
              children: [
                _buildMessageList(_inbox, isInbox: true),
                _buildMessageList(_sent, isInbox: false),
              ],
            ),
    );
  }

  Widget _buildMessageList(List<Message> messages, {required bool isInbox}) {
    if (messages.isEmpty) {
      return const Center(child: Text('Aucun message', style: TextStyle(color: AppColors.textSecondary)));
    }
    return RefreshIndicator(
      onRefresh: _loadMessages,
      child: ListView.builder(
        itemCount: messages.length,
        itemBuilder: (ctx, i) {
          final m = messages[i];
          final displayName = isInbox
              ? (m.senderName ?? 'Inconnu')
              : (m.receiverName ?? 'Inconnu');
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: (isInbox ? AppColors.primary : AppColors.info).withValues(alpha: 0.1),
                child: Icon(isInbox ? Icons.inbox : Icons.send, color: isInbox ? AppColors.primary : AppColors.info),
              ),
              title: Text(m.subject ?? 'Sans sujet', style: TextStyle(fontWeight: m.isRead ? FontWeight.w400 : FontWeight.w700)),
              subtitle: Text(
                '${isInbox ? '' : 'À: '}$displayName',
                style: const TextStyle(fontSize: 12),
              ),
              trailing: m.isRead ? null : Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
              onTap: () => _showMessageDetail(m),
            ),
          );
        },
      ),
    );
  }

  void _showMessageDetail(Message m) async {
    if (!m.isRead) {
      await DatabaseService.instance.markMessageAsRead(m.id!);
      _loadMessages();
    }

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(m.subject ?? 'Message', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('De: ${m.senderName ?? 'Inconnu'}', style: const TextStyle(color: AppColors.textSecondary)),
              if (m.createdAt != null) Text(m.createdAt!, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const Divider(height: 24),
              Text(m.message, style: const TextStyle(fontSize: 15, height: 1.5)),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Fermer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComposeMessageSheet extends StatefulWidget {
  const _ComposeMessageSheet();

  @override
  State<_ComposeMessageSheet> createState() => _ComposeMessageSheetState();
}

class _ComposeMessageSheetState extends State<_ComposeMessageSheet> {
  final _subjectCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  String? _receiverId;
  List<UserModel> _users = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    final all = await DatabaseService.instance.getAllUsers();
    final auth = context.read<AuthService>();
    if (!mounted) return;
    setState(() {
      _users = all.where((u) => u.id != auth.currentUser?.id).toList();
      _loading = false;
    });
  }

  Future<void> _send() async {
    if (_receiverId == null || _messageCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs'), backgroundColor: AppColors.danger),
      );
      return;
    }
    final auth = context.read<AuthService>();
    await DatabaseService.instance.insertMessage(Message(
      senderId: auth.currentUser!.id!,
      receiverId: _receiverId!,
      subject: _subjectCtrl.text.isNotEmpty ? _subjectCtrl.text : null,
      message: _messageCtrl.text,
    ));
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Message envoyé'), backgroundColor: AppColors.success),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Nouveau Message', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else ...[
              DropdownButtonFormField<String?>(
                value: _receiverId,
                decoration: const InputDecoration(labelText: 'Destinataire'),
                items: _users.map((u) => DropdownMenuItem(
                  value: u.id,
                  child: Text('${u.nom} (${u.roleLabel})'),
                )).toList(),
                onChanged: (v) => setState(() => _receiverId = v),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _subjectCtrl,
                decoration: const InputDecoration(labelText: 'Sujet'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _messageCtrl,
                decoration: const InputDecoration(labelText: 'Message'),
                maxLines: 5,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _send,
                child: const Text('Envoyer'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
