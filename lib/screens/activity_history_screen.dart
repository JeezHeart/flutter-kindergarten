import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/activities_api_service.dart';
import '../models/activity_model.dart';

class ActivityHistoryScreen extends StatefulWidget {
  final String studentId;
  final String studentName;

  const ActivityHistoryScreen({
    Key? key,
    required this.studentId,
    required this.studentName,
  }) : super(key: key);

  @override
  State<ActivityHistoryScreen> createState() => _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends State<ActivityHistoryScreen> {
  final _activitiesApi = ActivitiesApiService();
  
  List<Activity> _activities = [];
  List<Activity> _filteredActivities = [];
  bool _isLoading = true;
  String? _error;
  String _filterCategory = 'all';
  
  Map<String, dynamic>? _stats;

  @override
  void initState() {
    super.initState();
    _loadActivities();
  }

  Future<void> _loadActivities() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final activities = await _activitiesApi.getStudentActivities(
        int.parse(widget.studentId),
      );
      
      final stats = await _activitiesApi.getActivityStats(
        int.parse(widget.studentId),
      );

      setState(() {
        _activities = activities;
        _filteredActivities = activities;
        _stats = stats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _filterActivities(String category) {
    setState(() {
      _filterCategory = category;
      if (category == 'all') {
        _filteredActivities = _activities;
      } else {
        _filteredActivities = _activities
            .where((a) => a.activityType == category)
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Activity History',
              style: TextStyle(
                color: Colors.black87,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              widget.studentName,
              style: TextStyle(
                color: Colors.black54,
                fontSize: 14,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading activities...'),
                ],
              ),
            )
          : _error != null
              ? _buildError()
              : _activities.isEmpty
                  ? _buildEmpty()
                  : RefreshIndicator(
                      onRefresh: _loadActivities,
                      child: SingleChildScrollView(
                        physics: AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_stats != null) _buildStats(),
                            SizedBox(height: 20),
                            _buildFilterChips(),
                            SizedBox(height: 20),
                            _buildActivitiesList(),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(),
    );
  }

  Widget _buildStats() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF11998e).withOpacity(0.3),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            '📊 Activity Summary',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  '${_stats!['totalActivities']}',
                  'Activities',
                  Icons.check_circle,
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.white.withOpacity(0.3),
              ),
              Expanded(
                child: _buildStatItem(
                  '${_stats!['totalPoints']}',
                  'Points',
                  Icons.stars,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Divider(color: Colors.white.withOpacity(0.3)),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  '${_stats!['totalTime']} min',
                  'Total Time',
                  Icons.access_time,
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.white.withOpacity(0.3),
              ),
              Expanded(
                child: _buildStatItem(
                  '${_stats!['averageAccuracy'].toStringAsFixed(0)}%',
                  'Avg Accuracy',
                  Icons.trending_up,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChips() {
    final filters = [
      {'value': 'all', 'label': '🔷 All', 'color': Colors.grey},
      {'value': 'learn', 'label': '📚 Learn', 'color': Color(0xFF4CAF50)},
      {'value': 'play', 'label': '🎮 Play', 'color': Color(0xFF2196F3)},
      {'value': 'songs', 'label': '🎵 Songs', 'color': Color(0xFF9C27B0)},
      {'value': 'achievements', 'label': '🏆 Achievements', 'color': Color(0xFFFF9800)},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final isSelected = _filterCategory == filter['value'];
          final count = filter['value'] == 'all'
              ? _activities.length
              : _activities.where((a) => a.activityType == filter['value']).length;

          return Padding(
            padding: EdgeInsets.only(right: 8),
            child: FilterChip(
              selected: isSelected,
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(filter['label'] as String),
                  SizedBox(width: 4),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? Colors.white.withOpacity(0.3)
                          : (filter['color'] as Color).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : filter['color'] as Color,
                      ),
                    ),
                  ),
                ],
              ),
              backgroundColor: Colors.white,
              selectedColor: filter['color'] as Color,
              checkmarkColor: Colors.white,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
              ),
              onSelected: (selected) {
                if (selected) {
                  _filterActivities(filter['value'] as String);
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActivitiesList() {
    if (_filteredActivities.isEmpty) {
      return Container(
        padding: EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.filter_list_off, size: 64, color: Colors.grey.shade400),
              SizedBox(height: 16),
              Text(
                'No activities in this category',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: _filteredActivities.asMap().entries.map((entry) {
        final index = entry.key;
        final activity = entry.value;
        return _buildActivityCard(activity, index);
      }).toList(),
    );
  }

  Widget _buildActivityCard(Activity activity, int index) {
    final color = _getCategoryColor(activity.activityType);

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(
          left: BorderSide(color: color, width: 4),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: EdgeInsets.all(16),
        leading: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              activity.emoji,
              style: TextStyle(fontSize: 32),
            ),
          ),
        ),
        title: Text(
          activity.activityName,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                _buildInfoChip(
                  Icons.stars,
                  '${activity.pointsEarned} pts',
                  Colors.orange,
                ),
                _buildInfoChip(
                  Icons.access_time,
                  '${activity.timeSpent} min',
                  Colors.blue,
                ),
                _buildInfoChip(
                  Icons.trending_up,
                  '${activity.accuracy.toStringAsFixed(0)}%',
                  Colors.green,
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              _formatDate(activity.activityDate),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            if (activity.notes != null && activity.notes!.isNotEmpty) ...[
              SizedBox(height: 8),
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  activity.notes!,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ).animate().slideX(
      begin: 0.2,
      delay: Duration(milliseconds: index * 50),
    ).fadeIn();
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'learn':
        return Color(0xFF4CAF50);
      case 'play':
        return Color(0xFF2196F3);
      case 'songs':
        return Color(0xFF9C27B0);
      case 'achievements':
        return Color(0xFFFF9800);
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inSeconds < 60) {
      return 'Just now';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes} minute${diff.inMinutes > 1 ? 's' : ''} ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours} hour${diff.inHours > 1 ? 's' : ''} ago';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} day${diff.inDays > 1 ? 's' : ''} ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  Widget _buildEmpty() {
    return Center(
      child: Container(
        padding: EdgeInsets.all(40),
        margin: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.history,
              size: 80,
              color: Colors.grey.shade300,
            ),
            SizedBox(height: 20),
            Text(
              'No Activities Yet',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Start logging activities to see them here!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Container(
        padding: EdgeInsets.all(40),
        margin: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: Colors.red.shade300,
            ),
            SizedBox(height: 20),
            Text(
              'Failed to Load',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 12),
            Text(
              _error ?? 'Unknown error',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loadActivities,
              child: Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
