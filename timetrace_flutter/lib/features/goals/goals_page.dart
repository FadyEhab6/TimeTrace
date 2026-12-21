import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/tracked_time.dart';
import 'package:provider/provider.dart';

import 'goal.dart';
import 'goal_provider.dart';

// ═════════════════════════════════ PAGE ══════════════════════════════════════

class GoalsPage extends StatelessWidget {
  const GoalsPage({super.key});

  Future<void> _confirmDelete(BuildContext context, GoalProvider p, Goal g) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Delete this goal?'),
        content: Text('"${g.title}" will be removed permanently.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) await p.delete(g.id);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<GoalProvider>();
    final goals = p.visibleGoals;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showGoalDialog(context, p),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New goal'),
      ),
      body: p.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              edgeOffset: 120,
              onRefresh: p.refresh,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(child: _Header(p: p)),
                  SliverToBoxAdapter(child: _Filters(p: p)),
                  if (p.error != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                        child: Text(p.error!,
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.error)),
                      ),
                    ),
                  if (goals.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptyState(
                        filter: p.filter,
                        onCreate: () => showGoalDialog(context, p),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                      sliver: SliverList.builder(
                        itemCount: goals.length,
                        itemBuilder: (context, i) {
                          final g = goals[i];
                          return _GoalCard(
                            goal: g,
                            progress: p.progressFor(g),
                            scope: p.categoryName(g.categoryId),
                            onTap: () => showGoalDialog(context, p, goal: g),
                            onDelete: () => _confirmDelete(context, p, g),
                            onActiveChanged: (v) async {
                              final err = await p.setActive(g.id, v);
                              if (err != null && context.mounted) {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(SnackBar(content: Text(err)));
                              }
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

// ═════════════════════════════ HEADER & FILTERS ══════════════════════════════

class _Header extends StatelessWidget {
  const _Header({required this.p});
  final GoalProvider p;

  @override
  Widget build(BuildContext context) {
    final s = p.stats;
    final text = Theme.of(context).textTheme;

    Widget stat(IconData icon, String value, String label) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: Colors.white, size: 18),
                const SizedBox(height: 8),
                Text(value,
                    style: text.headlineSmall?.copyWith(
                        color: Colors.white, fontWeight: FontWeight.w700)),
                Text(label,
                    style: text.bodySmall?.copyWith(color: Colors.white70)),
              ],
            ),
          ),
        );

    return Container(
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 24, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Goals',
              style: text.headlineLarge?.copyWith(
                  color: Colors.white, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('Build good habits, one day at a time.',
              style: text.bodyMedium?.copyWith(color: Colors.white70)),
          const SizedBox(height: 20),
          Row(
            children: [
              stat(Icons.flag_rounded, '${s.active}', 'Active'),
              const SizedBox(width: 10),
              stat(Icons.check_circle_rounded, '${s.achieved}', 'Achieved'),
              const SizedBox(width: 10),
              stat(Icons.warning_amber_rounded, '${s.overLimit}', 'Over limit'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({required this.p});
  final GoalProvider p;

  @override
  Widget build(BuildContext context) {
    const labels = {
      GoalFilter.all: 'All',
      GoalFilter.active: 'Active',
      GoalFilter.paused: 'Paused',
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Wrap(
        spacing: 8,
        children: [
          for (final f in GoalFilter.values)
            ChoiceChip(
              label: Text(labels[f]!),
              selected: p.filter == f,
              onSelected: (_) => p.setFilter(f),
            ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.filter, required this.onCreate});
  final GoalFilter filter;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isAll = filter == GoalFilter.all;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: scheme.primaryContainer,
            child: Icon(Icons.flag_outlined,
                size: 40, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(height: 16),
          Text(isAll ? 'No goals yet' : 'Nothing here',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            isAll
                ? 'Set a daily or weekly target, like "study at least 2h".'
                : 'No ${filter == GoalFilter.active ? 'active' : 'paused'} goals.',
            textAlign: TextAlign.center,
          ),
          if (isAll) ...[
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create a goal'),
            ),
          ],
        ],
      ),
    );
  }
}

// ═══════════════════════════════ GOAL CARD ═══════════════════════════════════

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.goal,
    required this.progress,
    required this.scope,
    required this.onTap,
    required this.onDelete,
    required this.onActiveChanged,
  });

  final Goal goal;
  final GoalProgress progress;
  final String scope;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final ValueChanged<bool> onActiveChanged;

  Color _color(ColorScheme scheme) {
    switch (progress.status) {
      case GoalStatus.inProgress:
        return scheme.primary;
      case GoalStatus.achieved:
      case GoalStatus.withinLimit:
        return const Color(0xFF16A34A);
      case GoalStatus.nearLimit:
        return const Color(0xFFF59E0B);
      case GoalStatus.exceeded:
        return const Color(0xFFDC2626);
    }
  }

  IconData get _icon {
    switch (progress.status) {
      case GoalStatus.inProgress:
        return Icons.timelapse_rounded;
      case GoalStatus.achieved:
        return Icons.check_circle_rounded;
      case GoalStatus.withinLimit:
        return Icons.thumb_up_alt_rounded;
      case GoalStatus.nearLimit:
        return Icons.error_outline_rounded;
      case GoalStatus.exceeded:
        return Icons.warning_amber_rounded;
    }
  }

  String get _statusText {
    switch (progress.status) {
      case GoalStatus.inProgress:
        return '${durationText(progress.targetMinutes * 60 - progress.actualSeconds)} to go';

      case GoalStatus.achieved:
        return progress.actualSeconds > progress.targetMinutes * 60
            ? 'Achieved · ${durationText(progress.actualSeconds - progress.targetMinutes * 60)} extra'
            : 'Goal achieved!';

      case GoalStatus.withinLimit:
        return '${durationText(progress.targetMinutes * 60 - progress.actualSeconds)} left';

      case GoalStatus.nearLimit:
        return 'Almost at the limit · ${durationText(progress.targetMinutes * 60 - progress.actualSeconds)} left';

      case GoalStatus.exceeded:
        return 'Over the limit by ${durationText(progress.actualSeconds - progress.targetMinutes * 60)}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = _color(scheme);
    final pct = (progress.ratio * 100).round();

    return Opacity(
      opacity: goal.isActive ? 1 : 0.6,
      child: Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 12),
        color: scheme.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 68,
                  height: 68,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: progress.barValue,
                          strokeWidth: 7,
                          strokeCap: StrokeCap.round,
                          color: color,
                          backgroundColor: color.withValues(alpha: 0.15),
                        ),
                      ),
                      Text('$pct%',
                          style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700, color: color)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(goal.title,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _Tag(
                            icon: goal.type == GoalType.minimum
                                ? Icons.trending_up_rounded
                                : Icons.speed_rounded,
                            label: goal.typeLabel,
                          ),
                          _Tag(
                            icon: Icons.calendar_today_rounded,
                            label: goal.period == GoalPeriod.daily
                                ? 'Daily'
                                : 'Weekly',
                          ),
                          _Tag(icon: Icons.label_rounded, label: scope),
                          if (!goal.isActive)
                            const _Tag(icon: Icons.pause_rounded, label: 'Paused'),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${durationText(progress.actualSeconds)} of '
                        '${formatMinutes(progress.targetMinutes)} '
                        '${goal.period == GoalPeriod.daily ? 'today' : 'this week'}',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(_icon, size: 16, color: color),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(_statusText,
                                style: theme.textTheme.bodySmall?.copyWith(
                                    color: color, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.more_vert_rounded),
                      onSelected: (v) => v == 'edit' ? onTap() : onDelete(),
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                    ),
                    Switch(
                      value: goal.isActive,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onChanged: onActiveChanged,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: scheme.onSecondaryContainer),
          const SizedBox(width: 4),
          Text(label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onSecondaryContainer,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ═══════════════════════════ ADD / EDIT DIALOG ═══════════════════════════════

/// Opens the create dialog (goal == null) or edit dialog (goal != null).
/// The provider is passed in explicitly so the dialog works wherever the
/// Provider sits in the widget tree.
Future<void> showGoalDialog(BuildContext context, GoalProvider provider,
        {Goal? goal}) =>
    showDialog<void>(
      context: context,
      builder: (_) => _GoalDialog(provider: provider, goal: goal),
    );

class _GoalDialog extends StatefulWidget {
  const _GoalDialog({required this.provider, this.goal});
  final GoalProvider provider;
  final Goal? goal;

  @override
  State<_GoalDialog> createState() => _GoalDialogState();
}

class _GoalDialogState extends State<_GoalDialog> {
  late final TextEditingController _name;
  late final TextEditingController _hours;
  late final TextEditingController _minutes;
  late GoalType _type;
  late GoalPeriod _period;
  int? _categoryId; // null = all activities
  String? _error;
  bool _saving = false;

  bool get _isEditing => widget.goal != null;

  int get _total =>
      (int.tryParse(_hours.text.trim()) ?? 0) * 60 +
      (int.tryParse(_minutes.text.trim()) ?? 0);

  @override
  void initState() {
    super.initState();
    final g = widget.goal;
    final total = g?.targetMinutes ?? 60;
    _name = TextEditingController(text: g?.name ?? '');
    _hours = TextEditingController(text: '${total ~/ 60}');
    _minutes = TextEditingController(text: '${total % 60}');
    _type = g?.type ?? GoalType.minimum;
    _period = g?.period ?? GoalPeriod.daily;
    _categoryId = g?.categoryId;
  }

  @override
  void dispose() {
    _name.dispose();
    _hours.dispose();
    _minutes.dispose();
    super.dispose();
  }

  void _setTotal(int minutes) => setState(() {
        _hours.text = '${minutes ~/ 60}';
        _minutes.text = '${minutes % 60}';
        _error = null;
      });

  Future<void> _save() async {
    final name = _name.text.trim();
    final goal = Goal(
      id: widget.goal?.id ?? widget.provider.newId(),
      name: name.isEmpty ? null : name,
      categoryId: _categoryId,
      period: _period,
      type: _type,
      targetMinutes: _total,
      isActive: widget.goal?.isActive ?? true,
      createdAt: widget.goal?.createdAt ?? DateTime.now(),
    );
    setState(() => _saving = true);
    final error = await widget.provider.save(goal);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _error = error;
        _saving = false;
      });
    }
  }

  String get _preview {
    if (_total <= 0) return 'Choose an amount of time above';
    final what = _categoryId == null
        ? 'all categories'
        : widget.provider.categoryName(_categoryId);
    return '${_type == GoalType.minimum ? 'At least' : 'At most'} '
        '${formatMinutes(_total)} ${_period == GoalPeriod.daily ? 'per day' : 'per week'}'
        ' on $what';
  }

  Widget _step(String number, String title) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 8),
        child: Row(
          children: [
            CircleAvatar(
              radius: 11,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Text(number,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onPrimary)),
            ),
            const SizedBox(width: 10),
            Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
      );

  Widget _numberField(TextEditingController c, String label, String suffix, int maxLen) =>
      TextField(
        controller: c,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(maxLen),
        ],
        onChanged: (_) => setState(() => _error = null),
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    //final cats = widget.provider.categories.take(4).toList();
    final cats = context.watch<GoalProvider>().categories;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(Icons.flag_rounded,
                        color: scheme.onPrimaryContainer),
                  ),
                  const SizedBox(width: 12),
                  Text(_isEditing ? 'Edit goal' : 'New goal',
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700)),
                ],
              ),

              // 1 ── type
              _step('1', 'What kind of goal?'),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<GoalType>(
                  segments: const [
                    ButtonSegment(
                        value: GoalType.minimum,
                        label: Text('At least'),
                        icon: Icon(Icons.trending_up_rounded)),
                    ButtonSegment(
                        value: GoalType.maximum,
                        label: Text('At most'),
                        icon: Icon(Icons.speed_rounded)),
                  ],
                  selected: {_type},
                  onSelectionChanged: (s) => setState(() {
                    _type = s.first;
                    _error = null;
                  }),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _type == GoalType.minimum
                    ? 'A target to reach, e.g. study at least 2h.'
                    : 'A limit to stay under, e.g. social media at most 1h.',
                style: theme.textTheme.bodySmall,
              ),

              // 2 ── time
              _step('2', 'How much time?'),
              Row(
                children: [
                  Expanded(child: _numberField(_hours, 'Hours', 'h', 3)),
                  const SizedBox(width: 12),
                  Expanded(child: _numberField(_minutes, 'Minutes', 'min', 2)),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final m in const [30, 60, 120, 240])
                    ActionChip(
                        label: Text(formatMinutes(m)),
                        onPressed: () => _setTotal(m)),
                ],
              ),

              // 3 ── period
              _step('3', 'How often?'),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<GoalPeriod>(
                  segments: const [
                    ButtonSegment(
                        value: GoalPeriod.daily, label: Text('Every day')),
                    ButtonSegment(
                        value: GoalPeriod.weekly, label: Text('Every week')),
                  ],
                  selected: {_period},
                  onSelectionChanged: (s) => setState(() {
                    _period = s.first;
                    _error = null;
                  }),
                ),
              ),

              // 4 ── scope
              _step('4', 'Which category?'),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  ChoiceChip(
                    label: const Text('All categories'),
                    selected: _categoryId == null,
                    onSelected: (_) => setState(() {
                      _categoryId = null;
                      _error = null;
                    }),
                  ),
                  for (final c in cats)
                    ChoiceChip(
                      label: Text(c.name),
                      selected: _categoryId == c.categoryId,
                      onSelected: (_) => setState(() {
                        _categoryId = c.categoryId;
                        _error = null;
                      }),
                    ),
                ],
              ),

              // name
              const SizedBox(height: 18),
              TextField(
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Name (optional)',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),

              // preview
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(Icons.auto_awesome_rounded,
                        size: 18, color: scheme.onPrimaryContainer),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(_preview,
                          style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: scheme.onPrimaryContainer)),
                    ),
                  ],
                ),
              ),

              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(_error!,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: scheme.error)),
                ),

              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_isEditing ? 'Save' : 'Create goal'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
