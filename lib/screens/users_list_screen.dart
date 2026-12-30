import 'package:flutter/material.dart';
import '../core/admin_theme.dart';
import '../core/admin_message.dart';
import '../core/admin_api.dart';
import 'user_details_screen.dart';

class UsersListScreen extends StatefulWidget {
  const UsersListScreen({super.key});

  @override
  State<UsersListScreen> createState() => _UsersListScreenState();
}

class _UsersListScreenState extends State<UsersListScreen> {
  final searchCtrl = TextEditingController();
  List<dynamic> users = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => loading = true);
    try {
      final res = await AdminApi.get(
          "users_list.php?search=${Uri.encodeComponent(searchCtrl.text.trim())}");
      if (res['status'] == 'success') {
        users = res['data'] ?? [];
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminTheme.bg,
      appBar: AppBar(
        backgroundColor: AdminTheme.bg,
        iconTheme: const IconThemeData(color: AdminTheme.orange),
        title: const Text("Users", style: TextStyle(color: AdminTheme.orange)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchCtrl,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Search S2K ID / Username / Email",
                      hintStyle: const TextStyle(color: Colors.white38),
                      prefixIcon: const Icon(Icons.search, color: AdminTheme.orange),
                      filled: true,
                      fillColor: AdminTheme.card,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => _loadUsers(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminTheme.orange,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _loadUsers,
                  child: const Text("Search", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          Expanded(
            child: loading
                ? const Center(
                    child: CircularProgressIndicator(color: AdminTheme.orange))
                : users.isEmpty
                    ? const Center(
                        child: Text("No users found",
                            style: TextStyle(color: Colors.white54)))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: users.length,
                        itemBuilder: (ctx, i) {
                          final u = users[i];
                          final banned = (u['is_banned'] == 1 ||
                              u['is_banned'] == "1");
                          final s2kId = u['s2k_id'] ?? '#${u['id']}';
                          return Card(
                            color: AdminTheme.card,
                            margin: const EdgeInsets.only(bottom: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: const BorderSide(color: Colors.white10),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 6),
                              leading: CircleAvatar(
                                backgroundColor:
                                    AdminTheme.orange.withOpacity(0.2),
                                child: const Icon(Icons.person,
                                    color: AdminTheme.orange),
                              ),
                              title: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      "${u['username']}",
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  // S2K TOUR ID ব্যাজ
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AdminTheme.orange.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                          color: AdminTheme.orange.withOpacity(0.5)),
                                    ),
                                    child: Text(
                                      "$s2kId",
                                      style: const TextStyle(
                                        color: AdminTheme.orange,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  "${u['email']}",
                                  style: const TextStyle(
                                      color: Colors.white54, fontSize: 13),
                                ),
                              ),
                              trailing: banned
                                  ? const Icon(Icons.block,
                                      color: Colors.redAccent)
                                  : const Icon(Icons.arrow_forward_ios,
                                      color: Colors.white38, size: 16),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        UserDetailsScreen(s2kId: '${u['s2k_id']}'),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
