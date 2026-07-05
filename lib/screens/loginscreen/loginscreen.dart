import 'package:flutter/material.dart';
import 'package:studentapp/model/usermodel.dart';
import 'package:studentapp/screens/navigation/main_navigation_screen.dart';
import 'package:studentapp/services/sql/userdatabase.dart';

class loginScreen extends StatefulWidget {
  final bool register;
  const loginScreen({this.register = false, super.key});

  @override
  State<loginScreen> createState() => _loginScreenState();
}

class _loginScreenState extends State<loginScreen> {
  // TextEditingControllers capture whatever the user types in each TextField.
  // We read .text from them when the button is pressed.
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  // Tracks whether we're waiting for a DB operation — shows a spinner on the button.
  bool _isLoading = false;

  @override
  void dispose() {
    // Always dispose controllers to free memory when the widget is removed.
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  /// Shows a short message at the bottom of the screen.
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// Navigates to MainNavigationScreen and clears the entire navigation stack.
  /// The user can no longer press Back to return to Login.
  void _goHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
      (_) => false, // remove ALL previous routes
    );
  }

  // ── Login logic ───────────────────────────────────────────────────────────

  Future<void> _handleLogin() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    // Basic validation — don't even hit the DB if fields are empty.
    if (username.isEmpty || password.isEmpty) {
      _showSnackBar('Please fill in all fields.');
      return;
    }

    setState(() => _isLoading = true);

    // Step 1: Look up the user by username (SELECT)
    final user = await UserDatabase.instance.getUser(username);

    if (user == null) {
      // No row found for that username
      _showSnackBar('User not found. Please register first.');
      setState(() => _isLoading = false);
      return;
    }

    if (user.password != password) {
      // Row found but password doesn't match
      _showSnackBar('Incorrect password. Try again.');
      setState(() => _isLoading = false);
      return;
    }

    // Step 2: Mark the user as logged in (UPDATE is_logged_in = 1)
    await UserDatabase.instance.setLoggedIn(username);

    setState(() => _isLoading = false);
    _showSnackBar('Welcome back, $username!');

    // Step 3: Navigate to HomeScreen
    _goHome();
  }

  // ── Register logic ────────────────────────────────────────────────────────

  Future<void> _handleRegister() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (username.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      _showSnackBar('Please fill in all fields.');
      return;
    }

    if (password != confirmPassword) {
      _showSnackBar('Passwords do not match.');
      return;
    }

    setState(() => _isLoading = true);

    // Step 1: Check if the username is already taken BEFORE inserting.
    // This gives a clear, explicit error — much better than relying on
    // the INSERT returning 0 on a conflict.
    final taken = await UserDatabase.instance.userExists(username);

    if (taken) {
      // Username already exists in the DB → tell the user immediately.
      _showSnackBar('Username "$username" is already taken. Choose another.');
      setState(() => _isLoading = false);
      return;
    }

    // Step 2: Username is free — insert the new user.
    await UserDatabase.instance.addUser(
      UserModel(username: username, password: password),
    );

    // Step 3: Automatically log in the newly registered user.
    await UserDatabase.instance.setLoggedIn(username);

    setState(() => _isLoading = false);
    _showSnackBar('Account created! Welcome, $username!');

    // Step 4: Navigate to HomeScreen.
    _goHome();
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    // Decide which action to call when the main button is pressed.
    final isRegister = widget.register;

    return Scaffold(
      appBar: AppBar(title: Text(isRegister ? 'Register' : 'Login')),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        // Tapping anywhere outside a TextField dismisses the keyboard.
        onTap: () => FocusScope.of(context).unfocus(),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Avatar icon
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.orange,
                  child: Icon(Icons.person, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 24),

                // Username field
                TextField(
                  controller: _usernameController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    labelText: 'Username',
                    hintText: 'Enter your username',
                  ),
                ),
                const SizedBox(height: 10),

                // Password field
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    labelText: 'Password',
                    hintText: 'Enter your password',
                  ),
                ),
                const SizedBox(height: 10),

                // Confirm Password field — only shown on the Register screen
                if (isRegister)
                  TextField(
                    controller: _confirmPasswordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      labelText: 'Confirm Password',
                      hintText: 'Re-enter your password',
                    ),
                  ),
                if (isRegister) const SizedBox(height: 10),

                // Main action button — shows a spinner while _isLoading is true
                ElevatedButton(
                  onPressed: _isLoading
                      ? null // disabled while waiting for DB
                      : (isRegister ? _handleRegister : _handleLogin),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(isRegister ? 'Register' : 'Login'),
                ),
                const SizedBox(height: 10),

                // Toggle between Login ↔ Register
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isRegister
                          ? 'Already have an account?'
                          : "Don't have an account?",
                    ),
                    TextButton(
                      onPressed: () {
                        // pushReplacement swaps screens without adding to the stack,
                        // so pressing Back doesn't toggle back and forth endlessly.
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                loginScreen(register: !isRegister),
                          ),
                        );
                      },
                      child: Text(isRegister ? 'Login' : 'Register'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
