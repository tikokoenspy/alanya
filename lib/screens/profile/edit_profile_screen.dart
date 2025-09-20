import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user.dart';
import '../../repositories/auth_repository.dart';
class EditProfileScreen extends StatefulWidget {
  final User user; final bool isFirstTimeSetup;
  const EditProfileScreen({super.key, required this.user, this.isFirstTimeSetup = false});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}
class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _aboutController;
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _aboutController = TextEditingController(text: widget.user.about ?? 'Utilise Alanya !');
  }
  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      try {
        await context.read<AuthRepository>().updateUserProfile(
          name: _nameController.text, about: _aboutController.text,
        );
        if (mounted && !widget.isFirstTimeSetup) Navigator.of(context).pop();
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.isFirstTimeSetup ? 'Finaliser votre profil' : 'Modifier le profil')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Nom complet'), validator: (v) => (v?.isEmpty ?? true) ? 'Le nom est requis' : null),
            const SizedBox(height: 16),
            TextFormField(controller: _aboutController, decoration: const InputDecoration(labelText: 'À propos')),
            const SizedBox(height: 24),
            _isSaving ? const Center(child: CircularProgressIndicator()) : ElevatedButton(onPressed: _saveProfile, child: const Text('Enregistrer')),
          ],
        ),
      ),
    );
  }
}
