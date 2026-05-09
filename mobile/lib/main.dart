import 'package:flutter/material.dart';

import 'core/api_client.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const AssetManagementMobileApp());
}

class AssetManagementMobileApp extends StatelessWidget {
  const AssetManagementMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestion de Activos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1F7A5A),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F9F8),
        appBarTheme: const AppBarTheme(centerTitle: false),
      ),
      home: HomeScreen(apiClient: ApiClient()),
    );
  }
}
