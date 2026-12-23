import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'reminder_planner.dart';

/// Affiche et programme les notifications locales.
class NotificationService {
  NotificationService(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;
  Future<void>? _initialization;

  /// Canal Android : l'utilisateur peut le régler dans les paramètres
  /// (son, vibration, ou le désactiver).
  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'expiry_reminders',
      'Rappels de péremption',
      channelDescription: 'Prévient quand un aliment va bientôt périmer.',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  /// Initialise une seule fois. [onTap] reçoit l'identifiant de l'aliment
  /// quand l'utilisateur touche une notification.
  Future<void> init({required void Function(String itemId) onTap}) =>
      _initialization ??= _initialize(onTap);

  Future<void> _initialize(void Function(String itemId) onTap) async {
    tz_data.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.UTC); // fuseau inconnu : on garde UTC
    }

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (response) {
        final itemId = response.payload;
        if (itemId != null && itemId.isNotEmpty) onTap(itemId);
      },
    );

    // L'app était fermée et a été ouverte en touchant une notification.
    final launch = await _plugin.getNotificationAppLaunchDetails();
    final itemId = launch?.notificationResponse?.payload;
    if ((launch?.didNotificationLaunchApp ?? false) && itemId != null) {
      onTap(itemId);
    }
  }

  /// Demande la permission (Android 13+). Renvoie `true` si accordée.
  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? true;
  }

  /// Remplace tous les rappels programmés par [reminders].
  Future<void> reschedule(List<PlannedReminder> reminders) async {
    await _plugin.cancelAll();
    for (final reminder in reminders) {
      await _plugin.zonedSchedule(
        id: reminder.id,
        title: reminder.title,
        body: reminder.body,
        scheduledDate: tz.TZDateTime.from(reminder.at, tz.local),
        notificationDetails: _details,
        // Pas besoin de la seconde près : pas de permission « alarme exacte ».
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: reminder.itemId,
      );
    }
  }

  /// Rappel de démonstration dans 10 secondes.
  Future<void> scheduleDemo({required String itemId, required String name}) =>
      _plugin.zonedSchedule(
        id: 999999,
        title: '🚨 Dernier jour pour $name',
        body: "À consommer aujourd'hui pour éviter le gaspillage.",
        scheduledDate: tz.TZDateTime.now(tz.local).add(const Duration(seconds: 10)),
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: itemId,
      );

  Future<void> cancelAll() => _plugin.cancelAll();
}