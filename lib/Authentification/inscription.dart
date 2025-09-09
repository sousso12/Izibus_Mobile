import 'package:flutter/material.dart';
import 'package:izibus/Authentification/Verification_otp.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../Helper/SharedPrefsHelper.dart';
import '../services/client_service.dart';

class InscriptionPage extends StatefulWidget {
  const InscriptionPage({super.key});

  @override
  State<InscriptionPage> createState() => _InscriptionPageState();
}

class _InscriptionPageState extends State<InscriptionPage> {
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _telephoneController = TextEditingController();
  bool _isLoading = false;

  String _selectedCountryCode = "+228";
  final List<String> _countryCodes = ["+33", "+225", "+221", "+237", "+229", "+228", "+223"];

  final String backendUrl = "https://ec2-18-205-103-251.compute-1.amazonaws.com:8080/api/v1/register/client";

  void _submitForm() async {
    if (_isLoading) return;

    String nom = _nomController.text.trim();
    String prenom = _prenomController.text.trim();
    String telephone = _telephoneController.text.trim();
    String fullPhone = "$_selectedCountryCode$telephone";

    if (nom.isEmpty || prenom.isEmpty || telephone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Tous les champs sont requis.")),
      );
      return;
    }

    if (!RegExp(r'^[0-9]+$').hasMatch(telephone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Le numéro de téléphone doit être valide.")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      var response = await http.post(
        Uri.parse(backendUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nomClient": nom,
          "prenomClient": prenom,
          "telephoneClient": fullPhone,
        }),
      );

      if (response.statusCode == 200) {
        // 🔄 Récupération du client après enregistrement
        final client = await ClientService.getClientByTelephone(fullPhone);

        await SharedPrefsHelper.setRegistered(true);
        await SharedPrefsHelper.setPhone(fullPhone);
        await SharedPrefsHelper.setUserId(client.id);

        //print("Client ID enregistré : ${Sha.getString('user_id')}");
        //await prefs.setString('user_nom', client.nomClient);
        //await prefs.setString('user_prenom', client.prenomClient);

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VerificationOtpPage(phoneNumber: fullPhone),

          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur : ${response.body}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur réseau : ${e.toString()}")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 70),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Bienvenue,",
                style: TextStyle(fontSize: 33, fontWeight: FontWeight.bold, color: Colors.teal),
              ),
              const SizedBox(height: 36),
              const Center(
                child: Text(
                  "Entrez vos informations requises",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54),
                ),
              ),
              const SizedBox(height: 34),
              Center(child: Image.asset('assets/inscription.png', height: 150)),
              const SizedBox(height: 34),
              TextField(
                controller: _nomController,
                decoration: _buildInputDecoration("Entrez votre Nom"),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _prenomController,
                decoration: _buildInputDecoration("Entrez votre Prénom"),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  DropdownButton<String>(
                    value: _selectedCountryCode,
                    items: _countryCodes.map((String code) {
                      return DropdownMenuItem<String>(
                        value: code,
                        child: Text(code),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedCountryCode = newValue!;
                      });
                    },
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _telephoneController,
                      keyboardType: TextInputType.phone,
                      decoration: _buildInputDecoration("Numéro de Téléphone"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 45),
              Center(
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 80),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                  )
                      : const Text("S'inscrire", style: TextStyle(fontSize: 20, color: Colors.white)),

                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hintText) {
    return InputDecoration(
      hintText: hintText,
      filled: true,
      fillColor: Colors.grey[200],
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(15.0)),
        borderSide: BorderSide.none,
      ),
    );
  }
}
