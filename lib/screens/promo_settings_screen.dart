import 'package:flutter/material.dart';
import '../core/admin_theme.dart';
import '../core/admin_api.dart';
import '../core/admin_message.dart';

class PromoSettingsScreen extends StatefulWidget {
  const PromoSettingsScreen({super.key});

  @override
  State<PromoSettingsScreen> createState() => _PromoSettingsScreenState();
}

class _PromoSettingsScreenState extends State<PromoSettingsScreen> {
  final titleCtrl = TextEditingController();
  final textCtrl = TextEditingController();
  final linkCtrl = TextEditingController();

  bool loading = true;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await AdminApi.get("promo_settings.php");
      if (res['status'] == 'success' && res['data'] != null) {
        final d = res['data'];
        titleCtrl.text = d['promo_title'] ?? '';
        textCtrl.text = d['promo_text'] ?? '';
        linkCtrl.text = d['promo_link'] ?? '';
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  Future<void> _save() async {
    setState(() => saving = true);
    try {
      final res = await AdminApi.post("promo_settings.php", {
        "promo_title": titleCtrl.text.trim(),
        "promo_text": textCtrl.text.trim(),
        "promo_link": linkCtrl.text.trim(),
      });

      if (res['status'] == 'success') {
        if (mounted) AdminMessage.show(context, "Promotion updated", type: 'success');
      } else {
        if (mounted) AdminMessage.show(context, res['message'] ?? "Save failed", type: 'error');
      }
    } catch (_) {
      if (mounted) AdminMessage.show(context, "Server error", type: 'error');
    }
    if (mounted) setState(() => saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminTheme.bg,
      appBar: AppBar(
        backgroundColor: AdminTheme.bg,
        title: const Text("App Promotion", style: TextStyle(color: AdminTheme.orange)),
        iconTheme: const IconThemeData(color: AdminTheme.orange),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: AdminTheme.orange))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _field("Promotion Title", titleCtrl),
                _field("Promotion Text", textCtrl, maxLines: 4),
                _field("Promotion Link", linkCtrl),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminTheme.orange,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: saving ? null : _save,
                    child: saving
                        ? const CircularProgressIndicator(color: Colors.black)
                        : const Text("Save Promotion",
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 4),
          TextField(
            controller: ctrl,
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
