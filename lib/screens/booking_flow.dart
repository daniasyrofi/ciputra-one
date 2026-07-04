import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/category_grid.dart' show facilityHeroTag;
import '../widgets/flow_ui.dart';
import '../widgets/hero_morph.dart';
import '../widgets/hero_unit_card.dart';
import '../widgets/morph_page_route.dart';
import '../widgets/reveal_image.dart';
import '../widgets/staggered_reveal.dart';

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _fmtDate(DateTime d) =>
    '${_weekdays[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}';

const _slots = [
  '08:00–10:00',
  '10:00–12:00',
  '13:00–15:00',
  '15:00–17:00',
  '17:00–19:00',
  '19:00–21:00',
];

/// Booking metadata derived from a facility's name; the category feed only
/// carries title/subtitle/image, so richer booking context is inferred here.
typedef _Meta = ({
  String capacity,
  List<String> amenities,
  String about,
  bool bookable,
});

_Meta _metaFor(String name) {
  final n = name.toLowerCase();
  if (n.contains('pool') || n.contains('swim')) {
    return (
      capacity: 'Up to 8 lanes',
      amenities: ['Lap lanes', 'Sun deck', 'Shower & lockers', 'Lifeguard'],
      about:
          'A resort-style pool for residents. Book a lane for lap swimming '
          'or a poolside cabana for the family.',
      bookable: true,
    );
  }
  if (n.contains('gym') || n.contains('fitness')) {
    return (
      capacity: 'Small-group class',
      amenities: ['Cardio & weights', 'Group class', 'Towels', 'Lockers'],
      about:
          'Reserve a spot in a guided small-group class or a private training '
          'slot at the fitness center.',
      bookable: true,
    );
  }
  if (n.contains('hall') || n.contains('function') || n.contains('community')) {
    return (
      capacity: 'Up to 80 people',
      amenities: ['Sound system', 'Projector', 'Catering-ready', 'Parking'],
      about:
          'A versatile event space for gatherings, birthdays, and community '
          'events. Reserve a half-day or full-day block.',
      bookable: true,
    );
  }
  if (n.contains('court') ||
      n.contains('tennis') ||
      n.contains('badminton') ||
      n.contains('sport')) {
    return (
      capacity: 'Up to 4 players',
      amenities: [
        'Pro flooring',
        'Net & lighting',
        'Equipment rental',
        'Seating',
      ],
      about:
          'Book a court for a match or practice session. Evening slots include '
          'court lighting.',
      bookable: true,
    );
  }
  if (n.contains('amphitheater') || n.contains('amphitheatre')) {
    return (
      capacity: 'Up to 150 seats',
      amenities: [
        'Open-air stage',
        'Terraced seating',
        'Stage lighting',
        'Power',
      ],
      about:
          'An open-air venue for performances and community events. Reserve the '
          'stage for a scheduled program.',
      bookable: true,
    );
  }
  return (
    capacity: 'Open access',
    amenities: ['Open to residents', 'No booking needed'],
    about:
        'This facility is open to all residents during operating hours, no '
        'reservation required.',
    bookable: false,
  );
}

Future<void> openBookingFlow(
  BuildContext context, {
  required String facility,
  required String image,
  required String subtitle,
}) {
  return Navigator.of(context).push(
    MorphPageRoute(
      builder: (_) => _FacilityDetailScreen(
        facility: facility,
        image: image,
        subtitle: subtitle,
      ),
    ),
  );
}

class _FacilityDetailScreen extends StatefulWidget {
  const _FacilityDetailScreen({
    required this.facility,
    required this.image,
    required this.subtitle,
  });

  final String facility;
  final String image;
  final String subtitle;

  @override
  State<_FacilityDetailScreen> createState() => _FacilityDetailScreenState();
}

class _FacilityDetailScreenState extends State<_FacilityDetailScreen>
    with SingleTickerProviderStateMixin, RouteEntranceReveal {
  // Reference pacing: a short stillness after the hero lands, then the
  // sections materialize in unhurried beats.
  @override
  Duration get revealDelay => const Duration(milliseconds: 220);

  @override
  Duration get revealDuration => const Duration(milliseconds: 950);

  @override
  Widget build(BuildContext context) {
    final meta = _metaFor(widget.facility);

    // Grouped into sections (not one item per line) so the stagger reads
    // as a handful of deliberate beats, matching how Wise/Airbnb reveal
    // detail content, rather than a flood of individually-timed rows.
    final sections = [
      Text(widget.facility, style: AppText.title2Em),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const HeroIcon(HeroIcons.clock, size: 16, color: AppColors.gray),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  widget.subtitle,
                  style: AppText.footnote.copyWith(color: AppColors.gray),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const HeroIcon(
                HeroIcons.userGroup,
                size: 16,
                color: AppColors.gray,
              ),
              const SizedBox(width: 6),
              Text(
                meta.capacity,
                style: AppText.footnote.copyWith(color: AppColors.gray),
              ),
            ],
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('About', style: AppText.headline),
          const SizedBox(height: 6),
          Text(
            meta.about,
            style: AppText.subhead.copyWith(color: AppColors.gray),
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("What's included", style: AppText.headline),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in meta.amenities)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Text(a, style: AppText.footnote),
                ),
            ],
          ),
        ],
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Stack(
              children: [
                SizedBox(
                  height: 260,
                  width: double.infinity,
                  child: HeroMorph(
                    tag: facilityHeroTag(widget.facility),
                    child: RevealImage(widget.image),
                  ),
                ),
                Positioned(
                  top: MediaQuery.of(context).padding.top + 8,
                  left: 12,
                  child: const _CircleButton(icon: HeroIcons.chevronLeft),
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: StaggeredReveal(
                animation: revealController,
                spacing: 20,
                // Materialize almost in place: crisp beats, soft blur
                // sharpening, barely any travel.
                itemFraction: 0.5,
                slideDistance: 10,
                blurSigma: 6,
                children: sections,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: FlowBottomBar(
        child: meta.bookable
            ? Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Free', style: AppText.headline),
                      Text(
                        'Resident booking',
                        style: AppText.caption1.copyWith(color: AppColors.gray),
                      ),
                    ],
                  ),
                  const Spacer(),
                  SizedBox(
                    width: 180,
                    height: 48,
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).push(
                        MorphPageRoute(
                          builder: (_) => _BookingScreen(
                            facility: widget.facility,
                            image: widget.image,
                          ),
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.teal,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        'Book Now',
                        style: AppText.headline.copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              )
            : Row(
                children: [
                  const HeroIcon(
                    HeroIcons.checkCircle,
                    style: HeroIconStyle.solid,
                    size: 20,
                    color: AppColors.green,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Open to residents, no booking needed',
                      style: AppText.footnote.copyWith(color: AppColors.gray),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _BookingScreen extends StatefulWidget {
  const _BookingScreen({required this.facility, required this.image});

  final String facility;
  final String image;

  @override
  State<_BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<_BookingScreen> {
  final _controller = PageController();
  int _step = 0; // 0 schedule, 1 review, 2 success

  late final List<DateTime> _dates;
  int _dateIndex = 0;
  int? _slotIndex;
  int _guests = 2;
  Booking? _booking;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _dates = List.generate(
      14,
      (i) => DateTime(today.year, today.month, today.day + i),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _slotBooked(int slot) => (_dates[_dateIndex].day + slot) % 4 == 0;
  int get _popularSlot => 3;

  void _goTo(int step) {
    setState(() => _step = step);
    _controller.animateToPage(
      step,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _confirm() {
    final state = AppScope.of(context);
    final unit = activeUnitOf(state);
    final booking = Booking(
      id: 'BK-${_stamp()}-${state.nextSeq().toString().padLeft(3, '0')}',
      facility: widget.facility,
      image: widget.image,
      date: _dates[_dateIndex],
      slot: _slots[_slotIndex!],
      guests: _guests,
      unit: unit.subtitle,
    );
    state.addBooking(booking);
    setState(() => _booking = booking);
    _goTo(2);
  }

  String _stamp() {
    final d = DateTime.now();
    return '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _step == 2
          ? null
          : AppBar(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
              elevation: 0,
              scrolledUnderElevation: 0,
              leading: IconButton(
                icon: const HeroIcon(HeroIcons.chevronLeft, size: 22),
                onPressed: () =>
                    _step == 0 ? Navigator.pop(context) : _goTo(_step - 1),
              ),
              title: FlowStepBar(
                step: _step,
                labels: const ['Schedule', 'Review'],
              ),
              centerTitle: true,
            ),
      body: PageView(
        controller: _controller,
        physics: const NeverScrollableScrollPhysics(),
        children: [_scheduleStep(), _reviewStep(), _successStep()],
      ),
    );
  }

  Widget _scheduleStep() {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              Text('Select date', style: AppText.headline),
              const SizedBox(height: 12),
              SizedBox(
                height: 76,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _dates.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final d = _dates[i];
                    final active = i == _dateIndex;
                    return GestureDetector(
                      onTap: () => setState(() => _dateIndex = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 58,
                        decoration: BoxDecoration(
                          color: active ? AppColors.teal : AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: active ? AppColors.teal : AppColors.line,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              i == 0 ? 'Today' : _weekdays[d.weekday - 1],
                              style: AppText.caption2.copyWith(
                                color: active ? Colors.white70 : AppColors.gray,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${d.day}',
                              style: AppText.title3Em.copyWith(
                                color: active ? Colors.white : AppColors.ink,
                              ),
                            ),
                            Text(
                              _months[d.month - 1],
                              style: AppText.caption2.copyWith(
                                color: active ? Colors.white70 : AppColors.gray,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              Text('Select time', style: AppText.headline),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 10,
                children: [
                  for (var i = 0; i < _slots.length; i++) _slotChip(i),
                ],
              ),
              const SizedBox(height: 24),
              Text('Guests', style: AppText.headline),
              const SizedBox(height: 12),
              _GuestStepper(
                value: _guests,
                onChanged: (v) => setState(() => _guests = v),
              ),
            ],
          ),
        ),
        FlowBottomBar(
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: _slotIndex == null ? null : () => _goTo(1),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.teal,
                disabledBackgroundColor: AppColors.line,
                shape: const StadiumBorder(),
              ),
              child: Text(
                'Continue',
                style: AppText.headline.copyWith(color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _slotChip(int i) {
    final booked = _slotBooked(i);
    final active = i == _slotIndex;
    final popular = i == _popularSlot && !booked;
    return GestureDetector(
      onTap: booked ? null : () => setState(() => _slotIndex = i),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: active
              ? AppColors.teal
              : booked
              ? AppColors.surface
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: active ? AppColors.teal : AppColors.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _slots[i],
              style: AppText.footnoteEm.copyWith(
                color: active
                    ? Colors.white
                    : booked
                    ? AppColors.line
                    : AppColors.ink,
                decoration: booked ? TextDecoration.lineThrough : null,
              ),
            ),
            if (popular) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: active
                      ? Colors.white24
                      : AppColors.teal.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Popular',
                  style: AppText.caption2Em.copyWith(
                    color: active ? Colors.white : AppColors.teal,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _reviewStep() {
    // PageView builds every page eagerly; the review page must not touch
    // _slotIndex until the user has actually chosen one on the prior step.
    if (_slotIndex == null) return const SizedBox.shrink();
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              Text('Review your booking', style: AppText.title3Em),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                            width: 52,
                            height: 52,
                            child: RevealImage(widget.image),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(widget.facility, style: AppText.headline),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1, color: AppColors.line),
                    const SizedBox(height: 16),
                    _reviewRow(
                      HeroIcons.calendarDays,
                      'Date',
                      _fmtDate(_dates[_dateIndex]),
                    ),
                    _reviewRow(HeroIcons.clock, 'Time', _slots[_slotIndex!]),
                    _reviewRow(
                      HeroIcons.userGroup,
                      'Guests',
                      '$_guests people',
                    ),
                    _reviewRow(
                      HeroIcons.homeModern,
                      'For unit',
                      activeUnitOf(AppScope.of(context)).subtitle,
                      last: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.heroSurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const HeroIcon(
                      HeroIcons.informationCircle,
                      size: 18,
                      color: AppColors.teal,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Free for residents. Please cancel at least 2 hours '
                        'before your slot if plans change.',
                        style: AppText.caption1.copyWith(color: AppColors.teal),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        FlowBottomBar(
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: _confirm,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.teal,
                shape: const StadiumBorder(),
              ),
              child: Text(
                'Confirm Booking',
                style: AppText.headline.copyWith(color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _reviewRow(
    HeroIcons icon,
    String label,
    String value, {
    bool last = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 14),
      child: Row(
        children: [
          HeroIcon(icon, size: 18, color: AppColors.gray),
          const SizedBox(width: 10),
          Text(label, style: AppText.footnote.copyWith(color: AppColors.gray)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              style: AppText.footnoteEm,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _successStep() {
    final b = _booking;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        child: Column(
          children: [
            const Spacer(),
            const FlowSuccessCheck(),
            const SizedBox(height: 20),
            Text('Booking confirmed', style: AppText.title2Em),
            const SizedBox(height: 6),
            Text(
              'Your slot is reserved. A reminder will appear in your inbox.',
              style: AppText.subhead.copyWith(color: AppColors.gray),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (b != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Reference',
                      style: AppText.caption1.copyWith(color: AppColors.gray),
                    ),
                    const SizedBox(height: 2),
                    Text(b.id, style: AppText.headline),
                    const SizedBox(height: 12),
                    Text(
                      '${b.facility} · ${_fmtDate(b.date)} · ${b.slot}',
                      style: AppText.footnote.copyWith(color: AppColors.gray),
                    ),
                  ],
                ),
              ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const MyBookingsScreen()),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.teal),
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  'View my bookings',
                  style: AppText.headline.copyWith(color: AppColors.teal),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: () =>
                    Navigator.of(context).popUntil((r) => r.isFirst),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.teal,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  'Done',
                  style: AppText.headline.copyWith(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuestStepper extends StatelessWidget {
  const _GuestStepper({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget btn(HeroIcons icon, VoidCallback? onTap) => GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: onTap == null ? AppColors.line : AppColors.teal,
          ),
        ),
        child: HeroIcon(
          icon,
          size: 18,
          color: onTap == null ? AppColors.line : AppColors.teal,
        ),
      ),
    );

    return Row(
      children: [
        btn(HeroIcons.minus, value > 1 ? () => onChanged(value - 1) : null),
        SizedBox(
          width: 56,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: AppText.title3Em,
          ),
        ),
        btn(HeroIcons.plus, value < 50 ? () => onChanged(value + 1) : null),
      ],
    );
  }
}

/// Resident's facility bookings, newest first.
class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const HeroIcon(HeroIcons.chevronLeft, size: 22),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('My Bookings', style: AppText.headline),
        centerTitle: true,
      ),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          if (state.bookings.isEmpty) {
            return Center(
              child: Text(
                'No bookings yet.',
                style: AppText.footnote.copyWith(color: AppColors.gray),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: state.bookings.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final b = state.bookings[i];
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        width: 56,
                        height: 56,
                        child: RevealImage(b.image),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            b.facility,
                            style: AppText.footnoteEm,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_fmtDate(b.date)} · ${b.slot}',
                            style: AppText.footnote.copyWith(
                              color: AppColors.gray,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            b.id,
                            style: AppText.caption1.copyWith(
                              color: AppColors.teal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ── Shared bits ──────────────────────────────────────────────────────────

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon});

  final HeroIcons icon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 8,
            ),
          ],
        ),
        child: HeroIcon(icon, size: 22, color: AppColors.ink),
      ),
    );
  }
}
