import 'package:flutter/material.dart';
import 'package:yingcang/widget/parent_widget.dart';
import 'data/user_settings_dao.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 初始化用户设置服务
  await UserSettingsService().init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Library Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const MainPage(),
    );
  }
}

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: LibraryPage());
  }
}
