import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/services/app_state.dart';
import 'features/auth/login_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/screening/screening_flow_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const RongChokhApp(),
    ),
  );
}

class RongChokhApp extends StatelessWidget {
  const RongChokhApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RongChokh',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Times New Roman ',
        colorSchemeSeed: const Color(0xFF0D47A1), // High-contrast Blue (CVD-safe)
      ),
      home: Consumer<AppState>(
        builder: (context, state, _) {
          if (state.isLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (state.currentUser == null) {
            return const LoginScreen();
          }
          // Step 2: New users automatically go to Authorized Color Blind Screening
          if (state.currentUser!.isNewUser) {
            return const ScreeningFlowScreen();
          }
          // Step 5: Returning / calibrated users enter Core Features Dashboard
          return const DashboardScreen();
        },
      ),
    );
  }
}
