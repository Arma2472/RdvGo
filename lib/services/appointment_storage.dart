import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/appointment.dart';

class AppointmentStorage {
  AppointmentStorage._();

  static final AppointmentStorage instance = AppointmentStorage._();
  static const String _storageKey = 'rdvgo_appointments_v1';

  late SharedPreferences _preferences;

  Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
  }

  List<Appointment> loadAll() {
    final raw = _preferences.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map(
            (item) => Appointment.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveAll(List<Appointment> appointments) async {
    final encoded = jsonEncode(
      appointments.map((appointment) => appointment.toJson()).toList(),
    );
    await _preferences.setString(_storageKey, encoded);
  }
}
