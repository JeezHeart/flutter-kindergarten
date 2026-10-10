import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/ui_components.dart';
import '../models/student_progress_model.dart';
import '../services/student_api_service.dart';
import '../config/api_config.dart';
import 'log_activity_screen.dart';
import 'activity_history_screen.dart';

class TeacherTrackingScreen extends StatefulWidget {
  @override
  State<TeacherTrackingScreen> createState() => _TeacherTrackingScreenState();
}

class _TeacherTrackingScreenState extends State<TeacherTrackingScreen> with TickerProviderStateMixin {
  late AnimationController _floatController;
  late Animation<Offset> _floatAnimation;
  
  String _selectedFilter = 'All Students';
  String _sortBy = 'Progress';
  
  // API Service
  final StudentApiService _apiService = StudentApiService();
  
  // Students data from API or offline fallback
  List<StudentProgress> _students = [];
  bool _isLoading = true;
  bool _isOnline = false;
  String? _errorMessage;
  ClassroomStats _classroomStats = ClassroomStats(
    totalStudents: 0,
    averageProgress: 0.0,
    totalAchievements: 0,
    mostPopularCategory: 'Alphabet',
    classAccuracy: 0.0,
    totalClassTime: 0,
  );

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _floatAnimation = Tween<Offset>(
      begin: const Offset(0, 0),
      end: const Offset(0, -0.1),
    ).animate(CurvedAnimation(parent: _floatController, curve: Curves.easeInOut));
    _floatController.repeat(reverse: true);
    
    // Load students from API or use offline data
    _loadStudents();
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  /// Load students from API with offline fallback
  Future<void> _loadStudents() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // Print connection info for debugging
    ApiConfig.printConnectionInfo();

    try {
      // Try to fetch from API
      print('🔄 Attempting to load students from API...');
      final students = await _apiService.getAllStudents();
      
      setState(() {
        _students = students;
        _isOnline = true;
        _isLoading = false;
        _calculateClassroomStats();
      });
      
      print('✅ Loaded ${students.length} students from API');
    } catch (e) {
      // If API fails, use offline sample data
      print('⚠️ API failed, using offline sample data: $e');
      
      setState(() {
        _isOnline = false;
        _errorMessage = e.toString();
        _isLoading = false;
      });
      
      _loadSampleData();
    }
  }

  /// Offline fallback - Load sample data when API is unavailable
  void _loadSampleData() {
    // Sample student data
    _students = [
      StudentProgress(
        studentId: '1',
        studentName: 'Emma Johnson',
        lastActivity: DateTime.now().subtract(const Duration(hours: 2)),
        totalPoints: 1250,
        currentLevel: 5,
        categoryProgress: {
          'Alphabet': CategoryProgress(
            categoryName: 'Alphabet',
            completedLessons: 20,
            totalLessons: 26,
            accuracy: 0.92,
            lastAccessed: DateTime.now().subtract(const Duration(hours: 2)),
            timeSpent: 45,
            completedTopics: ['A-F', 'G-M', 'N-S'],
          ),
          'Colors': CategoryProgress(
            categoryName: 'Colors',
            completedLessons: 8,
            totalLessons: 12,
            accuracy: 0.88,
            lastAccessed: DateTime.now().subtract(const Duration(days: 1)),
            timeSpent: 25,
            completedTopics: ['Primary Colors', 'Secondary Colors'],
          ),
        },
        unlockedAchievements: ['first_letter', 'color_master', 'quick_learner'],
        totalPlayTime: 120,
        overallProgress: 0.75,
      ),
      StudentProgress(
        studentId: '2',
        studentName: 'Liam Chen',
        lastActivity: DateTime.now().subtract(const Duration(hours: 5)),
        totalPoints: 980,
        currentLevel: 4,
        categoryProgress: {
          'Alphabet': CategoryProgress(
            categoryName: 'Alphabet',
            completedLessons: 15,
            totalLessons: 26,
            accuracy: 0.85,
            lastAccessed: DateTime.now().subtract(const Duration(hours: 5)),
            timeSpent: 35,
            completedTopics: ['A-F', 'G-M'],
          ),
          'Numbers': CategoryProgress(
            categoryName: 'Numbers',
            completedLessons: 6,
            totalLessons: 10,
            accuracy: 0.90,
            lastAccessed: DateTime.now().subtract(const Duration(hours: 3)),
            timeSpent: 20,
            completedTopics: ['1-5', '6-10'],
          ),
        },
        unlockedAchievements: ['first_letter', 'number_ninja'],
        totalPlayTime: 85,
        overallProgress: 0.62,
      ),
      StudentProgress(
        studentId: '3',
        studentName: 'Sophia Martinez',
        lastActivity: DateTime.now().subtract(const Duration(days: 1)),
        totalPoints: 1580,
        currentLevel: 6,
        categoryProgress: {
          'Alphabet': CategoryProgress(
            categoryName: 'Alphabet',
            completedLessons: 26,
            totalLessons: 26,
            accuracy: 0.96,
            lastAccessed: DateTime.now().subtract(const Duration(days: 1)),
            timeSpent: 60,
            completedTopics: ['A-F', 'G-M', 'N-S', 'T-Z'],
          ),
          'Colors': CategoryProgress(
            categoryName: 'Colors',
            completedLessons: 12,
            totalLessons: 12,
            accuracy: 0.94,
            lastAccessed: DateTime.now().subtract(const Duration(days: 1)),
            timeSpent: 40,
            completedTopics: ['Primary Colors', 'Secondary Colors', 'Color Mixing'],
          ),
        },
        unlockedAchievements: ['first_letter', 'color_master', 'alphabet_champion', 'perfectionist'],
        totalPlayTime: 180,
        overallProgress: 0.95,
      ),
    ];

    // Calculate classroom stats
    _calculateClassroomStats();
  }

  /// Calculate classroom statistics from student data
  void _calculateClassroomStats() {
    if (_students.isEmpty) {
      _classroomStats = ClassroomStats(
        totalStudents: 0,
        averageProgress: 0.0,
        totalAchievements: 0,
        mostPopularCategory: 'N/A',
        classAccuracy: 0.0,
        totalClassTime: 0,
      );
      return;
    }

    _classroomStats = ClassroomStats(
      totalStudents: _students.length,
      averageProgress: _students.map((s) => s.overallProgress).reduce((a, b) => a + b) / _students.length,
      totalAchievements: _students.map((s) => s.unlockedAchievements.length).reduce((a, b) => a + b),
      mostPopularCategory: 'Alphabet',
      classAccuracy: 0.91,
      totalClassTime: _students.map((s) => s.totalPlayTime).reduce((a, b) => a + b),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF667eea), // Vibrant blue
              Color(0xFF764ba2), // Purple
              Color(0xFFf093fb), // Pink
              Color(0xFFf5576c), // Coral
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Floating elements
              ..._buildFloatingElements(),
              
              // Main content
              _isLoading
                ? _buildLoadingIndicator()
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Header
                        _buildHeader(),
                        
                        const SizedBox(height: 20),
                        
                        // Connection Status Badge
                        _buildConnectionStatus(),
                        
                        const SizedBox(height: 20),
                        
                        // Classroom Overview
                        _buildClassroomOverview(),
                        
                        const SizedBox(height: 25),
                        
                        // Filters and Controls
                        _buildFiltersAndControls(),
                        
                        const SizedBox(height: 25),
                        
                        // Student List
                        _buildStudentList(),
                      ],
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  /// Loading indicator while fetching data from API
  Widget _buildLoadingIndicator() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
          const SizedBox(height: 20),
          Text(
            'Loading students from database...',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            ApiConfig.studentsApiUrl,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 12,
              fontFamily: 'monospace',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Connection status badge showing online/offline mode
  Widget _buildConnectionStatus() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: _isOnline 
          ? const Color(0xFF58CC02).withOpacity(0.9)
          : Colors.orange.withOpacity(0.9),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: (_isOnline ? const Color(0xFF58CC02) : Colors.orange).withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _isOnline ? Icons.cloud_done : Icons.cloud_off,
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 10),
          Text(
            _isOnline 
              ? '🌐 Connected to Database' 
              : '📱 Offline Mode (Sample Data)',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (!_isOnline) ...[
            const SizedBox(width: 10),
            GestureDetector(
              onTap: _loadStudents,
              child: const Icon(
                Icons.refresh,
                color: Colors.white,
                size: 20,
              ),
            ),
          ],
        ],
      ),
    ).animate()
      .fadeIn(duration: const Duration(milliseconds: 400))
      .slideY(begin: -0.2, duration: const Duration(milliseconds: 400));
  }

  Widget _buildHeader() {
    return UiComponents.card(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF43cea2), // teal-green
          Color(0xFF185a9d), // deep blue
        ],
      ),
      elevation: 20,
      borderRadius: 28,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Header with brand pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(Icons.arrow_back_ios_new, color: Colors.white70, size: 18),
              ),
              UiComponents.brandPill(text: 'TEACHER DASHBOARD', icon: Icons.school),
              const Icon(Icons.more_vert, color: Colors.white70),
            ],
          ),
          
          const SizedBox(height: 18),
          
          const Text(
            'Student Progress',
            style: TextStyle(
              color: Colors.white70, 
              fontSize: 20, 
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'TRACKING',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.0,
              shadows: [
                Shadow(
                  color: Colors.black26,
                  offset: Offset(2, 2),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'CLASSROOM INSIGHTS', 
              style: TextStyle(
                color: Colors.white, 
                fontWeight: FontWeight.w800,
                fontSize: 18,
                letterSpacing: 0.8,
              ),
            ),
          ),
          
          const SizedBox(height: 18),
          
          // Teacher mascot
          const Text('👩‍🏫', style: TextStyle(fontSize: 120)),
          
          const SizedBox(height: 10),
          
          Text(
            'Monitor your students\' learning journey!',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildClassroomOverview() {
    return UiComponents.card(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white, Color(0xFFF8F9FA)],
      ),
      elevation: 12,
      borderRadius: 20,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Text(
            'Classroom Overview',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF58CC02),
              letterSpacing: 0.5,
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Stats grid
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            childAspectRatio: 1.5,
            children: [
              _buildStatCard('👥', '${_classroomStats.totalStudents}', 'Total Students', const Color(0xFF667eea)),
              _buildStatCard('📊', '${(_classroomStats.averageProgress * 100).toInt()}%', 'Avg Progress', const Color(0xFF58CC02)),
              _buildStatCard('🏆', '${_classroomStats.totalAchievements}', 'Achievements', const Color(0xFFf5576c)),
              _buildStatCard('⏱️', '${_classroomStats.totalClassTime}min', 'Total Time', const Color(0xFF764ba2)),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Most popular category
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFF58CC02).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF58CC02), width: 1),
            ),
            child: Row(
              children: [
                const Text('🔥', style: TextStyle(fontSize: 30)),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Most Popular Category',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        _classroomStats.mostPopularCategory,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF58CC02),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${(_classroomStats.classAccuracy * 100).toInt()}%',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF58CC02),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String emoji, String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, color.withOpacity(0.8)],
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 30)),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersAndControls() {
    return UiComponents.card(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white, Color(0xFFF8F9FA)],
      ),
      elevation: 12,
      borderRadius: 20,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Text(
            'Filter & Sort Students',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF58CC02),
              letterSpacing: 0.5,
            ),
          ),
          
          const SizedBox(height: 15),
          
          Row(
            children: [
              Expanded(
                child: _buildDropdown(
                  'Filter by:',
                  _selectedFilter,
                  ['All Students', 'High Performers', 'Needs Help', 'Recent Activity'],
                  (value) => setState(() => _selectedFilter = value!),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: _buildDropdown(
                  'Sort by:',
                  _sortBy,
                  ['Progress', 'Name', 'Last Activity', 'Points'],
                  (value) => setState(() => _sortBy = value!),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items, Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.withOpacity(0.3)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: const SizedBox(),
            items: items.map((String item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text(item),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildStudentList() {
    List<StudentProgress> filteredStudents = _getFilteredStudents();
    
    return UiComponents.card(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white, Color(0xFFF8F9FA)],
      ),
      elevation: 12,
      borderRadius: 20,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Students (${filteredStudents.length})',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF58CC02),
              letterSpacing: 0.5,
            ),
          ),
          
          const SizedBox(height: 20),
          
          ...filteredStudents.map((student) => _buildStudentCard(student)).toList(),
        ],
      ),
    );
  }

  Widget _buildStudentCard(StudentProgress student) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          // Student header
          Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: const Color(0xFF58CC02),
                child: Text(
                  student.studentName.split(' ').map((n) => n[0]).join(''),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.studentName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF333333),
                      ),
                    ),
                    Text(
                      'Level ${student.currentLevel} • ${student.totalPoints} points',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${(student.overallProgress * 100).toInt()}%',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF58CC02),
                    ),
                  ),
                  Text(
                    _getLastActivityText(student.lastActivity),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          const SizedBox(height: 15),
          
          // Progress bar
          LinearProgressIndicator(
            value: student.overallProgress,
            backgroundColor: Colors.grey.withOpacity(0.2),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF58CC02)),
            minHeight: 8,
          ),
          
          const SizedBox(height: 15),
          
          // Category progress
          Row(
            children: student.categoryProgress.entries.take(3).map((entry) {
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF58CC02).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Text(
                        entry.key,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        '${(entry.value.progressPercentage * 100).toInt()}%',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF58CC02),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          
          const SizedBox(height: 10),
          
          // Achievements
          Row(
            children: [
              const Icon(Icons.emoji_events, color: Color(0xFFf5576c), size: 16),
              const SizedBox(width: 5),
              Text(
                '${student.unlockedAchievements.length} achievements',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
              const Spacer(),
              const Icon(Icons.access_time, color: Color(0xFF764ba2), size: 16),
              const SizedBox(width: 5),
              Text(
                '${student.totalPlayTime}min played',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 15),
          const Divider(height: 1),
          const SizedBox(height: 10),
          
          // Action buttons
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  icon: Icons.add_circle,
                  label: 'Log Activity',
                  color: const Color(0xFF58CC02),
                  onTap: () => _navigateToLogActivity(student),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.history,
                  label: 'History',
                  color: const Color(0xFF667eea),
                  onTap: () => _navigateToHistory(student),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3), width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Future<void> _navigateToLogActivity(StudentProgress student) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LogActivityScreen(
          studentId: student.studentId,
          studentName: student.studentName,
        ),
      ),
    );
    
    // If activity was logged successfully, reload students
    if (result == true) {
      _loadStudents();
    }
  }
  
  void _navigateToHistory(StudentProgress student) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ActivityHistoryScreen(
          studentId: student.studentId,
          studentName: student.studentName,
        ),
      ),
    );
  }

  List<StudentProgress> _getFilteredStudents() {
    List<StudentProgress> filtered = List.from(_students);
    
    // Apply filter
    switch (_selectedFilter) {
      case 'High Performers':
        filtered = filtered.where((s) => s.overallProgress >= 0.8).toList();
        break;
      case 'Needs Help':
        filtered = filtered.where((s) => s.overallProgress < 0.5).toList();
        break;
      case 'Recent Activity':
        filtered = filtered.where((s) => 
          DateTime.now().difference(s.lastActivity).inHours < 24
        ).toList();
        break;
    }
    
    // Apply sort
    switch (_sortBy) {
      case 'Name':
        filtered.sort((a, b) => a.studentName.compareTo(b.studentName));
        break;
      case 'Progress':
        filtered.sort((a, b) => b.overallProgress.compareTo(a.overallProgress));
        break;
      case 'Last Activity':
        filtered.sort((a, b) => b.lastActivity.compareTo(a.lastActivity));
        break;
      case 'Points':
        filtered.sort((a, b) => b.totalPoints.compareTo(a.totalPoints));
        break;
    }
    
    return filtered;
  }

  String _getLastActivityText(DateTime lastActivity) {
    final difference = DateTime.now().difference(lastActivity);
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  List<Widget> _buildFloatingElements() {
    return [
      Positioned(
        top: 100,
        right: 30,
        child: AnimatedBuilder(
          animation: _floatAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, _floatAnimation.value.dy * 20),
              child: const Text('📊', style: TextStyle(fontSize: 30))
                  .animate()
                  .shimmer(duration: const Duration(milliseconds: 2000)),
            );
          },
        ),
      ),
      Positioned(
        bottom: 200,
        left: 20,
        child: AnimatedBuilder(
          animation: _floatAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, -_floatAnimation.value.dy * 15),
              child: const Text('👩‍🏫', style: TextStyle(fontSize: 25))
                  .animate()
                  .shimmer(duration: const Duration(milliseconds: 3000)),
            );
          },
        ),
      ),
    ];
  }
}
