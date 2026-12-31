import 'package:flutter/material.dart';
import '../core/admin_theme.dart';
import '../core/admin_api.dart';
import '../core/admin_message.dart';

class MatchEditorScreen extends StatefulWidget {
  const MatchEditorScreen({super.key});

  @override
  State<MatchEditorScreen> createState() => _MatchEditorScreenState();
}

class _MatchEditorScreenState extends State<MatchEditorScreen> {
  final titleCtrl = TextEditingController();
  final prizePoolCtrl = TextEditingController();
  final entryFeeCtrl = TextEditingController();
  final perKillCtrl = TextEditingController();
  final mapCtrl = TextEditingController();
  final slotsCtrl = TextEditingController();
  final prize1Ctrl = TextEditingController();
  final prize2Ctrl = TextEditingController();
  final prize3Ctrl = TextEditingController();
  final prize4Ctrl = TextEditingController();
  final matchCodeCtrl = TextEditingController();

  List<dynamic> categories = [];
  int? selectedCategoryId;
  String selectedType = 'Solo';
  String selectedPov = 'TPP';
  DateTime selectedDate = DateTime.now().add(const Duration(hours: 2));

  bool loading = true;
  bool saving = false;

  final types = ['Solo', 'Duo', 'Squad'];
  final povs = ['TPP', 'FPP'];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final res = await AdminApi.get("categories.php");
      if (res['status'] == 'success') {
        categories = res['data'] ?? [];
        if (categories.isNotEmpty) selectedCategoryId = int.tryParse("${categories[0]['id']}");
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (pickedDate != null) {
      final pickedTime = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(selectedDate));
      if (pickedTime != null) {
        setState(() {
          selectedDate = DateTime(pickedDate.year, pickedDate.month, pickedDate.day, pickedTime.hour, pickedTime.minute);
        });
      }
    }
  }

  Future<void> _save() async {
    if (titleCtrl.text.trim().isEmpty) {
      AdminMessage.show(context, "Title required", type: 'error');
      return;
    }
    if (selectedCategoryId == null) {
      AdminMessage.show(context, "Category required", type: 'error');
      return;
    }

    setState(() => saving = true);
    try {
      final formatted = "${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')} "
          "${selectedDate.hour.toString().padLeft(2, '0')}:${selectedDate.minute.toString().padLeft(2, '0')}:00";

      final res = await AdminApi.post("matches.php", {
        "action": "add",
        "category_id": selectedCategoryId,
        "title": titleCtrl.text.trim(),
        "match_date": formatted,
        "prize_pool": double.tryParse(prizePoolCtrl.text.trim()) ?? 0,
        "match_type": selectedType,
        "entry_fee": double.tryParse(entryFeeCtrl.text.trim()) ?? 0,
        "per_kill": double.tryParse(perKillCtrl.text.trim()) ?? 0,
        "map_name": mapCtrl.text.trim(),
        "pov": selectedPov,
        "total_slots": int.tryParse(slotsCtrl.text.trim()) ?? 0,
        "prize_1": double.tryParse(prize1Ctrl.text.trim()) ?? 0,
        "prize_2": double.tryParse(prize2Ctrl.text.trim()) ?? 0,
        "prize_3": double.tryParse(prize3Ctrl.text.trim()) ?? 0,
        "prize_4": double.tryParse(prize4Ctrl.text.trim()) ?? 0,
        "match_code": matchCodeCtrl.text.trim(),
      });

      if (mounted) {
        AdminMessage.show(context, res['message'] ?? (res['status'] == 'success' ? "Added" : "Failed"),
            type: res['status'] == 'success' ? 'success' : 'error');
      }
      if (res['status'] == 'success') {
        if (mounted) Navigator.pop(context, true);
      }
    } catch (_) {
      if (mounted) AdminMessage.show(context, "Server error", type: 'error');
    }
    if (mounted) setState(() => saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminTheme.bg,
      appBar: AppBar(
        backgroundColor: AdminTheme.bg,
        title: const Text("Add Match", style: TextStyle(color: AdminTheme.orange)),
        iconTheme: const IconThemeData(color: AdminTheme.orange),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: AdminTheme.orange))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _label("Category"),
                DropdownButtonFormField<int>(
                  value: selectedCategoryId,
                  dropdownColor: AdminTheme.card,
                  style: const TextStyle(color: Colors.white),
                  decoration: _dec(),
                  items: categories.map((c) => DropdownMenuItem<int>(
                    value: int.tryParse("${c['id']}"),
                    child: Text("${c['title']} (${c['section']})", style: const TextStyle(color: Colors.white)),
                  )).toList(),
                  onChanged: (v) => setState(() => selectedCategoryId = v),
                ),
                _field("Match Title", titleCtrl),
                _label("Date & Time"),
                GestureDetector(
                  onTap: _pickDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(color: AdminTheme.card, borderRadius: BorderRadius.circular(10)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("${selectedDate.day}/${selectedDate.month}/${selectedDate.year} ${selectedDate.hour.toString().padLeft(2, '0')}:${selectedDate.minute.toString().padLeft(2, '0')}",
                            style: const TextStyle(color: Colors.white)),
                        const Icon(Icons.calendar_today, color: AdminTheme.orange, size: 18),
                      ],
                    ),
                  ),
                ),
                _field("Total Prize Pool (BDT)", prizePoolCtrl, TextInputType.number),
                _label("Match Type"),
                Row(
                  children: types.map((t) {
                    final active = selectedType == t;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => selectedType = t),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: active ? AdminTheme.orange : AdminTheme.card,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(t, style: TextStyle(color: active ? Colors.black : Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                _field("Entry Fee (BDT)", entryFeeCtrl, TextInputType.number),
                _field("Per Kill (BDT)", perKillCtrl, TextInputType.number),
                _field("Map Name (e.g. Bermuda, Kalahari)", mapCtrl),
                _label("POV"),
                Row(
                  children: povs.map((t) {
                    final active = selectedPov == t;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => selectedPov = t),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: active ? AdminTheme.orange : AdminTheme.card,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(t, style: TextStyle(color: active ? Colors.black : Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                _field("Total Slots (e.g. 48)", slotsCtrl, TextInputType.number),
                _label("Position Prizes (BDT)"),
                Row(
                  children: [
                    Expanded(child: _field("1st Winner", prize1Ctrl, TextInputType.number)),
                    const SizedBox(width: 8),
                    Expanded(child: _field("2nd Position", prize2Ctrl, TextInputType.number)),
                  ],
                ),
                Row(
                  children: [
                    Expanded(child: _field("3rd Position", prize3Ctrl, TextInputType.number)),
                    const SizedBox(width: 8),
                    Expanded(child: _field("4th Position", prize4Ctrl, TextInputType.number)),
                  ],
                ),
                _field("Match Code (optional)", matchCodeCtrl),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AdminTheme.orange, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    onPressed: saving ? null : _save,
                    child: saving ? const CircularProgressIndicator(color: Colors.black) : const Text("Save Match", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 6),
        child: Text(t, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      );

  Widget _field(String label, TextEditingController ctrl, [TextInputType type = TextInputType.text]) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 4),
          TextField(
            controller: ctrl,
            keyboardType: type,
            style: const TextStyle(color: Colors.white),
            decoration: _dec(),
          ),
        ],
      ),
    );
  }

  InputDecoration _dec() => InputDecoration(
        filled: true,
        fillColor: AdminTheme.card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      );
}
