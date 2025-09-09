import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:izibus/processus/BusSelection.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:open_file/open_file.dart';
import 'package:share_plus/share_plus.dart';

class Ticket extends StatelessWidget {
  final Map<String, dynamic> trajet;
  final String compagnieNom;
  final String nomPassager;
  final String prenomPassager;
  final int nombrePlaces;
  final int montantTotal;

  const Ticket({
    super.key,
    required this.trajet,
    required this.compagnieNom,
    required this.nomPassager,
    required this.prenomPassager,
    required this.nombrePlaces,
    required this.montantTotal,
  });

  Future<void> _generateAndSharePDF(BuildContext context) async {
    try {
      // Génération du PDF
      final pdf = pw.Document();
      final dateFormat = DateFormat('dd MMM yyyy');
      final dateTrajet = trajet['dateDepart'] != null
          ? DateTime.parse(trajet['dateDepart'])
          : DateTime.now();

      // Style du PDF
      final bgColor = PdfColors.grey200;
      final red = PdfColors.red;
      final titleStyle = pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold);
      final labelStyle = pw.TextStyle(fontSize: 14, color: PdfColors.grey700);
      final valueStyle = pw.TextStyle(fontSize: 14);

      // Construction du PDF
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.all(24),
          build: (context) => pw.Container(
            color: bgColor,
            padding: const pw.EdgeInsets.all(20),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(
                  child: pw.Text(
                    'Détails de réservation',
                    style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: red),
                  ),
                ),
                pw.SizedBox(height: 20),

                _buildPDFCard('Trajet', [
                  _pdfRow('Lieu de départ', trajet['lieuDepart']),
                  _pdfRow('Lieu d\'arrivée', trajet['lieuArriver']),
                  _pdfRow('Date', dateFormat.format(dateTrajet)),
                ], titleStyle, labelStyle, valueStyle),

                _buildPDFCard('Compagnie', [
                  _pdfRow('Nom de la compagnie', compagnieNom),
                  _pdfRow('Nombre de places', nombrePlaces.toString()),
                ], titleStyle, labelStyle, valueStyle),

                _buildPDFCard('Client', [
                  _pdfRow('Nom', nomPassager),
                  _pdfRow('Prénom', prenomPassager),
                ], titleStyle, labelStyle, valueStyle),

                _buildPDFCard('Heure', [
                  _pdfRow('Départ', trajet['heureDepart'] ?? ''),
                  _pdfRow('Arrivée', trajet['heureArriver'] ?? ''),
                ], titleStyle, labelStyle, valueStyle),

                pw.SizedBox(height: 12),
                pw.Container(
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.white,
                    borderRadius: pw.BorderRadius.circular(10),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Montant total', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                      pw.Text('CFA $montantTotal', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: red)),
                    ],
                  ),
                ),

                pw.SizedBox(height: 20),
                pw.Center(
                  child: pw.Text(
                    'Merci de nous faire confiance, bon voyage !!!',
                    style: pw.TextStyle(fontSize: 14, fontStyle: pw.FontStyle.italic),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      // Sauvegarde temporaire dans le dossier de l'application
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/ticket_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await file.writeAsBytes(await pdf.save());

      // Partage immédiat du fichier
      if (!context.mounted) return;
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Votre ticket de voyage',
        subject: 'Ticket ${trajet['lieuDepart']} - ${trajet['lieuArriver']}',
      );

    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: ${e.toString()}'),
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  pw.Widget _buildPDFCard(String title, List<pw.Widget> children, pw.TextStyle titleStyle, pw.TextStyle labelStyle, pw.TextStyle valueStyle) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(10),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title, style: titleStyle),
          pw.SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  pw.Widget _pdfRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 14, color: PdfColors.grey700)),
          pw.Text(value, style: const pw.TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy');
    final dateTrajet = trajet['dateDepart'] != null
        ? DateTime.parse(trajet['dateDepart'])
        : DateTime.now();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Détails de réservation',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
            size: 30,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${trajet['lieuDepart']} - ${trajet['lieuArriver']}',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                dateFormat.format(dateTrajet),
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const Divider(thickness: 2, height: 20, color: Colors.black),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'Compagnie',
                    style: TextStyle(fontSize: 14, color: Colors.black),
                  ),
                  Text(
                    'Nbr de ticket',
                    style: TextStyle(fontSize: 14, color: Colors.black),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    compagnieNom,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    nombrePlaces.toString(),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'Nom client',
                    style: TextStyle(fontSize: 14, color: Colors.black),
                  ),
                  Text(
                    'Prénom',
                    style: TextStyle(fontSize: 14, color: Colors.black),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    nomPassager,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    prenomPassager,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'Départ',
                    style: TextStyle(fontSize: 14, color: Colors.black),
                  ),
                  Text(
                    'Arrivée',
                    style: TextStyle(fontSize: 14, color: Colors.black),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    trajet['heureDepart'] ?? '',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    trajet['heureArriver'] ?? '',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const Divider(thickness: 2, height: 30, color: Colors.black),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'TOTAL',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black),
                  ),
                  Text(
                    'CFA $montantTotal',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 80),
              const Center(
                child: Text(
                  'Merci de nous faire confiance, bon voyage !!!',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 30),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => BusSelectionScreen()
                            ),
                          );
                        },
                        icon: const Icon(Icons.home, color: Colors.white),
                        label: const Text(
                          'Accueil',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () => _generateAndSharePDF(context),
                        icon: const Icon(Icons.download, color: Colors.white),
                        label: const Text(
                          'Télécharger',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}