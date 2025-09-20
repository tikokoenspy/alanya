// lib/screens/login/enter_phone_screen.dart
import 'package:alanaya/screens/login/verify_otp_screen.dart';
import 'package:flutter/material.dart';

class EnterPhoneScreen extends StatefulWidget {
  const EnterPhoneScreen({super.key});
  @override
  State<EnterPhoneScreen> createState() => _EnterPhoneScreenState();
}

class _EnterPhoneScreenState extends State<EnterPhoneScreen> {
  void _goToVerifyScreen() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => const VerifyOtpScreen(phoneNumber: '699...'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Entrez votre numéro')),
      body: Center(
        child: ElevatedButton(
          onPressed: _goToVerifyScreen,
          child: const Text('Suivant'),
        ),
      ),
    );
  }
}