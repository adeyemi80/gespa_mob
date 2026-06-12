class Paiement {
  final int id;
  final int inscriptionId;
  final int fraisId;
  final String? datePaiement;
  final double montantVerse;
  final double? montantTotal;
  final String modePaiement;
  final String? numeroRecu;
  final String? reference;

  // Relations éventuellement chargées
  final String? fraisLibelle;

  Paiement({
    required this.id,
    required this.inscriptionId,
    required this.fraisId,
    this.datePaiement,
    required this.montantVerse,
    this.montantTotal,
    required this.modePaiement,
    this.numeroRecu,
    this.reference,
    this.fraisLibelle,
  });

  /// Reste à payer
  double? get resteAPayer {
    if (montantTotal == null) return null;
    return montantTotal! - montantVerse;
  }

  factory Paiement.fromJson(Map<String, dynamic> json) {
    return Paiement(
      id:             json['id'],
      inscriptionId:  json['inscription_id'],
      fraisId:        json['frais_id'],
      datePaiement:   json['date_paiement'],
      montantVerse:   double.parse(json['montant_verse'].toString()),
      montantTotal:   json['montant_total'] != null
                        ? double.tryParse(json['montant_total'].toString())
                        : null,
      modePaiement:   json['mode_paiement'],
      numeroRecu:     json['numero_recu'],
      reference:      json['reference'],
      fraisLibelle:   json['frais']?['libelle'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id':             id,
    'inscription_id': inscriptionId,
    'frais_id':       fraisId,
    'date_paiement':  datePaiement,
    'montant_verse':  montantVerse,
    'montant_total':  montantTotal,
    'mode_paiement':  modePaiement,
    'numero_recu':    numeroRecu,
    'reference':      reference,
  };
}