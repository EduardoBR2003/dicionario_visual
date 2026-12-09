import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'core/routes.dart';
import 'core/theme.dart';
import 'firebase_options.dart';
import 'repositories/firestore_saved_words_repository.dart';
import 'repositories/local_saved_words_repository.dart';
import 'services/auth_service.dart';
import 'services/dictionary_api_service.dart';
import 'services/local_database.dart';
import 'services/pixabay_api_service.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/saved_words_viewmodel.dart';
import 'viewmodels/search_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Carrega as chaves do arquivo .env (empacotado como asset).
  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    debugPrint('Arquivo .env não carregado: $e');
  }

  // Se o Firebase não estiver configurado, o app segue só com modo visitante.
  var firebaseReady = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseReady = true;
  } catch (e) {
    debugPrint('Firebase indisponível: $e');
  }

  runApp(
    DicionarioVisualApp(firebaseReady: firebaseReady, localDb: LocalDatabase()),
  );
}

class DicionarioVisualApp extends StatelessWidget {
  final bool firebaseReady;
  final LocalDatabase localDb;

  const DicionarioVisualApp({
    super.key,
    required this.firebaseReady,
    required this.localDb,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<LocalDatabase>.value(value: localDb),
        ChangeNotifierProvider(
          create: (_) => AuthViewModel(firebaseReady ? AuthService() : null),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              SearchViewModel(DictionaryApiService(), PixabayApiService()),
        ),
        // O repositório do CRUD muda conforme o modo (conta ou visitante).
        ChangeNotifierProxyProvider<AuthViewModel, SavedWordsViewModel>(
          create: (_) => SavedWordsViewModel(),
          update: (_, auth, vm) {
            vm ??= SavedWordsViewModel();
            switch (auth.mode) {
              case AppMode.account:
                vm.attach(
                  FirestoreSavedWordsRepository(auth.user!.uid),
                  auth.user!.uid,
                );
              case AppMode.guest:
                vm.attach(LocalSavedWordsRepository(localDb), 'guest');
              case AppMode.signedOut:
              case AppMode.unknown:
                vm.attach(null, null);
            }
            return vm;
          },
        ),
      ],
      child: MaterialApp(
        title: 'Dicionário Visual',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        initialRoute: AppRoutes.home,
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );
  }
}
