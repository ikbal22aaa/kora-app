import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/colors.dart';
import '../services/auth_service.dart';
import '../screens/login_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/profile_edit_screen.dart';
import '../screens/videos_screen.dart';
import '../screens/evaluations_screen.dart';
import '../screens/messages_screen.dart';
import '../screens/admin_users_screen.dart';

class AppDrawer extends StatelessWidget {
  final int? selectedIndex;

  const AppDrawer({super.key, this.selectedIndex});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final user = auth.currentUser;

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
            ),
            accountName: Text(
              user?.nom ?? 'KoraJob',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(user?.email ?? 'Plateforme de Recrutement'),
            currentAccountPicture: CircleAvatar(
              backgroundColor: AppColors.white,
              child: Text(
                (user?.nom.isNotEmpty == true ? user!.nom[0] : 'K').toUpperCase(),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          if (user != null) ...[
            _buildMenuItem(
              context,
              icon: Icons.dashboard,
              title: 'Tableau de Bord',
              onTap: () => _navigate(context, const DashboardScreen()),
            ),
            _buildMenuItem(
              context,
              icon: Icons.person,
              title: 'Mon Profil',
              onTap: () => _navigate(context, const ProfileEditScreen()),
            ),
            if (user.userType == 'joueur') ...[
              _buildMenuItem(
                context,
                icon: Icons.video_library,
                title: 'Mes Vidéos',
                onTap: () => _navigate(context, const VideosScreen()),
              ),
            ],
            if (user.userType == 'joueur' || user.userType == 'entraineur') ...[
              _buildMenuItem(
                context,
                icon: Icons.star,
                title: 'Mes Évaluations',
                onTap: () => _navigate(context, const EvaluationsScreen()),
              ),
            ],
            _buildMenuItem(
              context,
              icon: Icons.message,
              title: 'Messages',
              onTap: () => _navigate(context, const MessagesScreen()),
            ),
            if (user.userType == 'admin')
              _buildMenuItem(
                context,
                icon: Icons.admin_panel_settings,
                title: 'Gestion Utilisateurs',
                onTap: () => _navigate(context, const AdminUsersScreen()),
              ),
            const Spacer(),
            const Divider(),
            _buildMenuItem(
              context,
              icon: Icons.logout,
              title: 'Déconnexion',
              textColor: AppColors.danger,
              onTap: () {
                auth.logout();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
            ),
            const SizedBox(height: 16),
          ] else ...[
            _buildMenuItem(
              context,
              icon: Icons.login,
              title: 'Connexion',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
              },
            ),
            _buildMenuItem(
              context,
              icon: Icons.person_add,
              title: 'Inscription',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: textColor ?? AppColors.textSecondary),
      title: Text(
        title,
        style: TextStyle(
          color: textColor ?? AppColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }

  void _navigate(BuildContext context, Widget screen) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
}
