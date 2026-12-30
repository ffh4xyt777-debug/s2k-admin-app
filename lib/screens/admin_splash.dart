import 'package:flutter/material.dart';
import '../core/admin_theme.dart';
import 'admin_login.dart';
import 'dashboard.dart';
import '../core/admin_api.dart';

class AdminSplash extends StatefulWidget {
  const AdminSplash({super.key});

  @override
  State<AdminSplash> createState() => _AdminSplashState();
}

class _AdminSplashState extends State<AdminSplash> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    // Load saved admin token on app start
    await AdminApi.init();

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    // If token exists, go to dashboard else login
    if (AdminApi.token != null && AdminApi.token!.isNotEmpty) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AdminDashboard()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AdminLogin()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminTheme.bg,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1A0F05),
                boxShadow: [
                  BoxShadow(
                    color: AdminTheme.orange.withOpacity(0.5),
                    blurRadius: 40,
                    spreadRadius: 5,
                  ),
                ],
                border: Border.all(color: AdminTheme.orange, width: 1.5),
              ),
              child: const Icon(Icons.admin_panel_settings, size: 55, color: AdminTheme.orange),
            ),
            const SizedBox(height: 24),
            const Text(
              "S2K TOUR ADMIN",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AdminTheme.orange,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 10),
            const Text("Loading admin panel...", style: TextStyle(color: Colors.white54)),
            const SizedBox(height: 30),
            const CircularProgressIndicator(color: AdminTheme.orange),
          ],
        ),
      ),
    );
  }
}