import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/app_drawer.dart';
import '../../data/models/user_model.dart';
import '../providers/utilisateur_provider.dart';
import '../widgets/user_form_dialog.dart';
import '../widgets/user_card.dart';

class UtilisateursPage extends ConsumerStatefulWidget {
  const UtilisateursPage({super.key});

  @override
  ConsumerState<UtilisateursPage> createState() => _UtilisateursPageState();
}

class _UtilisateursPageState extends ConsumerState<UtilisateursPage> {
  final _searchCtrl = TextEditingController();

  final List<Map<String, String>> _roles = [
    {'value': '',           'label': 'Tous'},
    {'value': 'admin',      'label': 'Administrateur'},
    {'value': 'directeur',  'label': 'Directeur'},
    {'value': 'enseignant', 'label': 'Enseignant'},
    {'value': 'parent',     'label': 'Parent'},
    {'value': 'comptable',  'label': 'Comptable'},
    {'value': 'surveillant','label': 'Surveillant'},
    {'value': 'secretaire',  'label': 'Secrétaire'},
    {'value': 'censeur',     'label': 'Censeur'},
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync  = ref.watch(utilisateursProvider);
    final roleFilter  = ref.watch(userRoleFilterProvider);
    final currentPage = ref.watch(userCurrentPageProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Utilisateurs'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.refresh(utilisateursProvider),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showUserForm(context, null),
        icon: const Icon(Icons.person_add),
        label: const Text('Ajouter'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),

      body: Column(
        children: [

          // ===========================
          // FILTRES
          // ===========================
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                // Recherche
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Rechercher par nom ou email...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchCtrl.clear();
                              ref.read(userSearchFilterProvider.notifier)
                                  .state = '';
                              ref.read(userCurrentPageProvider.notifier)
                                  .state = 1;
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 12,
                    ),
                  ),
                  onChanged: (value) {
                    ref.read(userSearchFilterProvider.notifier).state = value;
                    ref.read(userCurrentPageProvider.notifier).state = 1;
                  },
                ),

                const SizedBox(height: 8),

                // Filtre par rôle
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _roles.map((r) {
                      final isSelected = roleFilter == r['value'];
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(r['label']!),
                          selected: isSelected,
                          onSelected: (_) {
                            ref.read(userRoleFilterProvider.notifier)
                                .state = r['value']!;
                            ref.read(userCurrentPageProvider.notifier)
                                .state = 1;
                          },
                          selectedColor: Colors.indigo.shade100,
                          checkmarkColor: Colors.indigo,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // ===========================
          // LISTE
          // ===========================
          Expanded(
            child: usersAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 60, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Erreur : $e', textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.refresh(utilisateursProvider),
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
              data: (data) {
                final users = (data['data'] as List)
                    .map((u) => UtilisateurModel.fromJson(u))
                    .toList();
                final lastPage = data['last_page'] as int;
                final total    = data['total'] as int;

                return Column(
                  children: [
                    // Compteur
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Row(
                        children: [
                          Text(
                            '$total utilisateur${total > 1 ? 's' : ''}',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Liste
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () async =>
                            ref.refresh(utilisateursProvider),
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 80),
                          itemCount: users.length,
                          itemBuilder: (context, index) {
                            return UserCard(
                              user: users[index],
                              onEdit: () =>
                                  _showUserForm(context, users[index]),
                              onDelete: () =>
                                  _confirmDelete(context, users[index]),
                              onResetPassword: () =>
                                  _showResetPassword(context, users[index]),
                            );
                          },
                        ),
                      ),
                    ),

                    // Pagination
                    if (lastPage > 1)
                      Container(
                        color: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.chevron_left),
                              onPressed: currentPage > 1
                                  ? () => ref
                                      .read(userCurrentPageProvider.notifier)
                                      .state = currentPage - 1
                                  : null,
                            ),
                            Text('$currentPage / $lastPage'),
                            IconButton(
                              icon: const Icon(Icons.chevron_right),
                              onPressed: currentPage < lastPage
                                  ? () => ref
                                      .read(userCurrentPageProvider.notifier)
                                      .state = currentPage + 1
                                  : null,
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showUserForm(BuildContext context, UtilisateurModel? user) {
    showDialog(
      context: context,
      builder: (_) => UserFormDialog(
        user: user,
        onSaved: () => ref.refresh(utilisateursProvider),
      ),
    );
  }

  void _confirmDelete(BuildContext context, UtilisateurModel user) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text(
            'Voulez-vous supprimer ${user.nomComplet} ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(context);
              try {
                await ref
                    .read(utilisateurDatasourceProvider)
                    .deleteUser(user.id);
                ref.refresh(utilisateursProvider);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Utilisateur supprimé'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Erreur : $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  void _showResetPassword(BuildContext context, UtilisateurModel user) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Réinitialiser — ${user.nomComplet}'),
        content: TextField(
          controller: ctrl,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Nouveau mot de passe',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (ctrl.text.length < 6) return;
              Navigator.pop(context);
              try {
                await ref
                    .read(utilisateurDatasourceProvider)
                    .resetPassword(user.id, ctrl.text);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Mot de passe réinitialisé'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Erreur : $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }
}