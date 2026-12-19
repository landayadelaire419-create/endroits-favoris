import 'dart:io';

import 'package:uuid/uuid.dart';

// Constante globale : générateur d'identifiants uniques (UUID).
const uuid = Uuid();

/// Modèle de données : représente un endroit favori.
class Endroit {
  // L'id est généré dans la liste d'initialisation (après ':').
  Endroit({
    required this.nom,
    required this.image,
    this.latitude,
    this.longitude,
    this.adresse,
  }) : id = uuid.v4();

  final String id; // Identifiant unique (UUID v4)
  final String nom; // Nom saisi par l'utilisateur
  final File image; // Photo prise avec la caméra
  final double? latitude; // Coordonnées GPS (optionnelles)
  final double? longitude;
  final String? adresse; // Adresse lisible

  /// Vrai si latitude ET longitude sont renseignées.
  bool get aLocalisation => latitude != null && longitude != null;
}