import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.valueOrNull;

    return Drawer(
      child: Column(
        children: [

          // ===========================
          // HEADER
          // ===========================
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.indigo, Colors.indigoAccent],
              ),
            ),
            accountName: Text(
              user != null ? '${user.prenom} ${user.nom}' : 'Utilisateur',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(user?.email ?? ''),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                user != null ? user.nom[0].toUpperCase() : 'U',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                ),
              ),
            ),
            otherAccountsPictures: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  user?.role.toUpperCase() ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          // ===========================
          // MENU ITEMS
          // ===========================
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [

                _DrawerSection(title: 'PRINCIPAL'),

                _DrawerItem(
                  icon: Icons.dashboard_outlined,
                  label: 'Tableau de bord',
                  route: '/dashboard',
                  context: context,
                ),

                if (user?.role == 'admin' || user?.role == 'directeur') ...[

                  _DrawerSection(title: 'GESTION'),

                  _DrawerItem(
                    icon: Icons.people_outline,
                    label: 'Élèves',
                    route: '/eleves',
                    context: context,
                  ),

                  _DrawerItem(
                    icon: Icons.class_outlined,
                    label: 'Classes',
                    route: '/classes',
                    context: context,
                  ),

                  _DrawerItem(
                    icon: Icons.person_outline,
                    label: 'Enseignants',
                    route: '/enseignants',
                    context: context,
                  ),
                  _DrawerItem(
                    icon: Icons.dashboard_outlined,
                    label: 'Mon espace',
                    route: '/parent-dashboard',
                    context: context,
                    ),
                  _DrawerItem(
                    icon: Icons.manage_accounts_outlined,
                    label: 'Utilisateurs',
                    route: '/utilisateurs',
                    context: context,
                  ),

                  _DrawerSection(title: 'ACADÉMIQUE'),

                  _DrawerItem(
                    icon: Icons.grade_outlined,
                    label: 'Notes',
                    route: '/notes',
                    context: context,
                  ),

                  _DrawerItem(
                    icon: Icons.description_outlined,
                    label: 'Bulletins',
                    route: '/bulletins',
                    context: context,
                  ),

                  _DrawerSection(title: 'FINANCES'),

                  _DrawerItem(
                    icon: Icons.payments_outlined,
                    label: 'Paiements',
                    route: '/paiements',
                    context: context,
                  ),
                ],

                if (user?.role == 'enseignant') ...[

                  _DrawerSection(title: 'MES CLASSES'),

                  _DrawerItem(
                    icon: Icons.grade_outlined,
                    label: 'Saisie des notes',
                    route: '/notes',
                    context: context,
                  ),

                  _DrawerItem(
                    icon: Icons.event_note_outlined,
                    label: 'Absences',
                    route: '/absences',
                    context: context,
                  ),
                ],

                if (user?.role == 'parent') ...[

                  _DrawerSection(title: 'MON ENFANT'),

                  _DrawerItem(
                    icon: Icons.child_care_outlined,
                    label: 'Mes enfants',
                    route: '/mes-enfants',
                    context: context,
                  ),

                  _DrawerItem(
                    icon: Icons.description_outlined,
                    label: 'Bulletins',
                    route: '/bulletins',
                    context: context,
                  ),

                  _DrawerItem(
                    icon: Icons.payments_outlined,
                    label: 'Paiements',
                    route: '/paiements',
                    context: context,
                  ),
                ],

                const Divider(),

                _DrawerSection(title: 'COMPTE'),

                _DrawerItem(
                  icon: Icons.person_outline,
                  label: 'Mon profil',
                  route: '/profil',
                  context: context,
                ),

                _DrawerItem(
                  icon: Icons.settings_outlined,
                  label: 'Paramètres',
                  route: '/parametres',
                  context: context,
                ),
              ],
            ),
          ),

          // ===========================
          // FOOTER — DÉCONNEXION
          // ===========================
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'Déconnexion',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

// ===========================
// WIDGET : SECTION TITRE
// ===========================
class _DrawerSection extends StatelessWidget {
  final String title;
  const _DrawerSection({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade500,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

// ===========================
// WIDGET : ITEM DE MENU
// ===========================
class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final BuildContext context;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.context,
  });

  @override
  Widget build(BuildContext context) {
    final currentRoute = GoRouterState.of(context).matchedLocation;
    final isActive = currentRoute == route;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isActive ? Colors.indigo.shade50 : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(
          icon,
          color: isActive ? Colors.indigo : Colors.grey.shade600,
          size: 22,
        ),
        title: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.indigo : Colors.grey.shade800,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
        onTap: () {
          Navigator.pop(context);
          context.go(route);
        },
      ),
    );
  }
}