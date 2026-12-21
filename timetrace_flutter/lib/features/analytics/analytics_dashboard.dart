import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/tracked_time.dart';
import '../goals/goal.dart';
import '../goals/goal_provider.dart';
import 'analytics_period.dart';
import 'analytics_service.dart';
import 'charts.dart';

class AnalyticsDashboard extends StatefulWidget {
  final bool demo;
  final VoidCallback onGoals;

  const AnalyticsDashboard({
    super.key,
    required this.demo,
    required this.onGoals,
  });

  @override
  State<AnalyticsDashboard> createState() =>
      _AnalyticsDashboardState();
}

class _AnalyticsDashboardState extends State<AnalyticsDashboard> {
  AnalyticsPeriod period = AnalyticsPeriod.daily;
  late DateTime selected;
  late AnalyticsDateRange range;
  AnalyticsDateRange? comparison;

  @override
  void initState() {
    super.initState();
    selected = DateTime.now();

    if (widget.demo) {
      selected = DateTime(2026, 12, 20);
    }

    range = AnalyticsDateRange.daily(selected);
  }

  // Kol ma ne8ayar el filter, el cards wel charts yet7esbo tany.
  void select(AnalyticsPeriod mode, DateTime date, [DateTime? first]) {
    setState(() {
      selected = date;
      period = mode;
      comparison = null;

      if (mode == AnalyticsPeriod.daily) {
        range = AnalyticsDateRange.daily(date);
      } else if (mode == AnalyticsPeriod.weekly) {
        range = AnalyticsDateRange.weekly(date);
      } else if (mode == AnalyticsPeriod.monthly) {
        range = AnalyticsDateRange.monthly(date);
      } else {
        range = AnalyticsDateRange.custom(first!, date);
      }
    });
  }

  // El mo2arna leha dates lewa7daha 3ashan el fatra el asaseya tefdal zay ma heya.
  Future<void> pickRange({bool compare = false}) async {
    final dates = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200, 12, 31),
      helpText: compare ? 'Compare with' : 'Select period',
    );

    if (!mounted || dates == null) return;

    if (compare) {
      setState(
        () => comparison = AnalyticsDateRange.custom(
          dates.start,
          dates.end,
        ),
      );
    } else {
      select(AnalyticsPeriod.custom, dates.end, dates.start);
    }
  }

  Future<void> pickDate() async {
    if (period == AnalyticsPeriod.custom) {
      await pickRange();
      return;
    }

    final date = await showDatePicker(
      context: context,
      initialDate: selected,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200, 12, 31),
    );

    if (mounted && date != null) {
      select(period, date);
    }
  }

  String label(AnalyticsDateRange dates) {
    final local = MaterialLocalizations.of(context);

    if (dates.days == 1) {
      return local.formatShortDate(dates.start);
    }

    return '${local.formatShortDate(dates.start)} – ${local.formatShortDate(dates.last)}';
  }

  // Hena bn3red el far2 bel wa2t wel nesba.
  Widget compareCard(
    AnalyticsSummary now,
    AnalyticsSummary before,
    AnalyticsDateRange old,
  ) {
    final percent = now.changeFrom(before);
    final diff = now.total - before.total;

    String change = 'No change';

    if (diff > 0) change = '${durationText(diff)} more';
    if (diff < 0) change = '${durationText(-diff)} less';

    if (percent != null) {
      change += ' (${percent.abs().toStringAsFixed(1)}%)';
    } else {
      change += ' · No percentage baseline';
    }

    final max = now.total > before.total
        ? now.total
        : before.total;

    return panel('Period comparison', [
      meter(
        'Selected',
        durationText(now.total),
        max == 0 ? 0 : now.total / max,
        indigo,
      ),
      meter(
        label(old),
        durationText(before.total),
        max == 0 ? 0 : before.total / max,
        teal,
      ),
      Text(
        change,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      TextButton(
        onPressed: () => pickRange(compare: true),
        child: const Text('Choose comparison dates'),
      ),
      if (comparison != null)
        TextButton(
          onPressed: () => setState(() => comparison = null),
          child: const Text('Use previous period'),
        ),
    ]);
  }

  // El goal el daily byet7eseb lel youm, wel weekly lel esboo3.
  Widget goalRow(GoalProvider provider, Goal goal) {
    final progress = calculateProgress(
      goal,
      provider.activities,
      selected,
    );

    String status = 'In progress';
    Color color = indigo;

    if (progress.status == GoalStatus.achieved) {
      status = 'Achieved';
      color = teal;
    } else if (progress.status == GoalStatus.exceeded) {
      status = 'Limit exceeded';
      color = Colors.red.shade800;
    } else if (progress.status == GoalStatus.withinLimit) {
      status = 'Within limit';
      color = teal;
    } else if (progress.status == GoalStatus.nearLimit) {
      status = 'Near limit';
      color = Colors.orange.shade900;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${goal.title} · ${provider.categoryName(goal.categoryId)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Text(
          '${goal.typeLabel} ${formatMinutes(goal.targetMinutes)} ${goal.periodLabel}',
        ),
        meter(
          status,
          '${durationText(progress.actualSeconds)} / ${formatMinutes(goal.targetMinutes)}',
          progress.barValue,
          color,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GoalProvider>();

    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (provider.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Unable to load tracked time. Open the TimeTrace tracker on this device, then retry.',
              ),
              FilledButton(
                onPressed: provider.refresh,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final data = provider.activities;
    final summary = AnalyticsSummary(data, range);
    final old = comparison ?? range.previous(period);
    final before = AnalyticsSummary(data, old);

    final active = provider.goals
        .where((g) => g.isActive)
        .toList();

    final bars = makeBars(data, range);

    return Scaffold(
      backgroundColor: const Color(0xfff4f6fc),

      // Nafs el colors beta3et Goals
      appBar: AppBar(
        title: const Text(
          'Time insights',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        foregroundColor: Colors.white,
        backgroundColor: const Color(0xFF4F46E5),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF4F46E5),
                Color(0xFF7C3AED),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          if (widget.demo) const Text('Demo'),
          IconButton(
            onPressed: provider.refresh,
            tooltip: 'Refresh analytics',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: provider.refresh,
        child: ListView(
          key: const PageStorageKey<String>('analyticsScroll'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              children: [
                for (final mode in AnalyticsPeriod.values)
                  ChoiceChip(
                    showCheckmark: false,
                    selected: period == mode,
                    label: Text(
                      mode.name[0].toUpperCase() +
                          mode.name.substring(1),
                    ),
                    onSelected: (_) {
                      if (mode == AnalyticsPeriod.custom) {
                        pickRange();
                      } else {
                        select(mode, selected);
                      }
                    },
                  ),
              ],
            ),

            TextButton.icon(
              onPressed: pickDate,
              icon: const Icon(
                Icons.calendar_today_outlined,
                size: 17,
              ),
              label: Text(label(range)),
            ),

            // Total tracked time card
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF4F46E5),
                    Color(0xFF7C3AED),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: DefaultTextStyle(
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total tracked time'),
                    Text(
                      durationText(summary.total),
                      key: const Key('total'),
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${summary.sessions} completed · ${summary.byCategory.length} categories',
                    ),
                  ],
                ),
              ),
            ),

            if (summary.sessions == 0)
              panel('No completed activities', [
                const Text(
                  'Choose another period or record time in the Android tracker and refresh.',
                ),
              ])
            else ...[
              categoryChart(summary, provider),
              timeChart(bars, range.days == 1),
            ],

            compareCard(summary, before, old),

            panel('Active goals (${active.length})', [
              Text(
                'Daily and weekly targets for ${MaterialLocalizations.of(context).formatShortDate(selected)} and its week. Custom ranges use the last day.',
              ),
              const SizedBox(height: 14),

              if (active.isEmpty)
                const Text('No active goals yet.'),

              for (final goal in active)
                goalRow(provider, goal),

              OutlinedButton(
                onPressed: widget.onGoals,
                child: const Text('Manage goals'),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
