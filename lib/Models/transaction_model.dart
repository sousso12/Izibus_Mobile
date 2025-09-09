class Paiement {
  final String nomCompagnie;
  final String date;
  final double montant;

  Paiement({
    required this.nomCompagnie,
    required this.date,
    required this.montant,
  });

  factory Paiement.fromJson(Map<String, dynamic> json) {
    return Paiement(
      nomCompagnie: json['nomCompagnie'] ?? "",   // valeur par défaut vide si null
      date: json['createDate'] ?? "",
      montant: (json['montant'] != null) ? json['montant'].toDouble() : 0.0,
    );
  }

}
