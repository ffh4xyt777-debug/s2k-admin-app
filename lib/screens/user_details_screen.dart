import 'package:flutter/material.dart';
import '../core/admin_theme.dart';
import '../core/admin_api.dart';

class UserDetailsScreen extends StatefulWidget {
  final int userId;
  const UserDetailsScreen({super.key, required this.userId});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  Map<String, dynamic>? user;
  List<dynamic> transactions = [];
  List<dynamic> matches = [];
  List<dynamic> withdraws = [];
  int totalKills = 0;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res =
          await AdminApi.get("user_details.php?user_id=${widget.userId}");
      if (res['status'] == 'success') {
        user = res['user'];
        transactions = res['transactions'] ?? [];
        matches = res['matches'] ?? [];
        withdraws = res['withdraws'] ?? [];
        totalKills = res['total_kills'] ?? 0;
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  Future<void> _editBalance() async {
    final balCtrl =
        TextEditingController(text: "${user?['balance'] ?? '0'}");
    final winCtrl =
        TextEditingController(text: "${user?['winning_balance'] ?? '0'}");

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AdminTheme.card,
        title: const Text("Edit Balance",
            style: TextStyle(color: AdminTheme.orange)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: balCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                  labelText: "Deposit Balance",
                  labelStyle: TextStyle(color: Colors.white54)),
            ),
            TextField(
              controller: winCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                  labelText: "Winning Balance",
                  labelStyle: TextStyle(color: Colors.white54)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AdminTheme.orange,
                foregroundColor: Colors.black),
            onPressed: () async {
              await AdminApi.post("update_user_balance.php", {
                "user_id": widget.userId,
                "balance": double.tryParse(balCtrl.text) ?? 0,
                "winning_balance": double.tryParse(winCtrl.text) ?? 0,
              });
              Navigator.pop(context);
              setState(() => loading = true);
              _load();
            },
            child: const Text("Save"),
          )
        ],
      ),
    );
  }

  Future<void> _toggleBan() async {
    final banned =
        (user?['is_banned'] == 1 || user?['is_banned'] == "1");
    await AdminApi.post("ban_user.php", {
      "user_id": widget.userId,
      "ban": banned ? 0 : 1,
    });
    setState(() => loading = true);
    _load();
  }

  Future<void> _sendNotification() async {
    final msgCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AdminTheme.card,
        title: const Text("Send Notification",
            style: TextStyle(color: AdminTheme.orange)),
        content: TextField(
          controller: msgCtrl,
          style: const TextStyle(color: Colors.white),
          maxLines: 3,
          decoration: const InputDecoration(
              hintText: "Write message...",
              hintStyle: TextStyle(color: Colors.white38)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AdminTheme.orange,
                foregroundColor: Colors.black),
            onPressed: () async {
              await AdminApi.post("send_notification.php", {
                "user_id": widget.userId,
                "title": "Admin Notice",
                "message": msgCtrl.text.trim(),
              });
              Navigator.pop(context);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Notification sent")),
                );
              }
            },
            child: const Text("Send"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        backgroundColor: AdminTheme.bg,
        body: Center(
            child: CircularProgressIndicator(color: AdminTheme.orange)),
      );
    }

    final banned = (user?['is_banned'] == 1 || user?['is_banned'] == "1");

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AdminTheme.bg,
        appBar: AppBar(
          backgroundColor: AdminTheme.bg,
          iconTheme: const IconThemeData(color: Colors.white),
          title: Text(user?['username'] ?? 'User',
              style: const TextStyle(color: Colors.white)),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit, color: AdminTheme.orange),
              onPressed: _editBalance,
            )
          ],
          bottom: const TabBar(
            indicatorColor: AdminTheme.orange,
            labelColor: AdminTheme.orange,
            unselectedLabelColor: Colors.white54,
            tabs: [
              Tab(icon: Icon(Icons.person), text: "Information"),
              Tab(icon: Icon(Icons.receipt_long), text: "Transactions"),
              Tab(icon: Icon(Icons.sports_esports), text: "Match history"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _infoTab(banned),
            _transactionsTab(),
            _matchesTab(),
          ],
        ),
      ),
    );
  }

  Widget _infoTab(bool banned) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: AdminTheme.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: AdminTheme.orange.withOpacity(0.4)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: Color(0xFF2A1608),
                      child: Icon(Icons.person,
                          color: AdminTheme.orange, size: 30),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user?['username'] ?? '',
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)),
                          Text(user?['email'] ?? '',
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 12)),
                        ],
                      ),
                    ),
                    Icon(
                      banned ? Icons.block : Icons.verified,
                      color: banned ? Colors.redAccent : Colors.greenAccent,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _statBox("Gaming balance",
                          "৳${user?['balance'] ?? 0}"),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _statBox("Total winning",
                          "৳${user?['winning_balance'] ?? 0}"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _detailRow("User ID", "${user?['id']}"),
        _detailRow("S2K ID", "${user?['s2k_id']}"),
        _detailRow("Username", "${user?['username']}"),
        _detailRow("Email", "${user?['email']}"),
        _detailRow("Phone", "${user?['phone']}"),
        _detailRow("Joined", "${user?['created_at']}"),
        _detailRow("Total kills", "$totalKills"),
        _detailRow("Status", banned ? "Banned" : "Active"),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(color: Colors.redAccent),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _toggleBan,
                icon: const Icon(Icons.block),
                label: Text(banned ? "Unban user" : "Ban user"),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AdminTheme.orange,
                  side: const BorderSide(color: AdminTheme.orange),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _sendNotification,
                icon: const Icon(Icons.notifications_active),
                label: const Text("Send notification"),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _statBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF2B1808),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminTheme.orange.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 11, color: Colors.white54)),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white54, fontSize: 13)),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 13)),
        ],
      ),
    );
  }

  Widget _transactionsTab() {
    if (transactions.isEmpty) {
      return const Center(
          child: Text("No transactions", style: TextStyle(color: Colors.white54)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: transactions.length,
      itemBuilder: (_, i) {
        final t = transactions[i];
        return Card(
          color: AdminTheme.card,
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            title: Text("${t['type']} - ৳${t['amount']}",
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: Text(
                "${t['method'] ?? ''} • ${t['status']} • ${t['created_at']}",
                style: const TextStyle(color: Colors.white54, fontSize: 11)),
          ),
        );
      },
    );
  }

  Widget _matchesTab() {
    if (matches.isEmpty) {
      return const Center(
          child: Text("No match history", style: TextStyle(color: Colors.white54)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: matches.length,
      itemBuilder: (_, i) {
        final m = matches[i];
        return Card(
          color: AdminTheme.card,
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            title: Text("${m['title'] ?? 'Match'} (${m['type'] ?? ''})",
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: Text(
              "IGN: ${m['ff_ign']} • Kills: ${m['kill_count']} • Rank: ${m['rank_position']} • Prize: ৳${m['prize_won']}",
              style: const TextStyle(color: Colors.white54, fontSize: 11),
            ),
          ),
        );
      },
    );
  }
}
