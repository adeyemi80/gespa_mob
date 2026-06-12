import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/user_model.dart';
import '../providers/utilisateur_provider.dart';

class UserFormDialog extends ConsumerStatefulWidget {
  final UtilisateurModel? user;
  final VoidCallback onSaved;

  const UserFormDialog({super.key, this.user, required this.onSaved});

  @override
  ConsumerState<UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends ConsumerState<UserFormDialog> {
  final _nomCtrl       = TextEditingController();
  final _prenomCtrl    = TextEditingController();
  final _emailCtrl     = TextEditingController();
  final _passwordCtrl  = TextEditingController();
  final _telephoneCtrl = TextEditingController();
  String _role         = 'parent';
  bool   _loading      = false;

  final List<Map<String, String>> _roles = [
  {'value': 'admin',       'label': 'Administrateur'},
  {'value': 'directeur',   'label': 'Directeur'},
  {'value': 'enseignant',  'label': 'Enseignant'},
  {'value': 'parent',      'label': 'Parent'},
  {'value': 'comptable',   'label': 'Comptable'},
  {'value': 'surveillant', 'label': 'Surveillant'},
  {'value': 'secretaire',  'label': 'Secrétaire'},
  {'value': 'censeur',     'label': 'Censeur'},
];

  @override
  void initState() {
    super.initState();
    if (widget.user != null) {
      _nomCtrl.text       = widget.user!.nom;
      _prenomCtrl.text    = widget.user!.prenom ?? '';
      _emailCtrl.text     = widget.user!.email;
      _telephoneCtrl.text = widget.user!.telephone ?? '';
      _role               = widget.user!.role ?? 'parent';
    }
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    _prenomCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _telephoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nomCtrl.text.isEmpty || _emailCtrl.text.isEmpty) return;

    setState(() => _loading = true);

    try {
      final data = {
        'nom':       _nomCtrl.text.trim(),
        'prenom':    _prenomCtrl.text.trim(),
        'email':     _emailCtrl.text.trim(),
        'role':      _role,
        'telephone': _telephoneCtrl.text.trim(),
        if (widget.user == null) 'password': _passwordCtrl.text.trim(),
      };

      final datasource = ref.read(utilisateurDatasourceProvider);

      if (widget.user == null) {
        await datasource.createUser(data);
      } else {
        await datasource.updateUser(widget.user!.id, data);
      }

      widget.onSaved();

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.user == null
                ? 'Utilisateur créé avec succès'
                : 'Utilisateur modifié avec succès'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.user != null;

    return AlertDialog(
      title: Text(isEdit ? 'Modifier utilisateur' : 'Nouvel utilisateur'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nomCtrl,
              decoration: const InputDecoration(
                labelText: 'Nom *',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _prenomCtrl,
              decoration: const InputDecoration(
                labelText: 'Prénom',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email *',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            if (!isEdit) ...[
              TextField(
                controller: _passwordCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Mot de passe *',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _telephoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Téléphone',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _role,
              decoration: const InputDecoration(
                labelText: 'Rôle *',
                border: OutlineInputBorder(),
              ),
              items: _roles.map((r) => DropdownMenuItem(
                value: r['value'],
                child: Text(r['label']!),
              )).toList(),
              onChanged: (v) => setState(() => _role = v!),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
          ),
          onPressed: _loading ? null : _save,
          child: _loading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(isEdit ? 'Modifier' : 'Créer'),
        ),
      ],
    );
  }
}
