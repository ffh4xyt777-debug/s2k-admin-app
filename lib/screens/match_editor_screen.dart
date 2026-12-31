import 'package:flutter/material.dart';
import '../core/admin_theme.dart';
import '../core/admin_api.dart';
import '../core/admin_message.dart';

class MatchEditorScreen extends StatefulWidget {
  final Map<String, dynamic>? matchData;
  const MatchEditorScreen({super.key, this.matchData});

  @override
  State<MatchEditorScreen> createState() => _MatchEditorScreenState();
}

class _MatchEditorScreenState extends State<MatchEditorScreen> {
  bool get isEdit => widget.matchData != null;

  List<dynamic> categories = [];
  bool loadingCats = true;

  int? selectedCategoryId;
  int? selectedSubCategoryId;
  String selectedCategoryTitle = '';

  final titleCtrl = TextEditingController();
  final prize1Ctrl = TextEditingController();
  final prize2Ctrl = TextEditingController();
  final prize3Ctrl = TextEditingController();
  final prize4Ctrl = TextEditingController();
  final prize5Ctrl = TextEditingController();
  final perKillPrizeCtrl = TextEditingController();
  final entryFeeCtrl = TextEditingController();
  final perKillFeeCtrl = TextEditingController();
  final totalSlotsCtrl = TextEditingController();
  final timeGapCtrl = TextEditingController();
  final numMatchesCtrl = TextEditingController();
  final notifyTitleCtrl = TextEditingController(text: "🔥 New Match Added!");
  final notifyBodyCtrl = TextEditingController(
      text: "🎯 {category}\n⚡ Limited Slots! Join Fast!\n\n— S2K TOUR ♥");
  final matchCodeCtrl = TextEditingController();

  final matchIdCtrl = TextEditingController();
  final roomIdCtrl = TextEditingController();
  final roomPassCtrl = TextEditingController();
  bool updatingRoom = false;

  DateTime? matchDate;
  TimeOfDay? matchTime;
  String matchType = 'Solo';
  String mapName = 'Bermuda';
  bool autoSlot = false;
  bool showPrizes = false;
  bool notifyEnabled = true;
  bool saveAsDefaultNotify = false;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    _initFromExisting();
    _loadCategories();
  }

  String _fmtNum(dynamic v) {
    if (v == null) return '';
    final d = double.tryParse('$v');
    if (d == null) return '$v';
    if (d == d.roundToDouble()) return d.toInt().toString();
    return d.toString();
  }

  void _initFromExisting() {
    final m = widget.matchData;
    if (m == null) {
      final base = DateTime.now().add(const Duration(minutes: 15));
      matchDate = base;
      matchTime = TimeOfDay(hour: base.hour, minute: base.minute);
      return;
    }

    matchIdCtrl.text = _fmtNum(m['id']);
    selectedCategoryId = int.tryParse("${m['category_id']}") ?? 0;
    selectedSubCategoryId = int.tryParse("${m['sub_category_id']}") ?? 0;
    titleCtrl.text = "${m['title'] ?? ''}";
    prize1Ctrl.text = _fmtNum(m['prize_1']);
    prize2Ctrl.text = _fmtNum(m['prize_2']);
    prize3Ctrl.text = _fmtNum(m['prize_3']);
    prize4Ctrl.text = _fmtNum(m['prize_4']);
    prize5Ctrl.text = _fmtNum(m['prize_5']);
    perKillPrizeCtrl.text = _fmtNum(m['per_kill']);
    entryFeeCtrl.text = _fmtNum(m['entry_fee']);
    perKillFeeCtrl.text = _fmtNum(m['per_kill']);
    totalSlotsCtrl.text = _fmtNum(m['total_slots']);
    autoSlot = (m['auto_slot'] == 1 || m['auto_slot'] == true || m['auto_slot'] == "1");
    matchType = "${m['match_type'] ?? 'Solo'}";
    mapName = "${m['map_name'] ?? 'Bermuda'}";
    timeGapCtrl.text = _fmtNum(m['time_gap']);
    numMatchesCtrl.text = _fmtNum(m['number_of_matches']);
    matchCodeCtrl.text = "${m['match_code'] ?? ''}";
    roomIdCtrl.text = "${m['room_id'] ?? ''}";
    roomPassCtrl.text = "${m['room_password'] ?? ''}";

    try {
      final dt = DateTime.parse("${m['match_date']}".replaceAll(' ', 'T'));
      matchDate = dt;
      matchTime = TimeOfDay(hour: dt.hour, minute: dt.minute);
    } catch (_) {
      final base = DateTime.now().add(const Duration(minutes: 15));
      matchDate = base;
      matchTime = TimeOfDay(hour: base.hour, minute: base.minute);
    }
  }

  @override
  void dispose() {
    titleCtrl.dispose();
    prize1Ctrl.dispose();
    prize2Ctrl.dispose();
    prize3Ctrl.dispose();
    prize4Ctrl.dispose();
    prize5Ctrl.dispose();
    perKillPrizeCtrl.dispose();
    entryFeeCtrl.dispose();
    perKillFeeCtrl.dispose();
    totalSlotsCtrl.dispose();
    timeGapCtrl.dispose();
    numMatchesCtrl.dispose();
    notifyTitleCtrl.dispose();
    notifyBodyCtrl.dispose();
    matchCodeCtrl.dispose();
    matchIdCtrl.dispose();
    roomIdCtrl.dispose();
    roomPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    setState(() => loadingCats = true);
    try {
      final res = await AdminApi.get("categories.php");
      if (res['status'] == 'success') {
        categories = res['data'] ?? [];
        final found = categories.firstWhere(
          (c) => int.tryParse("${c['id']}") == selectedCategoryId,
          orElse: () => null,
        );
        if (found != null) selectedCategoryTitle = "${found['title'] ?? ''}";
        _applyDefaultTitleIfNeeded();
      }
    } catch (_) {}
    if (mounted) setState(() => loadingCats = false);
  }

  void _applyDefaultTitleIfNeeded() {
    if (isEdit) return;
    if (selectedSubCategoryId == null) return;
    final sub = categories.firstWhere(
      (c) => int.tryParse("${c['id']}") == selectedSubCategoryId,
      orElse: () => null,
    );
    if (sub == null) return;
    final defTitle = "${sub['default_title'] ?? ''}".trim();
    if (defTitle.isNotEmpty) titleCtrl.text = defTitle;
  }

  double _d(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;
  int _i(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: matchDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF00ACC1),
            onPrimary: Colors.white,
            surface: Color(0xFF141414),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => matchDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: matchTime ?? TimeOfDay.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF00ACC1),
            onPrimary: Colors.white,
            surface: Color(0xFF141414),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => matchTime = picked);
  }

  String _formatDate(DateTime? d) {
    if (d == null) return "mm/dd/yyyy";
    return "${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}/${d.year}";
  }

  String _formatTime(TimeOfDay? t) {
    if (t == null) return "--:-- --";
    final h24 = t.hour;
    final ampm = h24 >= 12 ? 'PM' : 'AM';
    final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
    final mm = t.minute.toString().padLeft(2, '0');
    return "${h12.toString().padLeft(2, '0')}:$mm $ampm";
  }

  String _buildDateTimeString() {
    final now = DateTime.now();
    final d = matchDate ?? now;
    final t = matchTime ?? TimeOfDay.fromDateTime(now.add(const Duration(minutes: 15)));
    final dt = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    return "${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} "
        "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:00";
  }

  Future<void> _saveTitleAsDefault() async {
    if (selectedSubCategoryId == null || selectedSubCategoryId == 0) {
      AdminMessage.show(context, "Select Sub-Category first", type: 'error');
      return;
    }
    final t = titleCtrl.text.trim();
    if (t.isEmpty) {
      AdminMessage.show(context, "Enter match title first", type: 'error');
      return;
    }
    final res = await AdminApi.post("categories.php", {
      "action": "update_title",
      "id": selectedSubCategoryId,
      "default_title": t,
    });
    if (mounted) {
      AdminMessage.show(
        context,
        (res['message'] ?? 'Title saved').toString(),
        type: res['status'] == 'success' ? 'success' : 'error',
      );
    }
  }

  Future<void> _submit() async {
    if (selectedCategoryId == null || selectedCategoryId == 0) {
      AdminMessage.show(context, "Select Category", type: 'error');
      return;
    }
    if (titleCtrl.text.trim().isEmpty) {
      AdminMessage.show(context, "Enter Match Title", type: 'error');
      return;
    }
    if (matchDate == null || matchTime == null) {
      AdminMessage.show(context, "Select Date and Time", type: 'error');
      return;
    }

    setState(() => saving = true);
    final prize5 = _d(prize5Ctrl);
    final totalPrize = _d(prize1Ctrl) + _d(prize2Ctrl) + _d(prize3Ctrl) + _d(prize4Ctrl) + prize5;

    final payload = {
      "category_id": selectedCategoryId,
      "sub_category_id": selectedSubCategoryId ?? 0,
      "title": titleCtrl.text.trim(),
      "match_date": _buildDateTimeString(),
      "prize_pool": totalPrize,
      "match_type": matchType,
      "entry_fee": _d(entryFeeCtrl),
      "per_kill": _d(perKillFeeCtrl),
      "map_name": mapName,
      "pov": "TPP",
      "total_slots": _i(totalSlotsCtrl),
      "prize_1": _d(prize1Ctrl),
      "prize_2": _d(prize2Ctrl),
      "prize_3": _d(prize3Ctrl),
      "prize_4": _d(prize4Ctrl),
      "prize_5": prize5,
      "auto_slot": autoSlot ? 1 : 0,
      "time_gap": _i(timeGapCtrl),
      "number_of_matches": _i(numMatchesCtrl),
      "notify_title": notifyEnabled ? notifyTitleCtrl.text.trim() : "",
      "notify_body": notifyEnabled ? notifyBodyCtrl.text.trim() : "",
      "match_code": matchCodeCtrl.text.trim(),
    };

    try {
      if (isEdit) {
        payload["id"] = int.tryParse("${widget.matchData!['id']}") ?? 0;
        payload["action"] = "edit";
      } else {
        payload["action"] = "add";
      }

      final res = await AdminApi.post("matches.php", payload);
      if (res['status'] == 'success') {
        if (mounted) {
          AdminMessage.show(context, (res['message'] ?? 'Saved').toString(), type: 'success');
          Navigator.pop(context, true);
        }
      } else {
        if (mounted) {
          AdminMessage.show(context, (res['message'] ?? 'Failed').toString(), type: 'error');
        }
      }
    } catch (_) {
      if (mounted) AdminMessage.show(context, "Network error", type: 'error');
    }
    if (mounted) setState(() => saving = false);
  }

  Future<void> _updateRoom() async {
    final id = int.tryParse(matchIdCtrl.text.trim()) ?? 0;
    if (id <= 0) {
      AdminMessage.show(context, "Enter valid Match ID", type: 'error');
      return;
    }
    if (roomIdCtrl.text.trim().isEmpty && roomPassCtrl.text.trim().isEmpty) {
      AdminMessage.show(context, "Enter Room ID or Password", type: 'error');
      return;
    }

    setState(() => updatingRoom = true);
    try {
      final res = await AdminApi.post("matches.php", {
        "action": "update_room",
        "id": id,
        "room_id": roomIdCtrl.text.trim(),
        "room_password": roomPassCtrl.text.trim(),
      });
      if (mounted) {
        AdminMessage.show(
          context,
          (res['message'] ?? 'Room updated').toString(),
          type: res['status'] == 'success' ? 'success' : 'error',
        );
      }
    } catch (_) {
      if (mounted) AdminMessage.show(context, "Network error", type: 'error');
    }
    if (mounted) setState(() => updatingRoom = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060B14),
      body: SafeArea(
        child: loadingCats
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF00ACC1)))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _header(),
                    const SizedBox(height: 16),
                    _categoryRow(),
                    const SizedBox(height: 16),
                    _titleSection(),
                    const SizedBox(height: 14),
                    _positionPrizesToggle(),
                    if (showPrizes) ...[
                      const SizedBox(height: 12),
                      _positionPrizesGrid(),
                    ],
                    const SizedBox(height: 14),
                    _entryAndKillRow(),
                    const SizedBox(height: 14),
                    _dateTimeRow(),
                    const SizedBox(height: 14),
                    _typeAndMapRow(),
                    const SizedBox(height: 14),
                    _slotDurationBox(),
                    const SizedBox(height: 14),
                    _totalSlotsAndAutoSlot(),
                    const SizedBox(height: 14),
                    _notificationBox(),
                    const SizedBox(height: 20),
                    _roomSection(),
                    const SizedBox(height: 20),
                    _bottomButtons(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF00ACC1).withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF00ACC1)),
          ),
          child: Row(
            children: [
              const Icon(Icons.sports_esports, color: Color(0xFF00ACC1), size: 18),
              const SizedBox(width: 6),
              Text(
                isEdit ? "Edit Match" : "Create New Match",
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
        ),
        const Spacer(),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close, color: Color(0xFF00ACC1)),
        ),
      ],
    );
  }

  Widget _label(String text, {Color color = Colors.white70}) {
    return Text(
      text,
      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.8),
    );
  }

  Widget _inputBox({
    required TextEditingController ctrl,
    String hint = "",
    String? suffix,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF101826),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: ctrl,
              keyboardType: keyboard,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(color: Colors.white38),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              ),
            ),
          ),
          if (suffix != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Text(
                suffix,
                style: const TextStyle(color: Color(0xFF00ACC1), fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  Widget _dropdownBox<T>({
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF101826),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          dropdownColor: const Color(0xFF101826),
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white54),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _categoryRow() {
    final catItems = <DropdownMenuItem<int>>[
      const DropdownMenuItem(value: 0, child: Text("Select Category")),
      ...categories.map((c) {
        final id = int.tryParse("${c['id']}") ?? 0;
        return DropdownMenuItem(value: id, child: Text("${c['title'] ?? ''}"));
      }),
    ];
    final subItems = <DropdownMenuItem<int>>[
      const DropdownMenuItem(value: 0, child: Text("Select Sub Category")),
      ...categories.map((c) {
        final id = int.tryParse("${c['id']}") ?? 0;
        return DropdownMenuItem(value: id, child: Text("${c['title'] ?? ''}"));
      }),
    ];
    final catVal = (selectedCategoryId != null && catItems.any((e) => e.value == selectedCategoryId))
        ? selectedCategoryId!
        : 0;
    final subVal = (selectedSubCategoryId != null && subItems.any((e) => e.value == selectedSubCategoryId))
        ? selectedSubCategoryId!
        : 0;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label("CATEGORY"),
              const SizedBox(height: 6),
              _dropdownBox<int>(
                value: catVal,
                items: catItems,
                onChanged: (v) {
                  setState(() {
                    selectedCategoryId = v;
                    final c = categories.firstWhere(
                      (e) => int.tryParse("${e['id']}") == v,
                      orElse: () => null,
                    );
                    selectedCategoryTitle = "${c?['title'] ?? ''}";
                  });
                },
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label("SUB CATEGORY"),
              const SizedBox(height: 6),
              _dropdownBox<int>(
                value: subVal,
                items: subItems,
                onChanged: (v) {
                  setState(() => selectedSubCategoryId = v);
                  _applyDefaultTitleIfNeeded();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _titleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label("MATCH TITLE"),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(child: _inputBox(ctrl: titleCtrl, hint: "e.g. Regular Match")),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: _saveTitleAsDefault,
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFF00ACC1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.save, color: Colors.white),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _positionPrizesToggle() {
    return GestureDetector(
      onTap: () => setState(() => showPrizes = !showPrizes),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF0E2430),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF00ACC1).withOpacity(0.5)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              showPrizes ? Icons.keyboard_arrow_up : Icons.emoji_events,
              color: const Color(0xFF00ACC1),
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              showPrizes ? "Hide Position Prizes" : "Add Position Prizes",
              style: const TextStyle(color: Color(0xFF00ACC1), fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _positionPrizesGrid() {
    Widget box(String label, TextEditingController ctrl) {
      return Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
          const SizedBox(height: 6),
          _inputBox(ctrl: ctrl, hint: "0", keyboard: TextInputType.number),
        ],
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: box("🥇 1st", prize1Ctrl)),
            const SizedBox(width: 8),
            Expanded(child: box("🥈 2nd", prize2Ctrl)),
            const SizedBox(width: 8),
            Expanded(child: box("🥉 3rd", prize3Ctrl)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: box("4th", prize4Ctrl)),
            const SizedBox(width: 8),
            Expanded(child: box("5th", prize5Ctrl)),
            const SizedBox(width: 8),
            Expanded(child: box("🔥 Per Kill", perKillPrizeCtrl)),
          ],
        ),
      ],
    );
  }

  Widget _entryAndKillRow() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label("ENTRY FEE (TK)"),
              const SizedBox(height: 6),
              _inputBox(ctrl: entryFeeCtrl, hint: "0", suffix: "Tk", keyboard: TextInputType.number),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label("PER KILL (TK)"),
              const SizedBox(height: 6),
              _inputBox(ctrl: perKillFeeCtrl, hint: "0", suffix: "Tk", keyboard: TextInputType.number),
            ],
          ),
        ),
      ],
    );
  }

  Widget _dateTimeRow() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label("DATE"),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                  decoration: BoxDecoration(
                    color: const Color(0xFF101826),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _formatDate(matchDate),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const Icon(Icons.calendar_today, color: Colors.white54, size: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label("TIME"),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: _pickTime,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                  decoration: BoxDecoration(
                    color: const Color(0xFF101826),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _formatTime(matchTime),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const Icon(Icons.access_time, color: Colors.white54, size: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _typeAndMapRow() {
    final typeItems = ["Solo", "Duo", "Squad"]
        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
        .toList();
    final mapItems = ["Bermuda", "Kalahari", "Purgatory", "Nexterra", "Alpine"]
        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
        .toList();

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label("MATCH TYPE"),
              const SizedBox(height: 6),
              _dropdownBox<String>(
                value: typeItems.any((e) => e.value == matchType) ? matchType : "Solo",
                items: typeItems,
                onChanged: (v) => setState(() => matchType = v ?? 'Solo'),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label("MAP"),
              const SizedBox(height: 6),
              _dropdownBox<String>(
                value: mapItems.any((e) => e.value == mapName) ? mapName : "Bermuda",
                items: mapItems,
                onChanged: (v) => setState(() => mapName = v ?? 'Bermuda'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _slotDurationBox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0E2430),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF00ACC1).withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.access_time_filled, color: Color(0xFF00ACC1), size: 16),
              SizedBox(width: 6),
              Text(
                "SLOT & DURATION",
                style: TextStyle(
                  color: Color(0xFF00ACC1),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label("TIME GAP (MINUTES)", color: Colors.amber),
                    const SizedBox(height: 6),
                    _inputBox(
                      ctrl: timeGapCtrl,
                      hint: "e.g. 15",
                      suffix: "min",
                      keyboard: TextInputType.number,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label("NUMBER OF MATCHES", color: Colors.amber),
                    const SizedBox(height: 6),
                    _inputBox(
                      ctrl: numMatchesCtrl,
                      hint: "e.g. 2",
                      suffix: "match",
                      keyboard: TextInputType.number,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            "Leave both empty for a single match. Fill them in to create multiple matches at once starting from the Time above, spaced by that gap.",
            style: TextStyle(color: Colors.white54, fontSize: 11, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _totalSlotsAndAutoSlot() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label("TOTAL SLOTS"),
        const SizedBox(height: 6),
        _inputBox(ctrl: totalSlotsCtrl, hint: "e.g. 48", suffix: "Slots", keyboard: TextInputType.number),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: autoSlot,
              activeColor: const Color(0xFF00ACC1),
              onChanged: (v) => setState(() => autoSlot = v ?? false),
            ),
            const Expanded(
              child: Text(
                "Auto Slot (Anti-Scout) — Slots show shuffled until Room ID/Pass is given; users can't pick their own slot (except BR Duo)",
                style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _notificationBox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF101826),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.notifications_active, color: Color(0xFF00ACC1), size: 16),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  "NOTIFICATION (sent to all when this match is created)",
                  style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
              Switch(
                value: notifyEnabled,
                activeColor: const Color(0xFF00ACC1),
                onChanged: (v) => setState(() => notifyEnabled = v),
              ),
            ],
          ),
          if (notifyEnabled) ...[
            const SizedBox(height: 10),
            _inputBox(ctrl: notifyTitleCtrl, hint: "Notification Title"),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF0A1220),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white12),
              ),
              child: TextField(
                controller: notifyBodyCtrl,
                maxLines: 5,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: "Notification body...",
                  hintStyle: TextStyle(color: Colors.white38),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(12),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Use {category} placeholder to auto-insert the category name.",
              style: TextStyle(color: Colors.white54, fontSize: 11),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Checkbox(
                  value: saveAsDefaultNotify,
                  activeColor: const Color(0xFF00ACC1),
                  onChanged: (v) => setState(() => saveAsDefaultNotify = v ?? false),
                ),
                const Expanded(
                  child: Text(
                    "Save as default for next time",
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _roomSection() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF101826),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF00ACC1).withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.meeting_room, color: Color(0xFF00ACC1), size: 18),
              SizedBox(width: 8),
              Text(
                "ROOM ID / PASSWORD",
                style: TextStyle(
                  color: Color(0xFF00ACC1),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _label("MATCH ID"),
          const SizedBox(height: 6),
          _inputBox(ctrl: matchIdCtrl, hint: "e.g. 5", keyboard: TextInputType.number),
          const SizedBox(height: 12),
          _label("ROOM ID"),
          const SizedBox(height: 6),
          _inputBox(ctrl: roomIdCtrl, hint: "Enter Room ID"),
          const SizedBox(height: 12),
          _label("ROOM PASSWORD"),
          const SizedBox(height: 6),
          _inputBox(ctrl: roomPassCtrl, hint: "Enter Room Password"),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00ACC1),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: updatingRoom ? null : _updateRoom,
              icon: updatingRoom
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.send),
              label: Text(
                updatingRoom ? "Updating..." : "Update Room & Notify Users",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Room ID/Password update করলে সব ইউজারের কাছে বাংলা নোটিফিকেশন যাবে।",
            style: TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _bottomButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00ACC1),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: saving ? null : _submit,
            icon: saving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.check_circle, size: 18),
            label: Text(
              saving ? "Saving..." : (isEdit ? "Save Changes" : "Create Match"),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2A1414),
              foregroundColor: Colors.redAccent,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: saving ? null : () => Navigator.pop(context),
            icon: const Icon(Icons.cancel, size: 18),
            label: const Text("Cancel", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          ),
        ),
      ],
    );
  }
}
