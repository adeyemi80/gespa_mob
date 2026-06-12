import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/enfant.dart';
import 'enfant_provider.dart';

class MesEnfantsScreen extends ConsumerStatefulWidget {
  final int parenId;
  const MesEnfantsScreen({super.key, required this.parenId});

  @override
  ConsumerState<MesEnfantsScreen> createState() => _MesEnfantsScreenState();
}

class _MesEnfantsScreenState extends ConsumerState<MesEnfantsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        ref.read(enfantProvider.notifier).loadEnfants(widget.parenId));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(enfantProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Enfants'),
        centerTitle: true,
      ),
      body: Builder(
        builder: (_) {
          if (state.loading && state.enfants.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.error != null && state.enfants.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  Text(state.error!, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => ref
                        .read(enfantProvider.notifier)
                        .loadEnfants(widget.parenId),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          if (state.enfants.isEmpty) {
            return const Center(
              child: Text('Aucun enfant trouvé.'),
            );
          }

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(enfantProvider.notifier).loadEnfants(widget.parenId),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.enfants.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final enfant = state.enfants[i];
                return _EnfantCard(enfant: enfant);
              },
            ),
          );
        },
      ),
    );
  }
}

class _EnfantCard extends StatelessWidget {
  final Enfant enfant;
  const _EnfantCard({required this.enfant});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 12),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: Colors.indigo.shade100,
          backgroundImage: enfant.photo != null
              ? NetworkImage(enfant.photo!)
              : null,
          child: enfant.photo == null
              ? Text(
                  enfant.prenom[0].toUpperCase(),
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo),
                )
              : null,
        ),
        title: Text(
          enfant.nomComplet,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Matricule : ${enfant.matricule}'),
            Text('Statut : ${enfant.statut}'),
            if (enfant.dateNaissance != null)
              Text('Né(e) le : ${enfant.dateNaissance}'),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}