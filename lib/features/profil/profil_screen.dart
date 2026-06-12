import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'profil_provider.dart';

class ProfilScreen extends ConsumerStatefulWidget {
  final int parenId;
  const ProfilScreen({super.key, required this.parenId});

  @override
  ConsumerState<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends ConsumerState<ProfilScreen> {
  final _nomCtrl       = TextEditingController();
  final _prenomCtrl    = TextEditingController();
  final _telCtrl       = TextEditingController();
  final _adresseCtrl   = TextEditingController();
  bool _editing        = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref
        .read(profilProvider.notifier)
        .loadProfil(widget.parenId));
  }

  void _fillControllers(state) {
    _nomCtrl.text     = state.profil?.nomParent    ?? '';
    _prenomCtrl.text  = state.profil?.prenomParent ?? '';
    _telCtrl.text     = state.profil?.telephoneParent ?? '';
    _adresseCtrl.text = state.profil?.adresseParent ?? '';
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    _prenomCtrl.dispose();
    _telCtrl.dispose();
    _adresseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profilProvider);

    if (state.profil != null && !_editing) {
      _fillControllers(state);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Profil'),
        centerTitle: true,
        actions: [
          if (!_editing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => setState(() => _editing = true),
            ),
        ],
      ),
      body: state.loading && state.profil == null
          ? const Center(child: CircularProgressIndicator())
          : state.error != null && state.profil == null
              ? Center(child: Text(state.error!))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      /*
                      |----------------------------------------------
                      | AVATAR
                      |----------------------------------------------
                      */
                      CircleAvatar(
                        radius: 45,
                        backgroundColor: Colors.indigo.shade100,
                        child: Text(
                          (state.profil?.prenomParent ?? 'P')[0]
                              .toUpperCase(),
                          style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        state.profil?.nomComplet ?? '',
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 24),

                      /*
                      |----------------------------------------------
                      | CHAMPS
                      |----------------------------------------------
                      */
                      _ProfilField(
                        label: 'Nom',
                        controller: _nomCtrl,
                        enabled: _editing,
                      ),
                      const SizedBox(height: 14),
                      _ProfilField(
                        label: 'Prénom',
                        controller: _prenomCtrl,
                        enabled: _editing,
                      ),
                      const SizedBox(height: 14),
                      _ProfilField(
                        label: 'Téléphone',
                        controller: _telCtrl,
                        enabled: _editing,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 14),
                      _ProfilField(
                        label: 'Adresse',
                        controller: _adresseCtrl,
                        enabled: _editing,
                      ),
                      const SizedBox(height: 28),

                      /*
                      |----------------------------------------------
                      | BOUTONS
                      |----------------------------------------------
                      */
                      if (_editing)
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  setState(() => _editing = false);
                                  _fillControllers(state);
                                },
                                child: const Text('Annuler'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: state.loading
                                    ? null
                                    : () async {
                                        await ref
                                            .read(profilProvider
                                                .notifier)
                                            .updateProfil(
                                          widget.parenId,
                                          {
                                            'nom_parent':
                                                _nomCtrl.text,
                                            'prenom_parent':
                                                _prenomCtrl.text,
                                            'telephone_parent':
                                                _telCtrl.text,
                                            'adresse_parent':
                                                _adresseCtrl.text,
                                          },
                                        );
                                        setState(
                                            () => _editing = false);
                                      },
                                child: state.loading
                                    ? const SizedBox(
                                        height: 18,
                                        width: 18,
                                        child:
                                            CircularProgressIndicator(
                                                strokeWidth: 2))
                                    : const Text('Enregistrer'),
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

class _ProfilField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool enabled;
  final TextInputType? keyboardType;

  const _ProfilField({
    required this.label,
    required this.controller,
    required this.enabled,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10)),
        filled: !enabled,
        fillColor: enabled ? null : Colors.grey.shade100,
      ),
    );
  }
}