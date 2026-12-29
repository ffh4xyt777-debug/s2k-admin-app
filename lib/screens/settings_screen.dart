import 'package:flutter/material.dart';
import '../core/admin_theme.dart';
import '../core/admin_api.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final primaryCtrl = TextEditingController();
  final bgCtrl = TextEditingController();
  final cardCtrl = TextEditingController();
  final splashBgCtrl = TextEditingController();
  final splashGlowCtrl = TextEditingController();
  final splashTextCtrl = TextEditingController();
  final videoCtrl = TextEditingController();
  final bannerCtrl = TextEditingController();
  final titleCtrl = TextEditingController();
  final textCtrl = TextEditingController();
  final buttonCtrl = TextEditingController();

  bool loading = true;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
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
        videoCtrl.text = d['video_url'] ?? '';
        bannerCtrl.text = d['banner_url'] ?? '';
        titleCtrl.text = d['welcome_title'] ?? 'WELCOME NOTICE';
        textCtrl.text = d['welcome_text'] ?? '';
        buttonCtrl.text = d['welcome_button'] ?? 'READ ALL TO CONTINUE';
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
        "video_url": videoCtrl.text.trim(),
        "banner_url": bannerCtrl.text.trim(),
        "welcome_title": titleCtrl.text.trim(),
        "welcome_text": textCtrl.text.trim(),
        "welcome_button": buttonCtrl.text.trim(),
      });

      if (res['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Settings saved successfully")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? "Save failed")),
        );
      }
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Server connection error")),
      );
    }
    if (mounted) setState(() => saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminTheme.bg,
      appBar: AppBar(
        backgroundColor: AdminTheme.bg,
        title: const Text("Settings", style: TextStyle(color: AdminTheme.orange)),
        iconTheme: const IconThemeData(color: AdminTheme.orange),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: AdminTheme.orange))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _sectionTitle("Theme Colors"),
                _field("Primary Color", primaryCtrl),
                _field("Background Color", bgCtrl),
                _field("Card Color", cardCtrl),
                _field("Splash Background", splashBgCtrl),
                _field("Splash Glow Color", splashGlowCtrl),
                _field("Splash Text Color", splashTextCtrl),

                const SizedBox(height: 16),
                _sectionTitle("Banner & Video"),
                _field("Banner Image URL", bannerCtrl),
                _field("Video Tutorial URL", videoCtrl),

                const SizedBox(height: 16),
                _sectionTitle("Welcome Notice"),
                _field("Title", titleCtrl),
                _field("Notice Text", textCtrl, maxLines: 4),
                _field("Button Text", buttonCtrl),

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
                        : const Text("Save Settings",
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _sectionTitle(String t) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(t,
            style: const TextStyle(
                color: AdminTheme.orange,
                fontSize: 15,
                fontWeight: FontWeight.bold)),
      );

  Widget _field(String label, TextEditingController ctrl,
      {bool obscure = false, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 4),
          TextField(
            controller: ctrl,
            obscureText: obscure,
            maxLines: maxLines,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              filled: true,
              fillColor: AdminTheme.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}
