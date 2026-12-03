import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'l10n/app_strings.dart';
import 'providers/app_state.dart';
import 'screens/language_screen.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  await storage.init();
  final appState = AppState(storageService: storage);
  await appState.initialize();
  runApp(NewsReaderApp(appState: appState));
}

class NewsReaderApp extends StatelessWidget {
  final AppState appState;

  const NewsReaderApp({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: MaterialApp(
        title: 'News Digest',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.teal,
          useMaterial3: true,
        ),
        builder: (context, child) {
          final lang = context.watch<AppState>().language;
          return Directionality(
            textDirection: AppStrings.isRtl(lang)
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: const LanguageScreen(),
      ),
    );
  }
}
