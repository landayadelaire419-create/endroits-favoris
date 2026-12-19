import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Widget caméra : bouton « Prendre une photo » puis aperçu de la photo.
class ImagePrise extends StatefulWidget {
  const ImagePrise({super.key, required this.onPhotoSelectionnee});

  /// Callback appelé dès qu'une photo est prise.
  final void Function(File image) onPhotoSelectionnee;

  @override
  State<ImagePrise> createState() => _ImagePriseState();
}

class _ImagePriseState extends State<ImagePrise> {
  File? _photoSelectionnee; // Nulle tant qu'aucune photo n'a été prise

  /// Ouvre la caméra, stocke la photo et prévient le widget parent.
  Future<void> _prendrePhoto() async {
    final imagePicker = ImagePicker();
    final photo = await imagePicker.pickImage(
      source: ImageSource.camera,
      maxWidth: 600,
    );

    // L'utilisateur a annulé la prise de photo.
    if (photo == null) return;

    setState(() {
      _photoSelectionnee = File(photo.path);
    });
    widget.onPhotoSelectionnee(_photoSelectionnee!);
  }

  @override
  Widget build(BuildContext context) {
    // Aucune photo : on affiche le bouton.
    if (_photoSelectionnee == null) {
      return Center(
        child: TextButton.icon(
          onPressed: _prendrePhoto,
          icon: const Icon(Icons.camera_alt),
          label: const Text('Prendre une photo'),
        ),
      );
    }

    // Photo disponible : aperçu cliquable pour en reprendre une autre.
    return GestureDetector(
      onTap: _prendrePhoto,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          _photoSelectionnee!,
          fit: BoxFit.cover,
          width: double.infinity,
          height: 250,
        ),
      ),
    );
  }
}