import 'package:flutter/material.dart';
import '../core/admin_theme.dart';
import '../core/admin_api.dart';
import '../core/admin_message.dart';

class MoneySettingsScreen extends StatefulWidget {
  const MoneySettingsScreen({super.key});

  @override
  State<MoneySettingsScreen> createState() => _MoneySettingsScreenState();
}

class _MoneySettingsScreenState extends State<MoneySettingsScreen> {
  // withdraw & deposit settings controllers
  final dailyLimitCtrl = TextEditingController();
  final maxWithdrawCtrl = TextEditingController();
  final minWithdrawCtrl = TextEditingController();
  final minDepositCtrl = TextEditingController();
  final depositNumberCtrl = TextEditingController();

  // payment number controllers
  final bkashCtrl = TextEditingController();
  final nagadCtrl = TextEditingController();
  final rocketCtrl = TextEditingController();

  // transaction type controllers (send money / cash out)
  final bkashTxCtrl = TextEditingController();
  final nagadTxCtrl = TextEditingController();
  final rocketTxCtrl = TextEditingController();

  String bkashType = 'Personal';
  String nagadType = 'Personal';
  String rocketType = 'Personal';

  // withdraw limit time (in hours)
  int limitTimeHours = 24;

  bool loading = true;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // load settings from server
  Future<void> _load() async {
    try {
      final res = await AdminApi.get("money_settings_get.php");
      if (res['status'] == 'success' && res['data'] != null) {
        final d = res['data'];
        dailyLimitCtrl.text = "${d['withdraw_daily_limit'] ?? 2}";
        maxWithdrawCtrl.text = "${d['withdraw_max'] ?? 5000}";
        minWithdrawCtrl.text = "${d['withdraw_min'] ?? 50}";
        minDepositCtrl.text = "${d['min_deposit'] ?? 50}";
        depositNumberCtrl.text = d['deposit_number'] ?? '';
        limitTimeHours = int.tryParse("${d['withdraw_limit_time'] ?? 24}") ?? 24;

        bkashCtrl.text = d['bkash_number'] ?? '';
        bkashType = (d['bkash_type'] ?? 'Personal') == 'Agent' ? 'Agent' : 'Personal';
        nagadCtrl.text = d['nagad_number'] ?? '';
        nagadType = (d['nagad_type'] ?? 'Personal') == 'Agent' ? 'Agent' : 'Personal';
        rocketCtrl.text = d['rocket_number'] ?? '';
        rocketType = (d['rocket_type'] ?? 'Personal') == 'Agent' ? 'Agent' : 'Personal';

        bkashTxCtrl.text = d['bkash_tx_type'] ?? 'Send Money';
        nagadTxCtrl.text = d['nagad_tx_type'] ?? 'Send Money';
        rocketTxCtrl.text = d['rocket_tx_type'] ?? 'Send Money';
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  // save all money settings
  Future<void> _save() async {
    setState(() => saving = true);
    try {
      final res = await AdminApi.post("money_settings_update.php", {
        "withdraw_daily_limit": int.tryParse(dailyLimitCtrl.text.trim()) ?? 2,
        "withdraw_max": double.tryParse(maxWithdrawCtrl.text.trim()) ?? 5000,
        "withdraw_min": double.tryParse(minWithdrawCtrl.text.trim()) ?? 50,
        "withdraw_limit_time": limitTimeHours,
        "min_deposit": double.tryParse(minDepositCtrl.text.trim()) ?? 50,
        "deposit_number": depositNumberCtrl.text.trim(),
        "bkash_number": bkashCtrl.text.trim(),
        "bkash_type": bkashType,
        "bkash_tx_type": bkashTxCtrl.text.trim(),
        "nagad_number": nagadCtrl.text.trim(),
        "nagad_type": nagadType,
        "nagad_tx_type": nagadTxCtrl.text.trim(),
        "rocket_number": rocketCtrl.text.trim(),
        "rocket_type": rocketType,
        "rocket_tx_type": rocketTxCtrl.text.trim(),
      });

      if (res['status'] == 'success') {
        if (mounted) AdminMessage.show(context, "Money settings saved", type: 'success');
      } else {
        if (mounted) AdminMessage.show(context, res['message'] ?? "Save failed", type: 'error');
      }
    } catch (_) {
      if (mounted) AdminMessage.show(context, "Server error", type: 'error');
    }
    if (mounted) setState(() => saving = false);
  }

  // show dialog to choose withdraw limit time
  void _pickLimitTime() {
    final times = [6, 12, 24, 48, 72];
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AdminTheme.card,
        title: const Text("Select Limit Time", style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: times.map((h) {
            return ListTile(
              title: Text("$h hours", style: const TextStyle(color: Colors.white)),
              trailing: limitTimeHours == h ? Icon(Icons.check, color: AdminTheme.orange) : null,
              onTap: () {
                setState(() => limitTimeHours = h);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminTheme.bg,
      appBar: AppBar(
        backgroundColor: AdminTheme.bg,
        title: const Text("Money Settings", style: TextStyle(color: AdminTheme.orange)),
        iconTheme: const IconThemeData(color: AdminTheme.orange),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: AdminTheme.orange))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // withdraw & deposit settings
                _sectionTitle("Withdraw & Deposit Limits"),
                _field("Withdraw Daily Limit (Count)", dailyLimitCtrl, TextInputType.number),
                _field("Max Withdraw (BDT)", maxWithdrawCtrl, TextInputType.number),
                _field("Min Withdraw (BDT)", minWithdrawCtrl, TextInputType.number),
                _field("Min Deposit (BDT)", minDepositCtrl, TextInputType.number),
                _field("Deposit Number", depositNumberCtrl, TextInputType.phone),

                const SizedBox(height: 12),
                const Text("Withdraw Limit Time", style: TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: _pickLimitTime,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    decoration: BoxDecoration(
                      color: AdminTheme.card,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("$limitTimeHours hours", style: const TextStyle(color: Colors.white)),
                        const Icon(Icons.arrow_drop_down, color: Colors.white70),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                _sectionTitle("Payment Numbers"),

                // bKash
                _paymentField("bKash Number", bkashCtrl, bkashType,
                    (v) => setState(() => bkashType = v), bkashTxCtrl),
                // Nagad
                _paymentField("Nagad Number", nagadCtrl, nagadType,
                    (v) => setState(() => nagadType = v), nagadTxCtrl),
                // Rocket
                _paymentField("Rocket Number", rocketCtrl, rocketType,
                    (v) => setState(() => rocketType = v), rocketTxCtrl),

                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminTheme.orange,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: saving ? null : _save,
                    child: saving
                        ? const CircularProgressIndicator(color: Colors.black)
                        : const Text("Save Money Settings",
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _sectionTitle(String t) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(t,
            style: const TextStyle(
                color: AdminTheme.orange, fontSize: 15, fontWeight: FontWeight.bold)),
      );

  Widget _field(String label, TextEditingController ctrl, TextInputType type) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 4),
          TextField(
            controller: ctrl,
            keyboardType: type,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              filled: true,
              fillColor: AdminTheme.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentField(String label, TextEditingController ctrl,
      String currentType, Function(String) onTypeChanged, TextEditingController txCtrl) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AdminTheme.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 6),
          TextField(
            controller: ctrl,
            keyboardType: TextInputType.phone,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: "01XXXXXXXXX",
              hintStyle: const TextStyle(color: Colors.white38),
              filled: true,
              fillColor: Colors.black,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text("Account Type:", style: TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(width: 12),
              _typeChip("Personal", currentType == 'Personal', () => onTypeChanged('Personal')),
              const SizedBox(width: 8),
              _typeChip("Agent", currentType == 'Agent', () => onTypeChanged('Agent')),
            ],
          ),
          const SizedBox(height: 8),
          // transaction type field (Send Money / Cash Out)
          TextField(
            controller: txCtrl,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: "Transaction Type (Send Money / Cash Out)",
              labelStyle: const TextStyle(color: Colors.white54, fontSize: 12),
              filled: true,
              fillColor: Colors.black,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _typeChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AdminTheme.orange : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AdminTheme.orange : Colors.white38),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.black : Colors.white70,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
