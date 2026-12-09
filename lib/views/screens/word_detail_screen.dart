import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../models/saved_word.dart';
import '../../viewmodels/saved_words_viewmodel.dart';
import '../widgets/image_picker_grid.dart';
import '../widgets/meaning_tile.dart';
import '../widgets/state_views.dart';

/// Detalhes da palavra com abas superiores:
/// Significados / Imagens / Sinônimos.
class WordDetailScreen extends StatefulWidget {
  final WordDetailArgs args;

  const WordDetailScreen({super.key, required this.args});

  @override
  State<WordDetailScreen> createState() => _WordDetailScreenState();
}

class _WordDetailScreenState extends State<WordDetailScreen> {
  final _player = AudioPlayer();
  String? _selectedImage;

  @override
  void initState() {
    super.initState();
    final images = widget.args.images;
    if (images.isNotEmpty) _selectedImage = images.first.webformatUrl;
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _playAudio() async {
    try {
      await _player.play(UrlSource(widget.args.entry.audioUrl!));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível tocar o áudio.')),
      );
    }
  }

  Future<void> _openForm(SavedWord? existing) async {
    // Navegação passando parâmetros e recebendo o resultado.
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.form,
      arguments: WordFormArgs(
        existing: existing,
        entry: widget.args.entry,
        images: widget.args.images,
        selectedImageUrl: existing?.imageUrl ?? _selectedImage,
      ),
    );
    if (result is SavedWord && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null
                ? '"${result.word}" salva no seu vocabulário!'
                : '"${result.word}" atualizada!',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.args.entry;
    final saved = context.select<SavedWordsViewModel, SavedWord?>(
      (vm) => vm.findByWord(entry.word),
    );
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(entry.word),
              if (entry.phonetic != null)
                Text(entry.phonetic!, style: theme.textTheme.bodySmall),
            ],
          ),
          actions: [
            if (entry.audioUrl != null)
              IconButton(
                tooltip: 'Ouvir pronúncia',
                icon: const Icon(Icons.volume_up),
                onPressed: _playAudio,
              ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.notes), text: 'Significados'),
              Tab(icon: Icon(Icons.image_outlined), text: 'Imagens'),
              Tab(icon: Icon(Icons.compare_arrows), text: 'Sinônimos'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView.separated(
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: entry.meanings.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (_, i) => MeaningTile(meaning: entry.meanings[i]),
            ),
            _ImagesTab(
              args: widget.args,
              selected: _selectedImage,
              onSelected: (url) => setState(() => _selectedImage = url),
            ),
            _SynonymsTab(
              synonyms: entry.allSynonyms,
              antonyms: entry.allAntonyms,
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openForm(saved),
          icon: Icon(saved == null ? Icons.bookmark_add : Icons.edit),
          label: Text(saved == null ? 'Salvar' : 'Editar salva'),
        ),
      ),
    );
  }
}

class _ImagesTab extends StatelessWidget {
  final WordDetailArgs args;
  final String? selected;
  final ValueChanged<String?> onSelected;

  const _ImagesTab({
    required this.args,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (args.images.isEmpty) {
      return const EmptyState(
        icon: Icons.hide_image_outlined,
        title: 'Nenhuma imagem encontrada',
      );
    }
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text('Toque para escolher a imagem que será salva.'),
        ),
        Expanded(
          child: ImagePickerGrid(
            images: args.images,
            selectedUrl: selected,
            onSelected: onSelected,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 88, top: 4),
          child: Text(
            'Imagens: Pixabay',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

class _SynonymsTab extends StatelessWidget {
  final List<String> synonyms;
  final List<String> antonyms;

  const _SynonymsTab({required this.synonyms, required this.antonyms});

  @override
  Widget build(BuildContext context) {
    if (synonyms.isEmpty && antonyms.isEmpty) {
      return const EmptyState(
        icon: Icons.compare_arrows,
        title: 'Sem sinônimos ou antônimos',
      );
    }
    final theme = Theme.of(context);
    Widget section(String title, List<String> items) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final s in items) Chip(label: Text(s))],
        ),
        const SizedBox(height: 24),
      ],
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        if (synonyms.isNotEmpty) section('Sinônimos', synonyms),
        if (antonyms.isNotEmpty) section('Antônimos', antonyms),
      ],
    );
  }
}
