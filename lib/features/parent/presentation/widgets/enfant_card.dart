import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class EnfantCard extends StatelessWidget {
  final Map<String, dynamic> inscription;
  final List<dynamic>        notes;
  final dynamic              moyenne;
  final int                  trimestre;

  const EnfantCard({
    super.key,
    required this.inscription,
    required this.notes,
    required this.moyenne,
    required this.trimestre,
  });

  @override
  Widget build(BuildContext context) {
    /*
    |--------------------------------------------------------------------------
    | EXTRACTION DES DONNÉES
    |--------------------------------------------------------------------------
    */
    final eleve         = inscription['eleve']  as Map<String, dynamic>? ?? {};
    final classe        = inscription['classe'] as Map<String, dynamic>? ?? {};
    final inscriptionId = inscription['id']     as int;
    final eleveId       = eleve['id']           as int? ?? 0;
    final parenId       = eleve['paren_id']     as int? ?? 0;

    final nomComplet = '${eleve['prenom'] ?? ''} ${eleve['nom'] ?? ''}'.trim();
    final classeNom  = classe['nom'] as String? ?? '-';
    final matricule  = eleve['matricule'] as String? ?? '-';
    final statut     = eleve['statut']   as String? ?? '-';

    /*
    |--------------------------------------------------------------------------
    | MOYENNE
    |--------------------------------------------------------------------------
    */
    final moyenneVal = moyenne != null
        ? double.tryParse(moyenne.toString())
        : null;

    /*
    |--------------------------------------------------------------------------
    | NOTES DU TRIMESTRE SÉLECTIONNÉ
    |--------------------------------------------------------------------------
    */
    final notesDuTrimestre = notes
        .where((n) => n['trimestre_id'] == trimestre)
        .toList();

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /*
            |------------------------------------------------------------------
            | EN-TÊTE ENFANT
            |------------------------------------------------------------------
            */
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.indigo.shade100,
                  child: Text(
                    nomComplet.isNotEmpty
                        ? nomComplet[0].toUpperCase()
                        : 'E',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nomComplet,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Classe : $classeNom  ·  $matricule',
                        style: const TextStyle(
                            color: Colors.grey, fontSize: 12),
                      ),
                      Text(
                        'Statut : $statut',
                        style: TextStyle(
                          color: statut == 'passant'
                              ? Colors.green
                              : Colors.orange,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                /*
                |--------------------------------------------------------------
                | MOYENNE BADGE
                |--------------------------------------------------------------
                */
                if (moyenneVal != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: _moyenneColor(moyenneVal).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: _moyenneColor(moyenneVal)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          moyenneVal.toStringAsFixed(2),
                          style: TextStyle(
                            color: _moyenneColor(moyenneVal),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'moy.',
                          style: TextStyle(
                            color: _moyenneColor(moyenneVal),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 14),

            /*
            |------------------------------------------------------------------
            | NOTES DU TRIMESTRE (aperçu 3 matières max)
            |------------------------------------------------------------------
            */
            if (notesDuTrimestre.isNotEmpty) ...[
              Text(
                'Notes T$trimestre',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Colors.indigo,
                ),
              ),
              const SizedBox(height: 8),
              ...notesDuTrimestre.take(3).map((note) {
                final matiere = note['matiere'] as Map<String, dynamic>? ?? {};
                final matiereNom = matiere['nom'] as String? ??
                    'Matière ${note['matiere_id']}';
                final moy = note['moyenne_matiere'] != null
                    ? double.tryParse(
                        note['moyenne_matiere'].toString())
                    : null;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Text(matiereNom,
                          style: const TextStyle(fontSize: 13)),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: _moyenneColor(moy ?? 0)
                              .withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          moy != null
                              ? moy.toStringAsFixed(2)
                              : '-',
                          style: TextStyle(
                            color: _moyenneColor(moy ?? 0),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              if (notesDuTrimestre.length > 3)
                TextButton(
                  onPressed: () => context.go(
                    '/parent-dashboard/notes/$inscriptionId',
                  ),
                  child: Text(
                    'Voir toutes les notes (${notesDuTrimestre.length})',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
            ] else
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline,
                        size: 16, color: Colors.grey),
                    SizedBox(width: 8),
                    Text(
                      'Aucune note pour ce trimestre.',
                      style:
                          TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),

            const Divider(height: 20),

            /*
            |------------------------------------------------------------------
            | BOUTONS DE NAVIGATION
            |------------------------------------------------------------------
            */
            Row(
              children: [
                _NavButton(
                  icon: Icons.grade,
                  label: 'Notes',
                  color: Colors.indigo,
                  onTap: () => context.go(
                    '/parent-dashboard/notes/$inscriptionId',
                  ),
                ),
                _NavButton(
                  icon: Icons.description,
                  label: 'Bulletin',
                  color: Colors.green,
                  onTap: () => context.go(
                    '/parent-dashboard/bulletins/$eleveId',
                  ),
                ),
                _NavButton(
                  icon: Icons.payment,
                  label: 'Paiements',
                  color: Colors.orange,
                  onTap: () => context.go(
                    '/parent-dashboard/paiements/$eleveId',
                  ),
                ),
                _NavButton(
                  icon: Icons.person,
                  label: 'Profil',
                  color: Colors.blue,
                  onTap: () => context.go(
                    '/parent-dashboard/profil/$parenId',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /*
  |--------------------------------------------------------------------------
  | COULEUR SELON MOYENNE
  |--------------------------------------------------------------------------
  */
  Color _moyenneColor(double val) {
    if (val >= 14) return Colors.green;
    if (val >= 10) return Colors.orange;
    return Colors.red;
  }
}

/*
|--------------------------------------------------------------------------
| BOUTON DE NAVIGATION
|--------------------------------------------------------------------------
*/
class _NavButton extends StatelessWidget {
  final IconData icon;
  final String   label;
  final Color    color;
  final VoidCallback onTap;

  const _NavButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}