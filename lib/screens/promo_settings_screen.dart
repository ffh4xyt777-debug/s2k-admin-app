import 'package:flutter/material.dart';
import '../core/admin_theme.dart';
import '../core/admin_api.dart';
import '../core/admin_message.dart';

class PromoSettingsScreen extends StatefulWidget {
  const PromoSettingsScreen({super.key});

  @override
  State<PromoSettingsScreen> createState() => _PromoSettingsScreenState();
}

class _PromoSettingsScreenState extends State<PromoSettingsScreen> {
  final dailyLimitCtrl = TextEditingController();
  final minViewsCtrl = TextEditingController();
  final bonusLikesCtrl = TextEditingController();
  final bonusCommentsCtrl = TextEditingController();
  final rateYoutubeCtrl = TextEditingController();
  final rateTiktokCtrl = TextEditingController();
  final rateFacebookCtrl = TextEditingController();
  final rateInstagramCtrl = TextEditingController();
  final rateOtherCtrl = TextEditingController();
  final rulesCtrl = TextEditingController();

  bool allowYoutube = true;
  bool allowTiktok = true;
  bool allowFacebook = true;
  bool allowInstagram = true;
  bool allowOther = true;

  bool loading = true;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  String _fmt(dynamic v) {
    final n = double.tryParse("$v") ?? 0;
    if (n == n.roundToDouble()) return n.toInt().toString();
    return n.toString();
  }

  Future<void> _load() async {
    try {
      final res = await AdminApi.get("promo_settings.php");
      if (res['status'] == 'success' && res['data'] != null) {
        final d = res['data'];
        dailyLimitCtrl.text = _fmt(d['daily_limit'] ?? 2);
        minViewsCtrl.text = _fmt(d['min_views'] ?? 500);
        bonusLikesCtrl.text = _fmt(d['bonus_likes'] ?? 0);
        bonusCommentsCtrl.text = _fmt(d['bonus_comments'] ?? 0);
        rateYoutubeCtrl.text = _fmt(d['rate_youtube'] ?? 0);
        rateTiktokCtrl.text = _fmt(d['rate_tiktok'] ?? 0);
        rateFacebookCtrl.text = _fmt(d['rate_facebook'] ?? 0);
        rateInstagramCtrl.text = _fmt(d['rate_instagram'] ?? 0);
        rateOtherCtrl.text = _fmt(d['rate_other'] ?? 0);
        rulesCtrl.text = (d['promo_rules'] ?? '').toString();
        allowYoutube = "${d['allow_youtube']}" == '1';
        allowTiktok = "${d['allow_tiktok']}" == '1';
        allowFacebook = "${d['allow_facebook']}" == '1';
        allowInstagram = "${d['allow_instagram']}" == '1';
        allowOther = "${d['allow_other']}" == '1';
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  Future<void> _save() async {
    setState(() => saving = true);
    try {
      final res = await AdminApi.post("promo_settings.php", {
        "daily_limit": int.tryParse(dailyLimitCtrl.text.trim()) ?? 2,
        "min_views": int.tryParse(minViewsCtrl.text.trim()) ?? 500,
        "bonus_likes": double.tryParse(bonusLikesCtrl.text.trim()) ?? 0,
        "bonus_comments": double.tryParse(bonusCommentsCtrl.text.trim()) ?? 0,
        "rate_youtube": double.tryParse(rateYoutubeCtrl.text.trim()) ?? 0,
        "rate_tiktok": double.tryParse(rateTiktokCtrl.text.trim()) ?? 0,
        "rate_facebook": double.tryParse(rateFacebookCtrl.text.trim()) ?? 0,
        "rate_instagram": double.tryParse(rateInstagramCtrl.text.trim()) ?? 0,
        "rate_other": double.tryParse(rateOtherCtrl.text.trim()) ?? 0,
        "promo_rules": rulesCtrl.text.trim(),
        "allow_youtube": allowYoutube ? 1 : 0,
        "allow_tiktok": allowTiktok ? 1 : 0,
        "allow_facebook": allowFacebook ? 1 : 0,
        "allow_instagram": allowInstagram ? 1 : 0,
        "allow_other": allowOther ? 1 : 0,
      });
      if (mounted) {
        AdminMessage.show(context, res['message'] ?? (res['status'] == 'success' ? "Saved" : "Failed"),
            type: res['status'] == 'success' ? 'success' : 'error');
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
        title: const Text("Promo Settings", style: TextStyle(color: AdminTheme.orange)),
        iconTheme: const IconThemeData(color: AdminTheme.orange),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: AdminTheme.orange))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _field("Daily Limit (per user)", dailyLimitCtrl, TextInputType.number),
                _field("Min Views Required", minViewsCtrl, TextInputType.number),
                _field("YouTube Rate per 1000 Views (BDT)", rateYoutubeCtrl, TextInputType.number),
                _field("TikTok Rate per 1000 Views (BDT)", rateTiktokCtrl, TextInputType.number),
                _field("Facebook Rate per 1000 Views (BDT)", rateFacebookCtrl, TextInputType.number),
                _field("Instagram Rate per 1000 Views (BDT)", rateInstagramCtrl, TextInputType.number),
                _field("Other Rate per 1000 Views (BDT)", rateOtherCtrl, TextInputType.number),
                _field("Bonus per Like (BDT)", bonusLikesCtrl, TextInputType.number),
                _field("Bonus per Comment (BDT)", bonusCommentsCtrl, TextInputType.number),
                _field("Promo Rules (one per line)", rulesCtrl, TextInputType.text, maxLines: 6),
                const SizedBox(height: 16),
                const Text("Allowed Platforms", style: TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 8),
                _switch("YouTube", allowYoutube, (v) => setState(() => allowYoutube = v)),
                _switch("TikTok", allowTiktok, (v) => setState(() => allowTiktok = v)),
                _switch("Facebook", allowFacebook, (v) => setState(() => allowFacebook = v)),
                _switch("Instagram", allowInstagram, (v) => setState(() => allowInstagram = v)),
                _switch("Other", allowOther, (v) => setState(() => allowOther = v)),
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
                        : const Text("Save Promo Settings", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, TextInputType type, {int maxLines = 1}) {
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
            maxLines: maxLines,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              filled: true,
              fillColor: AdminTheme.card,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _switch(String label, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      title: Text(label, style: const TextStyle(color: Colors.white)),
      value: value,
      onChanged: onChanged,
      activeColor: AdminTheme.orange,
      contentPadding: EdgeInsets.zero,
    );
  }
}
