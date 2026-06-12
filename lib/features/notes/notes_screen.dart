import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'note_provider.dart';

class NotesScreen extends ConsumerStatefulWidget {
  final int inscriptionId;
  const NotesScreen({super.key, required this.inscriptionId});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    Future.microtask(() => ref
        .read(noteProvider.notifier)
        .loadNotes(widget.inscriptionId));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(noteProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Par trimestre'),
            Tab(text: 'Par matière'),
          ],
        ),
      ),
      body: state.loading && state.notes.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : state.error != null && state.notes.isEmpty
              ? Center(child: Text(state.error!))
              : Column(
                  children: [
                    /*
                    |--------------------------------------------------
                    | MOYENNE GENERALE
                    |--------------------------------------------------
                    */
                    if (state.moyenneGenerale != null)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.indigo,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Moyenne générale',
                              style: TextStyle(
                                  color: Colors.white, fontSize: 16),
                            ),
                            Text(
                              state.moyenneGenerale!
                                  .toStringAsFixed(2),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                    /*
                    |--------------------------------------------------
                    | TABS
                    |--------------------------------------------------
                    */
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _NotesByTrimestre(state: state),
                          _NotesByMatiere(state: state),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}

/*
|--------------------------------------------------------------------------
| PAR TRIMESTRE
|--------------------------------------------------------------------------
*/
class _NotesByTrimestre extends StatelessWidget {
  final NoteState state;
  const _NotesByTrimestre({required this.state});

  @override
  Widget build(BuildContext context) {
    final map = state.byTrimestre;

    return RefreshIndicator(
      onRefresh: () async {},
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: map.entries.map((entry) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Text(
                entry.key,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.indigo,
                ),
              ),
              const SizedBox(height: 8),
              ...entry.value.map((note) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                note.matiereNom ??
                                    'Matière ${note.matiereId}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15),
                              ),
                              _MoyenneChip(
                                  moyenne: note.moyenneMatiere),
                            ],
                          ),
                          const Divider(height: 16),
                          Row(
                            children: [
                              _NoteItem(
                                  label: 'Interro 1',
                                  value: note.interrogation1),
                              _NoteItem(
                                  label: 'Interro 2',
                                  value: note.interrogation2),
                              _NoteItem(
                                  label: 'Interro 3',
                                  value: note.interrogation3),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              _NoteItem(
                                  label: 'Devoir 1',
                                  value: note.devoir1),
                              _NoteItem(
                                  label: 'Devoir 2',
                                  value: note.devoir2),
                              _NoteItem(
                                  label: 'Moy. Interro',
                                  value: note.moyenneInterro),
                            ],
                          ),
                          if (note.appreciation != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Appréciation : ${note.appreciation}',
                              style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontStyle: FontStyle.italic),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )),
            ],
          );
        }).toList(),
      ),
    );
  }
}

/*
|--------------------------------------------------------------------------
| PAR MATIERE
|--------------------------------------------------------------------------
*/
class _NotesByMatiere extends StatelessWidget {
  final NoteState state;
  const _NotesByMatiere({required this.state});

  @override
  Widget build(BuildContext context) {
    final map = state.byMatiere;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: map.entries.map((entry) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Text(
              entry.key,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.indigo,
              ),
            ),
            const SizedBox(height: 8),
            ...entry.value.map((note) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  child: ListTile(
                    title: Text(
                      note.trimestreNom ??
                          'Trimestre ${note.trimestreId}',
                    ),
                    subtitle: Text(
                      'D1: ${note.devoir1 ?? "-"}  '
                      'D2: ${note.devoir2 ?? "-"}  '
                      'Moy: ${note.moyenneMatiere?.toStringAsFixed(2) ?? "-"}',
                    ),
                    trailing:
                        _MoyenneChip(moyenne: note.moyenneMatiere),
                  ),
                )),
          ],
        );
      }).toList(),
    );
  }
}

/*
|--------------------------------------------------------------------------
| WIDGETS COMMUNS
|--------------------------------------------------------------------------
*/
class _MoyenneChip extends StatelessWidget {
  final double? moyenne;
  const _MoyenneChip({required this.moyenne});

  Color get _color {
    if (moyenne == null) return Colors.grey;
    if (moyenne! >= 14) return Colors.green;
    if (moyenne! >= 10) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color),
      ),
      child: Text(
        moyenne != null ? moyenne!.toStringAsFixed(2) : '-',
        style: TextStyle(
            color: _color, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _NoteItem extends StatelessWidget {
  final String label;
  final double? value;
  const _NoteItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 2),
          Text(
            value != null ? value!.toStringAsFixed(2) : '-',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}