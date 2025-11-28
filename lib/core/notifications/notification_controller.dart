import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'notification_service.dart';

class NotificationSettings {
  const NotificationSettings({
    required this.enabled,
    required this.time,
  });

  final bool enabled;
  final TimeOfDay time;

  NotificationSettings copyWith({
    bool? enabled,
    TimeOfDay? time,
  }) {
    return NotificationSettings(
      enabled: enabled ?? this.enabled,
      time: time ?? this.time,
    );
  }
}

class NotificationController extends AsyncNotifier<NotificationSettings> {
  static const _enabledKey = 'daily_reminder_enabled';
  static const _hourKey = 'daily_reminder_hour';
  static const _minuteKey = 'daily_reminder_minute';

  final _storage = const FlutterSecureStorage();
  final _service = NotificationService();

  @override
  Future<NotificationSettings> build() async {
    final enabledValue = await _storage.read(key: _enabledKey);
    final hourValue = await _storage.read(key: _hourKey);
    final minuteValue = await _storage.read(key: _minuteKey);

    final enabled = enabledValue == 'true';
    final hour = int.tryParse(hourValue ?? '') ?? 18;
    final minute = int.tryParse(minuteValue ?? '') ?? 0;
    final time = TimeOfDay(hour: hour, minute: minute);

    if (enabled) {
      await _service.scheduleDaily(time: time);
    }

    return NotificationSettings(enabled: enabled, time: time);
  }

  Future<void> setEnabled(bool value) async {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }

    await _storage.write(key: _enabledKey, value: value.toString());
    if (value) {
      await _service.scheduleDaily(time: current.time);
    } else {
      await _service.cancelDaily();
    }

    state = AsyncValue.data(current.copyWith(enabled: value));
  }

  Future<void> setTime(TimeOfDay time) async {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }

    await _storage.write(key: _hourKey, value: time.hour.toString());
    await _storage.write(key: _minuteKey, value: time.minute.toString());

    if (current.enabled) {
      await _service.scheduleDaily(time: time);
    }

    state = AsyncValue.data(current.copyWith(time: time));
  }
}
