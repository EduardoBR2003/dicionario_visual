import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/routes.dart';
import '../../core/validators.dart';
import '../../viewmodels/saved_words_viewmodel.dart';
import '../widgets/image_picker_grid.dart';
import '../widgets/word_image.dart';

/// Formulário de cadastro (Create) e edição (Update) de palavra salva.
class SavedWordFormScreen extends StatefulWidget {
  final WordFormArgs args;

  const SavedWordFormScreen({super.key, required this.args});

  @override
  State<SavedWordFormScreen> createState() => _SavedWordFormScreenState();
}

class _SavedWordFormScreenState extends State<SavedWordFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _wordController;
  late final TextEditingController _definitionController;
  late final TextEditingController _noteController;
  late String? _category;
  late bool _learned;
  String? _imageUrl;
  bool _saving = false;

  bool get _isEditing => widget.args.existing != null;

  /// A palavra só pode ser digitada no cadastro manual.
  bool get _wordEditable => !_isEditing && widget.args.entry == null;

  @override
  void initState() {
    super.initState();
    final existing = widget.args.existing;
    final entry = widget.args.entry;
    _wordController = TextEditingController(
      text: existing?.word ?? entry?.word ?? '',
    );
    _definitionController = TextEditingController(
      text: existing?.definition ?? entry?.firstDefinition ?? '',
    );
    _noteController = TextEditingController(text: existing?.note ?? '');
    _category =
        existing?.category ??
        (entry != null
            ? categoryFromPartOfSpeech(entry.mainPartOfSpeech)
            : null);
    _learned = existing?.learned ?? false;
    _imageUrl = widget.args.selectedImageUrl ?? existing?.imageUrl;
  }

  @override
  void dispose() {
    _wordController.dispose();
    _definitionController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final vm = context.read<SavedWordsViewModel>();
    final word = _wordController.text.trim();

    if (!_isEditing && vm.contains(word)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('"$word" já está no seu vocabulário.')),
      );
      return;
    }

    setState(() => _saving = true);
    final result = _isEditing
        ? await vm.update(
            widget.args.existing!.copyWith(
              definition: _definitionController.text.trim(),
              note: _noteController.text.trim(),
              category: _category,
              learned: _learned,
              imageUrl: _imageUrl,
            ),
          )
        : await vm.create(
            word: word,
            phonetic: widget.args.entry?.phonetic,
            definition: _definitionController.text,
            imageUrl: _imageUrl,
            note: _noteController.text,
            category: _category!,
          );
    if (!mounted) return;
    setState(() => _saving = false);

    if (result != null) {
      Navigator.pop(context, result); // devolve o resultado à tela anterior
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.error ?? 'Não foi possível salvar.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.args.images;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar palavra' : 'Salvar palavra'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_imageUrl != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: WordImage(
                    url: _imageUrl,
                    height: 180,
                    width: double.infinity,
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _wordController,
                enabled: _wordEditable,
                decoration: const InputDecoration(
                  labelText: 'Palavra',
                  prefixIcon: Icon(Icons.abc),
                ),
                textInputAction: TextInputAction.next,
                validator: Validators.searchWord,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _definitionController,
                decoration: const InputDecoration(
                  labelText: 'Definição',
                  prefixIcon: Icon(Icons.notes),
                ),
                minLines: 2,
                maxLines: 5,
                validator: Validators.definition,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Categoria',
                  prefixIcon: Icon(Icons.label_outline),
                ),
                items: [
                  for (final c in AppConstants.categories)
                    DropdownMenuItem(value: c, child: Text(c)),
                ],
                onChanged: (v) => setState(() => _category = v),
                validator: Validators.category,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'Minha anotação (opcional)',
                  hintText: 'Tradução, frase de exemplo, dica de memória...',
                  prefixIcon: Icon(Icons.edit_note),
                  alignLabelWithHint: true,
                ),
                minLines: 3,
                maxLines: 6,
                maxLength: AppConstants.noteMaxLength,
                validator: Validators.note,
              ),
              if (_isEditing)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Já aprendi esta palavra'),
                  value: _learned,
                  onChanged: (v) => setState(() => _learned = v),
                ),
              if (images.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text('Imagem', style: theme.textTheme.titleSmall),
                ImagePickerGrid(
                  images: images,
                  selectedUrl: _imageUrl,
                  onSelected: (url) => setState(() => _imageUrl = url),
                  shrinkWrap: true,
                ),
                Text('Imagens: Pixabay', style: theme.textTheme.bodySmall),
              ] else if (_imageUrl != null)
                TextButton.icon(
                  onPressed: () => setState(() => _imageUrl = null),
                  icon: const Icon(Icons.hide_image_outlined),
                  label: const Text('Remover imagem'),
                ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(_isEditing ? 'Salvar alterações' : 'Salvar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
