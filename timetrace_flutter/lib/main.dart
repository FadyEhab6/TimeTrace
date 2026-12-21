import 'package:provider/provider.dart';
import 'features/goals/goal_provider.dart';
import 'features/analytics/analytics_dashboard.dart';
import 'models/tracked_time.dart';
import 'features/goals/goals_page.dart';

import 'package:flutter/material.dart';

import 'data/activity_repository.dart';
import 'models/activity.dart';
import 'models/category.dart';

void main() {
  // Law 3ayzeen negarab mn 8eir el Android app, nesha8al DEMO.
  const demo = bool.fromEnvironment('DEMO');
  final repo = demo ? ActivityRepository() : ActivityRepository.withNativeData();
  runApp(TimeTraceApp(repository: repo, demo: demo));
}

class TimeTraceApp extends StatelessWidget {
  const TimeTraceApp({super.key, required this.repository, this.demo = false});
  final bool demo;

  final ActivityRepository repository;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GoalProvider(
        loadActivities: repository.getActivities,
        loadCategories: repository.getCategories,
        refreshSource: repository.refresh,
      )..init(),
      child: MaterialApp(
        title: 'TimeTrace',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: MainShell(repository: repository, demo: demo),
      ),
    );
  }
}

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key, required this.repository});
  final ActivityRepository repository;

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  ActivityRepository get _repository => widget.repository;

  List<Activity> _activities = [];
  List<Category> _categories = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      List<Activity> activities =
          await _repository.getActivities();

      List<Category> categories =
          await _repository.getCategories();

      if (!mounted) return;

      setState(() {
        _activities = activities;
        _categories = categories;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Failed to load data: $e';
        _isLoading = false;
      });
    }
  }

  String _getCategoryName(int? categoryId) {
    if (categoryId == null) {
      return 'Uncategorized';
    }

    for (Category category in _categories) {
      if (category.categoryId == categoryId) {
        return category.name;
      }
    }

    return 'Unknown Category';
  }

  String _formatTime(DateTime time) {
    String hour = time.hour.toString().padLeft(2, '0');
    String minute = time.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  String _formatDate(DateTime time) {
    return '${time.day}/${time.month}/${time.year}';
  }

  Widget _buildActivityCard(Activity activity) {
    String categoryName =
        _getCategoryName(activity.categoryId);

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 6,
      ),
      child: ListTile(
        leading: CircleAvatar(
          child: const Icon(Icons.access_time),
        ),
        title: Text(
          activity.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(categoryName),
            Text(
              '${_formatDate(activity.startTime)}'
              ' • ${_formatTime(activity.startTime)}',
            ),
          ],
        ),
        trailing: Text(
          durationText(activity.durationSeconds),
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TimeTrace'),
        actions: [
          IconButton(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh activities',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_errorMessage!),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _loadData,
                        child: const Text('Try Again'),
                      ),
                    ],
                  ),
                )
              : _activities.isEmpty
                  ? const Center(
                      child: Text('No activities found.'),
                    )
                  : Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Your Activities',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          child: Text(
                            '${_activities.length} activities'
                            ' • ${_categories.length} categories',
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: ListView.builder(
                            itemCount: _activities.length,
                            itemBuilder: (context, index) {
                              return _buildActivityCard(
                                _activities[index],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.repository, required this.demo});
  final bool demo;
  final ActivityRepository repository;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          ActivityScreen(repository: widget.repository),
          const GoalsPage(),
          // El tab el talet byesma3 le nafs el provider.
          AnalyticsDashboard(
            demo: widget.demo,
            onGoals: () => setState(() => _index = 1),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) {
          setState(() => _index = i);
          if (i == 1 || i == 2) context.read<GoalProvider>().refresh();
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt),
            label: 'Activities',
          ),
          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag),
            label: 'Goals',
          ),
          NavigationDestination(icon: Icon(Icons.insights), label: 'Analytics'),
        ],
      ),
    );
  }
}