import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:izibus/Authentification/inscription.dart';
import '../processus/BusSelection.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  @override
  void initState() {
    super.initState();
    _checkRegistrationStatus();
  }

  void _checkRegistrationStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool isRegistered = prefs.getBool('is_registered') ?? false;

    await Future.delayed(const Duration(seconds: 5)); // Splash delay

    if (isRegistered) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const BusSelectionScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const InscriptionPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF11B1A9),
      body: Center(
        child: Image.asset("assets/izibus.png", width: 250),
      ),
    );
  }
}
