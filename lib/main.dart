import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// ----------------------------------------------------------------------------
// 1. Classe MonApplication
// ----------------------------------------------------------------------------
class MonApplication extends StatelessWidget {
  const MonApplication({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Application Météo',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const PrevisionInterface(),
      debugShowCheckedModeBanner:
          false, // La page d'accueil est PrevisionInterface
    );
  }
}

// ----------------------------------------------------------------------------
// main()
// ----------------------------------------------------------------------------
void main() {
  runApp(const MonApplication());
}

// ----------------------------------------------------------------------------
// 2. Classe PrevisionInterface (StatefulWidget)
// ----------------------------------------------------------------------------
class PrevisionInterface extends StatefulWidget {
  const PrevisionInterface({super.key});

  @override
  State<PrevisionInterface> createState() => _PrevisionInterfaceState();
}

class _PrevisionInterfaceState extends State<PrevisionInterface> {
  // Clé pour le champ de texte
  final TextEditingController _villeController = TextEditingController();

  // Données météo récupérées
  Map<String, dynamic>? _DonneesMeteo;

  // État de chargement
  bool _isLoading = false;

  // Clé API OpenWeather - REMPLACEZ CELA PAR VOTRE VÉRITABLE CLÉ
  static const String _apiKey = 'ddb2a354b08aac28f0736ebb3ccafada';

  // Message d'erreur (si applicable)
  String? _errorMessage;

  // Méthode pour récupérer les données de l'API OpenWeather
  Future<void> _RecupererDonnees() async {
    final ville = _villeController.text.trim();
    if (ville.isEmpty) {
      setState(() {
        _errorMessage = "Veuillez entrer le nom d'une ville.";
        _DonneesMeteo = null;
      });
      return;
    }

    // Réinitialisation de l'état et activation du chargement
    setState(() {
      _isLoading = true;
      _DonneesMeteo = null;
      _errorMessage = null;
    });

    try {
      // Construction de l'URL de l'API
      final url = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?q=$ville&appid=$_apiKey&units=metric&lang=fr',
      );

      final reponse = await http.get(url);

      if (reponse.statusCode == 200) {
        // Succès : conversion de la réponse JSON en objet Dart (Map)
        setState(() {
          _DonneesMeteo = json.decode(reponse.body) as Map<String, dynamic>;
        });
      } else if (reponse.statusCode == 404) {
        // Erreur 404: Ville non trouvée
        setState(() {
          _errorMessage = "Ville non trouvée. Veuillez vérifier le nom.";
        });
      } else {
        // Autres erreurs HTTP
        setState(() {
          _errorMessage =
              "Erreur lors de la récupération des données: Code ${reponse.statusCode}.";
        });
      }
    } catch (e) {
      // Erreur réseau ou autre exception
      setState(() {
        _errorMessage = "Une erreur s'est produite: ${e.toString()}";
      });
    } finally {
      // Désactivation du chargement
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _villeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prévisions Météorologiques'),
        titleTextStyle: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Champ de texte pour la ville
            TextField(
              controller: _villeController,
              decoration: const InputDecoration(
                labelText: 'Entrez le nom de la ville',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.location_city),
              ),
              onSubmitted: (_) =>
                  _RecupererDonnees(), // Déclenche la recherche lors de l'appui sur "Entrée"
            ),
            const SizedBox(height: 18),

            // Bouton de déclenchement
            ElevatedButton.icon(
              onPressed: _RecupererDonnees,
              icon: const Icon(Icons.cloud, color: Colors.white),
              label: const Text(
                'Obtenir la météo',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                backgroundColor: Colors.blueAccent,
              ),
            ),
            const SizedBox(height: 30),

            // Affichage conditionnel de l'état (Chargement, Erreur ou Données)
            _buildContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      // Affichage de l'icône de chargement
      return const Center(
        child: Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 10),
            Text("Chargement des données..."),
          ],
        ),
      );
    } else if (_errorMessage != null) {
      // Affichage de l'erreur
      return Center(
        child: Text(
          _errorMessage!,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.red,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    } else if (_DonneesMeteo != null) {
      // Affichage des données récupérées via le Widget dédié
      return DonneesMeteoWidget(donneesMeteo: _DonneesMeteo!);
    } else {
      // État initial
      return const Center(
        child: Text(
          "Entrez une ville pour obtenir ses prévisions météorologiques.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }
  }
}

// ----------------------------------------------------------------------------
// 3. Classe DonneesMeteoWidget (StatelessWidget)
// ----------------------------------------------------------------------------
class DonneesMeteoWidget extends StatelessWidget {
  final Map<String, dynamic> donneesMeteo;

  const DonneesMeteoWidget({super.key, required this.donneesMeteo});

  @override
  Widget build(BuildContext context) {
    // Extraction des informations clés du Map JSON
    final String nomVille = donneesMeteo['name'] ?? 'Inconnue';
    // La température est dans 'main' et 'temp' (conversion en int pour l'affichage)
    final double temperatureK = donneesMeteo['main']['temp'] as double;
    final int temperature = temperatureK.round();
    // La description est dans le premier élément de la liste 'weather'
    final String description =
        donneesMeteo['weather'][0]['description'] ?? 'Pas de description';

    // Affichage des données
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              nomVille,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Colors.blueAccent,
              ),
            ),
            const Divider(height: 30),
            Row(
              children: [
                const Icon(
                  Icons.thermostat_outlined,
                  size: 40,
                  color: Colors.redAccent,
                ),
                const SizedBox(width: 10),
                Text(
                  '$temperature°C', // Affichage de la température
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                const Icon(Icons.info_outline, size: 24, color: Colors.grey),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    // Affichage de la description (mise en majuscule de la première lettre)
                    'Condition : ${description[0].toUpperCase()}${description.substring(1)}',
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
