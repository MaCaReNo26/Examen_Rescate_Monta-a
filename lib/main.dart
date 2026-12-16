import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'models/rescue_models.dart';
import 'providers/rescue_controller.dart';
import 'screens/climber_screen.dart';
import 'screens/rescuer_screen.dart';
import 'screens/role_selection_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Supabase.initialize(
      url: SupabaseConfig.supabaseUrl,
      anonKey: SupabaseConfig.supabaseAnonKey,
    ).timeout(const Duration(seconds: 6));
  } catch (e) {
    debugPrint('Error inicializando Supabase: $e');
  }
  runApp(const RescateMontanaApp());
}

class RescateMontanaApp extends StatefulWidget {
  const RescateMontanaApp({super.key});

  @override
  State<RescateMontanaApp> createState() => _RescateMontanaAppState();
}

class _RescateMontanaAppState extends State<RescateMontanaApp> {
  final RescueController _controller = RescueController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _seedColorForRole(UserRole role) {
    switch (role) {
      case UserRole.climber:
        return const Color(0xFF1565C0);
      case UserRole.rescuer:
        return const Color(0xFFC62828);
      case UserRole.none:
        return const Color(0xFF2E7D32);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final seed = _seedColorForRole(_controller.currentRole);

        return MaterialApp(
          title: 'Rescate en Montaña',
          debugShowCheckedModeBanner: false,
          themeMode: _controller.themeMode,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorSchemeSeed: seed,
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorSchemeSeed: seed,
          ),
          home: _buildCurrentScreen(),
        );
      },
    );
  }

  Widget _buildCurrentScreen() {
    switch (_controller.currentRole) {
      case UserRole.climber:
        return ClimberScreen(controller: _controller);
      case UserRole.rescuer:
        return RescuerScreen(controller: _controller);
      case UserRole.none:
        return RoleSelectionScreen(controller: _controller);
    }
  }
}