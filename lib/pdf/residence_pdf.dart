// ============================================================
// FICHIER : lib/pdf/residence_pdf.dart
// SSC1 - Résidences
// Liste PDF
// ============================================================

import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/services.dart' show rootBundle;

class ResidencePdf {
  static Future<Uint8List> generateListe(
    List<dynamic> data,
    String titre,
  ) async {
    final pdf = pw.Document();

    final roboto = pw.Font.ttf(
      await rootBundle.load("assets/fonts/Roboto-Regular.ttf"),
    );

    final robotoBold = pw.Font.ttf(
      await rootBundle.load("assets/fonts/Roboto-Bold.ttf"),
    );

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),

        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            "Page ${context.pageNumber} de ${context.pagesCount}",
            style: pw.TextStyle(font: roboto, fontSize: 9),
          ),
        ),

        build: (context) => [
          pw.Text(
            titre,
            style: pw.TextStyle(
              font: robotoBold,
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),

          pw.SizedBox(height: 20),

          pw.Row(
            children: [
              pw.SizedBox(width: 35, child: _header("ID", robotoBold)),

              pw.SizedBox(width: 10),

              pw.SizedBox(width: 70, child: _header("Début", robotoBold)),

              pw.SizedBox(width: 5),

              pw.SizedBox(width: 70, child: _header("Fin", robotoBold)),

              pw.SizedBox(width: 5),

              pw.SizedBox(width: 40, child: _header("Type", robotoBold)),

              pw.SizedBox(width: 10),

              pw.Expanded(child: _header("Adresse", robotoBold)),
            ],
          ),

          pw.SizedBox(height: 8),

          ...data.map((e) {
            final id = (e["id"] ?? "").toString().padLeft(4, ' ');

            final debut = e["debut"] ?? "";
            final fin = e["fin"] ?? "";
            final type = e["type"] ?? "";

            final adresse1 = e["adresse1"] ?? "";
            final adresse2 = e["adresse2"] ?? "";

            final ville = e["ville"] ?? "";
            final province = e["province"] ?? "";
            final codePostal = e["codePostal"] ?? "";

            final ligneAdresse = adresse2.toString().trim().isEmpty
                ? adresse1
                : "$adresse1, $adresse2";

            final ligneVille = "$ville, $province, $codePostal";

            return pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 8),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.SizedBox(
                    width: 35,
                    child: pw.Text(
                      id,
                      textAlign: pw.TextAlign.right,
                      style: pw.TextStyle(font: roboto, fontSize: 9),
                    ),
                  ),

                  pw.SizedBox(width: 10),

                  pw.SizedBox(
                    width: 70,
                    child: pw.Text(
                      debut,
                      style: pw.TextStyle(font: roboto, fontSize: 9),
                    ),
                  ),

                  pw.SizedBox(width: 5),

                  pw.SizedBox(
                    width: 70,
                    child: pw.Text(
                      fin,
                      style: pw.TextStyle(font: roboto, fontSize: 9),
                    ),
                  ),

                  pw.SizedBox(width: 5),

                  pw.SizedBox(
                    width: 40,
                    child: pw.Text(
                      type,
                      style: pw.TextStyle(font: roboto, fontSize: 9),
                    ),
                  ),

                  pw.SizedBox(width: 10),

                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          ligneAdresse,
                          style: pw.TextStyle(font: roboto, fontSize: 9),
                        ),

                        pw.Text(
                          ligneVille,
                          style: pw.TextStyle(font: roboto, fontSize: 9),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );

    return pdf.save();
  }

  static pw.Widget _header(String text, pw.Font font) {
    return pw.Text(
      text,
      style: pw.TextStyle(
        font: font,
        fontSize: 11,
        fontWeight: pw.FontWeight.bold,
      ),
    );
  }

  static Future<Uint8List> generateRapport(
    List<dynamic> data,
    String titre,
  ) async {
    final pdf = pw.Document();

    final roboto = pw.Font.ttf(
      await rootBundle.load("assets/fonts/Roboto-Regular.ttf"),
    );

    final robotoBold = pw.Font.ttf(
      await rootBundle.load("assets/fonts/Roboto-Bold.ttf"),
    );

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),

        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            "Page ${context.pageNumber} de ${context.pagesCount}",
            style: pw.TextStyle(font: roboto, fontSize: 9),
          ),
        ),

        build: (context) => [
          pw.Text(
            titre,
            style: pw.TextStyle(
              font: robotoBold,
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),

          pw.SizedBox(height: 20),

          ...data.map((e) {
            final id = (e["id"] ?? "").toString().padLeft(4, '0');

            final debut = e["debut"] ?? "";

            final fin = e["fin"] == "-" ? "" : (e["fin"] ?? "");

            final adresse1 = e["adresse1"] ?? "";
            final adresse2 = e["adresse2"] ?? "";

            final ville = e["ville"] ?? "";
            final province = e["province"] ?? "";
            final codePostal = e["codePostal"] ?? "";
            final pays = e["pays"] ?? "";

            final telephone = e["telephone"] ?? "";

            final commentaire = (e["commentaire"] ?? "").toString();

            final loyer = e["loyer"];

            final ligneAdresse = adresse2.toString().trim().isEmpty
                ? adresse1
                : "$adresse1, $adresse2";

            final ligneVille = "$ville, $province, $codePostal, $pays";

            final loyerTexte = loyer == null
                ? ""
                : "${(loyer as num).toStringAsFixed(2).replaceAll('.', ',')} \$";

            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  children: [
                    pw.Text(
                      "ID : ",
                      style: pw.TextStyle(font: robotoBold, fontSize: 9),
                    ),

                    pw.Text(id, style: pw.TextStyle(font: roboto, fontSize: 9)),

                    pw.SizedBox(width: 12),

                    pw.Text(
                      "Début : ",
                      style: pw.TextStyle(font: robotoBold, fontSize: 9),
                    ),

                    pw.Text(
                      debut,
                      style: pw.TextStyle(font: roboto, fontSize: 9),
                    ),

                    pw.SizedBox(width: 12),

                    pw.Text(
                      "Fin : ",
                      style: pw.TextStyle(font: robotoBold, fontSize: 9),
                    ),

                    pw.Text(
                      fin,
                      style: pw.TextStyle(font: roboto, fontSize: 9),
                    ),

                    pw.Spacer(),

                    pw.Text(
                      "Loyer : ",
                      style: pw.TextStyle(font: robotoBold, fontSize: 9),
                    ),

                    pw.Text(
                      loyerTexte,
                      style: pw.TextStyle(font: roboto, fontSize: 9),
                    ),
                  ],
                ),

                pw.SizedBox(height: 4),

                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      "Adresse : ",
                      style: pw.TextStyle(font: robotoBold, fontSize: 9),
                    ),

                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            ligneAdresse,
                            style: pw.TextStyle(font: roboto, fontSize: 9),
                          ),

                          pw.Text(
                            ligneVille,
                            style: pw.TextStyle(font: roboto, fontSize: 9),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                pw.SizedBox(height: 4),

                pw.Row(
                  children: [
                    pw.Text(
                      "Téléphone : ",
                      style: pw.TextStyle(font: robotoBold, fontSize: 9),
                    ),

                    pw.Text(
                      telephone,
                      style: pw.TextStyle(font: roboto, fontSize: 9),
                    ),
                  ],
                ),

                pw.SizedBox(height: 4),

                pw.Text(
                  "Commentaires :",
                  style: pw.TextStyle(font: robotoBold, fontSize: 9),
                ),

                pw.Text(
                  commentaire.isEmpty ? " " : commentaire,
                  style: pw.TextStyle(font: roboto, fontSize: 9),
                ),

                pw.SizedBox(height: 6),

                pw.Divider(),

                pw.SizedBox(height: 6),
              ],
            );
          }),
        ],
      ),
    );

    return pdf.save();
  }
}
