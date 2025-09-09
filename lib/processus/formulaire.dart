import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:izibus/services/reservation_service.dart';
import '../Helper/SharedPrefsHelper.dart';
import 'ticket.dart';

class Formulaire extends StatefulWidget {
  final Map<String, dynamic> trajet;
  final String compagnieNom;

  const Formulaire({
    Key? key,
    required this.trajet,
    required this.compagnieNom,
  }) : super(key: key);

  @override
  _FormulaireState createState() => _FormulaireState();
}

class _FormulaireState extends State<Formulaire> {
  late ReservationService reservationService;
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  int seatCount = 1;
  String? selectedPaymentMethod = "Tmoney";
  String clientId = '';
  bool _isLoadingPage = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    reservationService = ReservationService(baseUrl: "https://ec2-18-205-103-251.compute-1.amazonaws.com:8080/api/v1/reservations");
    _loadClientId();
  }

  Future<void> _loadClientId() async {
    try {
      final id = await SharedPrefsHelper.getUserIdAsync();
      setState(() {
        clientId = id;
        _isLoadingPage = false;
      });
    } catch (e) {
      print('Erreur lors de la récupération de user_id: $e');
      setState(() {
        clientId = '';
        _isLoadingPage = false;
      });
    }
  }

  void showConfirmationDialog() {
    final prixUnitaire = widget.trajet['prix'] ?? 0;
    final montantTotal = seatCount * prixUnitaire;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirmation', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Vous allez payer pour $seatCount ticket(s)'),
              const SizedBox(height: 8),
              Text('Prix total : $montantTotal FCFA'),
              const SizedBox(height: 8),
              Text('Mode de paiement : $selectedPaymentMethod'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler', style: TextStyle(color: Colors.red)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                effectuerReservation();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
              child: const Text('Confirmer', style: TextStyle(color: Colors.white),),
            ),
          ],
        );
      },
    );
  }

  void effectuerReservation() async {
    final prixUnitaire = widget.trajet['prix'] ?? 0;
    final montantTotal = seatCount * prixUnitaire;

    final reservation = {
      "clientId": int.tryParse(clientId),
      "trajetId": widget.trajet['id'],
      "compagnieId": widget.trajet['compagnieId'],
      "nomPassager": fullNameController.text.trim(),
      "prenomPassager": firstNameController.text.trim(),
      "telephonePassager": phoneController.text.trim(),
      "nombrePlacesReservees": seatCount,
      "montantTotal": montantTotal,
      "annulee": false,
    };

    setState(() => _isSubmitting = true);

    try {
      final success = await reservationService.reserverEtPayer(
        reservation: reservation,
        modePaiement: selectedPaymentMethod ?? 'Tmoney',
        montant: montantTotal.toDouble(),
      );

      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => Ticket(
              trajet: widget.trajet,
              compagnieNom: widget.compagnieNom,
              nomPassager: fullNameController.text.trim(),
              prenomPassager: firstNameController.text.trim(),
              nombrePlaces: seatCount,
              montantTotal: montantTotal.toInt(),
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de la réservation')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : ${e.toString()}')),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingPage) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final trajet = widget.trajet;
    final dateAujourdhui = DateFormat('yyyy-MM-dd').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
        ),
        title: Text(dateAujourdhui, style: const TextStyle(color: Colors.white, fontSize: 20)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16.0),
              color: Colors.teal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.directions_bus, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(widget.compagnieNom, style: const TextStyle(color: Colors.white, fontSize: 18)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(trajet['lieuDepart'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                      const Icon(Icons.arrow_forward, color: Colors.white),
                      Text(trajet['lieuArriver'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(trajet['heureDepart'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 18)),
                      Text(trajet['heureArriver'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 18)),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  TextField(controller: fullNameController, decoration: const InputDecoration(labelText: 'Nom complet')),
                  const SizedBox(height: 20),
                  TextField(controller: firstNameController, decoration: const InputDecoration(labelText: 'Prénom')),
                  const SizedBox(height: 20),
                  TextField(controller: phoneController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Téléphone')),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Nombre de place', style: TextStyle(fontSize: 20)),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              if (seatCount > 1) {
                                setState(() => seatCount--);
                              }
                            },
                            icon: const Icon(Icons.remove),
                          ),
                          Text(seatCount.toString(), style: const TextStyle(fontSize: 16)),
                          IconButton(
                            onPressed: () => setState(() => seatCount++),
                            icon: const Icon(Icons.add),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: 250,
                    child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Mode de paiement'),
                      value: selectedPaymentMethod,
                      items: const [
                        DropdownMenuItem(value: 'Tmoney', child: Text('Tmoney')),
                        DropdownMenuItem(value: 'Flooz', child: Text('Flooz')),
                      ],
                      onChanged: (value) => setState(() => selectedPaymentMethod = value),
                      dropdownColor: Colors.white,
                      icon: const Icon(Icons.arrow_drop_down),
                    ),
                  ),
                  const SizedBox(height: 54),
                  SizedBox(
                    width: 200,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : showConfirmationDialog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Réserver', style: TextStyle(fontSize: 18, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
