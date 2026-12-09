import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/validators.dart';
import '../../core/view_state.dart';
import '../../viewmodels/saved_words_viewmodel.dart';
import '../../viewmodels/search_viewmodel.dart';
import '../widgets/state_views.dart';
import '../widgets/word_image.dart';

/// Aba de busca: formulário validado + resultado ou histórico.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<SearchViewModel>().search(_controller.text);
  }

  void _searchTerm(String term) {
    _controller.text = term;
    _submit();
  }

  void _clear() {
    _controller.clear();
    _formKey.currentState?.reset();
    context.read<SearchViewModel>().clear();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Form(
            key: _formKey,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildField()),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: IconButton.filled(
                    tooltip: 'Buscar',
                    iconSize: 28,
                    onPressed: _submit,
                    icon: const Icon(Icons.arrow_forward),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Consumer<SearchViewModel>(
            builder: (context, vm, _) {
              switch (vm.state) {
                case ViewState.idle:
                  return _HistoryList(onTap: _searchTerm);
                case ViewState.loading:
                  return const Center(child: CircularProgressIndicator());
                case ViewState.empty:
                  return EmptyState(
                    icon: Icons.search_off,
                    title: 'Palavra não encontrada',
                    message:
                        '${vm.error}\nVerifique a grafia e lembre-se: '
                        'o dicionário é em inglês.',
                  );
                case ViewState.error:
                  return ErrorState(message: vm.error ?? '', onRetry: _submit);
                case ViewState.success:
                  return const _ResultCard();
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildField() => TextFormField(
    controller: _controller,
    decoration: InputDecoration(
      labelText: 'Palavra em inglês',
      hintText: 'ex.: apple, happy, run',
      prefixIcon: const Icon(Icons.search),
      suffixIcon: IconButton(
        tooltip: 'Limpar',
        icon: const Icon(Icons.clear),
        onPressed: _clear,
      ),
    ),
    textInputAction: TextInputAction.search,
    onFieldSubmitted: (_) => _submit(),
    validator: Validators.searchWord,
  );
}

class _HistoryList extends StatelessWidget {
  final ValueChanged<String> onTap;

  const _HistoryList({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SearchViewModel>();
    if (vm.history.isEmpty) {
      return const EmptyState(
        icon: Icons.travel_explore,
        title: 'Pesquise uma palavra',
        message:
            'Veja definições, pronúncia e imagens e salve no seu '
            'vocabulário.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(
            'Buscas recentes',
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: vm.history.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final term = vm.history[i];
              return ListTile(
                leading: const Icon(Icons.history),
                title: Text(term),
                onTap: () => onTap(term),
                trailing: IconButton(
                  tooltip: 'Remover do histórico',
                  icon: const Icon(Icons.close),
                  onPressed: () => vm.removeFromHistory(term),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SearchViewModel>();
    final entry = vm.entry!;
    final saved = context.select<SavedWordsViewModel, bool>(
      (s) => s.contains(entry.word),
    );
    final theme = Theme.of(context);

    void openDetail() => Navigator.pushNamed(
      context,
      AppRoutes.detail,
      arguments: WordDetailArgs(entry, vm.images),
    );

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Card(
          child: InkWell(
            onTap: openDetail,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (vm.images.isNotEmpty)
                  WordImage(
                    url: vm.images.first.webformatUrl,
                    height: 200,
                    width: double.infinity,
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              entry.word,
                              style: theme.textTheme.headlineSmall,
                            ),
                          ),
                          if (saved)
                            const Chip(
                              avatar: Icon(Icons.bookmark, size: 16),
                              label: Text('Salva'),
                              visualDensity: VisualDensity.compact,
                            ),
                        ],
                      ),
                      if (entry.phonetic != null)
                        Text(
                          entry.phonetic!,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      const SizedBox(height: 8),
                      if (entry.mainPartOfSpeech != null)
                        Text(
                          entry.mainPartOfSpeech!,
                          style: theme.textTheme.labelLarge,
                        ),
                      Text(
                        entry.firstDefinition,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.tonalIcon(
                          onPressed: openDetail,
                          icon: const Icon(Icons.arrow_forward),
                          label: const Text('Ver detalhes'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!vm.imagesEnabled)
          const _Notice('Imagens desativadas: defina PIXABAY_KEY ao executar.'),
        if (vm.imageError != null) _Notice(vm.imageError!),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  final String text;
  const _Notice(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: Theme.of(context).colorScheme.outline),
    ),
  );
}
