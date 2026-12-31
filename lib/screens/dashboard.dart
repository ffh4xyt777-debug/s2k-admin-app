import 'category_screen.dart';
import 'theme_settings_screen.dart';
import 'home_slider_screen.dart';
import 'push_notification_screen.dart';
import 'users_list_screen.dart';
import 'admin_login.dart';
import 'settings_screen.dart';
import 'matches_screen.dart';
import 'match_rules_screen.dart';
import 'withdrawals_screen.dart';
import 'promo_settings_screen.dart';
import 'promo_submissions_screen.dart';
import 'developer_settings_screen.dart';
import 'money_settings_screen.dart';
import 'package:flutter/material.dart';
import '../core/admin_theme.dart';
import '../core/admin_message.dart';
import '../core/admin_api.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  Map<String, dynamic>? data;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await AdminApi.get("dashboard.php");
      if (res['status'] == 'success') {
        data = res['data'];
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminTheme.bg,
      drawer: _buildDrawer(),
      appBar: AppBar(
        backgroundColor: AdminTheme.bg,
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu, color: AdminTheme.orange, size: 28),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: const Text(
          "S2K TOUR ADMIN",
          style: TextStyle(color: AdminTheme.orange, fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: CircleAvatar(
              backgroundColor: AdminTheme.card,
              child: Icon(Icons.person, color: AdminTheme.orange),
            ),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: AdminTheme.orange))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Command Center Welcome Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E1008), Color(0xFF3B1E0A), Color(0xFF5A2D0C)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(color: AdminTheme.orange.withOpacity(0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "S2K TOUR • COMMAND CENTER",
                        style: TextStyle(fontSize: 11, color: AdminTheme.orange, letterSpacing: 1.5, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Welcome, Admin",
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Your operations, live and in control",
                        style: TextStyle(fontSize: 13, color: Colors.white60),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _pill("${data?['pending_deposits'] ?? 0} deposits"),
                          const SizedBox(width: 10),
                          _pill("${data?['pending_withdrawals'] ?? 0} withdrawals"),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Quick Actions
                const Text("Quick actions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _quickCard("Deposits", "Review requests", Icons.arrow_downward),
                      const SizedBox(width: 12),
                      _quickCard("Withdrawals", "Process payouts", Icons.arrow_upward),
                      const SizedBox(width: 12),
                      _quickCard("Matches", "Open rooms", Icons.sports_esports),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Overview Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Overview", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    Row(
                      children: const [
                        Icon(Icons.circle, color: Colors.greenAccent, size: 8),
                        SizedBox(width: 5),
                        Text("Live data", style: TextStyle(color: Colors.white54, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(height: 3, color: AdminTheme.orange),
                const SizedBox(height: 16),

                // Stat Grid
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 1.25,
                  children: [
                    _statCard("TOTAL USERS", "${data?['total_users'] ?? 0}", Icons.group, const Color(0xFF4A2A10)),
                    _statCard("BANNED USERS", "${data?['banned_users'] ?? 0}", Icons.block, const Color(0xFF3B1A10)),
                    _statCard("TOTAL BALANCE", "৳${data?['total_balance'] ?? 0}", Icons.account_balance_wallet, const Color(0xFF3B3010)),
                    _statCard("TOTAL WINNING", "৳${data?['total_winning'] ?? 0}", Icons.emoji_events, const Color(0xFF4A220C)),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _pill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black45,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AdminTheme.orange.withOpacity(0.4)),
      ),
      child: Text(text, style: const TextStyle(fontSize: 11, color: Colors.white70)),
    );
  }

  Widget _quickCard(String title, String sub, IconData icon) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AdminTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AdminTheme.orange, size: 26),
          const SizedBox(height: 24),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          Text(sub, style: const TextStyle(fontSize: 11, color: Colors.white54)),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color bgColor) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: AdminTheme.orange, size: 18),
              ),
              const Icon(Icons.arrow_outward, color: Colors.white38, size: 16),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 10, color: Colors.white60, letterSpacing: 0.8)),
              Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: Colors.black,
      child: Column(
        children: [
          const SizedBox(height: 40),
          const CircleAvatar(
            radius: 36,
            backgroundColor: Color(0xFF2A1608),
            child: Icon(Icons.shield, size: 36, color: AdminTheme.orange),
          ),
          const SizedBox(height: 12),
          const Text("Admin Panel", style: TextStyle(color: AdminTheme.orange, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text("admin@s2ktour.top", style: TextStyle(color: Colors.white54, fontSize: 12)),
          const Divider(color: Colors.white12, height: 30),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
          _drawerItem(Icons.dashboard, "Dashboard", () {
            Navigator.pop(context);
          }),
          _drawerItem(Icons.people, "Users", () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const UsersListScreen()));
          }),
          _drawerItem(Icons.account_balance_wallet, "Deposit", () {
            Navigator.pop(context);
          }),
          _drawerItem(Icons.payments, "Withdraw", () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const WithdrawalsScreen()));
          }),
          _drawerItem(Icons.category, "Category", () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const CategoryScreen()));
          }),
          _drawerItem(Icons.notifications_active, "Push Notification", () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const PushNotificationScreen()));
          }),
          _drawerItem(Icons.sports_esports, "Matches", () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const MatchesScreen()));
          }),
          _drawerItem(Icons.rule, "Match Rules", () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const MatchRulesScreen()));
          }),
          _drawerItem(Icons.emoji_events, "Winning", () {
            Navigator.pop(context);
          }),
          _drawerItem(Icons.view_carousel, "Home Slider", () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const HomeSliderScreen()));
          }),
          _drawerItem(Icons.color_lens, "Theme Colors", () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ThemeSettingsScreen()));
          }),
          _drawerItem(Icons.money, "Money Settings", () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const MoneySettingsScreen()));
          }),
          _drawerItem(Icons.campaign, "Promo Settings", () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const PromoSettingsScreen()));
          }),
          _drawerItem(Icons.video_library, "Promo Submissions", () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const PromoSubmissionsScreen()));
          }),
          _drawerItem(Icons.person_pin, "Developer Settings", () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const DeveloperSettingsScreen()));
          }),
          _drawerItem(Icons.settings, "Settings", () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
          }),
                ],
              ),
            ),
          ),
          const Divider(color: Colors.white12, height: 1),
          _drawerItem(Icons.logout, "Logout", () async {
            Navigator.pop(context);
            // Clear saved token on logout
            await AdminApi.logout();
            if (!mounted) return;
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminLogin()));
          }),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70),
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 15)),
      onTap: onTap,
    );
  }
}