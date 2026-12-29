import 'package:flutter/material.dart';
import '../core/admin_theme.dart';
import '../core/admin_api.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  List<dynamic> categories = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      final res = await AdminApi.get("categories.php");
      if (res['status'] == 'success') {
        categories = res['data'] ?? [];
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  Future<void> _delete(int id) async {
    final res = await AdminApi.post("categories.php", {
      "action": "delete",
      "id": id,
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? "Deleted"),
          backgroundColor: res['status'] == 'success'
              ? const Color(0xFF143D14)
              : const Color(0xFF3D1414),
        ),
      );
    }
    _load();
  }

  Future<void> _openEditor({Map<String, dynamic>? existing}) async {
    final titleCtrl = TextEditingController(text: existing?['title'] ?? '');
    final imageCtrl = TextEditingController(text: existing?['image_url'] ?? '');
    String section = existing?['section'] ?? 'BR';

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: AdminTheme.card,
          title: Text(existing == null ? "Add Category" : "Edit Category",
              style: const TextStyle(color: AdminTheme.orange)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field("Category Name (e.g. BR SOLO)", titleCtrl),
                _field("Image URL", imageCtrl),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text("Section:", style: TextStyle(color: Colors.white70, fontSize: 13)),
                    const SizedBox(width: 12),
                    _chip("BR", section == 'BR', () => setLocal(() => section = 'BR')),
                    const SizedBox(width: 8),
                    _chip("SQUAD", section == 'SQUAD', () => setLocal(() => section = 'SQUAD')),
                  ],
                ),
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
                if (titleCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Category name required")),
                  );
                  return;
                }
                final payload = {
                  "action": existing == null ? "add" : "edit",
                  "title": titleCtrl.text.trim(),
                  "image_url": imageCtrl.text.trim(),
                  "section": section,
                };
                if (existing != null) payload["id"] = existing['id'];
                await AdminApi.post("categories.php", payload);
                if (mounted) Navigator.pop(context);
                _load();
              },
              child: Text(existing == null ? "Add" : "Update",
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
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

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AdminTheme.orange : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AdminTheme.orange : Colors.white38),
        ),
        child: Text(label,
            style: TextStyle(
                color: selected ? Colors.black : Colors.white70,
                fontWeight: FontWeight.bold,
                fontSize: 12)),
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
        title: const Text("Category", style: TextStyle(color: AdminTheme.orange)),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AdminTheme.orange,
        onPressed: () => _openEditor(),
        child: const Icon(Icons.add, color: Colors.black),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: AdminTheme.orange))
          : categories.isEmpty
              ? const Center(
                  child: Text("No categories yet. Tap + to add.",
                      style: TextStyle(color: Colors.white54)))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: categories.length,
                  itemBuilder: (_, i) {
                    final c = categories[i];
                    return Card(
                      color: AdminTheme.card,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: Colors.white10),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        leading: Container(
                          width: 60, height: 60,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.black26,
                            image: (c['image_url'] ?? '').toString().isNotEmpty
                                ? DecorationImage(
                                    image: NetworkImage(c['image_url']),
                                    fit: BoxFit.cover)
                                : null,
                          ),
                          child: (c['image_url'] ?? '').toString().isEmpty
                              ? const Icon(Icons.shield, color: AdminTheme.orange)
                              : null,
                        ),
                        title: Text(c['title'] ?? '',
                            style: const TextStyle(
                                color: Colors.white, fontWeight: FontWeight.bold)),
                        subtitle: Text("Section: ${c['section'] ?? 'BR'}",
                            style: const TextStyle(color: Colors.white54, fontSize: 11)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: AdminTheme.orange),
                              onPressed: () => _openEditor(existing: c),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.redAccent),
                              onPressed: () => _delete(c['id']),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
