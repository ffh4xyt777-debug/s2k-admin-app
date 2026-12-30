import 'package:flutter/material.dart';
import '../core/admin_theme.dart';
import '../core/admin_api.dart';
import '../core/admin_message.dart';

class WithdrawalsScreen extends StatefulWidget {
  const WithdrawalsScreen({super.key});

  @override
  State<WithdrawalsScreen> createState() => _WithdrawalsScreenState();
}

class _WithdrawalsScreenState extends State<WithdrawalsScreen> {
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
      final res = await AdminApi.get("withdrawals.php");
      if (res['status'] == 'success') {
        list = res['data'] ?? [];
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  Future<void> _action(int id, String action) async {
    try {
      final res = await AdminApi.post("withdrawals.php", {
        "id": id,
        "action": action,
      });
      if (mounted) {
        AdminMessage.show(
          context,
          res['message'] ?? (res['status'] == 'success' ? "Done" : "Failed"),
          type: res['status'] == 'success' ? 'success' : 'error',
        );
      }
      _load();
    } catch (_) {
      if (mounted) AdminMessage.show(context, "Server error", type: 'error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminTheme.bg,
      appBar: AppBar(
        backgroundColor: AdminTheme.bg,
        title: const Text("Withdrawals", style: TextStyle(color: AdminTheme.orange)),
        iconTheme: const IconThemeData(color: AdminTheme.orange),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: AdminTheme.orange))
          : list.isEmpty
              ? const Center(child: Text("No withdraw requests", style: TextStyle(color: Colors.white54)))
              : RefreshIndicator(
                  color: AdminTheme.orange,
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final w = list[i];
                      final status = (w['status'] ?? '').toString().toLowerCase();
                      Color statusColor = Colors.orange;
                      if (status == 'approved') statusColor = Colors.greenAccent;
                      if (status == 'rejected') statusColor = Colors.redAccent;

                      return Card(
                        color: AdminTheme.card,
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: statusColor.withOpacity(0.4)),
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
                                  Text(
                                    "${w['username'] ?? 'User'} (${w['s2k_id'] ?? ''})",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: statusColor.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: statusColor),
                                    ),
                                    child: Text(
                                      status.toUpperCase(),
                                      style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.currency_exchange, color: Colors.white54, size: 14),
                                  const SizedBox(width: 4),
                                  Text("৳${w['amount']}",
                                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                                  const SizedBox(width: 16),
                                  const Icon(Icons.payment, color: Colors.white54, size: 14),
                                  const SizedBox(width: 4),
                                  Text("${w['method']}",
                                      style: const TextStyle(color: Colors.white70, fontSize: 13)),
                                  const SizedBox(width: 16),
                                  const Icon(Icons.phone, color: Colors.white54, size: 14),
                                  const SizedBox(width: 4),
                                  Text("${w['mobile']}",
                                      style: const TextStyle(color: Colors.white70, fontSize: 13)),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text("${w['created_at']}",
                                  style: const TextStyle(color: Colors.white38, fontSize: 11)),
                              if (status == 'pending') ...[
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ),
                                        onPressed: () => _action(int.tryParse("${w['id']}") ?? 0, 'approve'),
                                        icon: const Icon(Icons.check, size: 16),
                                        label: const Text("Approve", style: TextStyle(fontWeight: FontWeight.bold)),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.redAccent,
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ),
                                        onPressed: () => _action(int.tryParse("${w['id']}") ?? 0, 'reject'),
                                        icon: const Icon(Icons.close, size: 16),
                                        label: const Text("Reject", style: TextStyle(fontWeight: FontWeight.bold)),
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
    );
  }
}
