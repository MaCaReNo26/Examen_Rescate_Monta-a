import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/rescue_models.dart';

class SupabaseService {
  SupabaseClient get _client => Supabase.instance.client;

  Future<void> upsertClimberLocation({
    required double latitude,
    required double longitude,
    required double altitude,
    required bool isActive,
    required bool inEmergency,
  }) async {
    await _client.from('rescue_locations').upsert({
      'id': SupabaseConfig.climberId,
      'climber_name': SupabaseConfig.climberName,
      'latitude': latitude,
      'longitude': longitude,
      'altitude': altitude,
      'is_active': isActive,
      'in_emergency': inEmergency,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  Future<void> setClimberOffline() async {
    await _client.from('rescue_locations').update({
      'is_active': false,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', SupabaseConfig.climberId);
  }

  Stream<ClimberLocation?> watchClimberLocation() {
    return _client
        .from('rescue_locations')
        .stream(primaryKey: ['id'])
        .eq('id', SupabaseConfig.climberId)
        .map((rows) {
          if (rows.isEmpty) return null;
          return ClimberLocation.fromJson(rows.first);
        });
  }

  Stream<List<ChatMessage>> watchMessages() {
    return _client
        .from('rescue_messages')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: true)
        .map((rows) => rows.map((r) => ChatMessage.fromJson(r)).toList());
  }

  Future<void> sendMessage({
    required String senderRole,
    required String senderName,
    required String content,
    bool isAlert = false,
  }) async {
    await _client.from('rescue_messages').insert({
      'sender_role': senderRole,
      'sender_name': senderName,
      'content': content,
      'is_alert': isAlert,
    });
  }
}