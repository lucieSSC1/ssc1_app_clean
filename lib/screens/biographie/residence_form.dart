// ============================================================
// FICHIER : lib/screens/biographie/residence_form.dart
// FORMULAIRE SSC1 — Résidence (_clean)
// Base de travail sauvegarde
// ============================================================

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/residence_model.dart';
import '../../models/global_info_model.dart';

import '../../services/residence_service.dart';
import '../../services/global_info_service.dart';

class ResidenceForm extends StatefulWidget {
  final Residence? residence;

  const ResidenceForm({super.key, this.residence});

  @override
  State<ResidenceForm> createState() => _ResidenceFormState();
}

class _ResidenceFormState extends State<ResidenceForm> {
  final _resService = ResidenceService();
  final _globService = GlobalInfoService();

  DateTime? _debut;
  DateTime? _fin;
  String _type = "RES";

  final _adresse1Ctrl = TextEditingController();
  final _adresse2Ctrl = TextEditingController();

  final _villeCtrl = TextEditingController();
  final _etatProvinceCtrl = TextEditingController();
  final _codePostalCtrl = TextEditingController();

  final _paysCtrl = TextEditingController();
  final _casierPostalCtrl = TextEditingController();
  final _telephoneCtrl = TextEditingController();

  final _loyerCtrl = TextEditingController();

  final _commentaireCtrl = TextEditingController();

  bool _loading = false;
  bool _showErrors = false;

  @override
  void initState() {
    super.initState();
    _chargerInitial();
  }

  Future<void> _chargerInitial() async {
    if (widget.residence == null) {
      _debut = DateTime.now();
      _fin = null;

      setState(() {});
      return;
    }

    final r = widget.residence!;

    _adresse1Ctrl.text = r.adresse1;
    _adresse2Ctrl.text = r.adresse2 ?? "";

    _villeCtrl.text = r.ville;
    _etatProvinceCtrl.text = r.etatProvince;
    _codePostalCtrl.text = r.codePostal;

    _paysCtrl.text = r.pays ?? "";
    _casierPostalCtrl.text = r.casierPostal ?? "";
    _telephoneCtrl.text = r.telephone ?? "";

    _loyerCtrl.text = r.loyer == null ? "" : r.loyer.toString();

    _commentaireCtrl.text = r.commentaire ?? "";

    if (r.globId != null) {
      final info = await _globService.getById(r.globId!);

      if (info != null) {
        _debut = info.debut;
        _fin = info.fin;
        _type = info.type;
      }
    }

    setState(() {});
  }

  Map<String, String?> _validate() {
    final errors = <String, String?>{};

    if (_debut == null) {
      errors['debut'] = "Date début obligatoire";
    }

    if (_adresse1Ctrl.text.trim().isEmpty) {
      errors['adresse1'] = "Adresse 1 obligatoire";
    }

    if (_villeCtrl.text.trim().isEmpty) {
      errors['ville'] = "Ville obligatoire";
    }

    if (_etatProvinceCtrl.text.trim().isEmpty) {
      errors['etatProvince'] = "Province / État obligatoire";
    }

    if (_codePostalCtrl.text.trim().isEmpty) {
      errors['codePostal'] = "Code postal obligatoire";
    }

    if (_debut != null && _fin != null && _fin!.isBefore(_debut!)) {
      errors['dates'] = "Fin doit être égale ou ultérieure à début";
    }

    return errors;
  }

  // MODIFICATION
  void _refreshErrors() {
    if (_showErrors) {
      setState(() {});
    }
  }

  // MODIFICATION
  String _fmt(DateTime? d) {
    if (d == null) {
      return "-";
    }

    return "${d.day.toString().padLeft(2, '0')}-"
        "${d.month.toString().padLeft(2, '0')}-"
        "${d.year}";
  }

  Future<void> _pickDate(bool isDebut) async {
    final now = DateTime.now();

    final initialDate = isDebut ? (_debut ?? now) : (_fin ?? now);

    final d = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1),
      lastDate: DateTime(9999),
    );

    if (d == null) return;

    setState(() {
      if (isDebut) {
        _debut = d;
      } else {
        _fin = d;
      }
    });
  }

  Future<void> _save() async {
    final errors = _validate();

    if (errors.isNotEmpty) {
      setState(() {
        _showErrors = true;
      });
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      GlobalInfo glob = GlobalInfo(
        id: widget.residence?.globId,
        debut: _debut,
        fin: _fin,
        type: "RES",
      );

      if (glob.id == null) {
        glob = await _globService.create(glob);
      } else {
        glob = await _globService.update(glob);
      }

      Residence residence = Residence(
        id: widget.residence?.id,
        globId: glob.id,

        adresse1: _adresse1Ctrl.text.trim(),
        adresse2: _adresse2Ctrl.text.trim().isEmpty
            ? null
            : _adresse2Ctrl.text.trim(),

        ville: _villeCtrl.text.trim(),
        etatProvince: _etatProvinceCtrl.text.trim(),
        codePostal: _codePostalCtrl.text.trim(),

        pays: _paysCtrl.text.trim().isEmpty ? null : _paysCtrl.text.trim(),

        casierPostal: _casierPostalCtrl.text.trim().isEmpty
            ? null
            : _casierPostalCtrl.text.trim(),

        telephone: _telephoneCtrl.text.trim().isEmpty
            ? null
            : _telephoneCtrl.text.trim(),

        commentaire: _commentaireCtrl.text.trim().isEmpty
            ? null
            : _commentaireCtrl.text.trim(),

        loyer: _loyerCtrl.text.trim().isEmpty
            ? null
            : double.tryParse(_loyerCtrl.text.trim()),
      );

      if (residence.id == null) {
        await _resService.createResidence(residence);
      } else {
        await _resService.updateResidence(residence);
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      String msg = "Erreur système lors de la sauvegarde";

      if (e is PostgrestException) {
        print("DEBUG-SUPABASE");
        print("code=${e.code}");
        print("message=${e.message}");
        print("details=${e.details}");
        print("hint=${e.hint}");

        msg =
            "Erreur Supabase (${e.code}) : "
            "${e.message}";
      }

      await _popup(msg);
    }

    setState(() {
      _loading = false;
    });
  }

  Future<void> _popup(String msg) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text("Info"),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final errors = _showErrors ? _validate() : <String, String?>{};

    return SizedBox(
      width: 420,
      height: 750,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: Theme.of(context).primaryColor,
            child: Text(
              widget.residence == null ? "Ajouter" : "Modifier",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          if (_loading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ListView(
                  children: [
                    Row(
                      children: [
                        const SizedBox(
                          width: 100,
                          child: Text(
                            "Début",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            _pickDate(true);
                          },
                          child: Text(_fmt(_debut)),
                        ),
                      ],
                    ),

                    Row(
                      children: [
                        const SizedBox(
                          width: 100,
                          child: Text(
                            "Fin",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            _pickDate(false);
                          },
                          child: Text(_fmt(_fin)),
                        ),
                      ],
                    ),

                    if (errors['dates'] != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 100),
                        child: Text(
                          errors['dates']!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      ),

                    Row(
                      children: [
                        const SizedBox(
                          width: 100,
                          child: Text(
                            "Type",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Expanded(child: Text(_type)),
                      ],
                    ),

                    TextField(
                      controller: _adresse1Ctrl,
                      onChanged: (_) => _refreshErrors(),
                      decoration: InputDecoration(
                        labelText: "Adresse 1",
                        errorText: errors['adresse1'],
                      ),
                    ),

                    TextField(
                      controller: _adresse2Ctrl,
                      decoration: const InputDecoration(labelText: "Adresse 2"),
                    ),

                    TextField(
                      controller: _villeCtrl,
                      onChanged: (_) => _refreshErrors(),
                      decoration: InputDecoration(
                        labelText: "Ville",
                        errorText: errors['ville'],
                      ),
                    ),

                    TextField(
                      controller: _etatProvinceCtrl,
                      onChanged: (_) => _refreshErrors(),
                      decoration: InputDecoration(
                        labelText: "Province / État",
                        errorText: errors['etatProvince'],
                      ),
                    ),

                    TextField(
                      controller: _codePostalCtrl,
                      onChanged: (_) => _refreshErrors(),
                      decoration: InputDecoration(
                        labelText: "Code postal",
                        errorText: errors['codePostal'],
                      ),
                    ),

                    TextField(
                      controller: _paysCtrl,
                      decoration: const InputDecoration(labelText: "Pays"),
                    ),

                    TextField(
                      controller: _casierPostalCtrl,
                      decoration: const InputDecoration(
                        labelText: "Boîte postale",
                      ),
                    ),

                    TextField(
                      controller: _telephoneCtrl,
                      decoration: const InputDecoration(labelText: "Téléphone"),
                    ),

                    TextField(
                      controller: _loyerCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: "Loyer"),
                    ),

                    TextField(
                      controller: _commentaireCtrl,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: "Commentaires",
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ElevatedButton(
                          onPressed: _save,
                          child: const Text("Enregistrer"),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context, false);
                          },
                          child: const Text("Annuler"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
