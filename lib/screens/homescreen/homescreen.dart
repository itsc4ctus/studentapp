import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:studentapp/screens/addstudentscreen/addoreditstudent.dart';
import 'package:studentapp/screens/homescreen/widgets/studenttile.dart';
import 'package:studentapp/screens/mapscreen/map_screen.dart';
import 'package:studentapp/services/bloc/student_bloc.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isSearching = false;
  bool _isGridView = false; // false = list view, true = grid view
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _startSearch() => setState(() => _isSearching = true);

  void _stopSearch() {
    setState(() {
      _isSearching = false;
      _searchController.clear();
    });
    // Restore the full student list when closing search
    context.read<StudentBloc>().add(FetchStudent());
  }

  // Called on every keystroke in the search field.
  // Dispatches SearchStudent event to the BLoC with the current query.
  void _onSearchChanged(String query) {
    context.read<StudentBloc>().add(SearchStudent(query));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // When searching: show TextField; otherwise show normal title
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                // onChanged fires on every keystroke → dispatches SearchStudent
                onChanged: _onSearchChanged,
                decoration: const InputDecoration(
                  hintText: 'Search students...',
                  border: InputBorder.none,
                ),
              )
            : const Text('HomeScreen'),
        actions: [
          if (_isSearching)
            // Close button exits search mode
            IconButton(
              onPressed: _stopSearch,
              icon: const Icon(Icons.close),
            )
          else ...[
            IconButton(
              onPressed: () {
                BlocProvider.of<StudentBloc>(context).add(FetchStudent());
              },
              icon: const Icon(Icons.refresh),
            ),

            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MapScreen()),
                );
              },
              icon: const Icon(Icons.map_sharp),
              tooltip: 'College Location',
            ),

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

      // BlocBuilder listens to StudentBloc and rebuilds this widget
      // whenever the Bloc emits a new StudentState.
      // - `context` lets us access other providers or navigate.
      // - `state` is the latest StudentState emitted by the Bloc.
      body: BlocBuilder<StudentBloc, StudentState>(
        builder: (context, state) {
          // 1. Show Spinner when loading
          if (state is StudentLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Show Error Message if something goes wrong
          if (state is StudentError) {
            return Center(child: Text('Error: ${state.errorMessage}'));
          }

          // 3. Handle the Loaded State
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
                      'Press + to add a student or refresh to load.',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                  ],
                ),
              );
            }

            // Switch between GridView and ListView based on _isGridView flag
            if (_isGridView) {
              return GridView.builder(
                padding: const EdgeInsets.all(8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,       // 2 columns
                  childAspectRatio: 0.85,  // height relative to width
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                ),
                itemCount: students.length,
                itemBuilder: (context, index) {
                  // gridView: true uses the card-style tile layout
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
              separatorBuilder: (context, index) {
                return const SizedBox(height:10);
              },
            );
          }

          // 4. Default fallback (e.g., StudentInitial state before loading starts)
          return const Center(
            child: Text('Press the refresh button to load students.'),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddOrEditStudent()),
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
