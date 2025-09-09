// lib/models/ticket_model.dart

class TicketModel {
  final String depart;
  final String arrivee;
  final String date;
  final String compagnie;
  final int nombreTicket;
  final String nomClient;
  final String prenomClient;
  final String heureDepart;
  final String heureArrivee;
  final int prix;

  TicketModel({
    required this.depart,
    required this.arrivee,
    required this.date,
    required this.compagnie,
    required this.nombreTicket,
    required this.nomClient,
    required this.prenomClient,
    required this.heureDepart,
    required this.heureArrivee,
    required this.prix,
  });
}
