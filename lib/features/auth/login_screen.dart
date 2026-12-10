import 'package:flutter/material.dart';

import 'package:sudoku/core/core.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Center(
        child: FilledButton(
          onPressed: () {
            DevCore.locator<SessionManager>().start(
              accessToken: 'design-token',
              role: 'user',
            );
          },
          child: const Text('Sign in (design mode)'),
        ),
      ),
    );
  }
}
