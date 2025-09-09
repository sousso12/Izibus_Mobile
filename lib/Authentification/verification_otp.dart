import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:izibus/processus/BusSelection.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VerificationOtpPage extends StatefulWidget {
  final String phoneNumber;
  const VerificationOtpPage({Key? key, required this.phoneNumber}) : super(key: key);

  @override
  _VerificationOtpPageState createState() => _VerificationOtpPageState();
}

class _VerificationOtpPageState extends State<VerificationOtpPage> {
  final List<TextEditingController> _otpControllers = List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());
  bool isLoading = false;
  String errorMessage = "";
  int resendCooldown = 0;
  bool canResend = true;
  Timer? _cooldownTimer;
  int _attemptCount = 0;
  final int _maxAttempts = 3;
  bool _longCooldown = false;

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  String _formatDuration(int seconds) {
    return '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  void _handleOtpInput(int index, String value) {
    if (value.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    }
    if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  Future<void> verifierOTP() async {
    if (isLoading || !mounted) return;

    String otp = _otpControllers.map((controller) => controller.text).join();
    if (otp.length != 6) {
      if (mounted) {
        setState(() => errorMessage = "Le code doit contenir 6 chiffres");
      }
      return;
    }

    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = "";
      });
    }

    try {
      final encodedPhone = Uri.encodeComponent(widget.phoneNumber);
      final uri = Uri.parse(
        "https://ec2-18-205-103-251.compute-1.amazonaws.com:8080/api/v1/verify/client?phoneNumber=$encodedPhone&code=$otp",
      );

      final response = await http.post(uri);

      if (response.statusCode == 200 && mounted) {
        // // Récupérer l'ID utilisateur depuis SharedPreferences
        // SharedPreferences prefs = await SharedPreferences.getInstance();
        // String? userId = prefs.getString('user_id');

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => BusSelectionScreen(
              clientTelephone: widget.phoneNumber,
            ),
          ),
        );
      } else if (mounted) {
        setState(() => errorMessage = response.body);
      }
    } catch (error) {
      if (mounted) {
        setState(() => errorMessage = "Erreur de connexion");
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _resendOtp() async {
    if (!canResend || !mounted) return;

    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = "";
      });
    }

    try {
      final response = await http.post(
          Uri.parse("https://ec2-18-205-103-251.compute-1.amazonaws.com:8080/api/v1/resend-otp/client"),
          body: {"phoneNumber": widget.phoneNumber}
      );

      if (response.statusCode == 200 && mounted) {
        startCooldownTimer();
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Nouveau code envoyé !")));
      } else if (mounted) {
        setState(() => errorMessage = response.body);
      }
    } catch (e) {
      if (mounted) {
        setState(() => errorMessage = "Erreur de connexion");
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void startCooldownTimer() {
    int cooldownDuration;

    if (_attemptCount < _maxAttempts) {
      cooldownDuration = 60; // 1 minute pour les 3 premières tentatives
    } else {
      cooldownDuration = 600; // 10 minutes après 3 tentatives
      _longCooldown = true;
    }

    if (!mounted) return;

    setState(() {
      resendCooldown = cooldownDuration;
      canResend = false;
      _attemptCount++;
    });

    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (resendCooldown > 0) {
          resendCooldown--;
        } else {
          if (_longCooldown) {
            _attemptCount = 0;
            _longCooldown = false;
          }
          canResend = true;
          timer.cancel();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final progressValue = _longCooldown
        ? resendCooldown / 600
        : resendCooldown / 60;

    return Scaffold(
      appBar: AppBar(
        title: const Text("IZIBUS",
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 24)),
        backgroundColor: Colors.teal,
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(20),
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height - kToolbarHeight,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Veuillez entrer le code d'invitation",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.teal,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),
              Text(
                "Envoyé au ${widget.phoneNumber}",
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(6, (index) => Flexible(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      child: TextFormField(
                        controller: _otpControllers[index],
                        focusNode: _focusNodes[index],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        style: const TextStyle(fontSize: 24),
                        decoration: InputDecoration(
                          counterText: "",
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Colors.teal,
                              width: 2,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Colors.teal,
                              width: 2,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Colors.teal,
                              width: 2,
                            ),
                          ),
                        ),
                        onChanged: (value) => _handleOtpInput(index, value),
                      ),
                    ),
                  )),
                ),
              ),

              const SizedBox(height: 25),

              if (errorMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    errorMessage,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

              const SizedBox(height: 35),

              SizedBox(
                width: screenWidth * 0.8,
                child: ElevatedButton(
                  onPressed: isLoading ? null : verifierOTP,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    "VOUS SEREZ REDIRIGÉ",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              TextButton(
                onPressed: canResend && !isLoading ? _resendOtp : null,
                child: Column(
                  children: [
                    Text(
                      canResend
                          ? "Renvoyer le code"
                          : "Réessayer dans ${_formatDuration(resendCooldown)}",
                      style: TextStyle(
                        color: canResend ? Colors.teal : Colors.grey,
                        fontSize: 14,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    if (!canResend) ...[
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: progressValue,
                        backgroundColor: Colors.grey[200],
                        color: Colors.teal,
                        minHeight: 2,
                      ),
                    ],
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