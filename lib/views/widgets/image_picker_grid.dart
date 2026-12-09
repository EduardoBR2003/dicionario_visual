import 'package:flutter/material.dart';

import '../../models/pixabay_image.dart';
import 'word_image.dart';

/// Grade de imagens selecionáveis.
///
/// A seleção é comunicada ao widget pai pelo callback [onSelected].
class ImagePickerGrid extends StatelessWidget {
  final List<PixabayImage> images;
  final String? selectedUrl;
  final ValueChanged<String?> onSelected;
  final bool shrinkWrap;

  const ImagePickerGrid({
    super.key,
    required this.images,
    required this.selectedUrl,
    required this.onSelected,
    this.shrinkWrap = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GridView.builder(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: images.length,
      itemBuilder: (context, index) {
        final image = images[index];
        final selected = image.webformatUrl == selectedUrl;
        return Semantics(
          button: true,
          selected: selected,
          label: 'Imagem de ${image.user}: ${image.tags}',
          child: GestureDetector(
            onTap: () => onSelected(selected ? null : image.webformatUrl),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: WordImage(url: image.previewUrl),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: selected ? scheme.primary : Colors.transparent,
                      width: 3,
                    ),
                  ),
                ),
                if (selected)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: CircleAvatar(
                      radius: 12,
                      backgroundColor: scheme.primary,
                      child: Icon(
                        Icons.check,
                        size: 16,
                        color: scheme.onPrimary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
