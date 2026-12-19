import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/endroits_provider.dart';
import '../widgets/image_prise.dart';
import '../widgets/localisation_prise.dart';

/// Formulaire d'ajout : état local + accès aux providers.
class AjoutEndroit extends ConsumerStatefulWidget {
  const AjoutEndroit({super.key});

  @override
  ConsumerState<AjoutEndroit> createState() => _AjoutEndroitState();
}

class _AjoutEndroitState extends ConsumerState<AjoutEndroit> {
  final _nomController = TextEditingController();
  File? _imageSelectionnee;
  double? _latitude;
  double? _longitude;
  String? _adresse;

  /// Callback de ImagePrise : mémorise la photo.
  void _surPhotoSelectionnee(File image) {
    setState(() => _imageSelectionnee = image);
  }

  /// Callback de LocalisationPrise : mémorise coordonnées et adresse.
  void _surLocalisationSelectionnee(double lat, double lng, String adresse) {
    setState(() {
      _latitude = lat;
      _longitude = lng;
      _adresse = adresse;
    });
  }

  /// Valide le formulaire, ajoute l'endroit via le provider, ferme la page.
  void _enregistrerEndroit() {
    final nom = _nomController.text.trim();

    if (nom.isEmpty || _imageSelectionnee == null) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Veuillez saisir un nom et prendre une photo.'),
          ),
        );
      return;
    }

    ref.read(endroitsProvider.notifier).ajouterEndroit(
          nom,
          _imageSelectionnee!,
          latitude: _latitude,
          longitude: _longitude,
          adresse: _adresse,
        );

    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _nomController.dispose(); // Libération du contrôleur
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajout d\'un nouvel endroit')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nomController,
              decoration: const InputDecoration(
                labelText: 'Nom de l\'endroit',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Photo', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ImagePrise(onPhotoSelectionnee: _surPhotoSelectionnee),
            const SizedBox(height: 16),
            const Text('Localisation',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            LocalisationPrise(
              onLocalisationSelectionnee: _surLocalisationSelectionnee,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _enregistrerEndroit,
                icon: const Icon(Icons.save),
                label: const Text('Enregistrer l\'endroit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}