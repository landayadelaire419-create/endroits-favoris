import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../modele/endroit.dart';

/// Gère l'état de la liste des endroits (Riverpod v2 : Notifier).
class EndroitsNotifier extends Notifier<List<Endroit>> {
  /// Imposée par Riverpod v2 : remplace le constructeur.
  /// Retourne l'état initial : une liste vide.
  @override
  List<Endroit> build() => [];

  /// Crée un Endroit et l'ajoute EN TÊTE de la liste.
  void ajouterEndroit(
    String nom,
    File image, {
    double? latitude,
    double? longitude,
    String? adresse,
  }) {
    final nouvelEndroit = Endroit(
      nom: nom,
      image: image,
      latitude: latitude,
      longitude: longitude,
      adresse: adresse,
    );
    state = [nouvelEndroit, ...state];
  }

  /// Retire l'endroit dont l'id correspond.
  void supprimerEndroit(String id) {
    state = state.where((endroit) => endroit.id != id).toList();
  }
}

/// Provider global exposant la liste à toute l'application.
final endroitsProvider =
    NotifierProvider<EndroitsNotifier, List<Endroit>>(EndroitsNotifier.new);