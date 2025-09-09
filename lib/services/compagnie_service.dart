import 'dart:convert';
import 'package:http/http.dart' as http;

import '../Models/compagnie_model.dart';


class CompagnieService {
  static const String _baseUrl = 'https://ec2-18-205-103-251.compute-1.amazonaws.com:8080/api/v1';

  static Future<List<Compagnie>> fetchCompagnies() async {
    final response = await http.get(Uri.parse('$_baseUrl/compagnies'));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Compagnie.fromJson(json)).toList();
    } else {
      throw Exception('Échec du chargement des compagnies');
    }
  }

  static Future<List<Compagnie>> searchCompagnies(String query) async {
    try {
      final responses = await Future.wait([
        http.get(Uri.parse('$_baseUrl/compagnies/by-name/$query')),
        http.get(Uri.parse('$_baseUrl/compagnies/by-email/$query')),
      ]);

      for (var response in responses) {
        if (response.statusCode == 200) {
          return [Compagnie.fromJson(json.decode(response.body))];
        }
      }
      return [];
    } catch (e) {
      throw Exception('Erreur de recherche');
    }
  }
}
