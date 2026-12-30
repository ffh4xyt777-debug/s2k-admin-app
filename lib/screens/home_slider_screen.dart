import 'package:flutter/material.dart';
import '../core/admin_theme.dart';
import '../core/admin_api.dart';
import '../core/admin_message.dart';

class HomeSliderScreen extends StatefulWidget {
  const HomeSliderScreen({super.key});

  @override
  State<HomeSliderScreen> createState() => _HomeSliderScreenState();
}

class _HomeSliderScreenState extends State<HomeSliderScreen> {
  List<dynamic> sliders = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      final res = await AdminApi.get("sliders.php");
      if (res['status'] == 'success') {
        sliders = res['data'] ?? [];
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  // ডিলিট Confirmation Dialog
  Future<void> _confirmDelete(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AdminTheme.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AdminTheme.orange.withOpacity(0.5)),
        ),
        title: const Text(
          "Delete Slider",
          style: TextStyle(color: AdminTheme.orange, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          "Are you sure?",
          style: TextStyle(color: Colors.white70, fontSize: 15),
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.white70),
            onPressed: () => Navigator.pop(context, false),
            child: const Text("No", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Yes", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _delete(id);
    }
  }

  Future<void> _delete(int id) async {
    final res = await AdminApi.post("sliders.php", {
      "action": "delete",
      "id": id,
    });
    if (mounted) {
      AdminMessage.show(
        context,
        res['message'] ?? "Deleted",
        type: res['status'] == 'success' ? 'success' : 'error',
      );
    }
    _load();
  }

  Future<void> _openEditor({Map<String, dynamic>? existing}) async {
    final imageCtrl = TextEditingController(text: existing?['media_url'] ?? '');
    final videoCtrl = TextEditingController(text: existing?['video_url'] ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AdminTheme.card,
        title: Text(existing == null ? "Add Slider" : "Edit Slider",
            style: const TextStyle(color: AdminTheme.orange)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field("Image URL", imageCtrl),
              _field("Video URL (optional)", videoCtrl),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AdminTheme.orange, foregroundColor: Colors.black),
            onPressed: () async {
              if (imageCtrl.text.trim().isEmpty) {
                AdminMessage.show(context, "Image URL required", type: 'error');
                return;
              }
              final payload = {
                "action": existing == null ? "add" : "edit",
                "media_type": "image",
                "media_url": imageCtrl.text.trim(),
                "video_url": videoCtrl.text.trim(),
                "title": "",
                "sort_order": 0,
              };
              if (existing != null) payload["id"] = existing['id'];
              final res = await AdminApi.post("sliders.php", payload);
              if (mounted) Navigator.pop(context);
              AdminMessage.show(
                context,
                res['message'] ?? (existing == null ? "Slider added" : "Slider updated"),
                type: res['status'] == 'success' ? 'success' : 'error',
              );
              _load();
            },
            child: Text(existing == null ? "Add" : "Update",
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: ctrl,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white54),
          filled: true,
          fillColor: Colors.black,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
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
        title: const Text("Home Slider", style: TextStyle(color: AdminTheme.orange)),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AdminTheme.orange,
        onPressed: () => _openEditor(),
        child: const Icon(Icons.add, color: Colors.black),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: AdminTheme.orange))
          : sliders.isEmpty
              ? const Center(
                  child: Text("No sliders yet. Tap + to add.",
                      style: TextStyle(color: Colors.white54)))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: sliders.length,
                  itemBuilder: (_, i) {
                    final s = sliders[i];
                    return Card(
                      color: AdminTheme.card,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: Colors.white10),
                      ),
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                            child: Image.network(
                              s['media_url'] ?? '',
                              height: 140,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                height: 140,
                                color: Colors.black26,
                                child: const Center(
                                  child: Icon(Icons.broken_image, color: Colors.white38, size: 40),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("Image: ${s['media_url'] ?? ''}",
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(color: Colors.white54, fontSize: 11)),
                                      if ((s['video_url'] ?? '').toString().isNotEmpty)
                                        Text("Video: ${s['video_url']}",
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(color: AdminTheme.orange, fontSize: 11)),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit, color: AdminTheme.orange),
                                  onPressed: () => _openEditor(existing: s),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                                  onPressed: () => _confirmDelete(int.tryParse('${s['id']}') ?? 0),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
