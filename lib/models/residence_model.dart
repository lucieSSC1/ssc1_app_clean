// ============================================================
// FICHIER : lib/models/residence_model.dart
// SSC1 - Résidence
// ============================================================

class Residence {
  final int? id;
  final int? globId;

  final String adresse1;
  final String? adresse2;

  final String ville;
  final String etatProvince;
  final String codePostal;

  final String? pays;
  final String? casierPostal;
  final String? telephone;

  final String? commentaire;

  final double? loyer;

  Residence({
    this.id,
    this.globId,
    required this.adresse1,
    this.adresse2,
    required this.ville,
    required this.etatProvince,
    required this.codePostal,
    this.pays,
    this.casierPostal,
    this.telephone,
    this.commentaire,
    this.loyer,
  });

  factory Residence.fromJson(Map<String, dynamic> json) {
    return Residence(
      id: json['id'],
      globId: json['glob_id'],

      adresse1: json['adresse1'] ?? '',
      adresse2: json['adresse2'],

      ville: json['ville'] ?? '',
      etatProvince: json['etat_province'] ?? '',
      codePostal: json['code_postal'] ?? '',

      pays: json['pays'],
      casierPostal: json['casier_postal'],
      telephone: json['telephone'],

      commentaire: json['commentaire'],

      loyer: json['loyer'] != null ? (json['loyer'] as num).toDouble() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,

      'glob_id': globId,

      'adresse1': adresse1,
      'adresse2': adresse2,

      'ville': ville,
      'etat_province': etatProvince,
      'code_postal': codePostal,

      'pays': pays,
      'casier_postal': casierPostal,
      'telephone': telephone,

      'commentaire': commentaire,

      'loyer': loyer,
    };
  }
}
