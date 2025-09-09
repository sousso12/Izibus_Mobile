import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/client_model.dart';

class ClientService {
  static const String _baseUrl = 'https://ec2-18-205-103-251.compute-1.amazonaws.com:8080/api/v1';

  static Future<Client> getClientByTelephone(String telephone) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/clients/telephone/$telephone'),
      headers: {'Accept-Charset': 'utf-8'},
    );

    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');

    if (response.statusCode == 200) {
      final jsonMap = json.decode(utf8.decode(response.bodyBytes));
      return Client.fromJson(jsonMap);
    } else {
      throw Exception('Erreur de récupération du client');
    }
  }
}
