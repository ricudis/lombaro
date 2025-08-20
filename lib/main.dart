import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'services/theme_service.dart';
import 'widgets/theme_toggle_widget.dart';

void main() {
  runApp(ProviderScope(child: LombaroApp()));
}

/// Main application widget
class LombaroApp extends ConsumerStatefulWidget {
  const LombaroApp({super.key});

  @override
  ConsumerState<LombaroApp> createState() => _LombaroAppState();
}

class _LombaroAppState extends ConsumerState<LombaroApp> {
  @override
  void initState() {
    super.initState();
    // Initialize theme service
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(themeServiceProvider).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeService = ref.watch(themeServiceProvider);
    
    return MaterialApp(
      title: 'Lombaro - Pub Bill Manager',
      themeMode: themeService.themeMode,
      theme: themeService.getLightTheme(),
      darkTheme: themeService.getDarkTheme(),
      home: const SafeArea(child: HomeScreen()),
      debugShowCheckedModeBanner: false,
    );
  }
}
