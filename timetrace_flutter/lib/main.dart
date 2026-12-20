
import 'package:flutter/material.dart';

import 'data/activity_repository.dart';
import 'models/activity.dart';
import 'models/category.dart';

void main() {
  runApp(const TimeTraceApp());
}

class TimeTraceApp extends StatelessWidget {
  const TimeTraceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TimeTrace',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
        ),
        useMaterial3: true,
      ),
      home: const ActivityScreen(),
    );
  }
}

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  final ActivityRepository _repository = ActivityRepository();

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
        _errorMessage = 'Failed to load data.';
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
          '${activity.durationMinutes} min',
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
