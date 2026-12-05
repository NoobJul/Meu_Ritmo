import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Fachada para notificações locais e lembretes recorrentes.
/// MELHORIA FUTURA: persistir IDs, permitir cancelar lembretes individualmente
/// e separar implementações Android/Web para refletir limites de cada sistema.
class NotificationService {
  NotificationService._();

  static final instance = NotificationService._();
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('America/Sao_Paulo'));
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    try {
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (error) {
      debugPrint('Notificações indisponíveis: $error');
    }
  }

  Future<bool> requestPermission() async {
    await initialize();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? true;
  }

  Future<void> showTest() async {
    await initialize();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'routine_reminders',
        'Lembretes da rotina',
        channelDescription: 'Avisos das atividades programadas',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    await _plugin.show(
      id: 1000,
      title: 'Lembrete de teste',
      body: 'As notificações do Meu Ritmo estão funcionando.',
      notificationDetails: details,
    );
  }

  Future<void> scheduleDaily({
    required int id,
    required String title,
    required int hour,
    required int minute,
  }) async {
    await initialize();
    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    await _plugin.zonedSchedule(
      id: id,
      title: 'Próxima atividade',
      body:
          '$title às ${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}',
      scheduledDate: scheduled,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'routine_reminders',
          'Lembretes da rotina',
          channelDescription: 'Avisos das atividades programadas',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}
