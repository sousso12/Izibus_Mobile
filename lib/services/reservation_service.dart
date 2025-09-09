import 'dart:convert';
import 'package:http/http.dart' as http;

class ReservationService {
  final String baseUrl;

  ReservationService({required this.baseUrl});

  Future<bool> reserverEtPayer({
    required Map<String, dynamic> reservation,
    required String modePaiement,
    required double montant,
  }) async {
    final url = Uri.parse('$baseUrl/reserver-payer');

    final body = jsonEncode({
      "reservation": reservation,
      "modePaiement": modePaiement,
      "montant": montant,
    });

    print(jsonEncode({
      "reservation": reservation,
      "modePaiement": modePaiement,
      "montant": montant,
    }));


    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      print('Erreur API: ${response.statusCode} - ${response.body}');
      return false;
    }
  }
}
