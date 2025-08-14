import 'package:flutter/material.dart';
import 'providers/app_provider.dart';
import 'screens/home_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

//void main() {
//  runApp(const LombaroApp());
//}

void main() {
  runApp(ProviderScope(child: LombaroApp()));
}

// -  Widget build(BuildContext context) {
// -    return ChangeNotifierProvider(
// -      create: (context) => AppProvider(),
// -      child: MaterialApp(

/// Main application widget
class LombaroApp extends ConsumerWidget {
  const LombaroApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
        title: 'Lombaro - Pub Bill Manager',
        theme: ThemeData(
          primarySwatch: Colors.indigo,
          primaryColor: Colors.indigo,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.indigo,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            elevation: 2,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
            ),
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
          ),
        ),
        home: const HomeScreen(),
        debugShowCheckedModeBanner: false,
      );
  }
}
