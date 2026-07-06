import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remixicon/remixicon.dart';
import 'package:studentapp/data/constants.dart';
import 'package:studentapp/screens/addstudentscreen/addoreditstudent.dart';
import 'package:studentapp/screens/analytics/analyticsscreen.dart';
import 'package:studentapp/screens/homescreen/widgets/studenttile.dart';
import 'package:studentapp/screens/loginscreen/loginscreen.dart';
import 'package:studentapp/screens/mapscreen/map_screen.dart';
import 'package:studentapp/screens/photogallery/photogallery.dart';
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

          // ── Refresh ──────────────────────────────────────────────────
          ListTile(
            leading: const Icon(Remix.refresh_line, color: Colors.orange),
            title: const Text('Refresh'),
            onTap: () {
              Navigator.of(context).pop();
              context.read<StudentBloc>().add(FetchStudent(_username));
            },
          ),

          // ── Map ──────────────────────────────────────────────────────
          ListTile(
            leading: const Icon(AppConstants.locationmapIcon, color: Colors.orange),
            title: const Text('College Location'),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MapScreen()),
              );
            },
          ),
          // ── Analytics ────────────────────────────────────────────────
          ListTile(
            leading: const Icon(AppConstants.analyticsicon, color: Colors.orange),
            title: const Text('Analytics'),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AnalyticsScreen()),
              );
            },
          ),

          ListTile(
            leading: const Icon(AppConstants.photogalleryIcon, color: Colors.orange),
            title: const Text('Photo Gallery'),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PhotoGallery() ),
              );
            },
          ),


          const Divider(),

          // ── Logout ───────────────────────────────────────────────────
          ListTile(
            leading: const Icon(Remix.logout_box_line, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.of(context).pop();
              _handleLogout();
            },
          ),
        ],
      ),
    );
  }

  // ── Sliver body ───────────────────────────────────────────────────────────

  Widget _buildSliverBody(StudentState state) {
    if (state is StudentLoading) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state is StudentError) {
      return SliverFillRemaining(
        child: Center(child: Text('Error: ${state.errorMessage}')),
      );
    }

    if (state is StudentLoaded) {
      final students = state.students;

      if (students.isEmpty) {
        return const SliverFillRemaining(
          child: Center(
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
          ),
        );
      }

      if (_isGridView) {
        return SliverPadding(
          padding: const EdgeInsets.all(8),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (context, index) =>
                  Studenttile(student: students[index], gridView: true),
              childCount: students.length,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.76,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
            ),
          ),
        );
      }

      return SliverPadding(
        padding: const EdgeInsets.all(12),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              if (index.isOdd) return const SizedBox(height: 10);
              final studentIndex = index ~/ 2;
              return Studenttile(
                  student: students[studentIndex], gridView: false);
            },
            childCount: students.length * 2 - 1,
          ),
        ),
      );
    }

    return const SliverFillRemaining(
      child: Center(child: Text('Open the drawer to refresh.')),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(),
      body: BlocBuilder<StudentBloc, StudentState>(
        builder: (context, state) {
          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── SliverAppBar ─────────────────────────────────────────
              SliverAppBar(
                expandedHeight: 140,
                collapsedHeight: 65,
                floating: false,
                pinned: true,
                snap: false,
                elevation: 0,
                scrolledUnderElevation: 6,
                shadowColor: Colors.orange.withValues(alpha: 0.35),
                backgroundColor: const Color(0xFFFF6F00),
                foregroundColor: Colors.white,
                // ── Collapsed toolbar: logo row OR search bar ──────────
                // SliverAppBar.title only renders inside the fixed toolbar
                // zone — it does NOT bleed into the expanded background.
                title: _isSearching
                    ? Container(
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.20),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.45),
                          ),
                        ),
                        child: TextField(
                          controller: _searchController,
                          autofocus: true,
                          onChanged: _onSearchChanged,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Search students...',
                            hintStyle: TextStyle(color: Colors.white60),
                            border: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            prefixIcon: Icon(
                              AppConstants.searchIcon,
                              color: Colors.white70,
                              size: 18,
                            ),
                          ),
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Image.asset(
                              'assets/studentapp.png',
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Student App',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                // ── Expanded background: gradient + greeting ───────────
                // FlexibleSpaceBar has NO title — nothing overlaps the
                // background. The greeting sits at the bottom of the
                // expanded area, below the top toolbar icons.
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.pin,
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFFF6F00),
                          Color(0xFFFF8F00),
                          Color(0xFFFFA726),
                        ],
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                        child: Column(
                          // Push greeting to the bottom half of the
                          // expanded area — well below the toolbar row.
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello, ${_username.isEmpty ? 'Admin' : _username} \u{1F44B}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Manage your students',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                actions: [
                  if (_isSearching)
                    IconButton(
                      onPressed: _stopSearch,
                      icon: const Icon(Icons.close),
                      tooltip: 'Cancel search',
                    )
                  else ...[
                    IconButton(
                      onPressed: () =>
                          setState(() => _isGridView = !_isGridView),
                      icon: Icon(
                        _isGridView ? Icons.view_list : Icons.grid_view,
                      ),
                      tooltip: _isGridView ? 'List view' : 'Grid view',
                    ),
                    IconButton(
                      onPressed: _startSearch,
                      icon: const Icon(AppConstants.searchIcon),
                      tooltip: 'Search',
                    ),
                  ],
                ],
              ),

              // ── Content ───────────────────────────────────────────────
              _buildSliverBody(state),
            ],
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
        backgroundColor: const Color(0xFFFF6F00),
        foregroundColor: Colors.white,
        elevation: 6,
        child: const Icon(Icons.add),
      ),
    );
  }
}
