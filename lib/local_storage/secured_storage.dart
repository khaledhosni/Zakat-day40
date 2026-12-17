

import 'package:day37/util/auth_storage.dart';
import 'package:material_ui/material_ui.dart';

class SecureStorageScreen extends StatefulWidget {
  const SecureStorageScreen({super.key});

  @override
  State<SecureStorageScreen> createState() =>
      _SecureStorageScreenState();
}

class _SecureStorageScreenState
    extends State<SecureStorageScreen> {

  String? accessToken;
  String? refreshToken;

  bool get isLoggedIn =>
      accessToken != null && refreshToken != null;

  @override
  void initState() {
    super.initState();
    readTokens();
  }

  // ==========================
  // Save fake tokens
  // ==========================

  Future<void> saveTokens() async {
    await AuthStorage.saveTokens(
      "fake_access_token_123456",
      "fake_refresh_token_987654",
    );

    showMessage("Tokens saved successfully");
  }

  // ==========================
  // Read tokens
  // ==========================

  Future<void> readTokens() async {
    final access = await AuthStorage.getAccessToken();
    final refresh = await AuthStorage.getRefreshToken();

    if (!mounted) return;

    setState(() {
      accessToken = access;
      refreshToken = refresh;
    });
  }

  // ==========================
  // Check login status
  // ==========================

  Future<void> checkLoginStatus() async {
    await readTokens();

    if (!mounted) return;

    showMessage(
      isLoggedIn
          ? "User is authenticated"
          : "User is not authenticated",
    );
  }

  // ==========================
  // Logout
  // ==========================

  Future<void> logout() async {
    await AuthStorage.logout();

    await readTokens();

    showMessage("Logged out successfully");
  }

  // ==========================
  // UI
  // ==========================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Secure Storage"),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [

          const CircleAvatar(
            radius: 45,
            backgroundColor: Color(0xffE0E7FF),
            child: Icon(
              Icons.security,
              size: 45,
              color: Colors.indigo,
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            "Authentication Storage",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const Text(
            "Secure local token management",
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 16),

          Center(
            child: Chip(
              avatar: Icon(
                isLoggedIn
                    ? Icons.check_circle
                    : Icons.lock_outline,
                color: isLoggedIn
                    ? Colors.green
                    : Colors.grey,
              ),
              label: Text(
                isLoggedIn
                    ? "Authenticated"
                    : "Not Authenticated",
              ),
            ),
          ),

          const SizedBox(height: 20),

          tokenCard(
            "Access Token",
            accessToken,
            Icons.key,
          ),

          const SizedBox(height: 12),

          tokenCard(
            "Refresh Token",
            refreshToken,
            Icons.refresh,
          ),

          const SizedBox(height: 24),

          FilledButton.icon(
            onPressed: saveTokens,
            icon: const Icon(Icons.save_outlined),
            label: const Text("Save Tokens"),
          ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: readTokens,
            icon: const Icon(Icons.download),
            label: const Text("Read Tokens"),
          ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: checkLoginStatus,
            icon: const Icon(Icons.verified_user),
            label: const Text("Check Login Status"),
          ),

          const SizedBox(height: 12),

          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: logout,
            icon: const Icon(Icons.logout),
            label: const Text("Logout"),
          ),
        ],
      ),
    );
  }

  // ==========================
  // Reusable Token Card
  // ==========================

  Widget tokenCard(
      String title,
      String? token,
      IconData icon,
      ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.indigo),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                token ?? "No token stored",
                style: TextStyle(
                  color: token == null
                      ? Colors.grey
                      : Colors.indigo,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================
  // SnackBar
  // ==========================

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
