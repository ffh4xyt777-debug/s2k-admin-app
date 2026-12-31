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
  List<dynamic> categories = [];
  bool loading = true;
  String searchQuery = '';
  int? selectedCategoryId;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() => loading = true);
    try {
      final mRes = await AdminApi.get("matches.php");
      if (mRes['status'] == 'success') list = mRes['data'] ?? [];
      final cRes = await AdminApi.get("categories.php");
      if (cRes['status'] == 'success') categories = cRes['data'] ?? [];
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  Future<void> _loadMatchesOnly() async {
    setState(() => loading = true);
    try {
      final mRes = await AdminApi.get("matches.php");
      if (mRes['status'] == 'success') list = mRes['data'] ?? [];
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  Future<void> _delete(int id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AdminTheme.card,
        title: const Text("Delete Match", style: TextStyle(color: AdminTheme.orange)),
        content: Text("Are you sure you want to delete match #$id?", style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel", style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (ok != true) return;

    final res = await AdminApi.post("matches.php", {"action": "delete", "id": id});
    if (mounted) {
      AdminMessage.show(context, (res['message'] ?? "Deleted").toString(), type: res['status'] == 'success' ? 'success' : 'error');
    }
    _loadMatchesOnly();
  }

  Future<void> _showParticipants(int id) async {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: AdminTheme.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: SizedBox(
          width: double.maxFinite,
          height: 520,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(Icons.group, color: AdminTheme.orange),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Joined Players (#$id)",
                        style: const TextStyle(color: AdminTheme.orange, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white54),
                    ),
                  ],
                ),
              ),
              const Divider(color: Colors.white12, height: 1),
              Expanded(child: _ParticipantsList(matchId: id, onRefund: _loadMatchesOnly)),
            ],
          ),
        ),
      ),
    );
  }

  List<dynamic> get _filtered {
    return list.where((m) {
      final idStr = "${m['id'] ?? ''}";
      final title = "${m['title'] ?? ''}".toLowerCase();
      final matchCat = int.tryParse("${m['category_id']}") ?? 0;
      final matchSubCat = int.tryParse("${m['sub_category_id']}") ?? 0;
      final q = searchQuery.trim().toLowerCase();
      final matchesSearch = q.isEmpty || idStr == q || idStr.contains(q) || title.contains(q);
      final matchesCategory = selectedCategoryId == null || matchCat == selectedCategoryId || matchSubCat == selectedCategoryId;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  String _formatDate(String raw) {
    try {
      final dt = DateTime.parse(raw.replaceAll(' ', 'T'));
      const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      final h24 = dt.hour;
      final ampm = h24 >= 12 ? 'PM' : 'AM';
      final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
      final mm = dt.minute.toString().padLeft(2, '0');
      return "${months[dt.month - 1]} ${dt.day} - ${h12.toString().padLeft(2, '0')}:$mm $ampm";
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return Scaffold(
      backgroundColor: AdminTheme.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(
                        color: const Color(0xFF161616),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.chevron_left, color: Colors.white70, size: 18),
                          SizedBox(width: 4),
                          Text("Back to Dashboard", style: TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: _loadAll,
                    icon: const Icon(Icons.refresh, color: AdminTheme.orange),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF141414),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white10),
                ),
                child: TextField(
                  controller: _searchCtrl,
                  style: const TextStyle(color: Colors.white),
                  onChanged: (v) => setState(() => searchQuery = v),
                  decoration: InputDecoration(
                    hintText: "Search by Match ID...",
                    hintStyle: const TextStyle(color: Colors.white38),
                    prefixIcon: const Icon(Icons.search, color: Colors.white54),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close, color: Colors.white54, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => searchQuery = '');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: [
                  _categoryChip("All", null),
                  ...categories.map((c) {
                    final id = int.tryParse("${c['id']}") ?? 0;
                    final title = "${c['title'] ?? ''}";
                    return _categoryChip(title, id);
                  }),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator(color: AdminTheme.orange))
                  : filtered.isEmpty
                      ? const Center(child: Text("No matches found", style: TextStyle(color: Colors.white54)))
                      : RefreshIndicator(
                          color: AdminTheme.orange,
                          backgroundColor: AdminTheme.card,
                          onRefresh: _loadAll,
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(14, 4, 14, 90),
                            itemCount: filtered.length,
                            itemBuilder: (_, i) => _buildMatchCard(filtered[i]),
                          ),
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF00ACC1),
        foregroundColor: Colors.white,
        onPressed: () async {
          final r = await Navigator.push(context, MaterialPageRoute(builder: (_) => const MatchEditorScreen()));
          if (r == true) _loadMatchesOnly();
        },
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  Widget _categoryChip(String label, int? id) {
    final selected = selectedCategoryId == id;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => selectedCategoryId = id),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF00ACC1) : const Color(0xFF141A1F),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? const Color(0xFF00ACC1) : Colors.white12),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : Colors.white70,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMatchCard(dynamic m) {
    final id = int.tryParse("${m['id']}") ?? 0;
    final title = "${m['title'] ?? ''}";
    final joined = int.tryParse("${m['joined_count'] ?? 0}") ?? 0;
    final totalSlots = int.tryParse("${m['total_slots'] ?? 0}") ?? 0;
    final entryFee = double.tryParse("${m['entry_fee'] ?? 0}") ?? 0;
    final prizePool = double.tryParse("${m['prize_pool'] ?? 0}") ?? 0;
    final mapName = "${m['map_name'] ?? ''}";
    final type = "${m['match_type'] ?? ''}";
    final status = "${m['status'] ?? 'UPCOMING'}".toUpperCase();
    final dateStr = _formatDate("${m['match_date'] ?? ''}");
    final hasRoom = "${m['room_id'] ?? ''}".isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF10161D),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFF0E2A2F), borderRadius: BorderRadius.circular(8)),
                child: Text(
                  "#$id",
                  style: const TextStyle(color: Color(0xFF26C6DA), fontWeight: FontWeight.bold, fontSize: 11),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFF3A2B0D), borderRadius: BorderRadius.circular(20)),
                child: Text(
                  status,
                  style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 10),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _infoRow("Date:", dateStr),
          const SizedBox(height: 6),
          _infoRow("Map/Type:", "$mapName - $type"),
          const SizedBox(height: 6),
          Row(
            children: [
              const Text("Entry/Prize:", style: TextStyle(color: Colors.white54, fontSize: 13)),
              const Spacer(),
              Text(
                "Tk ${entryFee.toStringAsFixed(0)} / Tk ${prizePool.toStringAsFixed(0)}",
                style: const TextStyle(color: Color(0xFF26C6DA), fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Text("Joined:", style: TextStyle(color: Colors.white54, fontSize: 13)),
              const Spacer(),
              Text(
                "$joined/$totalSlots",
                style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
          if (hasRoom) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Text("Room:", style: TextStyle(color: Colors.white54, fontSize: 12)),
                const Spacer(),
                Text(
                  "${m['room_id']} / ${m['room_password'] ?? ''}",
                  style: const TextStyle(color: Colors.greenAccent, fontSize: 12),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00ACC1),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () async {
                    final r = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => MatchEditorScreen(matchData: m)),
                    );
                    if (r == true) _loadMatchesOnly();
                  },
                  icon: const Icon(Icons.settings, size: 16),
                  label: const Text("MANAGE", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2B2612),
                    foregroundColor: Colors.amber,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => _showParticipants(id),
                  icon: const Icon(Icons.people, size: 16),
                  label: Text("$joined", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2A1414),
                    foregroundColor: Colors.redAccent,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => _delete(id),
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 13)),
        const Spacer(),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
      ],
    );
  }
}

class _ParticipantsList extends StatefulWidget {
  final int matchId;
  final VoidCallback onRefund;
  const _ParticipantsList({required this.matchId, required this.onRefund});

  @override
  State<_ParticipantsList> createState() => _ParticipantsListState();
}

class _ParticipantsListState extends State<_ParticipantsList> {
  List<dynamic> data = [];
  bool loading = true;
  String searchId = '';
  bool refunding = false;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => loading = true);
    try {
      final res = await AdminApi.post("matches.php", {"action": "participants", "id": widget.matchId});
      if (res['status'] == 'success') data = res['data'] ?? [];
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  Future<void> _refundSingle(String s2kId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AdminTheme.card,
        title: const Text("Refund User", style: TextStyle(color: AdminTheme.orange)),
        content: Text("Refund this user ($s2kId)?", style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel", style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Refund", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => refunding = true);
    try {
      final res = await AdminApi.post("matches.php", {
        "action": "refund_user",
        "match_id": widget.matchId,
        "s2k_id": s2kId,
      });
      if (mounted) {
        AdminMessage.show(context, (res['message'] ?? 'Refunded').toString(), type: res['status'] == 'success' ? 'success' : 'error');
      }
      if (res['status'] == 'success') {
        await _fetch();
        widget.onRefund();
      }
    } catch (_) {
      if (mounted) AdminMessage.show(context, "Network error", type: 'error');
    }
    if (mounted) setState(() => refunding = false);
  }

  Future<void> _refundAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AdminTheme.card,
        title: const Text("Refund All", style: TextStyle(color: AdminTheme.orange)),
        content: const Text("Refund ALL participants of this match?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel", style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Refund All", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => refunding = true);
    try {
      final res = await AdminApi.post("matches.php", {
        "action": "refund_all",
        "match_id": widget.matchId,
      });
      if (mounted) {
        AdminMessage.show(context, (res['message'] ?? 'All refunded').toString(), type: res['status'] == 'success' ? 'success' : 'error');
      }
      if (res['status'] == 'success') {
        await _fetch();
        widget.onRefund();
      }
    } catch (_) {
      if (mounted) AdminMessage.show(context, "Network error", type: 'error');
    }
    if (mounted) setState(() => refunding = false);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator(color: AdminTheme.orange));
    }

    final filtered = data.where((p) {
      if (searchId.trim().isEmpty) return true;
      final sid = "${p['s2k_id'] ?? ''}".toLowerCase();
      return sid.contains(searchId.trim().toLowerCase());
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            style: const TextStyle(color: Colors.white),
            onChanged: (v) => setState(() => searchId = v),
            decoration: InputDecoration(
              hintText: "Search by S2K Tour ID...",
              hintStyle: const TextStyle(color: Colors.white38),
              prefixIcon: const Icon(Icons.search, color: Colors.white54),
              filled: true,
              fillColor: const Color(0xFF141414),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.white12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.white12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AdminTheme.orange),
              ),
            ),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text("No participants", style: TextStyle(color: Colors.white54)))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final p = filtered[i];
                    final slot = p['slot'] ?? '-';
                    final group = p['slot_group'] ?? '-';
                    final name = "${p['ff_ign'] ?? ''}";
                    final username = "${p['username'] ?? ''}";
                    final s2kId = "${p['s2k_id'] ?? ''}";

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF161616),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 15,
                            backgroundColor: AdminTheme.orange.withOpacity(0.2),
                            child: Text(
                              "$slot",
                              style: const TextStyle(color: AdminTheme.orange, fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                Text(
                                  "$username • S2K ID: $s2kId • Group: $group",
                                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: "Refund",
                            icon: const Icon(Icons.currency_exchange, color: Colors.redAccent, size: 18),
                            onPressed: refunding ? null : () => _refundSingle(s2kId),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: (refunding || data.isEmpty) ? null : _refundAll,
              icon: refunding
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.replay),
              label: const Text("Refund All", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ],
    );
  }
}
