// lib/screens/profile/edit_profile_screen.dart
import 'dart:io';
import 'package:alanaya/models/user.dart';
import 'package:alanaya/repositories/auth_repository.dart';
import 'package:alanaya/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileScreen extends StatefulWidget {
  final User user;
  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _aboutController;
  final _formKey = GlobalKey<FormState>();

  File? _profileImageFile;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _aboutController =
        TextEditingController(text: widget.user.about ?? 'Utilise Alanya !');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _aboutController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _profileImageFile = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveProfile() async {
    // On vérifie que les champs du formulaire sont valides.
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      try {
        // On utilise le AuthRepository fourni via le context pour appeler l'API.
        await context.read<AuthRepository>().updateUserProfile(
              name: _nameController.text,
              about: _aboutController.text,
              profileImage: _profileImageFile,
            );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Profil mis à jour avec succès !'),
                backgroundColor: Colors.green),
          );
          Navigator.of(context).pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isSaving = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier le profil'),
        actions: [
          // Affiche un bouton de sauvegarde ou une icône de chargement.
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _saveProfile,
            )
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            Center(
              child: Stack(
                children: [
                  // Affiche la nouvelle image si elle a été sélectionnée, sinon l'ancienne.
                  _profileImageFile != null
                      ? CircleAvatar(
                          radius: 60,
                          backgroundImage: FileImage(_profileImageFile!))
                      : UserAvatar(
                          name: widget.user.name,
                          imageUrl: widget.user.profileImage,
                          radius: 60),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: IconButton(
                        icon: const Icon(Icons.camera_alt, color: Colors.white),
                        onPressed: _pickImage,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nom complet'),
              validator: (value) => (value == null || value.isEmpty)
                  ? 'Le nom ne peut pas être vide'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _aboutController,
              decoration: const InputDecoration(labelText: 'À propos'),
            ),
          ],
        ),
      ),
    );
  }
}
