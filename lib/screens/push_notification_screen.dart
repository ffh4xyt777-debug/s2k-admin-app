import 'package:flutter/material.dart';
import '../core/admin_theme.dart';
import '../core/admin_api.dart';

class PushNotificationScreen extends StatefulWidget {
  const PushNotificationScreen({super.key});

  @override
  State<PushNotificationScreen> createState() => _PushNotificationScreenState();
}

class _PushNotificationScreenState extends State<PushNotificationScreen> {
  final titleCtrl = TextEditingController();
  final msgCtrl = TextEditingController();
  final userIdCtrl = TextEditingController();
  bool busy = false;

  Future<void> _send() async {
    if (msgCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Message required")),
      );
      return;
    }

    setState(() => busy = true);
    try {
      final res = await AdminApi.post("send_notification.php", {
        "user_id": int.tryParse(userIdCtrl.text.trim()) ?? 0,
        "title": titleCtrl.text.trim().isEmpty ? "S2K TOUR" : titleCtrl.text.trim(),
        "message": msgCtrl.text.trim(),
      });

      if (res['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Notification sent")),
        );
        msgCtrl.clear();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? "Send failed")),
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
      appBar: AppBar(
        backgroundColor: AdminTheme.bg,
        iconTheme: const IconThemeData(color: AdminTheme.orange),
        title: const Text("Push Notification", style: TextStyle(color: AdminTheme.orange)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text("User ID (0 হলে সব ইউজারকে যাবে)",
              style: TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 6),
          TextField(
            controller: userIdCtrl,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: "e.g. 15",
              hintStyle: const TextStyle(color: Colors.white38),
              filled: true,
              fillColor: AdminTheme.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text("Title", style: TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 6),
          TextField(
            controller: titleCtrl,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: "S2K TOUR",
              hintStyle: const TextStyle(color: Colors.white38),
              filled: true,
              fillColor: AdminTheme.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text("Message", style: TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 6),
          TextField(
            controller: msgCtrl,
            maxLines: 4,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: "Write notification message...",
              hintStyle: const TextStyle(color: Colors.white38),
              filled: true,
              fillColor: AdminTheme.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminTheme.orange,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: busy ? null : _send,
              icon: const Icon(Icons.send),
              label: busy
                  ? const CircularProgressIndicator(color: Colors.black)
                  : const Text("Send Notification", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
