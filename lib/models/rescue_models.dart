enum UserRole { none, climber, rescuer }

class ClimberLocation {
  final String id;
  final String climberName;
  final double latitude;
  final double longitude;
  final double altitude;
  final bool isActive;
  final bool inEmergency;
  final DateTime updatedAt;

  const ClimberLocation({
    required this.id,
    required this.climberName,
    required this.latitude,
    required this.longitude,
    required this.altitude,
    required this.isActive,
    required this.inEmergency,
    required this.updatedAt,
  });

  factory ClimberLocation.fromJson(Map<String, dynamic> json) {
    return ClimberLocation(
      id: json['id'] as String,
      climberName: json['climber_name'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      altitude: (json['altitude'] as num?)?.toDouble() ?? 0.0,
      isActive: json['is_active'] as bool? ?? true,
      inEmergency: json['in_emergency'] as bool? ?? false,
      updatedAt: DateTime.parse(json['updated_at'] as String).toLocal(),
    );
  }
}

class ChatMessage {
  final int? id;
  final String senderRole;
  final String senderName;
  final String content;
  final bool isAlert;
  final DateTime createdAt;

  const ChatMessage({
    this.id,
    required this.senderRole,
    required this.senderName,
    required this.content,
    required this.isAlert,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: (json['id'] as num?)?.toInt(),
      senderRole: json['sender_role'] as String,
      senderName: json['sender_name'] as String,
      content: json['content'] as String,
      isAlert: json['is_alert'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    );
  }
}

class WeatherInfo {
  final double temperature;
  final double windSpeed;

  const WeatherInfo({
    required this.temperature,
    required this.windSpeed,
  });

  factory WeatherInfo.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    return WeatherInfo(
      temperature: (current['temperature_2m'] as num).toDouble(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
    );
  }
}