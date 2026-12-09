import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget section(String title, String body) => Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(body),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Sobre e créditos')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          section(
            'Dicionário Visual',
            'Aplicativo para estudo de vocabulário em inglês que associa '
                'definições a imagens. Projeto final da disciplina de '
                'Programação Avançada II — IF Goiano, Campus Urutaí.',
          ),
          section(
            'Free Dictionary API',
            'Definições, fonética, exemplos e áudios de pronúncia — '
                'https://dictionaryapi.dev',
          ),
          section(
            'Pixabay API',
            'Imagens fornecidas pela Pixabay — https://pixabay.com',
          ),
          section(
            'Firebase',
            'Autenticação (Firebase Auth) e armazenamento em nuvem '
                '(Cloud Firestore) das palavras dos usuários com conta.',
          ),
          section(
            'Arquitetura',
            'MVVM com Provider, padrão Repository e persistência local com '
                'SQLite (sqflite) no modo visitante.',
          ),
        ],
      ),
    );
  }
}
