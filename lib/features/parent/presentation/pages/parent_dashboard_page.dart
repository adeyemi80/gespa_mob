import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/app_drawer.dart';
import '../providers/parent_provider.dart';
import '../widgets/enfant_card.dart';

class ParentDashboardPage extends ConsumerWidget {
  const ParentDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashAsync = ref.watch(parentDashboardProvider);
    final trimestre = ref.watch(trimestreParentProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Espace Parent'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          /*
          |--------------------------------------------------------------------
          | MES ENFANTS
          |--------------------------------------------------------------------
          */
          IconButton(
            icon: const Icon(Icons.people_outline),
            tooltip: 'Mes enfants',
            onPressed: () {
              final data = dashAsync.value?['data'];
              if (data == null) return;
              final parenId =
                  data['paren']?['id'] as int? ?? 0;
              context.go(
                  '/parent-dashboard/mes-enfants/$parenId');
            },
          ),

          /*
          |--------------------------------------------------------------------
          | PARAMETRES
          |--------------------------------------------------------------------
          */
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Paramètres',
            onPressed: () =>
                context.go('/parent-dashboard/parametres'),
          ),

          /*
          |--------------------------------------------------------------------
          | REFRESH
          |--------------------------------------------------------------------
          */
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualiser',
            onPressed: () => ref.refresh(parentDashboardProvider),
          ),
        ],
      ),
      body: dashAsync.when(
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
                onPressed: () =>
                    ref.refresh(parentDashboardProvider),
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
        data: (data) {
          final d             = data['data'];
          final paren         = d['paren'] as Map<String, dynamic>;
          final inscriptions  = d['inscriptions'] as List;
          final notes         = d['notes']    as Map<String, dynamic>;
          final moyennes      = d['moyennes'] as Map<String, dynamic>;
          final notifCount    = d['notificationsCount'] as int;
          final messagesCount = (d['messages'] as List).length;
          final parenId       = paren['id'] as int? ?? 0;

          return RefreshIndicator(
            onRefresh: () async =>
                ref.refresh(parentDashboardProvider),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  /*
                  |------------------------------------------------------------
                  | HEADER PARENT
                  |------------------------------------------------------------
                  */
                  GestureDetector(
                    onTap: () => context.go(
                        '/parent-dashboard/profil/$parenId'),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Colors.indigo,
                            Colors.indigoAccent
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: Colors.white,
                            child: Text(
                              (paren['nom_parent'] ?? 'P')[0]
                                  .toUpperCase(),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.indigo,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${paren['prenom_parent'] ?? ''} ${paren['nom_parent'] ?? ''}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  paren['telephone_parent'] ?? '',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          /*
                          |----------------------------------------------------
                          | ICONE PROFIL
                          |----------------------------------------------------
                          */
                          const Icon(
                            Icons.edit_outlined,
                            color: Colors.white70,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  /*
                  |------------------------------------------------------------
                  | STATS
                  |------------------------------------------------------------
                  */
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.people,
                          label: 'Enfants',
                          value: '${inscriptions.length}',
                          color: Colors.green,
                          onTap: () => context.go(
                            '/parent-dashboard/mes-enfants/$parenId',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.notifications,
                          label: 'Notifications',
                          value: '$notifCount',
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.message,
                          label: 'Messages',
                          value: '$messagesCount',
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  /*
                  |------------------------------------------------------------
                  | FILTRE TRIMESTRE
                  |------------------------------------------------------------
                  */
                  Row(
                    children: [
                      const Text(
                        'Trimestre :',
                        style:
                            TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 12),
                      ...List.generate(3, (i) {
                        final t = i + 1;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text('T$t'),
                            selected: trimestre == t,
                            onSelected: (_) => ref
                                .read(trimestreParentProvider
                                    .notifier)
                                .state = t,
                            selectedColor: Colors.indigo,
                            labelStyle: TextStyle(
                              color: trimestre == t
                                  ? Colors.white
                                  : Colors.black,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),

                  const SizedBox(height: 16),

                  /*
                  |------------------------------------------------------------
                  | LISTE ENFANTS
                  |------------------------------------------------------------
                  */
                  if (inscriptions.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: Text('Aucun enfant inscrit.'),
                      ),
                    )
                  else
                    ...inscriptions.map((inscription) {
                      final inscriptionId =
                          inscription['id'].toString();
                      final notesList = notes[inscriptionId] != null
                          ? (notes[inscriptionId] as List)
                          : <dynamic>[];
                      final moyenne = moyennes[inscriptionId];

                      return EnfantCard(
                        inscription: inscription,
                        notes: notesList,
                        moyenne: moyenne,
                        trimestre: trimestre,
                      );
                    }),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/*
|--------------------------------------------------------------------------
| STAT CARD
|--------------------------------------------------------------------------
*/
class _StatCard extends StatelessWidget {
  final IconData     icon;
  final String       label;
  final String       value;
  final Color        color;
  final VoidCallback? onTap;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                    fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}