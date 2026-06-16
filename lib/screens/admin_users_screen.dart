import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/colors.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../models/user.dart' show UserModel;

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  List<UserModel> _users = [];
  bool _loading = true;
  String? _statusFilter;
  String? _typeFilter;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    setState(() => _loading = true);
    var users = await DatabaseService.instance.getAllUsers();

    if (_statusFilter != null) {
      users = users.where((u) => u.status == _statusFilter).toList();
    }
    if (_typeFilter != null) {
      users = users.where((u) => u.userType == _typeFilter).toList();
    }
    if (_searchCtrl.text.isNotEmpty) {
      users = users.where((u) =>
        u.nom.toLowerCase().contains(_searchCtrl.text.toLowerCase()) ||
        u.email.toLowerCase().contains(_searchCtrl.text.toLowerCase())
      ).toList();
    }

    if (!mounted) return;
    setState(() {
      _users = users;
      _loading = false;
    });
  }

  Future<void> _updateStatus(UserModel user, String newStatus) async {
    await DatabaseService.instance.updateUserStatus(user.id!, newStatus);
    _loadUsers();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${user.nom}: ${newStatus == 'active' ? 'Approuvé' : 'Rejeté'}'), backgroundColor: AppColors.success),
    );
  }

  Future<void> _deleteUser(UserModel user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer'),
        content: Text('Supprimer ${user.nom}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Supprimer', style: TextStyle(color: AppColors.danger))),
        ],
      ),
    );
    if (confirmed == true) {
      await DatabaseService.instance.deleteUser(user.id!);
      _loadUsers();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    if (!auth.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Administration')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock, size: 64, color: AppColors.danger),
              SizedBox(height: 16),
              Text('Accès réservé aux administrateurs', style: TextStyle(color: AppColors.danger)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion Utilisateurs'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (v) {
              if (v == 'all') { _statusFilter = null; _typeFilter = null; }
              else if (['active', 'pending', 'inactive'].contains(v)) _statusFilter = v;
              else _typeFilter = v;
              _loadUsers();
            },
            itemBuilder: (ctx) => [
              const PopupMenuItem(value: 'all', child: Text('Tous')),
              const PopupMenuItem(value: 'active', child: Text('Actifs')),
              const PopupMenuItem(value: 'pending', child: Text('En attente')),
              const PopupMenuItem(value: 'inactive', child: Text('Inactifs')),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'joueur', child: Text('Joueurs')),
              const PopupMenuItem(value: 'entraineur', child: Text('Entraîneurs')),
              const PopupMenuItem(value: 'club', child: Text('Clubs')),
              const PopupMenuItem(value: 'admin', child: Text('Admins')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Rechercher...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _searchCtrl.clear(); _loadUsers(); })
                    : null,
              ),
              onChanged: (_) => _loadUsers(),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadUsers,
                    child: ListView.builder(
                      itemCount: _users.length,
                      itemBuilder: (ctx, i) {
                        final u = _users[i];
                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.roleColor(u.userType).withValues(alpha: 0.1),
                              child: Text(
                                u.nom.isNotEmpty ? u.nom[0].toUpperCase() : '?',
                                style: TextStyle(color: AppColors.roleColor(u.userType), fontWeight: FontWeight.bold),
                              ),
                            ),
                            title: Text(u.nom, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(u.email, style: const TextStyle(fontSize: 12)),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.roleColor(u.userType).withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(u.roleLabel, style: TextStyle(fontSize: 10, color: AppColors.roleColor(u.userType), fontWeight: FontWeight.w600)),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.statusColor(u.status).withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        u.status == 'active' ? 'Actif' : u.status == 'pending' ? 'En attente' : 'Inactif',
                                        style: TextStyle(fontSize: 10, color: AppColors.statusColor(u.status), fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (v) {
                                if (v == 'approve') _updateStatus(u, 'active');
                                else if (v == 'reject') _updateStatus(u, 'inactive');
                                else if (v == 'delete') _deleteUser(u);
                              },
                              itemBuilder: (ctx) => [
                                if (u.status != 'active')
                                  const PopupMenuItem(value: 'approve', child: Row(children: [Icon(Icons.check, color: AppColors.success, size: 18), SizedBox(width: 8), Text('Approuver')])),
                                if (u.status != 'inactive')
                                  const PopupMenuItem(value: 'reject', child: Row(children: [Icon(Icons.block, color: AppColors.danger, size: 18), SizedBox(width: 8), Text('Rejeter')])),
                                const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, color: AppColors.danger, size: 18), SizedBox(width: 8), Text('Supprimer')])),
                              ],
                            ),
                          ),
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
