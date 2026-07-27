import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_parlog/theme/app_theme.dart';
import 'package:flutter_parlog/providers/rounds_provider.dart';
import 'package:flutter_parlog/services/database_service.dart';
import 'package:flutter_parlog/screens/main_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseService().init();
  runApp(const ParLogApp());
}

class ParLogApp extends StatelessWidget {
  const ParLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RoundsProvider()),
      ],
      child: MaterialApp(
        title: 'ParLog',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: const MainShell(),
      ),
    );
  }
}
