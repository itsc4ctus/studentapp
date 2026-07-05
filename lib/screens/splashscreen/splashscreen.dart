import 'package:flutter/material.dart';
import 'package:studentapp/screens/navigation/main_navigation_screen.dart';
import 'package:studentapp/screens/loginscreen/loginscreen.dart';
import 'package:studentapp/services/sql/userdatabase.dart';

class SplahScreen extends StatefulWidget {
  const SplahScreen({super.key});

  @override
  State<SplahScreen> createState() => _SplahScreenState();
}

class _SplahScreenState extends State<SplahScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginAndNavigate();
  }

  /// Waits 2 seconds (so the splash is visible), then:
  ///   • queries the DB for any user whose is_logged_in = 1
  ///   • if found  → go straight to HomeScreen
  ///   • if not    → go to loginScreen (the normal login/register gate)
  Future<void> _checkLoginAndNavigate() async {
    // Show the splash for at least 2 seconds
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // Ask the DB: is there a currently logged-in user?
    final loggedInUser = await UserDatabase.instance.getLoggedInUser();

    if (!mounted) return;

    if (loggedInUser != null) {
      // ✅ User already logged in — skip login, go home
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const MainNavigationScreen(),
        ),
      );
    } else {
      // 🔒 No session found — show login screen
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const loginScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Image.asset(
                'assets/studentapp.png',
                width: 96,
                height: 96,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.school,
                  size: 72,
                  color: Colors.orange,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Student App',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(color: Colors.orange),
          ],
        ),
      ),
    );
  }
}


