import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'formulaire.dart';
import 'package:intl/intl.dart';

class Horaire extends StatefulWidget {
  final String compagnieId;
  const Horaire({super.key, required this.compagnieId });

  @override
  State<Horaire> createState() => _HoraireState();
}

class _HoraireState extends State<Horaire> {
  List<dynamic> _horaires = [];
  bool _isLoading = true;
  String _compagnieNom = 'Chargement...';
  String _compagnieTelephone = 'XX XX XX XX';
  // On conserve un formateur au cas où
  final DateFormat _dateFormatter = DateFormat('yyyy-MM-dd');

  @override
  void initState() {
    super.initState();
    _loadTrajets();
    _loadCompagnieInfo();
  }

  Future<void> _loadTrajets() async {
    try {
      // Assure-toi que l'adresse IP est bien celle attendue
      final response = await http.get(
        Uri.parse('https://ec2-18-205-103-251.compute-1.amazonaws.com:8080/api/v1/trajets/compagnie/${widget.compagnieId}'),
        headers: {'Accept-Charset': 'utf-8'},
      );

      if (response.statusCode == 200 && mounted) {
        final String decodedBody = utf8.decode(response.bodyBytes);
        print('Réponse trajets: $decodedBody');
        setState(() {
          _horaires = json.decode(decodedBody);
          _isLoading = false;
        });
      } else {
        print("Erreur lors du chargement des trajets: ${response.statusCode}");
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    } catch (e) {
      print("Exception lors du chargement des trajets: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadCompagnieInfo() async {
    try {
      final response = await http.get(
        Uri.parse('https://ec2-18-205-103-251.compute-1.amazonaws.com:8080/api/v1/compagnies/${widget.compagnieId}'),
        headers: {'Accept-Charset': 'utf-8'},
      );

      if (response.statusCode == 200 && mounted) {
        final String decodedBody = utf8.decode(response.bodyBytes);
        final data = json.decode(decodedBody);
        setState(() {
          _compagnieNom = data['nomCompagnie']?.toString() ?? 'Nom inconnu';
          _compagnieTelephone = data['telephoneCompagnie']?.toString() ?? 'XX XX XX XX';
        });
      }
    } catch (e) {
      print("Erreur lors du chargement des infos de compagnie: $e");
      // Conserver les valeurs par défaut
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'Date non définie';
    try {
      // Convertir la chaîne en DateTime
      DateTime parsedDate = DateTime.parse(dateStr);
      // Si tu préfères afficher le format 'dd MMM yyyy', utilise ceci :
      return DateFormat('dd MMM yyyy', 'fr_FR').format(parsedDate);
      // Sinon, si tu souhaites simplement afficher 'yyyy-MM-dd' :
      // return dateStr;
    } catch (e) {
      print('Erreur de formatage de date: $dateStr, error: $e');
      return 'Date invalide';
    }
  }


  String _formatHeure(String? heureStr) {
    try {
      if (heureStr == null) return '--:--';
      // On prend seulement HH:mm pour l'heure
      final timeParts = heureStr.split(':').take(2).join(':');
      return timeParts;
    } catch (e) {
      return '--:--';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal,
      appBar: AppBar(
        toolbarHeight: 70,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
        ),
        actions: [
          CircleAvatar(
            radius: 25,
            backgroundImage: const AssetImage('assets/profil.jpeg'),
          ),
          const SizedBox(width: 20),
        ],
        backgroundColor: Colors.teal,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 14.0),
            padding: const EdgeInsets.all(34.0),
            decoration: const BoxDecoration(color: Color(0xFF3A2955)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _compagnieNom,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Téléphone : $_compagnieTelephone",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  "+2 ans",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black, width: 1.0)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Text(
                      "Choisir l’horaire de votre choix",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _horaires.isEmpty
                        ? const Center(child: Text("Aucun trajet disponible"))
                        : ListView.builder(
                      itemCount: _horaires.length,
                      itemBuilder: (context, index) {
                        final trajet = _horaires[index];
                        final places = trajet['nombrePlaces'] as int?;
                        // Formatage de la date via la fonction dédiée
                        final String formattedDate = _formatDate(trajet['date']?.toString());
                        final String formattedHeure = "${_formatHeure(trajet['heureDepart']?.toString())} → ${_formatHeure(trajet['heureArriver']?.toString())}";

                        return GestureDetector(
                          onTap: () => (places ?? 0) > 0
                              ? Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => Formulaire(trajet: trajet, compagnieNom: _compagnieNom),
                            ),
                          )
                              : null,
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
                            padding: const EdgeInsets.all(16.0),
                            decoration: BoxDecoration(
                                color: const Color(0xFFEFEFEF),
                                borderRadius: BorderRadius.circular(8.0)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.calendar_today, size: 16, color: Colors.black),
                                        const SizedBox(width: 8),
                                        Text(
                                          formattedDate,
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      "${trajet['prix']?.toStringAsFixed(0) ?? '0'} CFA",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      formattedHeure,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "De ${trajet['lieuDepart']} à ${trajet['lieuArriver']}",
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Container(
                                      decoration: BoxDecoration(
                                          color: (places ?? 0) > 0 ? Colors.green : Colors.red,
                                          borderRadius: BorderRadius.circular(8.0)),
                                      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                                      child: Text(
                                        (places ?? 0) > 0 ? 'Disponible' : 'Complet',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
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
