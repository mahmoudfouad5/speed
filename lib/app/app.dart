import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/speed_tracking/presentation/screens/dashboard_page.dart';
import 'theme/app_theme.dart';
import 'theme/theme_mode_controller.dart';

class SpeedApp extends ConsumerWidget {
  const SpeedApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp(
      title: 'Velocity One',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: const DashboardPage(),
    );
  }
}
