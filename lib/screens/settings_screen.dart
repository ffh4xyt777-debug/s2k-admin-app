import 'package:flutter/material.dart';
import '../core/admin_theme.dart';
import '../core/admin_api.dart';
import '../core/admin_message.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final videoCtrl = TextEditingController();
  final videoTitleCtrl = TextEditingController();
  final bkashCtrl = TextEditingController();
  final nagadCtrl = TextEditingController();
  final rocketCtrl = TextEditingController();
  final titleCtrl = TextEditingController();
  final textCtrl = TextEditingController();
  final buttonCtrl = TextEditingController();
  final supportCtrl = TextEditingController();
  final howAddCtrl = TextEditingController();
  final howJoinCtrl = TextEditingController();
  final howWithdrawCtrl = TextEditingController();

  String bkashType = 'Personal';
  String nagadType = 'Personal';
  String rocketType = 'Personal';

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
        videoCtrl.text = d['video_url'] ?? '';
        videoTitleCtrl.text = d['video_title'] ?? '';
        bkashCtrl.text = d['bkash_number'] ?? '';
        bkashType = (d['bkash_type'] ?? 'Personal') == 'Agent' ? 'Agent' : 'Personal';
        nagadCtrl.text = d['nagad_number'] ?? '';
        nagadType = (d['nagad_type'] ?? 'Personal') == 'Agent' ? 'Agent' : 'Personal';
        rocketCtrl.text = d['rocket_number'] ?? '';
        rocketType = (d['rocket_type'] ?? 'Personal') == 'Agent' ? 'Agent' : 'Personal';
        titleCtrl.text = d['welcome_title'] ?? 'WELCOME NOTICE';
        textCtrl.text = d['welcome_text'] ?? '';
        buttonCtrl.text = d['welcome_button'] ?? 'READ ALL TO CONTINUE';
        supportCtrl.text = d['support_link'] ?? '';
        howAddCtrl.text = d['how_add_money_link'] ?? '';
        howJoinCtrl.text = d['how_join_match_link'] ?? '';
        howWithdrawCtrl.text = d['how_withdraw_link'] ?? '';
      }
      // support_settings থেকে support_link লোড
      try {
        final supRes = await AdminApi.get("support_get.php");
        if (supRes['status'] == 'success') {
          supportCtrl.text = supRes['support_link'] ?? '';
        }
      } catch (_) {}
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  Future<void> _save() async {
    setState(() => saving = true);
    try {
      // Support link আপডেট
      if (supportCtrl.text.trim().isNotEmpty) {
        await AdminApi.post("support_update.php", {
          "support_link": supportCtrl.text.trim(),
        });
      }

      // Content আপডেট
      final res = await AdminApi.post("settings_update_content.php", {
        "video_url": videoCtrl.text.trim(),
        "video_title": videoTitleCtrl.text.trim(),
        "bkash_number": bkashCtrl.text.trim(),
        "bkash_type": bkashType,
        "nagad_number": nagadCtrl.text.trim(),
        "nagad_type": nagadType,
        "rocket_number": rocketCtrl.text.trim(),
        "rocket_type": rocketType,
        "welcome_title": titleCtrl.text.trim(),
        "welcome_text": textCtrl.text.trim(),
        "welcome_button": buttonCtrl.text.trim(),
        "how_add_money_link": howAddCtrl.text.trim(),
        "how_join_match_link": howJoinCtrl.text.trim(),
        "how_withdraw_link": howWithdrawCtrl.text.trim(),
      });

      if (res['status'] == 'success') {
        if (mounted) {
          AdminMessage.show(context, "Settings saved successfully", type: 'success');
        }
      } else {
        if (mounted) {
          AdminMessage.show(context, res['message'] ?? "Save failed", type: 'error');
        }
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
        title: const Text("Settings", style: TextStyle(color: AdminTheme.orange)),
        iconTheme: const IconThemeData(color: AdminTheme.orange),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: AdminTheme.orange))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _sectionTitle("Video Tutorial"),
                _field("Video Tutorial URL", videoCtrl),
                _field("Video Button Text", videoTitleCtrl),

                const SizedBox(height: 18),
                _sectionTitle("Payment Numbers"),
                _paymentField("bKash Number", bkashCtrl, bkashType,
                    (v) => setState(() => bkashType = v)),
                _paymentField("Nagad Number", nagadCtrl, nagadType,
                    (v) => setState(() => nagadType = v)),
                _paymentField("Rocket Number", rocketCtrl, rocketType,
                    (v) => setState(() => rocketType = v)),

                const SizedBox(height: 18),
                _sectionTitle("Welcome Notice"),
                _field("Title", titleCtrl),
                _field("Notice Text", textCtrl, maxLines: 4),
                _field("Button Text", buttonCtrl),

                const SizedBox(height: 18),
                _sectionTitle("Support & Help Links"),
                _field("Support Link (Telegram/WhatsApp)", supportCtrl),
                _field("How to add money? (Link)", howAddCtrl),
                _field("How to join a match? (Link)", howJoinCtrl),
                _field("How to withdraw? (Link)", howWithdrawCtrl),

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
                color: AdminTheme.orange, fontSize: 15, fontWeight: FontWeight.bold)),
      );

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

  Widget _paymentField(String label, TextEditingController ctrl,
      String currentType, Function(String) onTypeChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AdminTheme.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 6),
          TextField(
            controller: ctrl,
            keyboardType: TextInputType.phone,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: "01XXXXXXXXX",
              hintStyle: const TextStyle(color: Colors.white38),
              filled: true,
              fillColor: Colors.black,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text("Account Type:",
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(width: 12),
              _typeChip("Personal", currentType == 'Personal', () {
                onTypeChanged('Personal');
              }),
              const SizedBox(width: 8),
              _typeChip("Agent", currentType == 'Agent', () {
                onTypeChanged('Agent');
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _typeChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AdminTheme.orange : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AdminTheme.orange : Colors.white38),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.black : Colors.white70,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
