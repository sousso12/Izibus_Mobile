class Compagnie {
  final String id;
  final String nomCompagnie;
  final String logoCompagnie;
  final String telephoneCompagnie;

  Compagnie({
    required this.id,
    required this.nomCompagnie,
    required this.logoCompagnie,
    required this.telephoneCompagnie,
  });

  factory Compagnie.fromJson(Map<String, dynamic> json) {
    return Compagnie(
      id: json['id'].toString(),
      nomCompagnie: json['nomCompagnie'] ?? 'Nom inconnu',
      logoCompagnie: json['logoCompagnie'] ?? '',
      telephoneCompagnie: json['telephoneCompagnie'] ?? '',
    );
  }
}
