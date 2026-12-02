// ============================================================
// FICHIER : lib/screens/biographie/residence_list.dart
// Résidences - Version SSC1 _clean
// Basé sur evenement_list.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../models/residence_model.dart';
import '../../models/global_info_model.dart';

import '../../services/residence_service.dart';
import '../../services/global_info_service.dart';

import 'residence_detail.dart';
import 'residence_form.dart';
import '../../pdf/residence_pdf.dart';
import '../../utils/pdf_saver.dart';

class ResidenceList extends StatefulWidget {
  const ResidenceList({super.key});

  @override
  State<ResidenceList> createState() => _ResidenceListState();
}

class _ResidenceListState extends State<ResidenceList> {
  final _service = ResidenceService();
  final _globService = GlobalInfoService();

  final _idCtrl = TextEditingController();

  List<Residence> _items = [];
  List<Residence> _currentList = [];

  Map<int, GlobalInfo?> _globMap = {};

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    try {
      _items = await _service.getAllResidences();

      _globMap.clear();

      for (var r in _items) {
        if (r.globId != null) {
          final info = await _globService.getById(r.globId!);

          _globMap[r.globId!] = info;
        }
      }

      _items.sort((a, b) {
        final da = _globMap[a.globId]?.debut;
        final db = _globMap[b.globId]?.debut;

        return da!.compareTo(db!);
      });

      _currentList = List.from(_items);
    } catch (e) {
      await _popup("Erreur chargement résidence\n$e");
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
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
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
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

  Future<void> _ajouter() async {
    final updated = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        child: SizedBox(width: 420, height: 750, child: const ResidenceForm()),
      ),
    );

    if (updated == true) {
      await _charger();
    }
  }

  Future<void> _searchById() async {
    final txt = _idCtrl.text.trim();

    if (txt.isEmpty) {
      return;
    }

    final id = int.tryParse(txt);

    if (id == null) {
      await _popup("ID invalide");
      return;
    }

    final residence = await _service.getResidenceById(id);

    if (residence == null) {
      await _popup("Aucun resultat");
      return;
    }

    final updated = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ResidenceDetail(residence: residence)),
    );

    if (updated == true) {
      await _charger();
    }
  }

  // ------------------------------------------------------------
  // PDF - STUBS _clean
  // À compléter lors de residence_pdf.dart
  // ------------------------------------------------------------

  Future<void> _genererListePdf() async {
    try {
      final data = _currentList.map((r) {
        final info = _globMap[r.globId];

        final adresse = r.adresse2 == null || r.adresse2!.trim().isEmpty
            ? r.adresse1
            : "${r.adresse1}, ${r.adresse2}";

        return {
          "id": r.id,
          "debut": _fmt(info?.debut),
          "fin": _fmt(info?.fin),
          "type": info?.type ?? "RES",

          "adresse1": r.adresse1,
          "adresse2": r.adresse2 ?? "",
          "ville": r.ville,
          "province": r.etatProvince,
          "codePostal": r.codePostal,
        };
      }).toList();

      final bytes = await ResidencePdf.generateListe(
        data,
        "Liste des résidences",
      );

      final path = await savePdf(
        bytes: bytes,
        baseName: "ssc1_residence_liste",
      );

      await _popup("PDF généré :\n$path");
    } catch (e) {
      await _popup("Erreur PDF\n$e");
    }
  }

  Future<void> _genererRapportPdf() async {
    try {
      final data = _currentList.map((r) {
        final info = _globMap[r.globId];

        return {
          "id": r.id,
          "debut": _fmt(info?.debut),
          "fin": _fmt(info?.fin),

          "adresse1": r.adresse1,
          "adresse2": r.adresse2 ?? "",

          "ville": r.ville,
          "province": r.etatProvince,
          "codePostal": r.codePostal,
          "pays": r.pays ?? "",

          "telephone": r.telephone ?? "",

          "loyer": r.loyer,

          "commentaire": r.commentaire ?? "",
        };
      }).toList();

      final bytes = await ResidencePdf.generateRapport(
        data,
        "Rapport des adresses complet",
      );

      final path = await savePdf(
        bytes: bytes,
        baseName: "ssc1_residence_rapport",
      );

      await _popup("PDF généré :\n$path");
    } catch (e) {
      await _popup("Erreur PDF\n$e");
    }
  }

  Future<void> _ouvrirPdf() async {
    final choix = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text("Ouvrir PDF"),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context, "liste"),
            child: const Text("Liste"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, "rapport"),
            child: const Text("Rapport"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text("Annuler"),
          ),
        ],
      ),
    );

    if (choix == null) {
      return;
    }

    try {
      bool ok = false;

      if (choix == "liste") {
        ok = await openSavedPdfByPrefix("ssc1_residence_liste");
      } else if (choix == "rapport") {
        ok = await openSavedPdfByPrefix("ssc1_residence_rapport");
      }

      if (!ok) {
        await _popup("Aucun PDF trouvé pour ce type.");
      }
    } catch (e) {
      await _popup("Erreur ouverture PDF\n$e");
    }
  }

  Future<void> _imprimerPdf() async {
    final choix = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text("Imprimer PDF"),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context, "liste"),
            child: const Text("Liste"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, "rapport"),
            child: const Text("Rapport"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text("Annuler"),
          ),
        ],
      ),
    );

    if (choix == null) {
      return;
    }

    try {
      List<Map<String, dynamic>> data;

      if (choix == "liste") {
        data = _currentList.map((r) {
          final info = _globMap[r.globId];

          return {
            "id": r.id,
            "debut": _fmt(info?.debut),
            "fin": _fmt(info?.fin),
            "type": info?.type ?? "RES",
            "adresse1": r.adresse1,
            "adresse2": r.adresse2 ?? "",
            "ville": r.ville,
            "province": r.etatProvince,
            "codePostal": r.codePostal,
          };
        }).toList();

        final bytes = await ResidencePdf.generateListe(
          data,
          "Liste des résidences",
        );

        await Printing.layoutPdf(onLayout: (_) => bytes);
      } else {
        data = _currentList.map((r) {
          final info = _globMap[r.globId];

          return {
            "id": r.id,
            "debut": _fmt(info?.debut),
            "fin": _fmt(info?.fin),
            "adresse1": r.adresse1,
            "adresse2": r.adresse2 ?? "",
            "ville": r.ville,
            "province": r.etatProvince,
            "codePostal": r.codePostal,
            "pays": r.pays ?? "",
            "telephone": r.telephone ?? "",
            "loyer": r.loyer,
            "commentaire": r.commentaire ?? "",
          };
        }).toList();

        final bytes = await ResidencePdf.generateRapport(
          data,
          "Rapport des adresses complet",
        );

        await Printing.layoutPdf(onLayout: (_) => bytes);
      }
    } catch (e) {
      await _popup("Erreur impression PDF\n$e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: "Accueil",
          onPressed: () => Navigator.pop(context),
        ),

        title: const Text("Résidences"),

        actions: [
          IconButton(
            tooltip: "Ajouter",
            icon: const Icon(Icons.add),
            onPressed: _ajouter,
          ),

          IconButton(
            tooltip: "Tout",
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _idCtrl.clear();
              _charger();
            },
          ),

          SizedBox(
            width: 50,
            child: TextField(
              controller: _idCtrl,
              maxLength: 4,
              decoration: const InputDecoration(
                counterText: "",
                hintText: "ID",
                contentPadding: EdgeInsets.symmetric(horizontal: 4),
              ),
              keyboardType: TextInputType.number,
            ),
          ),

          IconButton(
            tooltip: "Recherche ID",
            icon: const Icon(Icons.search),
            onPressed: _searchById,
          ),

          IconButton(
            tooltip: "Liste PDF",
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: _genererListePdf,
          ),

          IconButton(
            tooltip: "Rapport PDF",
            icon: const Icon(Icons.feed),
            onPressed: _genererRapportPdf,
          ),

          IconButton(
            tooltip: "Ouvrir PDF",
            icon: const Icon(Icons.open_in_new),
            onPressed: _ouvrirPdf,
          ),

          IconButton(
            tooltip: "Imprimer",
            icon: const Icon(Icons.print),
            onPressed: _imprimerPdf,
          ),
        ],
      ),

      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _currentList.isEmpty
          ? const Center(child: Text("Aucune résidence"))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Row(
                    children: const [
                      SizedBox(
                        width: 40,
                        child: Text(
                          "ID",
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontFamily: "RobotoMono",
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      SizedBox(width: 8),

                      SizedBox(
                        width: 80,
                        child: Text(
                          "Début",
                          style: TextStyle(
                            fontFamily: "RobotoMono",
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      SizedBox(width: 8),

                      SizedBox(
                        width: 80,
                        child: Text(
                          "Fin",
                          style: TextStyle(
                            fontFamily: "RobotoMono",
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      SizedBox(width: 8),

                      SizedBox(
                        width: 40,
                        child: Text(
                          "Type",
                          style: TextStyle(
                            fontFamily: "RobotoMono",
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      SizedBox(width: 8),

                      SizedBox(
                        width: 280,
                        child: Text(
                          "Adresse",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      SizedBox(width: 8),

                      SizedBox(
                        width: 120,
                        child: Text(
                          "Ville",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      SizedBox(width: 8),

                      SizedBox(
                        width: 120,
                        child: Text(
                          "Province",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      SizedBox(width: 8),

                      SizedBox(
                        width: 100,
                        child: Text(
                          "Code postal",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: ListView.builder(
                    itemCount: _currentList.length,
                    itemBuilder: (_, index) {
                      final r = _currentList[index];

                      final info = _globMap[r.globId];

                      final id4 = r.id.toString().padLeft(4, ' ');

                      final debut = _fmt(info?.debut);

                      final fin = _fmt(info?.fin);

                      final type = (info?.type ?? "RES").padRight(4);

                      final adresse = _adresseComplete(r);

                      return GestureDetector(
                        onTap: () async {
                          final updated = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ResidenceDetail(residence: r),
                            ),
                          );

                          if (updated == true) {
                            await _charger();
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 2,
                            horizontal: 8,
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 40,
                                child: Text(
                                  id4,
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    fontFamily: "RobotoMono",
                                    fontSize: 13,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 8),

                              SizedBox(
                                width: 80,
                                child: Text(
                                  debut,
                                  style: const TextStyle(
                                    fontFamily: "RobotoMono",
                                    fontSize: 13,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 8),

                              SizedBox(
                                width: 80,
                                child: Text(
                                  fin == "-" ? "          " : fin,
                                  style: const TextStyle(
                                    fontFamily: "RobotoMono",
                                    fontSize: 13,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 8),

                              SizedBox(
                                width: 40,
                                child: Text(
                                  type,
                                  style: const TextStyle(
                                    fontFamily: "RobotoMono",
                                    fontSize: 13,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 8),

                              SizedBox(
                                width: 280,
                                child: Text(
                                  adresse,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),

                              const SizedBox(width: 8),

                              SizedBox(
                                width: 120,
                                child: Text(
                                  r.ville,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),

                              const SizedBox(width: 8),

                              SizedBox(
                                width: 120,
                                child: Text(
                                  r.etatProvince,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),

                              const SizedBox(width: 8),

                              SizedBox(width: 100, child: Text(r.codePostal)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(8),
        child: ElevatedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Quitter"),
        ),
      ),
    );
  }
}
