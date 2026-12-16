import 'dart:async';
import 'dart:math';
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';

class GpsPoint {
  final double latitude;
  final double longitude;
  final double altitude;

  const GpsPoint({
    required this.latitude,
    required this.longitude,
    required this.altitude,
  });
}

class SensorGpsService {
  Future<GpsPoint> getCurrentPosition() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      throw Exception('El GPS está desactivado. Actívalo para compartir tu ubicación con rescate.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception(
          'Permiso de ubicación denegado. Es indispensable para que el equipo de rescate pueda localizarte en la montaña.',
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Permiso de ubicación bloqueado permanentemente. Habilítalo en los Ajustes del teléfono para tu seguridad.',
      );
    }

    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 12),
      ),
    );

    return GpsPoint(
      latitude: pos.latitude,
      longitude: pos.longitude,
      altitude: pos.altitude,
    );
  }

  Stream<double> accelerationMagnitudeStream() {
    return accelerometerEventStream().map((event) {
      return sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
    });
  }
}