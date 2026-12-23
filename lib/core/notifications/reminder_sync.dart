import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/food/data/food_providers.dart';
import '../../features/food/domain/food_item.dart';
import '../router/app_router.dart';
import '../router/routes.dart';
import 'notification_service.dart';
import 'reminder_planner.dart';

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(FlutterLocalNotificationsPlugin()),
);

/// Reprogramme les rappels à chaque changement du frigo.
/// Actif tant que l'utilisateur est dans l'app (connecté) ;
/// les rappels sont effacés à la déconnexion.
final reminderSyncProvider = Provider.autoDispose<void>((ref) {
  final service = ref.watch(notificationServiceProvider);
  final router = ref.watch(routerProvider);
  Timer? debounce;
  var permissionAsked = false;

  Future<void> sync(List<FoodItem> items) async {
    await service.init(onTap: (itemId) => router.push(Routes.food(itemId)));
    if (!permissionAsked) {
      permissionAsked = true;
      await service.requestPermission();
    }
    await service.reschedule(planReminders(items));
  }

  ref.listen(
    foodItemsProvider,
    (_, next) {
      if (next case AsyncData(:final value)) {
        // Regroupe les changements rapprochés (ex. 9 aliments d'un ticket).
        debounce?.cancel();
        debounce = Timer(const Duration(seconds: 2), () => sync(value));
      }
    },
    fireImmediately: true,
  );

  ref.onDispose(() {
    debounce?.cancel();
    unawaited(service.cancelAll());
  });
});