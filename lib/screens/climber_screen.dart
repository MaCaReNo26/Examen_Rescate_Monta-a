import 'package:flutter/material.dart';
import '../config/supabase_config.dart';
import '../providers/rescue_controller.dart';
import 'chat_panel_widget.dart';

class ClimberScreen extends StatefulWidget {
  final RescueController controller;

  const ClimberScreen({super.key, required this.controller});

  @override
  State<ClimberScreen> createState() => _ClimberScreenState();
}

class _ClimberScreenState extends State<ClimberScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final isDark = c.themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('🧗 ${SupabaseConfig.climberName} · ${SupabaseConfig.climberAge}a'),
        actions: [
          IconButton(
            onPressed: c.toggleThemeMode,
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
          ),
          TextButton.icon(
            onPressed: c.onExitButtonPressed,
            icon: const Icon(Icons.exit_to_app),
            label: Text(
              c.canConfirmExit
                  ? 'Confirmar Salir'
                  : c.isExitWaiting
                      ? 'Espera ${c.exitWaitRemaining}s'
                      : 'Salir',
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (c.isExitWaiting || c.canConfirmExit)
            Container(
              width: double.infinity,
              color: Colors.amber.shade800,
              padding: const EdgeInsets.all(12),
              child: Text(
                c.canConfirmExit
                    ? '¿Realmente quieres salir? Recuerda que tu ubicación dejará de ser enviada y nadie sabrá de ti. Presiona "Confirmar Salir".'
                    : '¿Realmente quieres salir? Recuerda que tu ubicación dejará de ser enviada y nadie sabrá de ti. Espera ${c.exitWaitRemaining}s para confirmar.',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
          if (c.isFallCountdownActive)
            Container(
              width: double.infinity,
              color: Colors.red.shade900,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'POSIBLE CAÍDA DETECTADA',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Enviando alerta de emergencia en ${c.fallSecondsRemaining} segundos...',
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: c.confirmClimberIsFine,
                      child: const Text(
                        'ESTOY BIEN',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _tabIndex == 0
                ? _buildTelemetryTab(context, c)
                : ChatPanelWidget(controller: c),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.sensors), label: 'Telemetría'),
          NavigationDestination(icon: Icon(Icons.chat), label: 'Chat Rescate'),
        ],
      ),
    );
  }

  Widget _buildTelemetryTab(BuildContext context, RescueController c) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (c.locationPermissionError != null)
          Card(
            color: Colors.orange.withValues(alpha: 0.2),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  const Icon(Icons.location_off, size: 36, color: Colors.orange),
                  const SizedBox(height: 8),
                  Text(c.locationPermissionError!, textAlign: TextAlign.center),
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: c.retryLocationPermission,
                    child: const Text('Conceder / Reintentar Ubicación'),
                  ),
                ],
              ),
            ),
          ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text(
                  'Acelerómetro en Tiempo Real',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  '${c.currentAcceleration.toStringAsFixed(2)} m/s²',
                  style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                Chip(
                  label: Text(
                    c.isSimulatedAccel ? 'Lectura: SIMULADA' : 'Lectura: SENSOR REAL',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.gps_fixed),
            title: const Text('Seguimiento GPS (Cada 15 segundos)'),
            subtitle: Text(
              c.climberGps == null
                  ? 'Esperando señal GPS...'
                  : 'Lat: ${c.climberGps!.latitude.toStringAsFixed(5)} · '
                      'Lon: ${c.climberGps!.longitude.toStringAsFixed(5)} · '
                      'Alt: ${c.climberGps!.altitude.toStringAsFixed(0)} m',
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.deepOrange,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
          ),
          onPressed: () => c.triggerPossibleFall(simulated: true),
          icon: const Icon(Icons.warning_amber),
          label: const Text('Simular Caída'),
        ),
      ],
    );
  }
}