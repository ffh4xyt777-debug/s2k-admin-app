import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/admin_theme.dart';
import '../core/admin_message.dart';
import '../core/admin_api.dart';

class UserDetailsScreen extends StatefulWidget {
  final String s2kId;
  const UserDetailsScreen({super.key, required this.s2kId});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  Map<String, dynamic>? user;
  List<dynamic> deposits = [];
  List<dynamic> withdraws = [];
  List<dynamic> matches = [];
  int totalKills = 0;
  bool loading = true;
  String? error;

  final matchSearchCtrl = TextEditingController();
  bool matchSearching = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    matchSearchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load({String matchSearch = ''}) async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final q = matchSearch.trim();
      final url = q.isEmpty
          ? "user_details.php?s2k_id=${Uri.encodeComponent(widget.s2kId)}"
          : "user_details.php?s2k_id=${Uri.encodeComponent(widget.s2kId)}&match_search=${Uri.encodeComponent(q)}";
      final res = await AdminApi.get(url);
      if (res['status'] == 'success') {
        user = res['user'];
        deposits = res['deposits'] ?? [];
        withdraws = res['withdraws'] ?? [];
        matches = res['matches'] ?? [];
        totalKills = res['total_kills'] ?? 0;
      } else {
        error = res['message'] ?? "User not found";
      }
    } catch (e) {
      error = "Server connection error";
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _searchMatches() async {
    setState(() => matchSearching = true);
    await _load(matchSearch: matchSearchCtrl.text);
    if (mounted) setState(() => matchSearching = false);
  }

  void _copyText(String text) {
    Clipboard.setData(ClipboardData(text: text));
    if (mounted) AdminMessage.show(context, "Copied: $text", type: 'success');
  }

  String _fmtBalance(dynamic raw) {
    final v = double.tryParse(raw.toString()) ?? 0;
    if (v == v.roundToDouble()) return v.toInt().toString();
    return v.toStringAsFixed(2);
  }

  Future<void> _editBalance() async {
    final balCtrl = TextEditingController(text: _fmtBalance(user?['balance']));
    final winCtrl = TextEditingController(text: _fmtBalance(user?['winning_balance']));

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AdminTheme.card,
        title: const Text("Edit Balance", style: TextStyle(color: AdminTheme.orange)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: balCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: "Deposit Balance",
                labelStyle: TextStyle(color: Colors.white54),
              ),
            ),
            TextField(
              controller: winCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: "Winning Balance",
                labelStyle: TextStyle(color: Colors.white54),
              ),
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
              final res = await AdminApi.post("user_balance_update.php", {
                "user_id": user?['id'] ?? 0,
                "balance": double.tryParse(balCtrl.text) ?? 0,
                "winning_balance": double.tryParse(winCtrl.text) ?? 0,
              });
              if (mounted) Navigator.pop(context);
              if (mounted) {
                AdminMessage.show(
                  context,
                  res['message'] ?? (res['status'] == 'success' ? "Balance updated" : "Update failed"),
                  type: res['status'] == 'success' ? 'success' : 'error',
                );
              }
              _load();
            },
            child: const Text("Update", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _banPermanent() async {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AdminTheme.card,
        title: const Text("Permanent Ban", style: TextStyle(color: AdminTheme.orange)),
        content: TextField(
          controller: reasonCtrl,
          style: const TextStyle(color: Colors.white),
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: "Ban Reason",
            labelStyle: TextStyle(color: Colors.white54),
            hintText: "e.g. Cheating / Multiple accounts",
            hintStyle: TextStyle(color: Colors.white38),
          ),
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
              final res = await AdminApi.post("user_ban.php", {
                "user_id": user?['id'] ?? 0,
                "action": "ban_permanent",
                "reason": reasonCtrl.text.trim(),
              });
              if (mounted) Navigator.pop(context);
              if (mounted) {
                AdminMessage.show(
                  context,
                  res['message'] ?? (res['status'] == 'success' ? "User banned" : "Ban failed"),
                  type: res['status'] == 'success' ? 'success' : 'error',
                );
              }
              _load();
            },
            child: const Text("Ban", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _banTemporary() async {
    DateTime selectedDate = DateTime.now().add(const Duration(hours: 24));
    final reasonCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: AdminTheme.card,
          title: const Text("Temporary Ban", style: TextStyle(color: AdminTheme.orange)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Ban until:", style: TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AdminTheme.orange,
                  side: BorderSide(color: AdminTheme.orange.withOpacity(0.5)),
                ),
                onPressed: () async {
                  final pickedDate = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (pickedDate != null) {
                    final pickedTime = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(selectedDate),
                    );
                    if (pickedTime != null) {
                      setLocal(() {
                        selectedDate = DateTime(
                          pickedDate.year, pickedDate.month, pickedDate.day,
                          pickedTime.hour, pickedTime.minute,
                        );
                      });
                    }
                  }
                },
                icon: const Icon(Icons.calendar_today, size: 16),
                label: Text(
                  "${selectedDate.day}/${selectedDate.month}/${selectedDate.year} ${selectedDate.hour.toString().padLeft(2, '0')}:${selectedDate.minute.toString().padLeft(2, '0')}",
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: reasonCtrl,
                style: const TextStyle(color: Colors.white),
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: "Ban Reason",
                  labelStyle: TextStyle(color: Colors.white54),
                  hintText: "e.g. Cheating",
                  hintStyle: TextStyle(color: Colors.white38),
                ),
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
                final formatted =
                    "${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')} "
                    "${selectedDate.hour.toString().padLeft(2, '0')}:${selectedDate.minute.toString().padLeft(2, '0')}:00";
                final res = await AdminApi.post("user_ban.php", {
                  "user_id": user?['id'] ?? 0,
                  "action": "ban_temporary",
                  "ban_until": formatted,
                  "reason": reasonCtrl.text.trim(),
                });
                if (mounted) Navigator.pop(context);
                if (mounted) {
                  AdminMessage.show(
                    context,
                    res['message'] ?? (res['status'] == 'success' ? "User temporarily banned" : "Ban failed"),
                    type: res['status'] == 'success' ? 'success' : 'error',
                  );
                }
                _load();
              },
              child: const Text("Ban", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _unban() async {
    final res = await AdminApi.post("user_ban.php", {
      "user_id": user?['id'] ?? 0,
      "action": "unban",
    });
    if (mounted) {
      AdminMessage.show(
        context,
        res['message'] ?? (res['status'] == 'success' ? "User unbanned" : "Unban failed"),
        type: res['status'] == 'success' ? 'success' : 'error',
      );
    }
    _load();
  }

  Color _statusColor(String status) {
    final s = status.toLowerCase();
    if (s == 'approved' || s == 'success') return const Color(0xFF00E676);
    if (s == 'rejected' || s == 'failed') return Colors.redAccent;
    return const Color(0xFFFFA726); // pending / orange
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        backgroundColor: AdminTheme.bg,
        body: Center(child: CircularProgressIndicator(color: AdminTheme.orange)),
      );
    }

    if (error != null || user == null) {
      return Scaffold(
        backgroundColor: AdminTheme.bg,
        appBar: AppBar(
          backgroundColor: AdminTheme.bg,
          iconTheme: const IconThemeData(color: AdminTheme.orange),
          title: const Text("User Details", style: TextStyle(color: AdminTheme.orange)),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
              const SizedBox(height: 12),
              Text(error ?? "User not found",
                  style: const TextStyle(color: Colors.white70, fontSize: 15)),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AdminTheme.orange),
                onPressed: _load,
                child: const Text("Retry", style: TextStyle(color: Colors.black)),
              ),
            ],
          ),
        ),
      );
    }

    final banned = (user?['is_banned'] == 1 || user?['is_banned'] == "1");
    final banUntil = user?['ban_until'];
    final isTempBan = banned && banUntil != null && banUntil.toString().isNotEmpty;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: AdminTheme.bg,
        appBar: AppBar(
          backgroundColor: AdminTheme.bg,
          iconTheme: const IconThemeData(color: Colors.white),
          title: Text(user?['username'] ?? 'User',
              style: const TextStyle(color: Colors.white)),
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: AdminTheme.orange,
            labelColor: AdminTheme.orange,
            unselectedLabelColor: Colors.white54,
            tabs: [
              Tab(icon: Icon(Icons.person), text: "Information"),
              Tab(icon: Icon(Icons.sports_esports), text: "Match History"),
              Tab(icon: Icon(Icons.add_circle_outline), text: "Add Money"),
              Tab(icon: Icon(Icons.payments), text: "Withdraw"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _infoTab(banned, isTempBan, banUntil),
            _matchesTab(),
            _depositsTab(),
            _withdrawsTab(),
          ],
        ),
      ),
    );
  }

  Widget _infoTab(bool banned, bool isTempBan, dynamic banUntil) {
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
                      child: Icon(Icons.person, color: AdminTheme.orange, size: 30),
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
                      child: _statBox("Deposit Balance", "৳${_fmtBalance(user?['balance'])}"),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _statBox("Winning Balance", "৳${_fmtBalance(user?['winning_balance'])}"),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Center(
                  child: TextButton.icon(
                    onPressed: _editBalance,
                    icon: const Icon(Icons.edit, color: AdminTheme.orange, size: 16),
                    label: const Text("Edit Balance",
                        style: TextStyle(color: AdminTheme.orange, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _detailRow("User ID", "${user?['id']}"),
        _detailRow("S2K TOUR ID", "${user?['s2k_id']}"),
        _detailRow("Username", "${user?['username']}"),
        _detailRow("Email", "${user?['email']}"),
        _detailRow("Phone", "${user?['phone']}"),
        _detailRowNoCopy("Account Created", "${user?['created_at']}"),
        _detailRowNoCopy("Status", banned ? (isTempBan ? "Temporary Banned" : "Permanently Banned") : "Active"),
        if (isTempBan) _detailRowNoCopy("Ban Until", "$banUntil"),
        if (banned && (user?['ban_reason'] ?? '').toString().isNotEmpty)
          _detailRowNoCopy("Ban Reason", "${user?['ban_reason']}"),
        const SizedBox(height: 24),
        if (banned) ...[
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _unban,
              icon: const Icon(Icons.check_circle),
              label: const Text("Unban User", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ] else ...[
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    side: const BorderSide(color: Colors.redAccent),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _banPermanent,
                  icon: const Icon(Icons.block),
                  label: const Text("Permanent Ban", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AdminTheme.orange,
                    side: const BorderSide(color: AdminTheme.orange),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _banTemporary,
                  icon: const Icon(Icons.timer),
                  label: const Text("Temp Ban", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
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
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.white54)),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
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
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 13)),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(value,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w500, fontSize: 13)),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _copyText(value),
                child: const Icon(Icons.copy, size: 15, color: AdminTheme.orange),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailRowNoCopy(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 13)),
          Flexible(
            child: Text(value,
                textAlign: TextAlign.right,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w500, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _matchesTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: matchSearchCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Search Match ID / Title / Type",
                    hintStyle: const TextStyle(color: Colors.white38),
                    prefixIcon: const Icon(Icons.search, color: AdminTheme.orange),
                    filled: true,
                    fillColor: AdminTheme.card,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onSubmitted: (_) => _searchMatches(),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminTheme.orange,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _searchMatches,
                child: matchSearching
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                    : const Text("Search", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
        Expanded(
          child: matches.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.sports_esports_outlined, color: Colors.white24, size: 60),
                      SizedBox(height: 12),
                      Text("No match history", style: TextStyle(color: Colors.white54)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  color: AdminTheme.orange,
                  onRefresh: () => _load(matchSearch: matchSearchCtrl.text),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: matches.length,
                    itemBuilder: (_, i) {
                      final m = matches[i];
                      final prize = double.tryParse("${m['prize_won'] ?? 0}") ?? 0;
                      final prizeColor = prize > 0 ? const Color(0xFF00E676) : Colors.white54;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AdminTheme.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AdminTheme.orange.withOpacity(0.25)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.sports_esports, color: AdminTheme.orange, size: 18),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    "${m['title'] ?? 'Match'} (${m['type'] ?? ''})",
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                ),
                                if ((m['match_code'] ?? '').toString().isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AdminTheme.orange.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: AdminTheme.orange.withOpacity(0.5)),
                                    ),
                                    child: Text(
                                      "${m['match_code']}",
                                      style: const TextStyle(color: AdminTheme.orange, fontSize: 10, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _miniStat("IGN", "${m['ff_ign'] ?? '-'}"),
                                _miniStat("Kills", "${m['kill_count'] ?? 0}"),
                                _miniStat("Rank", "#${m['rank_position'] ?? '-'}"),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.monetization_on, color: Color(0xFFFFC107), size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  "Prize: ৳${prize.toStringAsFixed(prize == prize.roundToDouble() ? 0 : 2)}",
                                  style: TextStyle(color: prizeColor, fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                const Spacer(),
                                Text("${m['joined_at'] ?? ''}", style: const TextStyle(color: Colors.white38, fontSize: 11)),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _miniStat(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _depositsTab() {
    if (deposits.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.account_balance_wallet_outlined, color: Colors.white24, size: 60),
            SizedBox(height: 12),
            Text("No add money history", style: TextStyle(color: Colors.white54)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      color: AdminTheme.orange,
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: deposits.length,
        itemBuilder: (_, i) {
          final d = deposits[i];
          final status = (d['status'] ?? '').toString();
          final color = _statusColor(status);
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AdminTheme.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withOpacity(0.35)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.add_circle, color: color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("+ ৳${d['amount']}",
                          style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text("${d['method'] ?? ''} • ${d['created_at'] ?? ''}",
                          style: const TextStyle(color: Colors.white54, fontSize: 11)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: color),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _withdrawsTab() {
    if (withdraws.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.payments_outlined, color: Colors.white24, size: 60),
            SizedBox(height: 12),
            Text("No withdraw history", style: TextStyle(color: Colors.white54)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      color: AdminTheme.orange,
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: withdraws.length,
        itemBuilder: (_, i) {
          final w = withdraws[i];
          final status = (w['status'] ?? '').toString();
          final color = _statusColor(status);
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AdminTheme.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withOpacity(0.35)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.payments, color: color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("- ৳${w['amount']}",
                          style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text("${w['method'] ?? ''} • ${w['created_at'] ?? ''}",
                          style: const TextStyle(color: Colors.white54, fontSize: 11)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: color),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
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
