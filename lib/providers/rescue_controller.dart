import 'dart:async';
import 'package:flutter/material.dart';
import '../config/supabase_config.dart';
import '../logic/fall_detector_engine.dart';
import '../models/rescue_models.dart';
import '../services/alarm_sound_service.dart';
import '../services/sensor_gps_service.dart';
import '../services/supabase_service.dart';
import '../services/weather_service.dart';

class RescueController extends ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  final SensorGpsService _sensorGpsService = SensorGpsService();
  final WeatherService _weatherService = WeatherService();
  final FallDetectorEngine _fallEngine = FallDetectorEngine();
  final AlarmSoundService _alarmService = AlarmSoundService();

  UserRole currentRole = UserRole.none;
  ThemeMode themeMode = ThemeMode.light;

  double currentAcceleration = 9.8;
  bool isSimulatedAccel = false;
  bool sensorAvailable = true;

  GpsPoint? climberGps;
  String? locationPermissionError;

  bool isFallCountdownActive = false;
  int fallSecondsRemaining = 20;
  Timer? _fallTimer;

  bool isExitWaiting = false;
  int exitWaitRemaining = 0;
  bool canConfirmExit = false;
  Timer? _exitTimer;

  Timer? _gpsPeriodicTimer;
  StreamSubscription<double>? _accelSubscription;
  StreamSubscription<ClimberLocation?>? _locationSubscription;
  StreamSubscription<List<ChatMessage>>? _messagesSubscription;

  ClimberLocation? trackedClimber;
  List<ChatMessage> messages = [];

  WeatherInfo? weatherInfo;
  bool isLoadingWeather = false;
  String? weatherError;
  bool rescuerEmergencyBanner = false;
  DateTime? _lastEmergencyAlertShown;

  void toggleThemeMode() {
    themeMode = themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void enterRole(UserRole role) {
    _cleanupSession();
    currentRole = role;
    _subscribeMessages();

    if (role == UserRole.climber) {
      _startClimberMonitoring();
    } else if (role == UserRole.rescuer) {
      _startRescuerMonitoring();
    }
    notifyListeners();
  }

  void onExitButtonPressed() {
    if (!isExitWaiting && !canConfirmExit) {
      isExitWaiting = true;
      exitWaitRemaining = 30;
      notifyListeners();

      _exitTimer?.cancel();
      _exitTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        exitWaitRemaining--;
        if (exitWaitRemaining <= 0) {
          timer.cancel();
          isExitWaiting = false;
          canConfirmExit = true;
        }
        notifyListeners();
      });
    } else if (canConfirmExit) {
      confirmExitRole();
    }
  }

  Future<void> confirmExitRole() async {
    if (currentRole == UserRole.climber) {
      try {
        await _supabaseService.setClimberOffline();
      } catch (_) {}
    }
    _cleanupSession();
    currentRole = UserRole.none;
    notifyListeners();
  }

  void _startClimberMonitoring() {
    isSimulatedAccel = false;
    sensorAvailable = true;
    _fallEngine.reset();

    _accelSubscription = _sensorGpsService.accelerationMagnitudeStream().listen(
      (mag) {
        isSimulatedAccel = false;
        currentAcceleration = mag;
        if (!isFallCountdownActive && _fallEngine.processAcceleration(mag)) {
          triggerPossibleFall(simulated: false);
        }
        notifyListeners();
      },
      onError: (_) {
        sensorAvailable = false;
        isSimulatedAccel = true;
        notifyListeners();
      },
    );

    _sendClimberPositionOnce();
    _gpsPeriodicTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      _sendClimberPositionOnce();
    });
  }

  Future<void> _sendClimberPositionOnce() async {
    try {
      final point = await _sensorGpsService.getCurrentPosition();
      climberGps = point;
      locationPermissionError = null;
      await _supabaseService.upsertClimberLocation(
        latitude: point.latitude,
        longitude: point.longitude,
        altitude: point.altitude,
        isActive: true,
        inEmergency: false,
      );
    } catch (e) {
      locationPermissionError = e.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  Future<void> retryLocationPermission() async {
    await _sendClimberPositionOnce();
  }

  void triggerPossibleFall({required bool simulated}) {
    if (isFallCountdownActive) return;
    if (simulated) {
      isSimulatedAccel = true;
      currentAcceleration = 26.4;
    }
    isFallCountdownActive = true;
    fallSecondsRemaining = 20;
    notifyListeners();

    _fallTimer?.cancel();
    _fallTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      fallSecondsRemaining--;
      if (fallSecondsRemaining <= 0) {
        timer.cancel();
        isFallCountdownActive = false;
        await _handleNoResponseEmergency();
      }
      notifyListeners();
    });
  }

  Future<void> confirmClimberIsFine() async {
    _fallTimer?.cancel();
    isFallCountdownActive = false;
    isSimulatedAccel = false;
    currentAcceleration = 9.8;
    notifyListeners();

    await _supabaseService.sendMessage(
      senderRole: 'system',
      senderName: 'Sistema',
      content: 'El andinista ${SupabaseConfig.climberName} está bien',
      isAlert: false,
    );
  }

  Future<void> _handleNoResponseEmergency() async {
    GpsPoint? finalPoint = climberGps;
    try {
      finalPoint = await _sensorGpsService.getCurrentPosition();
      climberGps = finalPoint;
    } catch (_) {}

    final lat = finalPoint?.latitude ?? -0.1604;
    final lon = finalPoint?.longitude ?? -78.5673;
    final alt = finalPoint?.altitude ?? 4696.0;

    await _supabaseService.upsertClimberLocation(
      latitude: lat,
      longitude: lon,
      altitude: alt,
      isActive: true,
      inEmergency: true,
    );

    await _supabaseService.sendMessage(
      senderRole: 'system',
      senderName: 'Sistema',
      content:
          'El andinista ${SupabaseConfig.climberName} está en alerta, su ubicación es: ${lat.toStringAsFixed(5)}, ${lon.toStringAsFixed(5)}',
      isAlert: true,
    );
  }

  void _startRescuerMonitoring() {
    _locationSubscription = _supabaseService.watchClimberLocation().listen((loc) {
      final firstLoad = trackedClimber == null && loc != null;
      trackedClimber = loc;
      if (firstLoad) {
        fetchWeatherForClimber();
      }
      notifyListeners();
    });
  }

  Future<void> fetchWeatherForClimber() async {
    if (trackedClimber == null) return;
    isLoadingWeather = true;
    weatherError = null;
    notifyListeners();

    try {
      weatherInfo = await _weatherService.fetchWeather(
        latitude: trackedClimber!.latitude,
        longitude: trackedClimber!.longitude,
      );
    } catch (e) {
      weatherError = 'No se pudo obtener el clima en esa ubicación';
    } finally {
      isLoadingWeather = false;
      notifyListeners();
    }
  }

  void _subscribeMessages() {
    _messagesSubscription = _supabaseService.watchMessages().listen((list) {
      messages = list;
      if (currentRole == UserRole.rescuer && list.isNotEmpty) {
        final lastMsg = list.last;
        if (lastMsg.isAlert &&
            (_lastEmergencyAlertShown == null ||
                lastMsg.createdAt.isAfter(_lastEmergencyAlertShown!))) {
          _lastEmergencyAlertShown = lastMsg.createdAt;
          rescuerEmergencyBanner = true;
          _alarmService.playEmergencyAlarm();
        }
      }
      notifyListeners();
    });
  }

  void dismissRescuerBanner() {
    rescuerEmergencyBanner = false;
    notifyListeners();
  }

  Future<void> sendChatMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final roleStr = currentRole == UserRole.climber ? 'climber' : 'rescuer';
    final nameStr = currentRole == UserRole.climber
        ? '${SupabaseConfig.climberName} (${SupabaseConfig.climberAge} años)'
        : '${SupabaseConfig.rescuerName} (${SupabaseConfig.rescuerAge} años)';

    await _supabaseService.sendMessage(
      senderRole: roleStr,
      senderName: nameStr,
      content: trimmed,
      isAlert: false,
    );
  }

  void _cleanupSession() {
    _accelSubscription?.cancel();
    _accelSubscription = null;
    _gpsPeriodicTimer?.cancel();
    _gpsPeriodicTimer = null;
    _fallTimer?.cancel();
    _fallTimer = null;
    _exitTimer?.cancel();
    _exitTimer = null;
    _locationSubscription?.cancel();
    _locationSubscription = null;
    _messagesSubscription?.cancel();
    _messagesSubscription = null;

    isFallCountdownActive = false;
    isExitWaiting = false;
    canConfirmExit = false;
    rescuerEmergencyBanner = false;
  }

  @override
  void dispose() {
    _cleanupSession();
    _alarmService.dispose();
    super.dispose();
  }
}