import 'package:flutter/material.dart';
import 'core/admin_theme.dart';
import 'screens/admin_splash.dart';

void main() {
  runApp(const S2KAdminApp());
}

class S2KAdminApp extends StatelessWidget {
  const S2KAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "S2K TOUR Admin",
      debugShowCheckedModeBanner: false,
      theme: AdminTheme.build(),
      home: const AdminSplash(),
    );
  }
}