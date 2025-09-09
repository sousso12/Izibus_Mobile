class Client {
  final String id;
  final String nomClient;
  final String prenomClient;
  final String telephoneClient;

  Client({
    required this.id,
    required this.nomClient,
    required this.prenomClient,
    required this.telephoneClient,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'].toString(),
      nomClient: json['nomClient'],
      prenomClient: json['prenomClient'],
      telephoneClient: json['telephoneClient'],
    );
  }
}
