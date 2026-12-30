import 'package:flutter/material.dart';
import '../core/admin_theme.dart';
import '../core/admin_api.dart';
import 'dashboard.dart';

class AdminLogin extends StatefulWidget {
  const AdminLogin({super.key});

  @override
  State<AdminLogin> createState() => _AdminLoginState();
}

class _AdminLoginState extends State<AdminLogin> {
  final userCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool busy = false;

  Future<void> _login() async {
    setState(() => busy = true);
    try {
      final res = await AdminApi.post("admin_login.php", {
        "username": userCtrl.text.trim(),
        "password": passCtrl.text,
      });

      if (res['status'] == 'success') {

        // Save admin token after successful login
        if (res['token'] != null) {
          await AdminApi.saveToken(res['token']);
        }
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AdminDashboard()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? "Login failed")),
        );
      }
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Server error")),
      );
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminTheme.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF1A0F05),
                    border: Border.all(color: AdminTheme.orange, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: AdminTheme.orange.withOpacity(0.4),
                        blurRadius: 30,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.admin_panel_settings, size: 45, color: AdminTheme.orange),
                ),
                const SizedBox(height: 20),
                const Text(
                  "ADMIN LOGIN",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AdminTheme.orange,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                const Text("Sign in to command center", style: TextStyle(color: Colors.white54)),
                const SizedBox(height: 28),
                _input(userCtrl, "Admin Username", Icons.person),
                const SizedBox(height: 16),
                _input(passCtrl, "Password", Icons.lock, obscure: true),
                const SizedBox(height: 26),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminTheme.orange,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: busy ? null : _login,
                    child: busy
                        ? const CircularProgressIndicator(color: Colors.black)
                        : const Text("LOGIN", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _input(TextEditingController ctrl, String hint, IconData icon, {bool obscure = false}) {
    return Container(
      decoration: BoxDecoration(
        color: AdminTheme.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: TextField(
        controller: ctrl,
        obscureText: obscure,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white38),
          prefixIcon: Icon(icon, color: AdminTheme.orange),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        ),
      ),
    );
  }
}