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
  final imageCtrl = TextEditingController();
  bool busy = false;

  Future<void> _send() async {
    if (msgCtrl.text.trim().isEmpty) {
      _snack("Message required", success: false);
      return;
    }

    setState(() => busy = true);
    try {
      final res = await AdminApi.post("send_notification.php", {
        "user_id": 0, // 0 = সব ইউজারকে
        "title": titleCtrl.text.trim().isEmpty ? "S2K TOUR" : titleCtrl.text.trim(),
        "message": msgCtrl.text.trim(),
        "image_url": imageCtrl.text.trim(),
      });

      if (res['status'] == 'success') {
        _snack(res['message'] ?? "Notification sent", success: true);
        msgCtrl.clear();
        imageCtrl.clear();
      } else {
        _snack(res['message'] ?? "Send failed", success: false);
      }
    } catch (_) {
      _snack("Server connection error", success: false);
    }
    if (mounted) setState(() => busy = false);
  }

  void _snack(String msg, {required bool success}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: success ? const Color(0xFF143D14) : const Color(0xFF3D1414),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            Icon(success ? Icons.check_circle : Icons.error_outline,
                color: success ? Colors.greenAccent : Colors.redAccent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(msg, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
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
          const Text("Notification Title",
              style: TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 6),
          _field(titleCtrl, "S2K TOUR"),

          const SizedBox(height: 16),
          const Text("Notification Message",
              style: TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 6),
          _field(msgCtrl, "Write notification message...", maxLines: 4),

          const SizedBox(height: 16),
          const Text("Image URL (optional)",
              style: TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 6),
          _field(imageCtrl, "https://example.com/image.jpg"),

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
              icon: busy
                  ? const SizedBox(
                      width: 18, height: 18,
                      child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                  : const Icon(Icons.send),
              label: Text(busy ? "Sending..." : "Send Notification",
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),

          const SizedBox(height: 16),
          const Text(
            "Note: Notification will be sent to ALL users (with FCM token).",
            style: TextStyle(color: Colors.white38, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String hint, {int maxLines = 1}) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: AdminTheme.card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
