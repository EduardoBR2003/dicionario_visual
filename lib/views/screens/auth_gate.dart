import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';
import 'home_shell.dart';
import 'login_screen.dart';

/// Decide a tela inicial conforme o modo de uso.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.select<AuthViewModel, AppMode>((vm) => vm.mode);
    switch (mode) {
      case AppMode.unknown:
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      case AppMode.signedOut:
        return const LoginScreen();
      case AppMode.guest:
      case AppMode.account:
        return const HomeShell();
    }
  }
}
