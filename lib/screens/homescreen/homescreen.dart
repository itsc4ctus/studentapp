import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:studentapp/screens/addstudentscreen/addoreditstudent.dart';
import 'package:studentapp/screens/homescreen/widgets/studenttile.dart';
import 'package:studentapp/screens/loginscreen/loginscreen.dart';
import 'package:studentapp/screens/mapscreen/map_screen.dart';
import 'package:studentapp/services/bloc/student_bloc.dart';
import 'package:studentapp/services/sql/userdatabase.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isSearching = false;
  bool _isGridView = false;
  final TextEditingController _searchController = TextEditingController();

  // The username of the admin currently logged in.
  // Loaded once in initState from UserDatabase, then reused everywhere.
  String _username = '';

  @override
  void initState() {
    super.initState();
    _loadUsernameAndFetch();
  }

  /// Reads the logged-in user from the DB, stores their username,
  /// then triggers the initial student fetch scoped to that username.
  Future<void> _loadUsernameAndFetch() async {
    final user = await UserDatabase.instance.getLoggedInUser();
    if (!mounted) return;
    _username = user?.username ?? '';
    context.read<StudentBloc>().add(FetchStudent(_username));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ── Logout ────────────────────────────────────────────────────────────────

  Future<void> _handleLogout() async {
    // Show confirmation dialog before logging out
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (shouldLogout != true) return;

    final user = await UserDatabase.instance.getLoggedInUser();
    if (user != null) {
      await UserDatabase.instance.setLoggedOut(user.username);
    }
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const loginScreen()),
      (_) => false,
    );
  }

  void _startSearch() => setState(() => _isSearching = true);

  void _stopSearch() {
    setState(() {
      _isSearching = false;
      _searchController.clear();
    });
    context.read<StudentBloc>().add(FetchStudent(_username));
  }

  void _onSearchChanged(String query) {
    context.read<StudentBloc>().add(SearchStudent(query, _username));
  }

  // ── Drawer ────────────────────────────────────────────────────────────────

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Orange header showing the logged-in admin avatar + username
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.orange),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 70,
                  height: 70,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Image.asset(
                    'assets/studentapp.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.person,
                      size: 35,
                      color: Colors.orange,
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Student App',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _username.isEmpty ? 'Admin' : _username,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Refresh ────────────────────────────────────────────────────
          ListTile(
            leading: const Icon(Icons.refresh, color: Colors.orange),
            title: const Text('Refresh'),
            onTap: () {
              Navigator.of(context).pop(); // close drawer first
              context.read<StudentBloc>().add(FetchStudent(_username));
            },
          ),

          // ── Map ────────────────────────────────────────────────────────
          ListTile(
            leading: const Icon(Icons.map_sharp, color: Colors.orange),
            title: const Text('College Location'),
            onTap: () {
              Navigator.of(context).pop(); // close drawer first
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MapScreen()),
              );
            },
          ),

          const Divider(),

          // ── Logout ─────────────────────────────────────────────────────
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.of(context).pop(); // close drawer first
              _handleLogout();
            },
          ),
        ],
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Flutter automatically adds the hamburger (☰) icon to the AppBar
      // when a drawer is provided — no manual leading widget needed.
      drawer: _buildDrawer(),

      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: _onSearchChanged,
                decoration: const InputDecoration(
                  hintText: 'Search students...',
                  border: InputBorder.none,
                ),
              )
            : Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Image.asset(
                      'assets/studentapp.png',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const SizedBox.shrink(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text('Student App'),
                ],
              ),
        actions: [
          if (_isSearching)
            IconButton(
              onPressed: _stopSearch,
              icon: const Icon(Icons.close),
            )
          else ...[
            // Toggle between grid and list view
            IconButton(
              onPressed: () => setState(() => _isGridView = !_isGridView),
              icon: Icon(_isGridView ? Icons.view_list : Icons.grid_view),
              tooltip: _isGridView ? 'List view' : 'Grid view',
            ),
            IconButton(
              onPressed: _startSearch,
              icon: const Icon(Icons.search),
            ),
          ],
        ],
      ),

      body: BlocBuilder<StudentBloc, StudentState>(
        builder: (context, state) {
          if (state is StudentLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is StudentError) {
            return Center(child: Text('Error: ${state.errorMessage}'));
          }

          if (state is StudentLoaded) {
            final students = state.students;

            if (students.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.school_outlined, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      'No students yet',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Press + to add a student.',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                  ],
                ),
              );
            }

            if (_isGridView) {
              return GridView.builder(
                padding: const EdgeInsets.all(8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.85,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                ),
                itemCount: students.length,
                itemBuilder: (context, index) {
                  return Studenttile(student: students[index], gridView: true);
                },
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: students.length,
              itemBuilder: (context, index) {
                return Studenttile(student: students[index], gridView: false);
              },
              separatorBuilder: (context, index) => const SizedBox(height: 10),
            );
          }

          return const Center(
            child: Text('Open the drawer to refresh.'),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddOrEditStudent(username: _username),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
