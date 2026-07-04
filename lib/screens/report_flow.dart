import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/flow_ui.dart';
import '../widgets/hero_unit_card.dart';

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _fmtDateTime(DateTime d) {
  final h = d.hour.toString().padLeft(2, '0');
  final m = d.minute.toString().padLeft(2, '0');
  return '${_weekdays[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]} · $h:$m';
}

Future<void> openReportFlow(BuildContext context) {
  return Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => const ReportFlowScreen()),
  );
}

class ReportFlowScreen extends StatefulWidget {
  const ReportFlowScreen({super.key});

  @override
  State<ReportFlowScreen> createState() => _ReportFlowScreenState();
}

class _ReportFlowScreenState extends State<ReportFlowScreen> {
  final _controller = PageController();
  final _descController = TextEditingController();
  final _areaController = TextEditingController();

  int _step = 0; // 0 category, 1 details, 2 review, 3 success
  ReportCategory? _category;
  ReportPriority _priority = ReportPriority.normal;
  int _photos = 0;
  Report? _report;

  @override
  void dispose() {
    _controller.dispose();
    _descController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    setState(() => _step = step);
    _controller.animateToPage(
      step,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  String _location() {
    final unit = activeUnitOf(AppScope.of(context));
    final area = _areaController.text.trim();
    return area.isEmpty ? unit.subtitle : '${unit.subtitle} · $area';
  }

  void _submit() {
    final state = AppScope.of(context);
    final now = DateTime.now();
    final report = Report(
      id: 'RPT-${now.year}${now.month.toString().padLeft(2, '0')}'
          '${now.day.toString().padLeft(2, '0')}'
          '-${state.nextSeq().toString().padLeft(3, '0')}',
      category: _category!,
      description: _descController.text.trim(),
      location: _location(),
      priority: _priority,
      photoCount: _photos,
      filedAt: now,
    );
    state.addReport(report);
    setState(() => _report = report);
    _goTo(3);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _step == 3
          ? null
          : flowAppBar(
              context,
              onBack: () =>
                  _step == 0 ? Navigator.pop(context) : _goTo(_step - 1),
              title: FlowStepBar(
                step: _step,
                labels: const ['Category', 'Details', 'Review'],
              ),
            ),
      body: PageView(
        controller: _controller,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _categoryStep(),
          _detailsStep(),
          _reviewStep(),
          _successStep(),
        ],
      ),
    );
  }

  Widget _categoryStep() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      children: [
        Text("What's the issue?", style: AppText.title3Em),
        const SizedBox(height: 4),
        Text('Pick the closest category — you can add detail next.',
            style: AppText.footnote.copyWith(color: AppColors.gray)),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            for (final c in reportCategories)
              GestureDetector(
                onTap: () {
                  setState(() => _category = c);
                  _goTo(1);
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _category == c ? AppColors.teal : AppColors.line,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      HeroIcon(c.icon, size: 26, color: AppColors.teal),
                      Text(c.label,
                          style: AppText.footnoteEm,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _detailsStep() {
    final canContinue = _descController.text.trim().length >= 5;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              if (_category != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: AppColors.heroSurface,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      HeroIcon(_category!.icon, size: 16, color: AppColors.teal),
                      const SizedBox(width: 6),
                      Text(_category!.label,
                          style:
                              AppText.footnoteEm.copyWith(color: AppColors.teal)),
                    ],
                  ),
                ),
              Text('Describe the problem', style: AppText.headline),
              const SizedBox(height: 8),
              TextField(
                controller: _descController,
                onChanged: (_) => setState(() {}),
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText:
                      'e.g. The kitchen tap has been dripping since morning…',
                  hintStyle: AppText.subhead.copyWith(color: AppColors.gray),
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.all(14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.teal),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('Add photos', style: AppText.headline),
              const SizedBox(height: 4),
              Text('Optional — a photo helps the technician prepare.',
                  style: AppText.footnote.copyWith(color: AppColors.gray)),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (var i = 0; i < _photos; i++)
                    Container(
                      width: 64,
                      height: 64,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: AppColors.heroSurface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const HeroIcon(HeroIcons.photo,
                          size: 24, color: AppColors.teal),
                    ),
                  if (_photos < 4)
                    GestureDetector(
                      onTap: () => setState(() => _photos++),
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: const HeroIcon(HeroIcons.plus,
                            size: 22, color: AppColors.gray),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text('Location', style: AppText.headline),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const HeroIcon(HeroIcons.mapPin,
                        size: 18, color: AppColors.teal),
                    const SizedBox(width: 8),
                    Text(activeUnitOf(AppScope.of(context)).subtitle,
                        style: AppText.footnoteEm),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _areaController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Area within unit (e.g. Kitchen) — optional',
                  hintStyle: AppText.footnote.copyWith(color: AppColors.gray),
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.teal),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('Priority', style: AppText.headline),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final p in ReportPriority.values) ...[
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _priority = p),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _priority == p
                                ? AppColors.teal
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _priority == p
                                  ? AppColors.teal
                                  : AppColors.line,
                            ),
                          ),
                          child: Text(
                            p.label,
                            textAlign: TextAlign.center,
                            style: AppText.footnoteEm.copyWith(
                              color: _priority == p
                                  ? Colors.white
                                  : AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (p != ReportPriority.values.last)
                      const SizedBox(width: 8),
                  ],
                ],
              ),
            ],
          ),
        ),
        FlowBottomBar(
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: canContinue ? () => _goTo(2) : null,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.teal,
                disabledBackgroundColor: AppColors.line,
                shape: const StadiumBorder(),
              ),
              child: Text('Continue',
                  style: AppText.headline.copyWith(color: Colors.white)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _reviewStep() {
    // PageView builds every page eagerly; guard against a not-yet-chosen
    // category (review is unreachable until Details, which requires one).
    if (_category == null) return const SizedBox.shrink();
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              Text('Review your report', style: AppText.title3Em),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _row(HeroIcons.tag, 'Category', _category!.label),
                    _row(HeroIcons.flag, 'Priority', _priority.label),
                    _row(HeroIcons.mapPin, 'Location', _location()),
                    _row(HeroIcons.photo, 'Photos',
                        _photos == 0 ? 'None' : '$_photos attached'),
                    const SizedBox(height: 8),
                    const Divider(height: 1, color: AppColors.line),
                    const SizedBox(height: 12),
                    Text('Description',
                        style:
                            AppText.footnote.copyWith(color: AppColors.gray)),
                    const SizedBox(height: 4),
                    Text(_descController.text.trim(), style: AppText.subhead),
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
              onPressed: _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.teal,
                shape: const StadiumBorder(),
              ),
              child: Text('Submit Report',
                  style: AppText.headline.copyWith(color: Colors.white)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _row(HeroIcons icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          HeroIcon(icon, size: 18, color: AppColors.gray),
          const SizedBox(width: 10),
          Text(label, style: AppText.footnote.copyWith(color: AppColors.gray)),
          const Spacer(),
          Flexible(
            child: Text(value,
                style: AppText.footnoteEm,
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }

  Widget _successStep() {
    final r = _report;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        child: Column(
          children: [
            const Spacer(),
            const FlowSuccessCheck(),
            const SizedBox(height: 20),
            Text('Report submitted', style: AppText.title2Em),
            const SizedBox(height: 6),
            Text(
              "We'll keep you posted as it moves through review.",
              style: AppText.subhead.copyWith(color: AppColors.gray),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (r != null)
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
                    Text('Ticket',
                        style:
                            AppText.caption1.copyWith(color: AppColors.gray)),
                    const SizedBox(height: 2),
                    Text(r.id, style: AppText.headline),
                    const SizedBox(height: 4),
                    Text('${r.category.label} · ${r.priority.label} priority',
                        style:
                            AppText.footnote.copyWith(color: AppColors.gray)),
                  ],
                ),
              ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                      builder: (_) => ReportDetailScreen(report: r!)),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.teal),
                  shape: const StadiumBorder(),
                ),
                child: Text('Track this report',
                    style: AppText.headline.copyWith(color: AppColors.teal)),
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
                child: Text('Done',
                    style: AppText.headline.copyWith(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Single report with its staged status timeline — the core of the research's
/// "make progress visible" recommendation.
class ReportDetailScreen extends StatelessWidget {
  const ReportDetailScreen({super.key, required this.report});

  final Report report;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: flowAppBar(context, title: Text('Report', style: AppText.headline)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.heroSurface,
                  shape: BoxShape.circle,
                ),
                child:
                    HeroIcon(report.category.icon, size: 22, color: AppColors.teal),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(report.category.label, style: AppText.headline),
                    Text(report.id,
                        style:
                            AppText.footnote.copyWith(color: AppColors.gray)),
                  ],
                ),
              ),
              _PriorityPill(priority: report.priority),
            ],
          ),
          const SizedBox(height: 20),
          _StatusTimeline(report: report),
          const SizedBox(height: 24),
          Text('Details', style: AppText.headline),
          const SizedBox(height: 8),
          _detailRow('Location', report.location),
          _detailRow('Photos',
              report.photoCount == 0 ? 'None' : '${report.photoCount} attached'),
          _detailRow('Filed', _fmtDateTime(report.filedAt)),
          const SizedBox(height: 12),
          Text('Description',
              style: AppText.footnote.copyWith(color: AppColors.gray)),
          const SizedBox(height: 4),
          Text(report.description, style: AppText.subhead),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(label,
                style: AppText.footnote.copyWith(color: AppColors.gray)),
          ),
          Expanded(child: Text(value, style: AppText.footnoteEm)),
        ],
      ),
    );
  }
}

class _StatusTimeline extends StatelessWidget {
  const _StatusTimeline({required this.report});

  final Report report;

  @override
  Widget build(BuildContext context) {
    final stages = ReportStatus.values;
    final currentIndex = report.status.index;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          for (var i = 0; i < stages.length; i++)
            _timelineRow(
              stage: stages[i],
              done: i < currentIndex,
              current: i == currentIndex,
              isLast: i == stages.length - 1,
              timestamp: i == 0 ? _fmtDateTime(report.filedAt) : null,
            ),
        ],
      ),
    );
  }

  Widget _timelineRow({
    required ReportStatus stage,
    required bool done,
    required bool current,
    required bool isLast,
    String? timestamp,
  }) {
    final active = done || current;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: active ? AppColors.teal : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: active ? AppColors.teal : AppColors.line,
                    width: 2,
                  ),
                ),
                child: done
                    ? const HeroIcon(HeroIcons.check,
                        size: 14, color: Colors.white)
                    : current
                        ? const Center(
                            child: HeroIcon(HeroIcons.check,
                                size: 14, color: Colors.white))
                        : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: done ? AppColors.teal : AppColors.line,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(stage.label,
                      style: active
                          ? AppText.footnoteEm
                          : AppText.footnote
                              .copyWith(color: AppColors.gray)),
                  const SizedBox(height: 2),
                  Text(
                    current || done ? stage.caption : 'Pending',
                    style: AppText.caption1.copyWith(color: AppColors.gray),
                  ),
                  if (timestamp != null) ...[
                    const SizedBox(height: 2),
                    Text(timestamp,
                        style:
                            AppText.caption1.copyWith(color: AppColors.teal)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PriorityPill extends StatelessWidget {
  const _PriorityPill({required this.priority});

  final ReportPriority priority;

  @override
  Widget build(BuildContext context) {
    final urgent = priority == ReportPriority.urgent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: urgent ? const Color(0xFFFDE8E8) : AppColors.heroSurface,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(priority.label,
          style: AppText.caption2Em.copyWith(
            color: urgent ? const Color(0xFFC53A3A) : AppColors.teal,
          )),
    );
  }
}

/// Resident's filed reports, newest first, each showing its current stage.
class MyReportsScreen extends StatelessWidget {
  const MyReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: flowAppBar(context, title: Text('My Reports', style: AppText.headline)),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          if (state.reports.isEmpty) {
            return Center(
              child: Text('No reports yet.',
                  style: AppText.footnote.copyWith(color: AppColors.gray)),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: state.reports.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final r = state.reports[i];
              return GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => ReportDetailScreen(report: r)),
                ),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: AppColors.heroSurface,
                          shape: BoxShape.circle,
                        ),
                        child: HeroIcon(r.category.icon,
                            size: 22, color: AppColors.teal),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.category.label,
                                style: AppText.footnoteEm,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 2),
                            Text(r.id,
                                style: AppText.caption1
                                    .copyWith(color: AppColors.gray)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: r.status == ReportStatus.resolved
                              ? AppColors.greenSoft
                              : AppColors.heroSurface,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(r.status.label,
                            style: AppText.caption2Em.copyWith(
                              color: r.status == ReportStatus.resolved
                                  ? AppColors.green
                                  : AppColors.teal,
                            )),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
