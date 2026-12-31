import 'package:flutter/material.dart';
import '../core/admin_theme.dart';
import '../core/admin_api.dart';
import '../core/admin_message.dart';
import 'match_editor_screen.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  List<dynamic> list = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      final res = await AdminApi.get("matches.php");
      if (res['status'] == 'success') list = res['data'] ?? [];
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  Future<void> _delete(int id) async {
    final res = await AdminApi.post("matches.php", {"action": "delete", "id": id});
    if (mounted) AdminMessage.show(context, res['message'] ?? "Deleted", type: res['status'] == 'success' ? 'success' : 'error');
    _load();
  }

  Future<void> _openRoom(int id, String currentRoom, String currentPass) async {
    final roomCtrl = TextEditingController(text: currentRoom);
    final passCtrl = TextEditingController(text: currentPass);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AdminTheme.card,
        title: const Text("Room Details", style: TextStyle(color: AdminTheme.orange)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: roomCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Room ID", labelStyle: TextStyle(color: Colors.white54))),
            TextField(controller: passCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Room Password", labelStyle: TextStyle(color: Colors.white54))),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel", style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AdminTheme.orange, foregroundColor: Colors.black),
            onPressed: () async {
              final res = await AdminApi.post("matches.php", {
                "action": "update_room",
                "id": id,
                "room_id": roomCtrl.text.trim(),
                "room_password": passCtrl.text.trim(),
              });
              if (mounted) Navigator.pop(context);
              if (mounted) AdminMessage.show(context, res['message'] ?? "Updated", type: res['status'] == 'success' ? 'success' : 'error');
              _load();
            },
            child: const Text("Save", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminTheme.bg,
      appBar: AppBar(
        backgroundColor: AdminTheme.bg,
        title: const Text("Matches", style: TextStyle(color: AdminTheme.orange)),
        iconTheme: const IconThemeData(color: AdminTheme.orange),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AdminTheme.orange,
        onPressed: () async {
          final r = await Navigator.push(context, MaterialPageRoute(builder: (_) => const MatchEditorScreen()));
          if (r == true) _load();
        },
        child: const Icon(Icons.add, color: Colors.black),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: AdminTheme.orange))
          : list.isEmpty
              ? const Center(child: Text("No matches yet", style: TextStyle(color: Colors.white54)))
              : RefreshIndicator(
                  color: AdminTheme.orange,
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final m = list[i];
                      return Card(
                        color: AdminTheme.card,
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text("${m['title'] ?? ''}",
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.key, color: AdminTheme.orange, size: 20),
                                    onPressed: () => _openRoom(int.tryParse("${m['id']}") ?? 0, "${m['room_id'] ?? ''}", "${m['room_password'] ?? ''}"),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.redAccent, size: 20),
                                    onPressed: () => _delete(int.tryParse("${m['id']}") ?? 0),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text("Category: ${m['category_title'] ?? m['category_id']} • Type: ${m['match_type']}",
                                  style: const TextStyle(color: Colors.white54, fontSize: 12)),
                              Text("Date: ${m['match_date']} • Fee: ৳${m['entry_fee']} • Prize: ৳${m['prize_pool']}",
                                  style: const TextStyle(color: Colors.white54, fontSize: 12)),
                              Text("Map: ${m['map_name']} • POV: ${m['pov']} • Slots: ${m['total_slots']}",
                                  style: const TextStyle(color: Colors.white54, fontSize: 12)),
                              if ((m['room_id'] ?? '').toString().isNotEmpty)
                                Text("Room: ${m['room_id']} / ${m['room_password']}",
                                    style: const TextStyle(color: Colors.greenAccent, fontSize: 12)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
