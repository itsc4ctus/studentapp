import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:studentapp/screens/splashscreen/splashscreen.dart';
import 'package:studentapp/services/bloc/student_bloc.dart';
import 'package:studentapp/services/imagebloc/bloc/image_bloc.dart';
import 'package:studentapp/services/sql/database.dart';
import 'package:studentapp/services/todobloc/bloc/todo_bloc.dart';
import 'package:studentapp/theme/app_theme.dart';

// main() is async so we can await initDatabase() before the app starts
void main() async {
  // Required before calling any native plugin (like sqflite) before runApp()
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize the database once here — _db gets assigned before any widget uses it
  await initDatabase();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => StudentBloc()),
        BlocProvider(create: (context) => ImageBloc()),
        BlocProvider(create: (context) => TodoBloc()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Student App',
        // All theme config lives in lib/theme/app_theme.dart
        theme: AppTheme.light,
        home: const SplahScreen(),
      ),
    );
  }
}
