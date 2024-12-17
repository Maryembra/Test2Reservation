import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class PharmacyMapScreen extends StatefulWidget {
  const PharmacyMapScreen({Key? key}) : super(key: key);

  @override
  State<PharmacyMapScreen> createState() => _PharmacyMapScreenState();
}

class _PharmacyMapScreenState extends State<PharmacyMapScreen> {
  List<Marker> _pharmacyMarkers = [];

  @override
  void initState() {
    super.initState();
    fetchPharmacyData();
  }

  Future<void> fetchPharmacyData() async {
    final url = 'https://api.jsonbin.io/v3/b/658212f71f5677401f10889b';
    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> pharmacies = data['record']['pharmacies'];

        setState(() {
          _pharmacyMarkers = pharmacies
              .where((pharmacy) =>
                  pharmacy['fields']['latitude'] != null &&
                  pharmacy['fields']['longitude'] != null)
              .map((pharmacy) {
            final fields = pharmacy['fields'];
            return Marker(
              point: LatLng(double.parse(fields['latitude']),
                  double.parse(fields['longitude'])),
              width: 60.0,
              height: 60.0,
              child: Tooltip(
                message: fields['pharmacie'] ?? 'Pharmacie inconnue',
                child: const Icon(
                  Icons.local_pharmacy,
                  color: Colors.red,
                  size: 35.0,
                ),
              ),
            );
          }).toList();
        });
      } else {
        print('Erreur de chargement des données : ${response.statusCode}');
      }
    } catch (e) {
      print('Erreur : $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Carte des Pharmacies'),
      ),
      body: FlutterMap(
        options: const MapOptions(
          initialCenter: LatLng(48.8077948, 2.2360871), // Position centrale
          initialZoom: 13.0,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
            subdomains: const ['a', 'b', 'c'],
            userAgentPackageName: 'com.example.app',
          ),
          MarkerLayer(
            markers: _pharmacyMarkers,
          ),
        ],
      ),
    );
  }
}
