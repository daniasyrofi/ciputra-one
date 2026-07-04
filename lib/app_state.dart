import 'package:flutter/widgets.dart';

import 'models.dart';

/// Shared prototype state: bill status, notifications, saved properties.
class AppState extends ChangeNotifier {
  bool billPaid = false;
  bool notificationsRead = false;

  /// Which township (location) is active, and which of ITS units. Units
  /// are scoped to a township — switching township always resets the unit
  /// to 0, so a unit from one location never leaks into another.
  int activeTownship = 0;
  int activeUnit = 0;
  final Set<String> saved = {};

  /// Facility bookings and maintenance reports the resident has filed,
  /// newest first. Prototype-local — reset on reload.
  final List<Booking> bookings = [];
  final List<Report> reports = [];
  int _seq = 0;

  /// Monotonic per-session sequence for human-readable reference codes.
  int nextSeq() => ++_seq;

  void addBooking(Booking booking) {
    bookings.insert(0, booking);
    notifyListeners();
  }

  void addReport(Report report) {
    reports.insert(0, report);
    notifyListeners();
  }

  void setActiveTownship(int i) {
    if (activeTownship == i) return;
    activeTownship = i;
    activeUnit = 0;
    notifyListeners();
  }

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
