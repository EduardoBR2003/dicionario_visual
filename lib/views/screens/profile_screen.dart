import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../repositories/local_saved_words_repository.dart';
import '../../services/local_database.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/saved_words_viewmodel.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _import(BuildContext context) async {
    final vm = context.read<SavedWordsViewModel>();
    final local = LocalSavedWordsRepository(context.read<LocalDatabase>());
    final messenger = ScaffoldMessenger.of(context);
    final count = await vm.importFrom(local);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          vm.error ??
              (count == 0
                  ? 'Nenhuma palavra nova para importar.'
                  : '$count palavra(s) importada(s) para sua conta.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final words = context.watch<SavedWordsViewModel>();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: CircleAvatar(
            radius: 40,
            backgroundColor: scheme.primaryContainer,
            child: Text(
              auth.displayName.substring(0, 1).toUpperCase(),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          auth.displayName,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        Text(
          auth.isGuest ? 'Modo visitante' : auth.user?.email ?? '',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.outline),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _Stat(label: 'Salvas', value: words.total),
            ),
            Expanded(
              child: _Stat(label: 'Aprendidas', value: words.learnedCount),
            ),
            Expanded(
              child: _Stat(
                label: 'Estudando',
                value: words.total - words.learnedCount,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Card(
          child: ListTile(
            leading: Icon(
              auth.isGuest ? Icons.phone_android : Icons.cloud_done,
            ),
            title: Text(
              auth.isGuest
                  ? 'Dados salvos neste aparelho'
                  : 'Dados sincronizados na nuvem',
            ),
            subtitle: Text(
              auth.isGuest
                  ? 'Crie uma conta para acessar de qualquer lugar.'
                  : 'Firebase Cloud Firestore',
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (auth.isGuest && auth.firebaseAvailable)
          FilledButton.icon(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.register),
            icon: const Icon(Icons.person_add),
            label: const Text('Criar conta'),
          ),
        if (!auth.isGuest)
          OutlinedButton.icon(
            onPressed: () => _import(context),
            icon: const Icon(Icons.download),
            label: const Text('Importar palavras do modo visitante'),
          ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => context.read<AuthViewModel>().signOut(),
          icon: const Icon(Icons.logout),
          label: Text(
            auth.isGuest ? 'Sair do modo visitante' : 'Sair da conta',
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final int value;

  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          '$value',
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
