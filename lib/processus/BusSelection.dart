import 'package:convex_bottom_bar/convex_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:izibus/processus/historique.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Models/compagnie_model.dart';
import '../services/compagnie_service.dart';
import 'package:izibus/processus/horaire.dart';
import 'package:izibus/services/client_service.dart';

class BusSelectionScreen extends StatefulWidget {
  final String? clientTelephone;

  const BusSelectionScreen({Key? key, this.clientTelephone}) : super(key: key);

  @override
  _BusSelectionScreenState createState() => _BusSelectionScreenState();
}

class _BusSelectionScreenState extends State<BusSelectionScreen> {
  int _currentIndex = 0;
  List<Compagnie> _compagnies = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String? _errorMessage;
  final TextEditingController _searchController = TextEditingController();
  String _clientName = '';
  bool _loadingClient = true;

  @override
  void initState() {
    super.initState();
    _loadClientData();
    _loadCompagnies();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadClientData() async {
    setState(() => _loadingClient = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedName = prefs.getString('user_name');

      if (savedName != null) {
        setState(() {
          _clientName = savedName;
          _loadingClient = false;
        });
        return;
      }

      if (widget.clientTelephone != null) {
        final client = await ClientService.getClientByTelephone(widget.clientTelephone!);
        await prefs.setString('user_name', client.nomClient);
        setState(() {
          _clientName = client.nomClient;
          _loadingClient = false;
        });
      } else {
        setState(() {
          _clientName = 'Utilisateur';
          _loadingClient = false;
        });
      }
    } catch (e) {
      setState(() {
        _clientName = 'Utilisateur';
        _loadingClient = false;
      });
    }
  }

  Future<void> _loadCompagnies() async {
    try {
      final result = await CompagnieService.fetchCompagnies();
      setState(() {
        _compagnies = result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Erreur de connexion au serveur';
        _isLoading = false;
      });
    }
  }

  Future<void> _handleSearch(String query) async {
    if (query.isEmpty) {
      await _loadCompagnies();
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await CompagnieService.searchCompagnies(query);
      setState(() {
        _compagnies = result;
        _isLoading = false;
        if (result.isEmpty) _errorMessage = 'Aucune compagnie trouvée';
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Recherche échouée';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchBar(),
            SizedBox(height: 30),
            _buildCompanySelection(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.all(16.0),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Salut,", style: TextStyle(fontSize: 18, color: Colors.white)),
              _loadingClient
                  ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text(_clientName, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
          Spacer(),
          CircleAvatar(backgroundImage: AssetImage('assets/avatar.png'), radius: 26),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Où allons-nous ?", style: TextStyle(fontSize: 18, color: Colors.white)),
          SizedBox(height: 10),
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: "Rechercher par nom ou email",
              hintStyle: TextStyle(color: Colors.grey[700]),
              filled: true,
              fillColor: Colors.white,
              prefixIcon: Icon(Icons.search, color: Colors.grey[700]),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
            onChanged: (value) => _handleSearch(value),
          ),
        ],
      ),
    );
  }

  Widget _buildCompanySelection() {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
        ),
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Sélectionner la compagnie", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              Expanded(
                child: _isLoading
                    ? Center(child: CircularProgressIndicator())
                    : _errorMessage != null
                    ? Center(child: Text(_errorMessage!, style: TextStyle(color: Colors.red)))
                    : _compagnies.isEmpty
                    ? Center(child: Text("Aucune compagnie disponible"))
                    : ListView.builder(
                  itemCount: _compagnies.length,
                  itemBuilder: (context, index) {
                    return _buildBusCard(_compagnies[index]);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBusCard(Compagnie compagnie) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => Horaire(compagnieId: compagnie.id)),
          );
        },
        child: Card(
          color: Colors.white70,
          elevation: 5,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          margin: EdgeInsets.symmetric(vertical: 10),
          child: Padding(
            padding: EdgeInsets.all(10.0),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: compagnie.logoCompagnie.isNotEmpty
                      ? Image.network(
                    compagnie.logoCompagnie,
                    width: 100,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildDefaultImage(),
                  )
                      : _buildDefaultImage(),
                ),
                SizedBox(width: 15),
                Expanded(
                  child: Text(
                    compagnie.nomCompagnie,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
                Icon(Icons.arrow_forward_ios, color: Colors.teal),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultImage() {
    return Image.asset('assets/bus1.jpeg', width: 100, height: 80, fit: BoxFit.cover);
  }

  Widget _buildBottomNavigationBar() {
    return ConvexAppBar(
      style: TabStyle.react,
      backgroundColor: Colors.teal,
      activeColor: Colors.white,
      items: [
        TabItem(icon: Icons.home, title: 'Accueil'),
        TabItem(icon: Icons.history, title: 'Historique'),
      ],
      initialActiveIndex: _currentIndex,
      onTap: (index) {
        setState(() => _currentIndex = index);
        if (index == 1) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => Historique()));
        }
      },
    );
  }
}
