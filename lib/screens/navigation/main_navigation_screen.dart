import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:studentapp/data/constants.dart';
import 'package:studentapp/screens/addstudentscreen/addoreditstudent.dart';
import 'package:studentapp/screens/analytics/analyticsscreen.dart';
import 'package:studentapp/screens/homescreen/homescreen.dart';
import 'package:studentapp/screens/photogallery/photogallery.dart';
import 'package:studentapp/screens/todo/todoscreen.dart';
import 'package:studentapp/services/sql/userdatabase.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;
  String _username = '';

  @override
  void initState() {
    super.initState();
    _loadUsername();
  }

  Future<void> _loadUsername() async {
    final user = await UserDatabase.instance.getLoggedInUser();
    if (!mounted) return;
    setState(() {
      _username = user?.username ?? '';
    });
    // Re-build pages now that username is available
    setState(() {});
  }

  List<Widget> get _buildPages => [
        const HomeScreen(),
        const AnalyticsScreen(),
        const PhotoGallery(),
        const TodoScreen(),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps all pages alive so state is preserved
      body: IndexedStack(
        index: _selectedIndex,
        children: _buildPages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              blurRadius: 20,
              color: Colors.black.withValues(alpha: 0.10),
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: GNav(
              rippleColor: Colors.orange.shade100,
              hoverColor: Colors.orange.shade100,
              gap: 8,
              activeColor: Colors.white,
              iconSize: 22,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              duration: const Duration(milliseconds: 400),
              tabBackgroundColor: const Color(0xFFFF6F00),
              color: Colors.grey.shade600,
              tabs: const [
                GButton(
                  icon: AppConstants.homeicon,
                  text: 'Home',
                ),
                GButton(
                  icon: AppConstants.analyticsicon,
                  text: 'Analytics',
                ),
                GButton(
                  icon: AppConstants.photogalleryIcon,
                  text: 'Gallery',
                ),
                GButton(
                  icon: AppConstants.todoIcon,
                  text: 'Todo',
                ),
              ],
              selectedIndex: _selectedIndex,
              onTabChange: (index) {
                // When "Add Student" tab is tapped, rebuild so the
                // username is always fresh
                setState(() => _selectedIndex = index);
              },
            ),
          ),
        ),
      ),
    );
  }
}
