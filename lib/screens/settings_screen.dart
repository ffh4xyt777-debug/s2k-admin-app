import 'package:flutter/material.dart';
import '../core/admin_theme.dart';
import '../core/admin_api.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final videoCtrl = TextEditingController();
  final videoTitleCtrl = TextEditingController();
  final titleCtrl = TextEditingController();
  final textCtrl = TextEditingController();
  final buttonCtrl = TextEditingController();

  final bkashCtrl = TextEditingController();
  final nagadCtrl = TextEditingController();
  final rocketCtrl = TextEditingController();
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
        videoTitleCtrl.text = d['video_title'] ?? 'account khulte na parle ei khane click kore video dekhun';
        titleCtrl.text = d['welcome_title'] ?? 'WELCOME NOTICE';
        textCtrl.text = d['welcome_text'] ?? '';
        buttonCtrl.text = d['welcome_button'] ?? 'READ ALL TO CONTINUE';

        bkashCtrl.text = d['bkash_number'] ?? '';
        bkashType = (d['bkash_type'] ?? 'Personal') == 'Agent' ? 'Agent' : 'Personal';

        nagadCtrl.text = d['nagad_number'] ?? '';
        nagadType = (d['nagad_type'] ?? 'Personal') == 'Agent' ? 'Agent' : 'Personal';

        rocketCtrl.text = d['rocket_number'] ?? '';
        rocketType = (d['rocket_type'] ?? 'Personal') == 'Agent' ? 'Agent' : 'Personal';
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  Future<void> _save() async {
    setState(() => saving = true);
    try {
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
      });

      if (res['status'] == 'success') {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Settings saved successfully"),
              backgroundColor: Color(0xFF143D14),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(res['message'] ?? "Save failed")),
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
      {int maxLines = 1}) {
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
          border: Border.all(
              color: selected ? AdminTheme.orange : Colors.white38),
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
