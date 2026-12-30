import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/admin_theme.dart';
import '../core/admin_api.dart';
import '../core/admin_message.dart';

class DeveloperSettingsScreen extends StatefulWidget {
  const DeveloperSettingsScreen({super.key});

  @override
  State<DeveloperSettingsScreen> createState() => _DeveloperSettingsScreenState();
}

class _DeveloperSettingsScreenState extends State<DeveloperSettingsScreen> {
  final nameCtrl = TextEditingController();
  final roleCtrl = TextEditingController();
  final bio1Ctrl = TextEditingController();
  final bio2Ctrl = TextEditingController();
  final contactCtrl = TextEditingController();
  final websiteCtrl = TextEditingController();
  final avatarCtrl = TextEditingController();

  bool loading = true;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await AdminApi.get("developer_settings.php");
      if (res['status'] == 'success' && res['data'] != null) {
        final d = res['data'];
        nameCtrl.text = d['dev_name'] ?? '';
        roleCtrl.text = d['dev_role'] ?? '';
        bio1Ctrl.text = d['dev_bio1'] ?? '';
        bio2Ctrl.text = d['dev_bio2'] ?? '';
        contactCtrl.text = d['dev_contact_text'] ?? '';
        websiteCtrl.text = d['dev_website'] ?? '';
        avatarCtrl.text = d['dev_avatar'] ?? '';
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  Future<void> _save() async {
    setState(() => saving = true);
    try {
      final res = await AdminApi.post("developer_settings.php", {
        "dev_name": nameCtrl.text.trim(),
        "dev_role": roleCtrl.text.trim(),
        "dev_bio1": bio1Ctrl.text.trim(),
        "dev_bio2": bio2Ctrl.text.trim(),
        "dev_contact_text": contactCtrl.text.trim(),
        "dev_website": websiteCtrl.text.trim(),
        "dev_avatar": avatarCtrl.text.trim(),
      });

      if (res['status'] == 'success') {
        if (mounted) AdminMessage.show(context, "Developer settings updated", type: 'success');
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
        title: const Text("Developer Settings", style: TextStyle(color: AdminTheme.orange)),
        iconTheme: const IconThemeData(color: AdminTheme.orange),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: AdminTheme.orange))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _field("Developer Name", nameCtrl),
                _field("Role / Title", roleCtrl),
                _field("Profile Photo URL", avatarCtrl),
                _field("Bio Paragraph 1", bio1Ctrl, maxLines: 4),
                _field("Bio Paragraph 2", bio2Ctrl, maxLines: 4),
                _field("Contact Text", contactCtrl, maxLines: 3),
                _field("Website Link", websiteCtrl),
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
                        : const Text("Save Developer Settings",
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
