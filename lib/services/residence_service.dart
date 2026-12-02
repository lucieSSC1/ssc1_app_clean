// ============================================================
// FICHIER : lib/services/residence_service.dart
// SSC1 - Service Résidence
// ============================================================

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/residence_model.dart';

class ResidenceService {
  final supabase = Supabase.instance.client;

  void _debug(String msg, [dynamic data]) {
    print("DEBUG-RESIDENCE: $msg");

    if (data != null) {
      print("DEBUG-DATA: $data");
    }
  }

  // ------------------------------------------------------------
  // LISTER TOUTES LES RÉSIDENCES
  // ------------------------------------------------------------
  Future<List<Residence>> getAllResidences() async {
    _debug("getAllResidences()");

    final data = await supabase.from('residence').select('*').order('id');

    return (data as List)
        .map((e) => Residence.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ------------------------------------------------------------
  // OBTENIR PAR ID
  // ------------------------------------------------------------
  Future<Residence?> getResidenceById(int id) async {
    _debug("getResidenceById($id)");

    final data = await supabase
        .from('residence')
        .select('*')
        .eq('id', id)
        .maybeSingle();

    if (data == null) {
      return null;
    }

    return Residence.fromJson(data as Map<String, dynamic>);
  }

  // ------------------------------------------------------------
  // CRÉER
  // ------------------------------------------------------------
  Future<Residence> createResidence(Residence residence) async {
    final json = residence.toJson();

    _debug("createResidence()", json);

    print("DEBUG-RES JSON = $json");

    final response = await supabase
        .from('residence')
        .insert(json)
        .select('*')
        .maybeSingle();

    if (response == null) {
      throw Exception("Erreur création résidence : réponse vide");
    }

    return Residence.fromJson(response as Map<String, dynamic>);
  }

  // ------------------------------------------------------------
  // METTRE À JOUR
  // ------------------------------------------------------------
  Future<Residence> updateResidence(Residence residence) async {
    if (residence.id == null) {
      throw Exception("Impossible de mettre à jour : id manquant");
    }

    _debug("updateResidence(${residence.id})");

    await supabase
        .from('residence')
        .update(residence.toJson())
        .eq('id', residence.id!);

    final data = await supabase
        .from('residence')
        .select('*')
        .eq('id', residence.id!)
        .maybeSingle();

    if (data == null) {
      throw Exception("Erreur update résidence : GET après update vide");
    }

    return Residence.fromJson(data as Map<String, dynamic>);
  }

  // ------------------------------------------------------------
  // SUPPRIMER
  // ------------------------------------------------------------
  Future<void> deleteResidence(int id) async {
    _debug("deleteResidence($id)");

    final residence = await getResidenceById(id);

    if (residence == null) {
      return;
    }

    final globId = residence.globId;

    await supabase.from('residence').delete().eq('id', id);

    if (globId != null) {
      await supabase.from('glob_info').delete().eq('id', globId);

      _debug("glob_info supprimé", globId);
    }
  }
}
