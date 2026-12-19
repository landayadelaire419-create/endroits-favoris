import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Widget localisation : obtient la position GPS et affiche une mini-carte.
class LocalisationPrise extends StatefulWidget {
  const LocalisationPrise({super.key, required this.onLocalisationSelectionnee});

  /// Callback appelé dès que la position est obtenue.
  final void Function(double lat, double lng, String adresse)
      onLocalisationSelectionnee;

  @override
  State<LocalisationPrise> createState() => _LocalisationPriseState();
}

class _LocalisationPriseState extends State<LocalisationPrise> {
  double? _latitude;
  double? _longitude;
  String? _adresse;
  bool _chargement = false; // Vrai pendant la récupération GPS

  void _afficherMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Vérifie les permissions, lit la position GPS, la convertit en adresse,
  /// met à jour l'état puis appelle le callback.
  Future<void> _obtenirLocalisation() async {
    setState(() => _chargement = true);

    try {
      // 1. Le service de localisation (GPS) doit être activé.
      final serviceActif = await Geolocator.isLocationServiceEnabled();
      if (!serviceActif) {
        _afficherMessage('Veuillez activer la localisation de l\'appareil.');
        return;
      }

      // 2. Vérification / demande de permission.
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _afficherMessage('Permission de localisation refusée.');
        return;
      }

      // 3. Lecture de la position actuelle.
      final position = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high),
      );

      // 4. Conversion coordonnées -> adresse lisible.
      String adresse = 'Adresse inconnue';
      try {
        final placemarks = await Geocoding().placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          final morceaux = [p.locality, p.administrativeArea, p.country]
              .where((m) => m != null && m.isNotEmpty)
              .cast<String>();
          if (morceaux.isNotEmpty) adresse = morceaux.join(', ');
        }
      } catch (_) {
        // Le géocodage peut échouer (pas d'Internet) : valeur par défaut.
      }

      if (!mounted) return;
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _adresse = adresse;
      });

      // 5. On transmet les données au widget parent.
      widget.onLocalisationSelectionnee(
        position.latitude,
        position.longitude,
        adresse,
      );
    } catch (e) {
      _afficherMessage('Impossible d\'obtenir la localisation.');
    } finally {
      if (mounted) setState(() => _chargement = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Chargement en cours.
    if (_chargement) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(),
        ),
      );
    }

    // Position disponible : mini-carte + adresse.
    if (_latitude != null && _longitude != null) {
      final position = LatLng(_latitude!, _longitude!);
      return Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 150,
              child: GoogleMap(
                initialCameraPosition:
                    CameraPosition(target: position, zoom: 15),
                markers: {
                  Marker(
                    markerId: const MarkerId('position'),
                    position: position,
                  ),
                },
                liteModeEnabled: true, // Carte légère
                zoomControlsEnabled: false,
                myLocationButtonEnabled: false,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(_adresse ?? '', textAlign: TextAlign.center),
        ],
      );
    }

    // Aucune position encore : bouton.
    return Center(
      child: TextButton.icon(
        onPressed: _obtenirLocalisation,
        icon: const Icon(Icons.location_on),
        label: const Text('Obtenir ma localisation'),
      ),
    );
  }
}