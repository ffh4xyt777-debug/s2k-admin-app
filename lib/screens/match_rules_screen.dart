import 'package:flutter/material.dart';
import '../core/admin_theme.dart';
import '../core/admin_api.dart';
import '../core/admin_message.dart';

class MatchRulesScreen extends StatefulWidget {
  const MatchRulesScreen({super.key});

  @override
  State<MatchRulesScreen> createState() => _MatchRulesScreenState();
}

class _MatchRulesScreenState extends State<MatchRulesScreen> {
  List<dynamic> categories = [];
  bool loading = true;
  int? selectedCategoryId;
  final rulesCtrl = TextEditingController();
  final rulesTitleCtrl = TextEditingController();
  bool saving = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    rulesCtrl.dispose();
    rulesTitleCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    setState(() => loading = true);
    try {
      final res = await AdminApi.get("categories.php");
      if (res['status'] == 'success') {
        categories = res['data'] ?? [];
        if (categories.isNotEmpty && selectedCategoryId == null) {
          selectedCategoryId = int.tryParse("${categories.first['id']}") ?? 0;
          rulesCtrl.text = "${categories.first['rules'] ?? ''}";
          rulesTitleCtrl.text = "${categories.first['rules_title'] ?? ''}";
        }
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  void _onCategoryChanged(int? id) {
    if (id == null) return;
    setState(() {
      selectedCategoryId = id;
      final c = categories.firstWhere(
        (e) => int.tryParse("${e['id']}") == id,
        orElse: () => null,
      );
      rulesCtrl.text = "${c?['rules'] ?? ''}";
      rulesTitleCtrl.text = "${c?['rules_title'] ?? ''}";
    });
  }

  Future<void> _save() async {
    if (selectedCategoryId == null || selectedCategoryId == 0) {
      AdminMessage.show(context, "Select a category first", type: 'error');
      return;
    }

    setState(() => saving = true);
    try {
      final r1 = await AdminApi.post("categories.php", {
        "action": "update_rules",
        "id": selectedCategoryId,
        "rules": rulesCtrl.text.trim(),
      });
      final r2 = await AdminApi.post("categories.php", {
        "action": "update_rules_title",
        "id": selectedCategoryId,
        "rules_title": rulesTitleCtrl.text.trim(),
      });

      if (mounted) {
        final ok = r1['status'] == 'success' && r2['status'] == 'success';
        AdminMessage.show(
          context,
          ok ? "Rules saved" : (r1['message'] ?? r2['message'] ?? 'Failed').toString(),
          type: ok ? 'success' : 'error',
        );
      }
      if (r1['status'] == 'success' || r2['status'] == 'success') {
        _loadCategories();
      }
    } catch (_) {
      if (mounted) AdminMessage.show(context, "Network error", type: 'error');
    }
    if (mounted) setState(() => saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminTheme.bg,
      appBar: AppBar(
        backgroundColor: AdminTheme.bg,
        title: const Text("Match Rules", style: TextStyle(color: AdminTheme.orange)),
        iconTheme: const IconThemeData(color: AdminTheme.orange),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: AdminTheme.orange))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "CATEGORY",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AdminTheme.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: selectedCategoryId,
                        isExpanded: true,
                        dropdownColor: AdminTheme.card,
                        icon: const Icon(Icons.keyboard_arrow_down, color: AdminTheme.orange),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                        items: categories.map((c) {
                          final id = int.tryParse("${c['id']}") ?? 0;
                          return DropdownMenuItem<int>(
                            value: id,
                            child: Text("${c['title'] ?? ''}"),
                          );
                        }).toList(),
                        onChanged: _onCategoryChanged,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "RULES TITLE",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: AdminTheme.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: TextField(
                      controller: rulesTitleCtrl,
                      maxLength: 100,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: 'e.g. "CMFF CLUB"',
                        hintStyle: TextStyle(color: Colors.white38),
                        counterStyle: TextStyle(color: Colors.white38),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "RULES",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AdminTheme.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: TextField(
                        controller: rulesCtrl,
                        maxLines: null,
                        expands: true,
                        textAlignVertical: TextAlignVertical.top,
                        style: const TextStyle(color: Colors.white, height: 1.5),
                        decoration: const InputDecoration(
                          hintText: "Write rules here...\n1. No cheating\n2. Join room on time",
                          hintStyle: TextStyle(color: Colors.white38),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.all(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminTheme.orange,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: saving ? null : _save,
                      icon: saving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.black,
                              ),
                            )
                          : const Icon(Icons.save),
                      label: Text(
                        saving ? "Saving..." : "Save Rules",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
