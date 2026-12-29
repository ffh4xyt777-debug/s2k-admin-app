import 'package:flutter/material.dart';
import '../core/admin_theme.dart';
import '../core/admin_api.dart';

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

  Future<void> _delete(int id) async {
    await AdminApi.post("sliders.php", {"action": "delete", "id": id});
    _load();
  }

  Future<void> _openEditor({Map<String, dynamic>? existing}) async {
    final titleCtrl = TextEditingController(text: existing?['title'] ?? '');
    final imageCtrl = TextEditingController(text: existing?['media_url'] ?? '');
    final videoCtrl = TextEditingController(text: existing?['video_url'] ?? '');
    final orderCtrl = TextEditingController(text: "${existing?['sort_order'] ?? 0}");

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
              _field("Title (optional)", titleCtrl),
              _field("Image URL", imageCtrl),
              _field("Video URL (optional)", videoCtrl),
              _field("Sort Order", orderCtrl, number: true),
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
              final payload = {
                "action": existing == null ? "add" : "edit",
                "title": titleCtrl.text.trim(),
                "media_type": "image",
                "media_url": imageCtrl.text.trim(),
                "video_url": videoCtrl.text.trim(),
                "sort_order": int.tryParse(orderCtrl.text) ?? 0,
              };
              if (existing != null) payload["id"] = existing['id'];
              await AdminApi.post("sliders.php", payload);
              if (mounted) Navigator.pop(context);
              _load();
            },
            child: Text(existing == null ? "Add" : "Update",
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {bool number = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: ctrl,
        keyboardType: number ? TextInputType.number : TextInputType.text,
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
                                      Text(s['title'] ?? 'No title',
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      Text("Image: ${s['media_url'] ?? ''}",
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(color: Colors.white54, fontSize: 11)),
                                      if ((s['video_url'] ?? '').toString().isNotEmpty)
                                        Text("Video: ${s['video_url']}",
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(color: AdminTheme.orange, fontSize: 11)),
                                      Text("Order: ${s['sort_order'] ?? 0}",
                                          style: const TextStyle(color: Colors.white38, fontSize: 11)),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit, color: AdminTheme.orange),
                                  onPressed: () => _openEditor(existing: s),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                                  onPressed: () => _delete(s['id']),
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
