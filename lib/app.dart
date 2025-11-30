import 'package:flutter/material.dart';
import 'modules_common/theme/app_theme.dart';
import 'modules_common/presentation/pages/main_page.dart';

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Local Lens',
      theme: AppTheme.light,
      home: const MainPage(),
    );
  }
}
