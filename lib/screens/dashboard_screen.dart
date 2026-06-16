import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/colors.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';

import '../models/message.dart';
import '../models/notification_model.dart';
import '../models/candidature.dart';
import '../widgets/stat_card.dart';
import '../widgets/app_drawer.dart';
import 'profile_edit_screen.dart';
import 'messages_screen.dart';
import 'videos_screen.dart';
import 'evaluations_screen.dart';
import 'admin_users_screen.dart';
import 'joueurs_screen.dart';
import 'entraineurs_screen.dart';
import 'landing_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, int> _counts = {};
  List<Message> _recentMessages = [];
  List<Candidature> _candidatures = [];
  List<AppNotification> _notifications = [];
  int _unreadCount = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final auth = context.read<AuthService>();
    final user = auth.currentUser;
    if (user == null) return;

    final db = DatabaseService.instance;
    final counts = await db.getUserCounts();
    final messages = await db.getMessagesForUser(user.id!);
    final unread = messages.where((m) => !m.isRead).length;
    final notifs = await db.getNotifications(user.id!);
    final unreadNotifs = notifs.where((n) => !n.isRead).length;

    List<Candidature> cands = [];
    if (user.userType == 'joueur') {
      final joueur = await db.getJoueurByUserId(user.id!);
      if (joueur?.id != null) {
        cands = await db.getCandidaturesForJoueur(joueur!.id!);
      }
    }

    if (!mounted) return;
    setState(() {
      _counts = counts;
      _recentMessages = messages.take(5).toList();
      _candidatures = cands;
      _notifications = notifs.take(5).toList();
      _unreadCount = unread + unreadNotifs;
      _loading = false;
    });
  }

  Color _roleBg(String role) {
    switch (role) {
      case 'admin': return AppColors.danger;
      case 'joueur': return AppColors.primary;
      case 'entraineur': return AppColors.success;
      case 'club': return AppColors.info;
      default: return AppColors.gray500;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final user = auth.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('KoraJob')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock, size: 64, color: AppColors.gray400),
              SizedBox(height: 16),
              Text('Veuillez vous connecter', style: TextStyle(color: AppColors.textSecondary)),
            ],
          ),
        ),
      );
    }

    final roleColor = _roleBg(user.userType);

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: Text('Tableau de Bord'),
        actions: [
          if (_unreadCount > 0)
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MessagesScreen())),
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
                    child: Text('$_unreadCount', style: const TextStyle(color: AppColors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            )
          else
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MessagesScreen())),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: _loading
              ? const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome Card
                    Card(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [roleColor, roleColor.withValues(alpha: 0.8)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: AppColors.white.withValues(alpha: 0.2),
                                  child: Text(
                                    user.nom.isNotEmpty ? user.nom[0].toUpperCase() : '?',
                                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.white),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Bienvenue, ${user.nom}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.white)),
                                      Text(user.roleLabel, style: TextStyle(fontSize: 14, color: AppColors.white.withValues(alpha: 0.8))),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                user.status == 'active' ? 'Compte actif' : 'Compte en attente',
                                style: const TextStyle(color: AppColors.white, fontSize: 13, fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Admin Dashboard
                    if (user.userType == 'admin') ...[
                      const Text('Statistiques', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.1,
                        children: [
                          StatCard(title: 'Total', value: '${_counts['total'] ?? 0}', icon: Icons.people, color: AppColors.info),
                          StatCard(title: 'Joueurs', value: '${_counts['joueurs'] ?? 0}', icon: Icons.person, color: AppColors.primary),
                          StatCard(title: 'Entraîneurs', value: '${_counts['entraineurs'] ?? 0}', icon: Icons.school, color: AppColors.success),
                          StatCard(title: 'Clubs', value: '${_counts['clubs'] ?? 0}', icon: Icons.business, color: AppColors.warning),
                          StatCard(title: 'En attente', value: '${_counts['pending'] ?? 0}', icon: Icons.hourglass_empty, color: AppColors.danger),
                          StatCard(title: 'Messages', value: '${_counts['messages'] ?? 0}', icon: Icons.message, color: AppColors.info),
                          StatCard(title: 'Annonces', value: '${_counts['annonces'] ?? 0}', icon: Icons.campaign, color: AppColors.accent),
                          StatCard(title: 'Candidatures', value: '${_counts['candidatures'] ?? 0}', icon: Icons.work, color: AppColors.primaryLight),
                        ],
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminUsersScreen())),
                        icon: const Icon(Icons.admin_panel_settings),
                        label: const Text('Gérer les utilisateurs'),
                      ),
                    ],

                    // Joueur Dashboard
                    if (user.userType == 'joueur') ...[
                      const Text('Mes Statistiques', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.4,
                        children: [
                          StatCard(title: 'Candidatures', value: '${_candidatures.length}', icon: Icons.work, color: AppColors.primary),
                          StatCard(title: 'Messages', value: '${_recentMessages.length}', icon: Icons.message, color: AppColors.info),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _QuickAction(
                        icon: Icons.edit,
                        title: 'Modifier mon profil',
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileEditScreen())),
                      ),
                      _QuickAction(
                        icon: Icons.video_library,
                        title: 'Gérer mes vidéos',
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VideosScreen())),
                      ),
                      _QuickAction(
                        icon: Icons.work,
                        title: 'Voir mes candidatures',
                        onTap: () => _showCandidatures(),
                      ),
                      _QuickAction(
                        icon: Icons.message,
                        title: 'Messagerie',
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MessagesScreen())),
                      ),
                      _QuickAction(
                        icon: Icons.search,
                        title: 'Parcourir les annonces',
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const JoueursScreen())),
                      ),
                    ],

                    // Entraineur Dashboard
                    if (user.userType == 'entraineur') ...[
                      const Text('Actions rapides', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      _QuickAction(
                        icon: Icons.edit,
                        title: 'Modifier mon profil',
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileEditScreen())),
                      ),
                      _QuickAction(
                        icon: Icons.star,
                        title: 'Évaluer des joueurs',
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EvaluationsScreen())),
                      ),
                      _QuickAction(
                        icon: Icons.message,
                        title: 'Messagerie',
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MessagesScreen())),
                      ),
                      _QuickAction(
                        icon: Icons.people,
                        title: 'Voir les joueurs',
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const JoueursScreen())),
                      ),
                    ],

                    // Club Dashboard
                    if (user.userType == 'club') ...[
                      const Text('Actions rapides', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      _QuickAction(
                        icon: Icons.edit,
                        title: 'Modifier mon profil',
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileEditScreen())),
                      ),
                      _QuickAction(
                        icon: Icons.people,
                        title: 'Rechercher des joueurs',
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const JoueursScreen())),
                      ),
                      _QuickAction(
                        icon: Icons.school,
                        title: 'Voir les entraîneurs',
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EntraineursScreen())),
                      ),
                      _QuickAction(
                        icon: Icons.message,
                        title: 'Messagerie',
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MessagesScreen())),
                      ),
                    ],

                    if (_recentMessages.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      const Text('Messages récents', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      ...(_recentMessages.take(3).map((m) => Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                            child: Icon(Icons.message, color: AppColors.primary, size: 20),
                          ),
                          title: Text(m.subject ?? 'Sans sujet', style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(m.senderName ?? 'Inconnu', style: const TextStyle(fontSize: 13)),
                          trailing: m.isRead ? null : Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
                        ),
                      ))),
                    ],

                    if (_notifications.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      const Text('Notifications', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      ...(_notifications.take(3).map((n) => Card(
                        child: ListTile(
                          leading: Icon(
                            n.type == 'success' ? Icons.check_circle : Icons.info,
                            color: n.type == 'success' ? AppColors.success : AppColors.info,
                          ),
                          title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(n.message, style: const TextStyle(fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis),
                        ),
                      ))),
                    ],

                    const SizedBox(height: 24),
                    Center(
                      child: TextButton.icon(
                        onPressed: () {
                          auth.logout();
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (_) => const LandingScreen()),
                            (route) => false,
                          );
                        },
                        icon: const Icon(Icons.logout, color: AppColors.danger),
                        label: const Text('Déconnexion', style: TextStyle(color: AppColors.danger)),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
        ),
      ),
    );
  }

  void _showCandidatures() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (ctx, scrollCtrl) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Mes Candidatures', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              Expanded(
                child: _candidatures.isEmpty
                    ? const Center(child: Text('Aucune candidature', style: TextStyle(color: AppColors.textSecondary)))
                    : ListView.builder(
                        controller: scrollCtrl,
                        itemCount: _candidatures.length,
                        itemBuilder: (ctx, i) {
                          final c = _candidatures[i];
                          return Card(
                            child: ListTile(
                              title: Text(c.annonceTitre ?? 'Annonce', style: const TextStyle(fontWeight: FontWeight.w600)),
                              subtitle: Text(c.clubNom ?? '', style: const TextStyle(fontSize: 13)),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.statusColor(c.status).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  c.status == 'pending' ? 'En attente' : c.status == 'accepted' ? 'Accepté' : 'Refusé',
                                  style: TextStyle(
                                    color: AppColors.statusColor(c.status),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _QuickAction({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.primary, size: 22),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.gray400),
        onTap: onTap,
      ),
    );
  }
}
