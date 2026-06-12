import 'package:flutter/material.dart';
import '../../data/models/user_model.dart';

class UserCard extends StatelessWidget {
  final UtilisateurModel user;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onResetPassword;

  const UserCard({
    super.key,
    required this.user,
    required this.onEdit,
    required this.onDelete,
    required this.onResetPassword,
  });

  Color get _roleColor {
    return switch (user.role) {
      'admin'       => Colors.red,
      'directeur'   => Colors.purple,
      'enseignant'  => Colors.orange,
      'parent'      => Colors.blue,
      'comptable'   => Colors.teal,
      'surveillant' => Colors.green,
      _             => Colors.grey,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: _roleColor.withOpacity(0.15),
          child: Text(
            user.nom.isNotEmpty ? user.nom[0].toUpperCase() : 'U',
            style: TextStyle(
              color: _roleColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          user.nomComplet,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.email,
                style: const TextStyle(fontSize: 12)),
            if (user.telephone != null) ...[
              const SizedBox(height: 2),
              Text('📞 ${user.telephone}',
                  style: const TextStyle(fontSize: 11)),
            ],
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: _roleColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                user.roleLabel,
                style: TextStyle(
                  color: _roleColor,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton(
          icon: const Icon(Icons.more_vert),
          itemBuilder: (_) => [
            const PopupMenuItem(
              value: 'edit',
              child: ListTile(
                dense: true,
                leading: Icon(Icons.edit, color: Colors.blue),
                title: Text('Modifier'),
              ),
            ),
            const PopupMenuItem(
              value: 'password',
              child: ListTile(
                dense: true,
                leading: Icon(Icons.lock_reset, color: Colors.orange),
                title: Text('Réinitialiser MDP'),
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: ListTile(
                dense: true,
                leading: Icon(Icons.delete, color: Colors.red),
                title: Text('Supprimer'),
              ),
            ),
          ],
          onSelected: (value) {
            if (value == 'edit') onEdit();
            if (value == 'password') onResetPassword();
            if (value == 'delete') onDelete();
          },
        ),
      ),
    );
  }
}