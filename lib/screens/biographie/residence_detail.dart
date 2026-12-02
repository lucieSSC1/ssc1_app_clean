// ============================================================
// FICHIER : lib/screens/biographie/residence_detail.dart
// Résidence - Version SSC1 _clean
// ============================================================

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../models/residence_model.dart';
import '../../models/global_info_model.dart';

import '../../services/residence_service.dart';
import '../../services/global_info_service.dart';

import 'residence_form.dart';

import '../../pdf/residence_fiche_pdf.dart';

class ResidenceDetail extends StatefulWidget {
  final Residence residence;

  const ResidenceDetail({super.key, required this.residence});

  @override
  State<ResidenceDetail> createState() => _ResidenceDetailState();
}

class _ResidenceDetailState extends State<ResidenceDetail> {
  final _service = ResidenceService();
  final _globService = GlobalInfoService();

  GlobalInfo? _info;

  bool _loading = true;

  Residence? _residence;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    setState(() => _loading = true);

    final residence = await _service.getResidenceById(widget.residence.id!);

    _residence = residence;

    if (residence?.globId != null) {
      _info = await _globService.getById(residence!.globId!);
    }

    setState(() => _loading = false);
  }

  String _fmt(DateTime? d) {
    if (d == null) {
      return "-";
    }

    return "${d.day.toString().padLeft(2, '0')}-"
        "${d.month.toString().padLeft(2, '0')}-"
        "${d.year}";
  }

  String _adresseComplete(Residence r) {
    final a1 = r.adresse1.trim();

    final a2 = (r.adresse2 ?? "").trim();

    if (a2.isEmpty) {
      return a1;
    }

    return "$a1, $a2";
  }

  Future<void> _modifier() async {
    if (_residence == null) return;

    final updated = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        child: SizedBox(
          width: 420,
          child: ResidenceForm(residence: _residence),
        ),
      ),
    );

    if (updated == true) {
      await _charger();
    }
  }

  Future<void> _supprimer() async {
    if (_residence == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text("Supprimer"),
        content: Text("Supprimer cette résidence ?"),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Supprimer"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Annuler"),
          ),
        ],
      ),
    );

    if (confirm != true) {
      return;
    }

    await _service.deleteResidence(_residence!.id!);

    if (!mounted) return;

    Navigator.pop(context, true);
  }

  Future<void> _imprimerPDFIndividuel() async {
    if (_residence == null) return;

    final r = _residence!;

    final dataResidence = {
      "id": r.id,
      "adresse": _adresseComplete(r),
      "ville": r.ville,
      "etatProvince": r.etatProvince,
      "codePostal": r.codePostal,
      "pays": r.pays ?? "—",
      "casierPostal": r.casierPostal ?? "—",
      "telephone": r.telephone ?? "—",
      "loyer": r.loyer == null
          ? "—"
          : "${r.loyer!.toStringAsFixed(2).replaceAll('.', ',')} \$",
      "commentaire": r.commentaire ?? "",
    };

    final dataGlob = {
      "debut": _fmt(_info?.debut),
      "fin": _fmt(_info?.fin),
      "type": _info?.type ?? "RES",
    };

    final bytes = await ResidenceFichePdf.generate(
      residence: dataResidence,
      glob: dataGlob,
    );

    await Printing.layoutPdf(onLayout: (_) => bytes);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final r = _residence!;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context, true),
        ),
        title: const Text("Fiche résidence"),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: "Modifier",
            onPressed: _modifier,
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: "Supprimer",
            onPressed: _supprimer,
          ),
          IconButton(
            icon: const Icon(Icons.print),
            tooltip: "Imprimer",
            onPressed: _imprimerPDFIndividuel,
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                _ligne("ID", "${r.id}"),

                _ligne("Début", _fmt(_info?.debut)),

                _ligne("Fin", _fmt(_info?.fin)),

                _ligne("Type", _info?.type ?? "RES"),

                _ligne("Adresse", _adresseComplete(r)),

                _ligne("Ville", r.ville),

                _ligne("Province / État", r.etatProvince),

                _ligne("Code postal", r.codePostal),

                _ligne("Pays", r.pays ?? "—"),

                _ligne("Boîte postale", r.casierPostal ?? "—"),

                _ligne("Téléphone", r.telephone ?? "—"),

                _ligne("Loyer", r.loyer == null ? "—" : "${r.loyer}"),

                _ligne("Commentaires", r.commentaire ?? "—"),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _ligne(String label, String valeur) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(valeur)),
        ],
      ),
    );
  }
}
