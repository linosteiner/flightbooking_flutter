import 'dart:io';

import 'package:flutter/cupertino.dart';

import '../services/api_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameCtrl = TextEditingController(text: 'felix.huber');
  final _passwordCtrl = TextEditingController(text: 'password123');

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _login() async {
    try {
      final success = await apiService.login(
        _usernameCtrl.text,
        _passwordCtrl.text,
      );
      if (!mounted) return;
      if (success) {
        Navigator.pushReplacement(
          context,
          CupertinoPageRoute(builder: (_) => const HomeScreen()),
        );
      } else {
        _showDialog(
          'Login fehlgeschlagen',
          'Benutzername oder Passwort falsch.',
        );
      }
    } on SocketException {
      if (!mounted) return;
      _showDialog(
        'Keine Verbindung',
        'Der Server ist nicht erreichbar. Bitte prüfe deine Verbindung.',
      );
    } catch (_) {
      if (!mounted) return;
      _showDialog('Fehler', 'Ein unerwarteter Fehler ist aufgetreten.');
    }
  }

  void _showDialog(String title, String message) {
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.pop(ctx),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(middle: Text('Login')),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                CupertinoIcons.airplane,
                size: 72,
                color: CupertinoColors.systemBlue,
              ),
              const SizedBox(height: 36),
              CupertinoTextField(
                controller: _usernameCtrl,
                placeholder: 'Benutzername',
                prefix: const Padding(
                  padding: EdgeInsets.only(left: 10),
                  child: Icon(
                    CupertinoIcons.person,
                    size: 18,
                    color: CupertinoColors.systemGrey,
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 14,
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              CupertinoTextField(
                controller: _passwordCtrl,
                placeholder: 'Passwort',
                obscureText: true,
                prefix: const Padding(
                  padding: EdgeInsets.only(left: 10),
                  child: Icon(
                    CupertinoIcons.lock,
                    size: 18,
                    color: CupertinoColors.systemGrey,
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 14,
                ),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _login(),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: CupertinoButton.filled(
                  onPressed: _login,
                  child: const Text('Anmelden'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
