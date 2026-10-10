import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/activities_api_service.dart';
import '../services/student_api_service.dart';
import '../models/activity_model.dart';

class LogActivityScreen extends StatefulWidget {
  final String studentId;
  final String studentName;

  const LogActivityScreen({
    Key? key,
    required this.studentId,
    required this.studentName,
  }) : super(key: key);

  @override
  State<LogActivityScreen> createState() => _LogActivityScreenState();
}

class _LogActivityScreenState extends State<LogActivityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _activitiesApi = ActivitiesApiService();
  
  String _selectedCategory = 'learn';
  List<Lesson> _lessons = [];
  Lesson? _selectedLesson;
  bool _isLoadingLessons = false;
  bool _isSubmitting = false;
  
  final _pointsController = TextEditingController();
  final _timeController = TextEditingController();
  final _accuracyController = TextEditingController(text: '100');
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadLessons();
  }

  @override
  void dispose() {
    _pointsController.dispose();
    _timeController.dispose();
    _accuracyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadLessons() async {
    setState(() => _isLoadingLessons = true);
    
    try {
      final lessons = await _activitiesApi.getLessons(category: _selectedCategory);
      setState(() {
        _lessons = lessons;
        _selectedLesson = lessons.isNotEmpty ? lessons[0] : null;
        
        // Auto-fill points and time when lesson selected
        if (_selectedLesson != null) {
          _pointsController.text = _selectedLesson!.pointsValue.toString();
          _timeController.text = _selectedLesson!.estimatedTime.toString();
        }
        
        _isLoadingLessons = false;
      });
    } catch (e) {
      setState(() => _isLoadingLessons = false);
      _showError('Failed to load lessons: $e');
    }
  }

  Future<void> _submitActivity() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedLesson == null) {
      _showError('Please select a lesson');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final success = await _activitiesApi.logActivity(
        studentId: int.parse(widget.studentId),
        activityType: _selectedCategory,
        activityName: _selectedLesson!.title,
        pointsEarned: int.parse(_pointsController.text),
        timeSpent: int.parse(_timeController.text),
        accuracy: double.parse(_accuracyController.text),
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      setState(() => _isSubmitting = false);

      if (success) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Activity logged successfully! Progress updated.',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );
        
        // Go back after short delay
        await Future.delayed(Duration(milliseconds: 500));
        Navigator.pop(context, true); // Return true to indicate success
      } else {
        _showError('Failed to log activity. Please try again.');
      }
    } catch (e) {
      setState(() => _isSubmitting = false);
      _showError('Error: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.white),
            SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
      ),
    );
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
              'Log Activity',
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
      body: _isLoadingLessons
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading lessons...'),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCategorySelector(),
                    SizedBox(height: 20),
                    
                    if (_lessons.isEmpty)
                      _buildEmptyLessons()
                    else ...[
                      _buildLessonSelector(),
                      SizedBox(height: 20),
                      _buildPointsField(),
                      SizedBox(height: 16),
                      _buildTimeField(),
                      SizedBox(height: 16),
                      _buildAccuracyField(),
                      SizedBox(height: 16),
                      _buildNotesField(),
                      SizedBox(height: 32),
                      _buildSubmitButton(),
                    ],
                  ],
                ),
              ),
            ).animate().fadeIn(),
    );
  }

  Widget _buildCategorySelector() {
    final categories = [
      {'value': 'learn', 'label': '📚 Learn', 'color': Color(0xFF4CAF50)},
      {'value': 'play', 'label': '🎮 Play', 'color': Color(0xFF2196F3)},
      {'value': 'songs', 'label': '🎵 Songs', 'color': Color(0xFF9C27B0)},
      {'value': 'achievements', 'label': '🏆 Achievements', 'color': Color(0xFFFF9800)},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: categories.map((cat) {
            final isSelected = _selectedCategory == cat['value'];
            return InkWell(
              onTap: () {
                setState(() {
                  _selectedCategory = cat['value'] as String;
                  _loadLessons();
                });
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? cat['color'] as Color : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected 
                        ? cat['color'] as Color
                        : Colors.grey.shade300,
                    width: 2,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: (cat['color'] as Color).withOpacity(0.3),
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ]
                      : [],
                ),
                child: Text(
                  cat['label'] as String,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildLessonSelector() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Lesson',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 12),
          DropdownButtonFormField<Lesson>(
            value: _selectedLesson,
            decoration: InputDecoration(
              filled: true,
              fillColor: Color(0xFFF5F7FA),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            items: _lessons.map((lesson) {
              return DropdownMenuItem(
                value: lesson,
                child: Row(
                  children: [
                    Text(lesson.emoji, style: TextStyle(fontSize: 24)),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            lesson.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${lesson.pointsValue} pts • ${lesson.estimatedTime} min • ${lesson.difficulty}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged: (lesson) {
              setState(() {
                _selectedLesson = lesson;
                if (lesson != null) {
                  _pointsController.text = lesson.pointsValue.toString();
                  _timeController.text = lesson.estimatedTime.toString();
                }
              });
            },
            validator: (value) {
              if (value == null) return 'Please select a lesson';
              return null;
            },
          ),
          if (_selectedLesson != null) ...[
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _selectedLesson!.description,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPointsField() {
    return _buildTextField(
      controller: _pointsController,
      label: 'Points Earned',
      icon: Icons.stars,
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.isEmpty) return 'Required';
        if (int.tryParse(value) == null) return 'Invalid number';
        return null;
      },
    );
  }

  Widget _buildTimeField() {
    return _buildTextField(
      controller: _timeController,
      label: 'Time Spent (minutes)',
      icon: Icons.access_time,
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.isEmpty) return 'Required';
        if (int.tryParse(value) == null) return 'Invalid number';
        return null;
      },
    );
  }

  Widget _buildAccuracyField() {
    return _buildTextField(
      controller: _accuracyController,
      label: 'Accuracy (%)',
      icon: Icons.trending_up,
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.isEmpty) return 'Required';
        final num = double.tryParse(value);
        if (num == null) return 'Invalid number';
        if (num < 0 || num > 100) return 'Must be 0-100';
        return null;
      },
    );
  }

  Widget _buildNotesField() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.note, color: Colors.blue),
              SizedBox(width: 8),
              Text(
                'Notes (Optional)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          TextFormField(
            controller: _notesController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Add any notes or observations...',
              filled: true,
              fillColor: Color(0xFFF5F7FA),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.blue),
              SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            validator: validator,
            decoration: InputDecoration(
              filled: true,
              fillColor: Color(0xFFF5F7FA),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyLessons() {
    return Container(
      padding: EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.info_outline, size: 64, color: Colors.orange),
            SizedBox(height: 16),
            Text(
              'No lessons available',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Please add lessons to this category first',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF11998e).withOpacity(0.3),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _submitActivity,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: _isSubmitting
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Logging Activity...',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 12),
                  Text(
                    'Log Activity',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
