import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/admin_theme.dart';
import '../core/admin_api.dart';
import '../core/admin_message.dart';

class PromoSubmissionsScreen extends StatefulWidget {
  const PromoSubmissionsScreen({super.key});

  @override
  State<PromoSubmissionsScreen> createState() => _PromoSubmissionsScreenState();
}

class _PromoSubmissionsScreenState extends State<PromoSubmissionsScreen> {
  final searchCtrl = TextEditingController();
  List<dynamic> list = [];
  bool loading = true;
  bool searching = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      final q = searchCtrl.text.trim();
      final search = q.isEmpty ? '' : '&search=${Uri.encodeComponent(q)}';
      final status = q.isEmpty ? 'pending' : 'all';
      final res = await AdminApi.get("promo_list.php?status=$status$search");
      if (res['status'] == 'success') {
        list = res['data'] ?? [];
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  Future<void> _action(int id, String action) async {
    try {
      final res = await AdminApi.post("promo_list.php", {"id": id, "action": action});
      if (mounted) {
        AdminMessage.show(
          context,
          res['message'] ?? (res['status'] == 'success' ? "Done" : "Failed"),
          type: res['status'] == 'success' ? 'success' : 'error',
        );
      }
      _load();
    } catch (_) {}
  }

  void _copyText(String text) {
    Clipboard.setData(ClipboardData(text: text));
    if (mounted) AdminMessage.show(context, "Copied: $text", type: 'success');
  }

  @override
  Widget build(BuildContext context) {
    final isSearchMode = searchCtrl.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: AdminTheme.bg,
      appBar: AppBar(
        backgroundColor: AdminTheme.bg,
        title: const Text("Promo Submissions", style: TextStyle(color: AdminTheme.orange)),
        iconTheme: const IconThemeData(color: AdminTheme.orange),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchCtrl,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Search S2K ID / Username",
                      hintStyle: const TextStyle(color: Colors.white38),
                      prefixIcon: const Icon(Icons.search, color: AdminTheme.orange),
                      filled: true,
                      fillColor: AdminTheme.card,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => _load(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminTheme.orange,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _load,
                  child: const Text("Search", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          // Info label
          if (isSearchMode)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text("Showing all statuses for: ${searchCtrl.text.trim()}",
                  style: const TextStyle(color: Colors.white54, fontSize: 11)),
            ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator(color: AdminTheme.orange))
                : list.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(isSearchMode ? Icons.search_off : Icons.check_circle_outline,
                                color: Colors.white24, size: 60),
                            const SizedBox(height: 12),
                            Text(
                              isSearchMode ? "No submissions found" : "No pending submissions",
                              style: const TextStyle(color: Colors.white54),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        color: AdminTheme.orange,
                        onRefresh: _load,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: list.length,
                          itemBuilder: (_, i) {
                            final v = list[i];
                            final status = (v['status'] ?? '').toString().toLowerCase();
                            Color statusColor = Colors.orange;
                            if (status == 'approved') statusColor = const Color(0xFF00E676);
                            if (status == 'rejected') statusColor = Colors.redAccent;

                            return Card(
                              color: AdminTheme.card,
                              margin: const EdgeInsets.only(bottom: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(color: statusColor.withOpacity(0.3)),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.person, color: AdminTheme.orange, size: 18),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            "${v['username'] ?? 'User'} (${v['s2k_id'] ?? ''})",
                                            style: const TextStyle(
                                                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () => _copyText("${v['s2k_id'] ?? ''}"),
                                          child: const Icon(Icons.copy, size: 16, color: AdminTheme.orange),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: statusColor.withOpacity(0.15),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: statusColor),
                                          ),
                                          child: Text(
                                            status.toUpperCase(),
                                            style: TextStyle(
                                                color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text("${v['platform']}",
                                        style: const TextStyle(color: Colors.white70, fontSize: 13)),
                                    Text("${v['video_url']}",
                                        style: const TextStyle(color: Colors.blueAccent, fontSize: 12)),
                                    const SizedBox(height: 6),
                                    Text(
                                      "Views: ${v['views']} • Likes: ${v['likes']} • Comments: ${v['comments']}",
                                      style: const TextStyle(color: Colors.white54, fontSize: 12),
                                    ),
                                    Text("Estimated: ৳${v['estimated_amount']}",
                                        style: const TextStyle(color: Colors.yellowAccent, fontWeight: FontWeight.bold)),
                                    if (status == 'pending') ...[
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: ElevatedButton.icon(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.green,
                                                foregroundColor: Colors.white,
                                                shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(10)),
                                              ),
                                              onPressed: () =>
                                                  _action(int.tryParse("${v['id']}") ?? 0, 'approve'),
                                              icon: const Icon(Icons.check, size: 16),
                                              label: const Text("Approve",
                                                  style: TextStyle(fontWeight: FontWeight.bold)),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: ElevatedButton.icon(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.redAccent,
                                                foregroundColor: Colors.white,
                                                shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(10)),
                                              ),
                                              onPressed: () =>
                                                  _action(int.tryParse("${v['id']}") ?? 0, 'reject'),
                                              icon: const Icon(Icons.close, size: 16),
                                              label: const Text("Reject",
                                                  style: TextStyle(fontWeight: FontWeight.bold)),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
