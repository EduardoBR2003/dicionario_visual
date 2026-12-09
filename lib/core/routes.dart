import 'package:flutter/material.dart';

import '../models/dictionary_entry.dart';
import '../models/pixabay_image.dart';
import '../models/saved_word.dart';
import '../views/screens/about_screen.dart';
import '../views/screens/auth_gate.dart';
import '../views/screens/register_screen.dart';
import '../views/screens/saved_word_form_screen.dart';
import '../views/screens/word_detail_screen.dart';

/// Argumentos da tela de detalhes.
class WordDetailArgs {
  final DictionaryEntry entry;
  final List<PixabayImage> images;
  const WordDetailArgs(this.entry, this.images);
}

/// Argumentos do formulário. Sem [existing] é cadastro; com ele é edição.
class WordFormArgs {
  final SavedWord? existing;
  final DictionaryEntry? entry;
  final List<PixabayImage> images;
  final String? selectedImageUrl;

  const WordFormArgs({
    this.existing,
    this.entry,
    this.images = const [],
    this.selectedImageUrl,
  });
}

/// Rotas nomeadas do aplicativo.
class AppRoutes {
  static const home = '/';
  static const register = '/register';
  static const detail = '/detail';
  static const form = '/form';
  static const about = '/about';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return _page(settings, const AuthGate());
      case register:
        return _page(settings, const RegisterScreen());
      case detail:
        return _page(
          settings,
          WordDetailScreen(args: settings.arguments as WordDetailArgs),
        );
      case form:
        return _page(
          settings,
          SavedWordFormScreen(args: settings.arguments as WordFormArgs),
        );
      case about:
        return _page(settings, const AboutScreen());
      default:
        return _page(
          settings,
          const Scaffold(body: Center(child: Text('Página não encontrada'))),
        );
    }
  }

  static MaterialPageRoute<dynamic> _page(RouteSettings s, Widget child) =>
      MaterialPageRoute(settings: s, builder: (_) => child);
}
