import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Import ให้ครบทั้ง 3 ตัว (เพิ่ม NoteRepository เข้ามาแล้ว)
import 'package:flutter_application_1/data/repositories/note_repository.dart';
import 'package:flutter_application_1/ui/home_page.dart';
import 'package:flutter_application_1/ui/state/note_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // 1. สร้าง Repository ก่อน
        Provider<NoteRepository>(
          create: (_) => NoteRepository(),
        ),
        
        // 2. สร้าง Store โดยดึง Repository มาใช้
        ChangeNotifierProvider<NoteStore>(
          create: (context) => NoteStore(context.read<NoteRepository>()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Flutter + SQLite Notes',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: const HomePage(),
      ),
    );
  }
}