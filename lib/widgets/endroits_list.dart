import 'package:flutter/material.dart';

import '../modele/endroit.dart';
import '../vue/endroit_detail.dart';

/// Affiche la liste des endroits (sans état propre : StatelessWidget).
class EndroitsList extends StatelessWidget {
  const EndroitsList({super.key, required this.endroits});

  /// Liste fournie par le provider Riverpod.
  final List<Endroit> endroits;

  @override
  Widget build(BuildContext context) {
    // Liste vide : message d'information centré.
    if (endroits.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.location_on_outlined, size: 48, color: Colors.grey[600]),
            const SizedBox(height: 12),
            const Text('Aucun endroit favori pour le moment.'),
            const SizedBox(height: 4),
            const Text(
              'Appuyez sur + pour en ajouter un.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    // Liste non vide : construction dynamique des éléments.
    return ListView.builder(
      itemCount: endroits.length,
      itemBuilder: (ctx, index) {
        final endroit = endroits[index];
        return ListTile(
          leading: CircleAvatar(
            radius: 26,
            backgroundImage: FileImage(endroit.image),
          ),
          title: Text(endroit.nom),
          // L'adresse n'est affichée que si elle existe.
          subtitle: endroit.adresse != null ? Text(endroit.adresse!) : null,
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (ctx) => EndroitDetail(endroit: endroit),
              ),
            );
          },
        );
      },
    );
  }
}