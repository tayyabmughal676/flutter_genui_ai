import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:gemini_ui/screens/main_screen.dart';
import 'package:genui/genui.dart';
import 'package:logging/logging.dart';
import 'firebase_options.dart';

final logger = configureGenUiLogging(level: Level.ALL);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  logger.onRecord.listen((record) {
    debugPrint('${record.loggerName}: ${record.message}');
  });

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Riddle Master AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
      ),
      home: const MyHomePage(title: '✨ Riddle Master'),
    );
  }
}
