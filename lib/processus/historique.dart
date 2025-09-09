import 'dart:convert';
import 'package:convex_bottom_bar/convex_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../Helper/SharedPrefsHelper.dart';
import '../Models/transaction_model.dart';
import 'BusSelection.dart';


class Historique extends StatefulWidget {
  @override
  State<Historique> createState() => _HistoriqueState();
}

class _HistoriqueState extends State<Historique> {
  List<Paiement> transactions = [];
  bool isLoading = true;
  int _currentIndex = 1; // Historique par défaut

  @override
  void initState() {
    super.initState();
    fetchPaiements();
  }

  Future<void> fetchPaiements() async {
    try {
      String idStr = await SharedPrefsHelper.getUserIdAsync();
      if (idStr.isEmpty) {
        print('Aucun ID utilisateur trouvé');
        return;
      }

      int clientId = int.tryParse(idStr) ?? 0;
      if (clientId == 0) {
        print('ID utilisateur invalide');
        return;
      }

      final response = await http.get(
        Uri.parse('https://ec2-18-205-103-251.compute-1.amazonaws.com:8080/api/v1/paiements/client/$clientId'),
      );

      print('Status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        List jsonResponse = jsonDecode(response.body);
        print('Données décodées: $jsonResponse');

        setState(() {
          transactions = jsonResponse.map((e) => Paiement.fromJson(e)).toList().reversed.toList();
          isLoading = false;
        });
      } else {
        throw Exception('Échec du chargement des paiements');
      }
    } catch (e) {
      print('Erreur fetchPaiements: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Historique",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            const Text(
              "Liste des transactions",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: isLoading
                  ? Center(child: CircularProgressIndicator())
                  : transactions.isEmpty
                  ? Center(child: Text("Aucune transaction trouvée"))
                  : ListView.separated(
                itemCount: transactions.length,
                separatorBuilder: (context, index) =>
                const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final transaction = transactions[index];
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.shade300,
                          blurRadius: 6,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.credit_card,
                                size: 36, color: Colors.black),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  transaction.nomCompagnie,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  transaction.date,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              "CFA ${transaction.montant}",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.teal,
                                borderRadius:
                                BorderRadius.circular(5),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              child: const Text(
                                "Payé",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildBottomNavigationBar() {
    return ConvexAppBar(
      style: TabStyle.react,
      backgroundColor: Colors.teal,
      activeColor: Colors.white,
      items: [
        TabItem(icon: Icons.home, title: 'Accueil'),
        TabItem(icon: Icons.history, title: 'Historique'),
      ],
      initialActiveIndex: _currentIndex,
      onTap: (index) {
        setState(() {
          _currentIndex = index;
        });

        if (index == 0) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => BusSelectionScreen()),
          );
        }
      },
    );
  }
}
