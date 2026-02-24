import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/note_provider.dart';
import 'screens/home_screen.dart';

// Replace the bracketed name/ID with your actual name and student id if required by instructor.
const STUDENT_NAME = 'Nguyễn Anh Đức';
const STUDENT_ID = '2351060431';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final provider = NoteProvider(prefs);
  await provider.loadNotes();

  runApp(ChangeNotifierProvider.value(
    value: provider,
    child: const MyApp(),
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final title = 'Smart Note - $STUDENT_NAME - $STUDENT_ID';
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Node',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: HomeScreen(studentNameLabel: title),
    );
  }
}
