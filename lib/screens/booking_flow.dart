import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../app_state.dart';
import '../models.dart';
import '../motion.dart';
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

/// A single resident review shown on a facility's detail screen.
typedef _Review = ({String name, String unit, String comment, double rating});

/// A single house rule: short text plus an icon so the rules read as
/// scannable cards instead of a plain checklist.
typedef _Rule = ({String text, HeroIcons icon});

/// Busy-ness level (0-1) per entry in [_slots], split by day type since a
/// facility like a pool runs noticeably busier on weekends.
typedef _BusyPattern = ({List<double> weekday, List<double> weekend});

/// Booking metadata derived from a facility's name; the category feed only
/// carries title/subtitle/images, so richer booking context is inferred here.
///
/// [rules], [rating], [reviewCount], [reviews], and [busyLevels] are
/// optional: most facilities only have the baseline fields below, and their
/// sections simply don't render until that facility gets richer content.
typedef _Meta = ({
  String capacity,
  List<String> amenities,
  String about,
  bool bookable,
  List<_Rule>? rules,
  double? rating,
  int? reviewCount,
  List<_Review>? reviews,
  _BusyPattern? busyLevels,
});

/// Best-effort icon for an amenity label, matched by keyword so new
/// amenities added to any facility still get a sensible icon for free.
HeroIcons _amenityIcon(String label) {
  final l = label.toLowerCase();
  if (l.contains('lane')) return HeroIcons.arrowsRightLeft;
  if (l.contains('sun') || l.contains('deck')) return HeroIcons.sun;
  if (l.contains('shower') || l.contains('locker')) return HeroIcons.lockClosed;
  if (l.contains('lifeguard')) return HeroIcons.lifebuoy;
  if (l.contains('cardio') || l.contains('weight') || l.contains('power')) {
    return HeroIcons.bolt;
  }
  if (l.contains('class')) return HeroIcons.userGroup;
  if (l.contains('towel')) return HeroIcons.sparkles;
  if (l.contains('sound')) return HeroIcons.speakerWave;
  if (l.contains('projector')) return HeroIcons.presentationChartBar;
  if (l.contains('catering')) return HeroIcons.cake;
  if (l.contains('parking')) return HeroIcons.truck;
  if (l.contains('floor')) return HeroIcons.homeModern;
  if (l.contains('light')) return HeroIcons.lightBulb;
  if (l.contains('net') || l.contains('equipment')) {
    return HeroIcons.wrenchScrewdriver;
  }
  if (l.contains('seat')) return HeroIcons.userGroup;
  if (l.contains('stage')) return HeroIcons.musicalNote;
  return HeroIcons.checkBadge;
}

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
      rules: const [
        (text: 'Shower before entering the pool', icon: HeroIcons.eyeDropper),
        (
          text: 'Children under 12 must be accompanied by an adult',
          icon: HeroIcons.userGroup,
        ),
        (text: 'No glass containers poolside', icon: HeroIcons.noSymbol),
        (
          text: 'Swim caps recommended for long hair',
          icon: HeroIcons.lifebuoy,
        ),
      ],
      rating: 4.8,
      reviewCount: 3,
      reviews: const [
        (
          name: 'Widya S.',
          unit: 'New Park Avenue · AD/23',
          comment:
              'Lanes are never crowded before 9am, great for a proper swim '
              'before work.',
          rating: 5,
        ),
        (
          name: 'Bram T.',
          unit: 'Cluster Volga · L08',
          comment:
              'Water is always clean and the lifeguard is attentive with kids '
              'around.',
          rating: 5,
        ),
        (
          name: 'Nadia R.',
          unit: 'New Park Avenue · AD/12',
          comment: 'Gets busy on weekend afternoons, book a morning slot instead.',
          rating: 4,
        ),
      ],
      // Weekday peak matches the existing _popularSlot (index 3, 15:00–17:00)
      // so the busy-times bar and the "Popular" chip in the slot picker
      // agree; weekends run busier across every slot, not just the peak.
      busyLevels: (
        weekday: [0.2, 0.35, 0.55, 0.9, 0.7, 0.35],
        weekend: [0.5, 0.75, 0.85, 0.95, 0.8, 0.5],
      ),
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
      rules: null,
      rating: null,
      reviewCount: null,
      reviews: null,
      busyLevels: null,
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
      rules: null,
      rating: null,
      reviewCount: null,
      reviews: null,
      busyLevels: null,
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
      rules: null,
      rating: null,
      reviewCount: null,
      reviews: null,
      busyLevels: null,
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
      rules: null,
      rating: null,
      reviewCount: null,
      reviews: null,
      busyLevels: null,
    );
  }
  return (
    capacity: 'Open access',
    amenities: ['Open to residents', 'No booking needed'],
    about:
        'This facility is open to all residents during operating hours, no '
        'reservation required.',
    bookable: false,
    rules: null,
    rating: null,
    reviewCount: null,
    reviews: null,
    busyLevels: null,
  );
}

Future<void> openBookingFlow(
  BuildContext context, {
  required String facility,
  required List<String> images,
  required String subtitle,
}) {
  return Navigator.of(context).push(
    MorphPageRoute(
      builder: (_) => _FacilityDetailScreen(
        facility: facility,
        images: images,
        subtitle: subtitle,
      ),
    ),
  );
}

class _FacilityDetailScreen extends StatefulWidget {
  const _FacilityDetailScreen({
    required this.facility,
    required this.images,
    required this.subtitle,
  });

  final String facility;
  final List<String> images;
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

  final _galleryController = PageController();
  int _galleryPage = 0;

  // 0 = weekday, 1 = weekend, for the "Busy times" section.
  int _busyDay = 0;

  @override
  void dispose() {
    _galleryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final meta = _metaFor(widget.facility);

    // Grouped into sections (not one item per line) so the stagger reads
    // as a handful of deliberate beats, matching how Wise/Airbnb reveal
    // detail content, rather than a flood of individually-timed rows.
    final sections = [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(widget.facility, style: AppText.title2Em),
              ),
              if (meta.rating != null) ...[
                const SizedBox(width: 8),
                _RatingBadge(
                  rating: meta.rating!,
                  reviewCount: meta.reviewCount,
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const HeroIcon(HeroIcons.clock, size: 17, color: AppColors.gray),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  widget.subtitle,
                  style: AppText.subhead.copyWith(color: AppColors.gray),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const HeroIcon(
                HeroIcons.userGroup,
                size: 17,
                color: AppColors.gray,
              ),
              const SizedBox(width: 6),
              Text(
                meta.capacity,
                style: AppText.subhead.copyWith(color: AppColors.gray),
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
      if (meta.busyLevels != null)
        _SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Busy times', style: AppText.headline),
                  ),
                  _DayToggle(
                    active: _busyDay,
                    onChanged: (i) => setState(() => _busyDay = i),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Based on typical resident activity, so you can pick a '
                'quieter slot.',
                style: AppText.footnote.copyWith(color: AppColors.gray),
              ),
              const SizedBox(height: 12),
              _BusyTimesChart(
                levels: _busyDay == 0
                    ? meta.busyLevels!.weekday
                    : meta.busyLevels!.weekend,
                labels: _slots,
              ),
            ],
          ),
        ),
      _SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("What's included", style: AppText.headline),
            const SizedBox(height: 12),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: meta.amenities.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) => _AmenityChip(label: meta.amenities[i]),
              ),
            ),
          ],
        ),
      ),
      if (meta.rules != null)
        _SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('House rules', style: AppText.headline),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cardWidth = (constraints.maxWidth - 10) / 2;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final rule in meta.rules!)
                        SizedBox(
                          width: cardWidth,
                          child: _RuleCard(rule: rule),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      if (meta.reviews != null && meta.reviews!.isNotEmpty)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Resident reviews', style: AppText.headline),
                const Spacer(),
                if (meta.rating != null)
                  Text(
                    '${meta.rating!.toStringAsFixed(1)} '
                    '(${meta.reviewCount ?? meta.reviews!.length})',
                    style: AppText.footnote.copyWith(color: AppColors.gray),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            for (final review in meta.reviews!) _ReviewCard(review: review),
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
                    // The hero flight only ever shows the resting first
                    // frame; the gallery itself becomes interactive once
                    // the flight settles, so wrapping it here is safe.
                    child: widget.images.length > 1
                        ? PageView.builder(
                            controller: _galleryController,
                            itemCount: widget.images.length,
                            onPageChanged: (i) =>
                                setState(() => _galleryPage = i),
                            itemBuilder: (_, i) => RevealImage(widget.images[i]),
                          )
                        : RevealImage(widget.images.first),
                  ),
                ),
                if (widget.images.length > 1)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 12,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < widget.images.length; i++)
                          AnimatedContainer(
                            duration: AppDuration.base,
                            curve: AppCurve.emphasized,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            width: i == _galleryPage ? 16 : 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: i == _galleryPage
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                      ],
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
                spacing: 16,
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
                      Text('Free', style: AppText.title3Em),
                      Text(
                        'Resident booking',
                        style: AppText.footnote.copyWith(color: AppColors.gray),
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
                            image: widget.images.first,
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

/// Bordered white card that groups one section's content, so the detail
/// screen reads as a stack of distinct chunks instead of one long scroll.
class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.line),
      ),
      child: child,
    );
  }
}

/// One amenity in the horizontally-scrolling "What's included" strip: an
/// icon plus label, so the list reads faster than plain text pills and
/// signals there may be more to scroll to.
class _AmenityChip extends StatelessWidget {
  const _AmenityChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          HeroIcon(_amenityIcon(label), size: 18, color: AppColors.teal),
          const SizedBox(width: 8),
          Text(label, style: AppText.subhead),
        ],
      ),
    );
  }
}

/// Two-way Weekday/Weekend segmented control for the busy-times chart.
class _DayToggle extends StatelessWidget {
  const _DayToggle({required this.active, required this.onChanged});

  final int active;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget segment(String label, int index) {
      final isActive = active == index;
      return GestureDetector(
        onTap: () => onChanged(index),
        child: AnimatedContainer(
          duration: AppDuration.quick,
          curve: AppCurve.enter,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isActive ? AppColors.teal : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: AppText.caption1Em.copyWith(
              color: isActive ? Colors.white : AppColors.gray,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [segment('Weekday', 0), segment('Weekend', 1)],
      ),
    );
  }
}

/// One house rule, presented as an icon-led card in a two-column grid
/// rather than a plain checklist row.
class _RuleCard extends StatelessWidget {
  const _RuleCard({required this.rule});

  final _Rule rule;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HeroIcon(rule.icon, size: 22, color: AppColors.teal),
          const SizedBox(height: 8),
          Text(
            rule.text,
            style: AppText.subhead.copyWith(color: AppColors.gray),
          ),
        ],
      ),
    );
  }
}

/// Compact star rating pill, shown next to a facility's title.
class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.rating, this.reviewCount});

  final double rating;
  final int? reviewCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const HeroIcon(
            HeroIcons.star,
            style: HeroIconStyle.solid,
            size: 14,
            color: Color(0xFFF5A623),
          ),
          const SizedBox(width: 4),
          Text(rating.toStringAsFixed(1), style: AppText.footnoteEm),
          if (reviewCount != null) ...[
            const SizedBox(width: 3),
            Text(
              '($reviewCount)',
              style: AppText.caption1.copyWith(color: AppColors.gray),
            ),
          ],
        ],
      ),
    );
  }
}

/// Bar chart of relative busy-ness per slot, so residents can pick a
/// quieter time before they even open the schedule step.
class _BusyTimesChart extends StatelessWidget {
  const _BusyTimesChart({required this.levels, required this.labels});

  final List<double> levels;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < levels.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      height: 44 * levels[i].clamp(0.08, 1.0),
                      decoration: BoxDecoration(
                        color: levels[i] >= 0.75
                            ? AppColors.red.withValues(alpha: 0.55)
                            : AppColors.teal.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      // The slot label's start time is enough context here;
                      // the full range is already spelled out in the
                      // schedule step below.
                      labels[i].split('–').first,
                      style: AppText.caption1.copyWith(color: AppColors.gray),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A single resident review row: initials avatar, name/unit, stars, comment.
class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final _Review review;

  @override
  Widget build(BuildContext context) {
    final initials = review.name
        .trim()
        .split(RegExp(r'\s+'))
        .map((w) => w.isEmpty ? '' : w[0])
        .take(2)
        .join()
        .toUpperCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.teal,
            child: Text(
              initials,
              style: AppText.caption1Em.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(review.name, style: AppText.subheadEm),
                    ),
                    for (var i = 0; i < 5; i++)
                      HeroIcon(
                        HeroIcons.star,
                        style: HeroIconStyle.solid,
                        size: 13,
                        color: i < review.rating.round()
                            ? const Color(0xFFF5A623)
                            : AppColors.line,
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  review.unit,
                  style: AppText.footnote.copyWith(color: AppColors.gray),
                ),
                const SizedBox(height: 6),
                Text(
                  review.comment,
                  style: AppText.subhead.copyWith(color: AppColors.gray),
                ),
              ],
            ),
          ),
        ],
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
