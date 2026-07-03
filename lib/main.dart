import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/theme_service.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LibraryApplication());
}

class LibraryApplication extends StatelessWidget {
  const LibraryApplication({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ThemeService(),
      child: Consumer<ThemeService>(
        builder: (context, themeService, _) {
          return MaterialApp(
            title: 'Bibliothèque Universitaire',
            debugShowCheckedModeBanner: false,
            theme: themeService.currentTheme,
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
