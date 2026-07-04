import 'package:flutter/widgets.dart';

/// Shared prototype state: bill status, notifications, saved properties.
class AppState extends ChangeNotifier {
  bool billPaid = false;
  bool notificationsRead = false;
  int activeUnit = 0;
  final Set<String> saved = {};

  /// The active unit is the single source of truth for "location" — no
  /// separate field to drift out of sync with the unit card the user is on.
  void setActiveUnit(int i) {
    if (activeUnit == i) return;
    activeUnit = i;
    notifyListeners();
  }

  int get unreadCount => notificationsRead ? 0 : 2;

  void payBill() {
    billPaid = true;
    notifyListeners();
  }

  void readNotifications() {
    notificationsRead = true;
    notifyListeners();
  }

  void toggleSaved(String id) {
    saved.contains(id) ? saved.remove(id) : saved.add(id);
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
