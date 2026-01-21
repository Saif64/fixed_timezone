import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'services/time_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await TrueTime().init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fixed Timezone POC',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: TimeScreen(),
    );
  }
}
