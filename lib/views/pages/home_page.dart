import 'package:flutter/material.dart';
import 'package:frontend/data/session/session_store.dart';
import 'package:frontend/views/pages/admin_shell_page.dart';
import 'package:frontend/views/pages/homeClient_page.dart';
import 'package:frontend/views/pages/homeFuncionario_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final session = SessionStore.current;

    if (session == null) {
      return const Scaffold(
        body: Center(child: Text('Usuário não autenticado')),
      );
    }

    // Identifica o tipo de usuário.
    final tipoUsuario = session.user.role.toLowerCase();

    switch (tipoUsuario) {
      case 'admin':
      case 'administrador':
        return const AdminShellPage();

      case 'employe':
      case 'employee':
      case 'funcionario':
      case 'funcionário':
        return const HomeFuncionarioPage();

      case 'client':
      case 'cliente':
        return const HomeClientePage();

      default:
        return const Scaffold(
          body: Center(child: Text('Tipo de usuário não reconhecido')),
        );
    }
  }
}
