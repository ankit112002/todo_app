import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:todoapp/auth.dart';
import 'package:todoapp/notes.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: "https://wvtqpwxlrbzpatxjtvaq.supabase.co", anonKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Ind2dHFwd3hscmJ6cGF0eGp0dmFxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTkyMjYyODMsImV4cCI6MjA3NDgwMjI4M30.rHjjzoaw2abyUyB5Fs-0_XweiW0LJZzu3Y2_aGNQFz8");
  runApp(const MyApp());
}
final supabase=Supabase.instance.client;
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: supabase.auth.currentUser==null ? AuthScreen() : NotesScreen(),
    );
  }
}

