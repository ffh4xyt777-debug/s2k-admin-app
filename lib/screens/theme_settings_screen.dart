import 'package:flutter/material.dart';
import '../core/admin_theme.dart';
import '../core/admin_api.dart';

class ThemeSettingsScreen extends StatefulWidget {
  const ThemeSettingsScreen({super.key});

  @override
  State<ThemeSettingsScreen> createState() => _ThemeSettingsScreenState();
}

class _ThemeSettingsScreenState extends State<ThemeSettingsScreen> {
  final primaryCtrl = TextEditingController();
  final bgCtrl = TextEditingController();
  final cardCtrl = TextEditingController();
  final splashBgCtrl = TextEditingController();
  final splashGlowCtrl = TextEditingController();
  final splashTextCtrl = TextEditingController();

  bool loading = true;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await AdminApi.get("settings_get.php");
      if (res['status'] == 'success' && res['data'] != null) {
        final d = res['data'];
        primaryCtrl.text = d['primary_color'] ?? '#1A3BFF';
        bgCtrl.text = d['bg_color'] ?? '#000000';
        cardCtrl.text = d['card_color'] ?? '#1A1A1A';
        splashBgCtrl.text = d['splash_bg_color'] ?? '#000000';
        splashGlowCtrl.text = d['splash_glow_color'] ?? '#1A3BFF';
        splashTextCtrl.text = d['splash_text_color'] ?? '#2B5CFF';
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  Future<void> _save() async {
    setState(() => saving = true);
    try {
      final res = await AdminApi.post("settings_update.php", {
        "primary_color": primaryCtrl.text.trim(),
        "bg_color": bgCtrl.text.trim(),
        "card_color": cardCtrl.text.trim(),
        "splash_bg_color": splashBgCtrl.text.trim(),
        "splash_glow_color": splashGlowCtrl.text.trim(),
        "splash_text_color": splashTextCtrl.text.trim(),
        "video_url": "",
        "banner_url": "",
        "welcome_title": "",
        "welcome_text": "",
        "welcome_button": ""
      });

      if (res['status'] == 'success') {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Theme colors updated! All users will see new colors."),
              backgroundColor: Color(0xFF143D14),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(res['message'] ?? "Update failed")),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Server error")),
        );
      }
    }
    if (mounted) setState(() => saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminTheme.bg,
      appBar: AppBar(
        backgroundColor: AdminTheme.bg,
        iconTheme: const IconThemeData(color: AdminTheme.orange),
        title: const Text("Theme Colors", style: TextStyle(color: AdminTheme.orange)),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: AdminTheme.orange))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _field("Primary Color", primaryCtrl),
                _field("Background Color", bgCtrl),
                _field("Card Color", cardCtrl),
                _field("Splash Background", splashBgCtrl),
                _field("Splash Glow Color", splashGlowCtrl),
                _field("Splash Text Color", splashTextCtrl),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminTheme.orange,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: saving ? null : _save,
                    child: saving
                        ? const CircularProgressIndicator(color: Colors.black)
                        : const Text("Update Theme",
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _field(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 6),
          TextField(
            controller: ctrl,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              filled: true,
              fillColor: AdminTheme.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}
