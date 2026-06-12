import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/bulletin.dart';
import 'bulletin_provider.dart';

class BulletinsScreen extends ConsumerStatefulWidget {
  final int eleveId;
  const BulletinsScreen({super.key, required this.eleveId});

  @override
  ConsumerState<BulletinsScreen> createState() =>
      _BulletinsScreenState();
}

class _BulletinsScreenState extends ConsumerState<BulletinsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref
        .read(bulletinProvider.notifier)
        .loadBulletins(widget.eleveId));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(bulletinProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bulletins'),
        centerTitle: true,
      ),
      body: state.loading && state.bulletins.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : state.error != null && state.bulletins.isEmpty
              ? Center(child: Text(state.error!))
              : state.bulletins.isEmpty
                  ? const Center(child: Text('Aucun bulletin disponible.'))
                  : RefreshIndicator(
                      onRefresh: () => ref
                          .read(bulletinProvider.notifier)
                          .loadBulletins(widget.eleveId),
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: state.bulletins.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 12),
                        itemBuilder: (_, i) =>
                            _BulletinCard(bulletin: state.bulletins[i]),
                      ),
                    ),
    );
  }
}

class _BulletinCard extends StatelessWidget {
  final Bulletin bulletin;
  const _BulletinCard({required this.bulletin});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /*
            |--------------------------------------------------
            | EN-TETE
            |--------------------------------------------------
            */
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  bulletin.trimestreNom ?? 'Trimestre ${bulletin.trimestreId}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade50,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    bulletin.mention,
                    style: TextStyle(
                        color: Colors.indigo.shade700,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),

            /*
            |--------------------------------------------------
            | MOYENNES
            |--------------------------------------------------
            */
            _BulletinRow(
              label: 'Moyenne trimestrielle',
              value: bulletin.moyenneTrimestrielle,
              highlight: true,
            ),
            _BulletinRow(
              label: 'Moyenne scientifique',
              value: bulletin.moyenneScientifique,
            ),
            _BulletinRow(
              label: 'Moyenne littéraire',
              value: bulletin.moyenneLitteraire,
            ),
            _BulletinRow(
              label: 'Moyenne annuelle',
              value: bulletin.moyenneAnnuelle,
            ),
            const Divider(height: 20),

            /*
            |--------------------------------------------------
            | RANGS
            |--------------------------------------------------
            */
            Row(
              children: [
                Expanded(
                  child: _RangChip(
                    label: 'Rang trimestre',
                    rang: bulletin.rangTrimestre,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _RangChip(
                    label: 'Rang annuel',
                    rang: bulletin.rangAnnuel,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BulletinRow extends StatelessWidget {
  final String label;
  final double? value;
  final bool highlight;

  const _BulletinRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                fontWeight:
                    highlight ? FontWeight.bold : FontWeight.normal,
              )),
          Text(
            value != null ? value!.toStringAsFixed(2) : '-',
            style: TextStyle(
              fontWeight:
                  highlight ? FontWeight.bold : FontWeight.normal,
              color: highlight ? Colors.indigo : null,
              fontSize: highlight ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _RangChip extends StatelessWidget {
  final String label;
  final double? rang;
  const _RangChip({required this.label, required this.rang});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.indigo.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(label,
              style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(
            rang != null ? '${rang!.toInt()}e' : '-',
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.indigo),
          ),
        ],
      ),
    );
  }
}