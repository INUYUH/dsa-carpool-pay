// Screen 1: Login. Log in with email and password, or create an account and
// choose Passenger or Driver.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../db.dart';
import '../ui.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  bool _register = false;
  String _role = 'passenger';
  bool _busy = false;

  Future<void> _submit() async {
    final email = _email.text.trim();
    final pass = _password.text;
    if (email.isEmpty || pass.isEmpty) {
      showMessage(context, 'Missing details', 'Please enter your email and password.');
      return;
    }
    if (_register && _name.text.trim().isEmpty) {
      showMessage(context, 'Missing details', 'Please enter your name.');
      return;
    }
    setState(() => _busy = true);
    try {
      if (_register) {
        final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: pass);
        await userRef(cred.user!.uid).set({
          'name': _name.text.trim(),
          'email': email,
          'phone': _phone.text.trim(),
          'role': _role,
          'walletBalance': 0,
        });
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: pass);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) showMessage(context, 'Could not log in', e.message ?? e.code);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _roleCard(String value, String title, IconData icon) {
    final selected = _role == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _role = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: selected ? kSoftBlue : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: selected ? kBlue : kLine, width: selected ? 1.5 : 1),
          ),
          child: Column(children: [
            Icon(icon, color: selected ? kBlue : kMuted),
            const SizedBox(height: 6),
            Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: selected ? kBlue : kInk)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(color: kBlue, borderRadius: BorderRadius.circular(18)),
                child: const Icon(Icons.qr_code_2_rounded, color: Colors.white, size: 32),
              ),
            ),
            const SizedBox(height: 28),
            Text(_register ? 'Create account' : 'Welcome back',
                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: kInk)),
            const SizedBox(height: 6),
            const Text('DSA Carpool Pay. Scan the trip QR and pay from your wallet.',
                style: TextStyle(fontSize: 15, color: kMuted)),
            const SizedBox(height: 32),
            if (_register) ...[
              TextField(controller: _name, decoration: field('Full name', icon: Icons.person_outline)),
              const SizedBox(height: 12),
              TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: field('Phone', icon: Icons.phone_outlined)),
              const SizedBox(height: 12),
            ],
            TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: field('Email', icon: Icons.mail_outline)),
            const SizedBox(height: 12),
            TextField(
                controller: _password,
                obscureText: true,
                decoration: field('Password (min 6 characters)', icon: Icons.lock_outline)),
            if (_register) ...[
              const SizedBox(height: 20),
              const Text('I am a', style: TextStyle(fontWeight: FontWeight.w600, color: kInk)),
              const SizedBox(height: 10),
              Row(children: [
                _roleCard('passenger', 'Passenger', Icons.person_outline),
                const SizedBox(width: 12),
                _roleCard('driver', 'Driver', Icons.directions_car_outlined),
              ]),
            ],
            const SizedBox(height: 28),
            PrimaryButton(
              label: _busy ? 'Please wait...' : (_register ? 'Create account' : 'Log in'),
              onPressed: _busy ? null : _submit,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => setState(() => _register = !_register),
              child: Text(_register ? 'Already have an account? Log in' : 'New here? Create an account',
                  style: const TextStyle(color: kBlue, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}
