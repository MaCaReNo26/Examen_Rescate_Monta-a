import 'package:flutter/material.dart';
import '../config/supabase_config.dart';
import '../models/rescue_models.dart';
import '../providers/rescue_controller.dart';

class RoleSelectionScreen extends StatelessWidget {
  final RescueController controller;

  const RoleSelectionScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final isDark = controller.themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rescate en Montaña · Ecuador'),
        actions: [
          IconButton(
            tooltip: 'Cambiar modo claro/oscuro',
            onPressed: controller.toggleThemeMode,
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Selecciona tu perfil operativo',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 68,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF1565C0),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => controller.enterRole(UserRole.climber),
                  child: const Text(
                    '🧗 Entrar como andinista',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Perfil: ${SupabaseConfig.climberName} (${SupabaseConfig.climberAge} años)',
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 68,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFC62828),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => controller.enterRole(UserRole.rescuer),
                  child: const Text(
                    '🚑 Entrar como rescatista',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Perfil: ${SupabaseConfig.rescuerName} (${SupabaseConfig.rescuerAge} años)',
              ),
            ],
          ),
        ),
      ),
    );
  }
}