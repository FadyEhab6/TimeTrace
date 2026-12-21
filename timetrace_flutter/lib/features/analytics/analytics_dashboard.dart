
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/tracked_time.dart';
import '../goals/goal_provider.dart';
import 'analytics_period.dart';
import 'analytics_service.dart';
import 'charts.dart';

class AnalyticsDashboard extends StatefulWidget {
  const AnalyticsDashboard({super.key});

  @override
  State<AnalyticsDashboard> createState() =>
      _AnalyticsDashboardState();
}

class _AnalyticsDashboardState
    extends State<AnalyticsDashboard> {
  AnalyticsPeriod _period = AnalyticsPeriod.weekly;
  DateTime _selectedDate = DateTime.now();
  DateTimeRange? _customRange;

  AnalyticsDateRange _getRange() {
    switch (_period) {
      case AnalyticsPeriod.daily:
        return AnalyticsDateRange.daily(_selectedDate);
      case AnalyticsPeriod.weekly:
        return AnalyticsDateRange.weekly(_selectedDate);
      case AnalyticsPeriod.monthly:
        return AnalyticsDateRange.monthly(_selectedDate);
      case AnalyticsPeriod.custom:
        final custom = _customRange!;
        return AnalyticsDateRange.custom(
          custom.start,
          custom.end,
        );
    }
  }

  Future<void> _changePeriod(
    AnalyticsPeriod period,
  ) async {
    if (period == AnalyticsPeriod.custom) {
      final picked = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2000),
        lastDate: DateTime(2100),
        initialDateRange: _customRange,
      );

      if (!mounted || picked == null) return;

      setState(() {
        _customRange = picked;
        _period = period;
      });
    } else {
      setState(() {
        _period = period;
        _selectedDate = DateTime.now();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GoalProvider>();

    if (provider.isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (provider.error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Analytics')),
        body: Center(
          child: Text(provider.error!),
        ),
      );
    }

    final range = _getRange();

    final summary = AnalyticsSummary(
      provider.activities,
      range,
    );

    final previous = AnalyticsSummary(
      provider.activities,
      range.previous(_period),
    );

    final change = summary.changeFrom(previous);

    final bars = makeBars(
      provider.activities,
      range,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => provider.refresh(),
          ),
        ],
      ),
      backgroundColor: const Color(0xfff3f5fb),
      body: RefreshIndicator(
        onRefresh: provider.refresh,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final period in AnalyticsPeriod.values)
                  ChoiceChip(
                    label: Text(period.name),
                    selected: _period == period,
                    onSelected: (_) =>
                        _changePeriod(period),
                  ),
              ],
            ),

            panel('Overview', [
              Text(
                durationText(summary.total),
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text('Total tracked time'),
              const SizedBox(height: 12),
              Text(
                '${summary.sessions} completed sessions',
              ),
            ]),

            panel('Previous period comparison', [
              Text(
                change == null
                    ? 'No previous period data'
                    : '${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Previous: ${durationText(previous.total)}',
              ),
            ]),

            categoryChart(summary, provider),

            timeChart(
              bars,
              _period == AnalyticsPeriod.daily,
            ),

            panel('Active goals', [
              if (provider.goals.where(
                (goal) => goal.isActive,
              ).isEmpty)
                const Text('No active goals'),

              for (final goal in provider.goals)
                if (goal.isActive)
                  ListTile(
                    title: Text(goal.title),
                    subtitle: const Text(
                      'View progress in Goals',
                    ),
                    leading: const Icon(
                      Icons.flag_outlined,
                    ),
                  ),
            ]),
          ],
        ),
      ),
    );
  }
}
