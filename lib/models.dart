import 'package:heroicons/heroicons.dart';

/// A resident-bookable facility session, stored in [AppState.bookings].
class Booking {
  const Booking({
    required this.id,
    required this.facility,
    required this.image,
    required this.date,
    required this.slot,
    required this.guests,
    required this.unit,
  });

  final String id;
  final String facility;
  final String image;
  final DateTime date;
  final String slot;
  final int guests;
  final String unit;
}

/// A maintenance/issue report. Research (resident complaint apps) stresses
/// visible, staged status tracking — hence the [ReportStatus] ladder.
enum ReportStatus { submitted, inReview, assigned, resolved }

extension ReportStatusInfo on ReportStatus {
  String get label => switch (this) {
        ReportStatus.submitted => 'Submitted',
        ReportStatus.inReview => 'In Review',
        ReportStatus.assigned => 'Assigned',
        ReportStatus.resolved => 'Resolved',
      };

  String get caption => switch (this) {
        ReportStatus.submitted => 'We received your report.',
        ReportStatus.inReview => 'Estate management is reviewing it.',
        ReportStatus.assigned => 'A technician has been assigned.',
        ReportStatus.resolved => 'The issue has been resolved.',
      };
}

enum ReportPriority { low, normal, urgent }

extension ReportPriorityInfo on ReportPriority {
  String get label => switch (this) {
        ReportPriority.low => 'Low',
        ReportPriority.normal => 'Normal',
        ReportPriority.urgent => 'Urgent',
      };
}

/// One of the small set of major report categories. Research: collapse long
/// issue dropdowns into a handful of touch-friendly categories.
class ReportCategory {
  const ReportCategory(this.icon, this.label);
  final HeroIcons icon;
  final String label;
}

const reportCategories = [
  ReportCategory(HeroIcons.wrench, 'Plumbing & Leaks'),
  ReportCategory(HeroIcons.bolt, 'Electrical'),
  ReportCategory(HeroIcons.trash, 'Cleanliness'),
  ReportCategory(HeroIcons.shieldCheck, 'Security & Safety'),
  ReportCategory(HeroIcons.buildingOffice2, 'Facility Damage'),
  ReportCategory(HeroIcons.ellipsisHorizontal, 'Other'),
];

class Report {
  Report({
    required this.id,
    required this.category,
    required this.description,
    required this.location,
    required this.priority,
    required this.photoCount,
    required this.filedAt,
    this.status = ReportStatus.submitted,
  });

  final String id;
  final ReportCategory category;
  final String description;
  final String location;
  final ReportPriority priority;
  final int photoCount;
  final DateTime filedAt;
  ReportStatus status;
}
