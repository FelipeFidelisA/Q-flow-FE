import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/queue_provider.dart';
import 'screens/entry_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/triage_queue_screen.dart';
import 'screens/queue_screen.dart';
import 'screens/tv_dashboard_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => QueueProvider(),
      child: MaterialApp(
        title: 'Q-Flow Emergência',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
          useMaterial3: true,
        ),
        initialRoute: '/login',
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/entry': (context) => const EntryScreen(),
          '/triage-queue': (context) => const TriageQueueScreen(),
          '/queue': (context) => const QueueScreen(),
          '/tv-dashboard': (context) => const TvDashboardScreen(tenantId: 1),
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
