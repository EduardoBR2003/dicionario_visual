import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/routes.dart';
import '../../core/view_state.dart';
import '../../models/saved_word.dart';
import '../../viewmodels/saved_words_viewmodel.dart';
import '../widgets/state_views.dart';
import '../widgets/word_image.dart';

/// Aba "Meu Vocabulário": lista dinâmica do CRUD.
class SavedWordsScreen extends StatelessWidget {
  final VoidCallback onGoToSearch;

  const SavedWordsScreen({super.key, required this.onGoToSearch});

  Future<void> _openForm(BuildContext context, [SavedWord? existing]) async {
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.form,
      arguments: WordFormArgs(existing: existing),
    );
    if (result is SavedWord && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null
                ? '"${result.word}" adicionada!'
                : '"${result.word}" atualizada!',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SavedWordsViewModel>();

    return Scaffold(
      body: Column(
        children: [
          if (vm.total > 0) const _Filters(),
          Expanded(child: _buildBody(context, vm)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Adicionar palavra manualmente',
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SavedWordsViewModel vm) {
    switch (vm.state) {
      case ViewState.idle:
      case ViewState.loading:
        return const Center(child: CircularProgressIndicator());
      case ViewState.error:
        return ErrorState(message: vm.error ?? '', onRetry: vm.load);
      case ViewState.empty:
        return EmptyState(
          icon: Icons.bookmarks_outlined,
          title: 'Seu vocabulário está vazio',
          message: 'Busque uma palavra e toque em "Salvar".',
          action: FilledButton.icon(
            onPressed: onGoToSearch,
            icon: const Icon(Icons.search),
            label: const Text('Buscar palavra'),
          ),
        );
      case ViewState.success:
        final words = vm.words;
        if (words.isEmpty) {
          return const EmptyState(
            icon: Icons.filter_alt_off,
            title: 'Nenhuma palavra neste filtro',
          );
        }
        return RefreshIndicator(
          onRefresh: vm.load,
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: words.length,
            itemBuilder: (context, i) => _SavedWordTile(
              key: ValueKey(words[i].id),
              word: words[i],
              onTap: () => _openForm(context, words[i]),
            ),
          ),
        );
    }
  }
}

class _Filters extends StatelessWidget {
  const _Filters();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SavedWordsViewModel>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${vm.total} ${vm.total == 1 ? 'palavra' : 'palavras'} • '
            '${vm.learnedCount} ${vm.learnedCount == 1 ? 'aprendida' : 'aprendidas'}',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                SegmentedButton<LearnedFilter>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: LearnedFilter.all,
                      label: Text('Todas'),
                    ),
                    ButtonSegment(
                      value: LearnedFilter.learning,
                      label: Text('Estudando'),
                    ),
                    ButtonSegment(
                      value: LearnedFilter.learned,
                      label: Text('Aprendidas'),
                    ),
                  ],
                  selected: {vm.filter},
                  onSelectionChanged: (s) => vm.setFilter(s.first),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<String?>(
                  tooltip: 'Filtrar por categoria',
                  onSelected: vm.setCategoryFilter,
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: null, child: Text('Todas')),
                    for (final c in AppConstants.categories)
                      PopupMenuItem(value: c, child: Text(c)),
                  ],
                  child: Chip(
                    avatar: const Icon(Icons.filter_list, size: 18),
                    label: Text(vm.categoryFilter ?? 'Categoria'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SavedWordTile extends StatelessWidget {
  final SavedWord word;
  final VoidCallback onTap;

  const _SavedWordTile({super.key, required this.word, required this.onTap});

  Future<bool> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir palavra?'),
        content: Text('"${word.word}" será removida do seu vocabulário.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _delete(BuildContext context) async {
    final vm = context.read<SavedWordsViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await vm.delete(word.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text(ok ? '"${word.word}" excluída' : vm.error ?? 'Erro'),
        action: ok
            ? SnackBarAction(
                label: 'Desfazer',
                onPressed: () => vm.restore(word),
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey('dismiss_${word.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: scheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Icon(Icons.delete, color: scheme.onErrorContainer),
      ),
      confirmDismiss: (_) => _confirmDelete(context),
      onDismissed: (_) => _delete(context),
      child: Card(
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.fromLTRB(8, 4, 4, 4),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: WordImage(url: word.imageUrl, width: 56, height: 56),
          ),
          title: Text(
            word.word,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              decoration: word.learned ? TextDecoration.lineThrough : null,
            ),
          ),
          subtitle: Text(
            '${word.category} • ${word.note.isNotEmpty ? word.note : word.definition}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: IconButton(
            tooltip: word.learned
                ? 'Marcar como estudando'
                : 'Marcar como aprendida',
            icon: Icon(
              word.learned ? Icons.check_circle : Icons.radio_button_unchecked,
              color: word.learned ? scheme.primary : null,
            ),
            onPressed: () =>
                context.read<SavedWordsViewModel>().toggleLearned(word),
          ),
        ),
      ),
    );
  }
}
