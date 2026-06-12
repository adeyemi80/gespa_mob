import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/paiement.dart';
import 'paiement_provider.dart';

class PaiementsScreen extends ConsumerStatefulWidget {
  final int eleveId;
  const PaiementsScreen({super.key, required this.eleveId});

  @override
  ConsumerState<PaiementsScreen> createState() =>
      _PaiementsScreenState();
}

class _PaiementsScreenState extends ConsumerState<PaiementsScreen> {
  final _fmt = NumberFormat('#,###', 'fr_FR');

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref
        .read(paiementProvider.notifier)
        .loadPaiements(widget.eleveId));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(paiementProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paiements'),
        centerTitle: true,
      ),
      body: state.loading && state.paiements.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : state.error != null && state.paiements.isEmpty
              ? Center(child: Text(state.error!))
              : state.paiements.isEmpty
                  ? const Center(
                      child: Text('Aucun paiement trouvé.'))
                  : RefreshIndicator(
                      onRefresh: () => ref
                          .read(paiementProvider.notifier)
                          .loadPaiements(widget.eleveId),
                      child: Column(
                        children: [
                          /*
                          |----------------------------------------------
                          | RESUME
                          |----------------------------------------------
                          */
                          Container(
                            margin: const EdgeInsets.all(16),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.indigo,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _SummaryItem(
                                    label: 'Total versé',
                                    value:
                                        '${_fmt.format(state.totalVerse)} FCFA',
                                    color: Colors.greenAccent,
                                  ),
                                ),
                                Container(
                                    width: 1,
                                    height: 40,
                                    color: Colors.white24),
                                Expanded(
                                  child: _SummaryItem(
                                    label: 'Reste à payer',
                                    value:
                                        '${_fmt.format(state.totalRestant)} FCFA',
                                    color: Colors.redAccent.shade100,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          /*
                          |----------------------------------------------
                          | LISTE
                          |----------------------------------------------
                          */
                          Expanded(
                            child: ListView.separated(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16),
                              itemCount: state.paiements.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (_, i) => _PaiementCard(
                                paiement: state.paiements[i],
                                fmt: _fmt,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _SummaryItem(
      {required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label,
            style:
                const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14)),
      ],
    );
  }
}

class _PaiementCard extends StatelessWidget {
  final Paiement paiement;
  final NumberFormat fmt;
  const _PaiementCard(
      {required this.paiement, required this.fmt});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  paiement.fraisLibelle ?? 'Frais ${paiement.fraisId}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
                Text(
                  paiement.datePaiement ?? '-',
                  style: const TextStyle(
                      color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
            const Divider(height: 14),
            Row(
              children: [
                Expanded(
                  child: _PaiementRow(
                    label: 'Versé',
                    value: '${fmt.format(paiement.montantVerse)} F',
                    color: Colors.green,
                  ),
                ),
                if (paiement.montantTotal != null)
                  Expanded(
                    child: _PaiementRow(
                      label: 'Total',
                      value:
                          '${fmt.format(paiement.montantTotal)} F',
                      color: Colors.grey.shade700,
                    ),
                  ),
                if (paiement.resteAPayer != null)
                  Expanded(
                    child: _PaiementRow(
                      label: 'Reste',
                      value:
                          '${fmt.format(paiement.resteAPayer)} F',
                      color: paiement.resteAPayer! > 0
                          ? Colors.red
                          : Colors.green,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.payment,
                    size: 14, color: Colors.grey.shade500),
                const SizedBox(width: 4),
                Text(
                  paiement.modePaiement,
                  style: TextStyle(
                      color: Colors.grey.shade600, fontSize: 12),
                ),
                if (paiement.numeroRecu != null) ...[
                  const SizedBox(width: 12),
                  Icon(Icons.receipt,
                      size: 14, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Text(
                    'Reçu : ${paiement.numeroRecu}',
                    style: TextStyle(
                        color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PaiementRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _PaiementRow(
      {required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label,
            style:
                const TextStyle(fontSize: 11, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(value,
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold)),
      ],
    );
  }
}