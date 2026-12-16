import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../config/supabase_config.dart';
import '../providers/rescue_controller.dart';
import 'chat_panel_widget.dart';

class RescuerScreen extends StatefulWidget {
  final RescueController controller;

  const RescuerScreen({super.key, required this.controller});

  @override
  State<RescuerScreen> createState() => _RescuerScreenState();
}

class _RescuerScreenState extends State<RescuerScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final isDark = c.themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('🚑 ${SupabaseConfig.rescuerName} · ${SupabaseConfig.rescuerAge}a'),
        actions: [
          IconButton(
            onPressed: c.toggleThemeMode,
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
          ),
          TextButton.icon(
            onPressed: c.confirmExitRole,
            icon: const Icon(Icons.exit_to_app),
            label: const Text('Salir'),
          ),
        ],
      ),
      body: Column(
        children: [
          if (c.rescuerEmergencyBanner)
            Container(
              width: double.infinity,
              color: Colors.red.shade900,
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.notification_important, color: Colors.white),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'ALERTA SONORA: ¡El andinista Alex Suárez requiere rescate inmediato!',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    onPressed: c.dismissRescuerBanner,
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _tabIndex == 0
                ? _buildMapAndWeatherTab(context, c)
                : ChatPanelWidget(controller: c),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.map), label: 'Mapa y Clima'),
          NavigationDestination(icon: Icon(Icons.chat), label: 'Chat Operativo'),
        ],
      ),
    );
  }

  Widget _buildMapAndWeatherTab(BuildContext context, RescueController c) {
    final loc = c.trackedClimber;
    final position = loc != null
        ? LatLng(loc.latitude, loc.longitude)
        : const LatLng(-0.1604, -78.5673);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(10),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Clima en punto del andinista',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        tooltip: 'Actualizar clima',
                        onPressed: c.fetchWeatherForClimber,
                        icon: const Icon(Icons.refresh),
                      ),
                    ],
                  ),
                  if (loc == null)
                    const Text('Esperando coordenadas del andinista...')
                  else if (c.isLoadingWeather)
                    const LinearProgressIndicator()
                  else if (c.weatherError != null)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            c.weatherError!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                        OutlinedButton(
                          onPressed: c.fetchWeatherForClimber,
                          child: const Text('Reintentar'),
                        ),
                      ],
                    )
                  else if (c.weatherInfo != null)
                    Text(
                      'Temperatura: ${c.weatherInfo!.temperature.toStringAsFixed(1)} °C  ·  '
                      'Viento: ${c.weatherInfo!.windSpeed.toStringAsFixed(1)} km/h',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: FlutterMap(
            options: MapOptions(
              initialCenter: position,
              initialZoom: 15.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}@2x.png',
                userAgentPackageName: 'ec.edu.epn.rescate.montana',
              ),
              if (loc != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: position,
                      width: 60,
                      height: 60,
                      child: Icon(
                        Icons.person_pin_circle,
                        size: 48,
                        color: loc.inEmergency ? Colors.red : Colors.blue.shade800,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}