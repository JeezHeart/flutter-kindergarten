import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../widgets/ui_components.dart';

class ShapesLearningCategory extends StatefulWidget {
  const ShapesLearningCategory({super.key});

  @override
  State<ShapesLearningCategory> createState() => _ShapesLearningCategoryState();
}

class _ShapesLearningCategoryState extends State<ShapesLearningCategory> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  int _currentShapeIndex = 0;
  bool _isPlayingAudio = false;
  bool _showGrid = true; // Toggle between grid view and shape detail view

  // Shapes data with colors, emojis, and examples
  final List<Map<String, dynamic>> _shapes = [
    {
      'name': 'Circle',
      'emoji': '⭕',
      'color': Colors.red,
      'sides': 'Round',
      'examples': ['🌕', '⚽', '🍪', '🎯', '🔴']
    },
    {
      'name': 'Square',
      'emoji': '⬜',
      'color': Colors.blue,
      'sides': '4 equal sides',
      'examples': ['📦', '🧊', '🎲', '🟦', '🔲']
    },
    {
      'name': 'Triangle',
      'emoji': '🔺',
      'color': Colors.green,
      'sides': '3 sides',
      'examples': ['🏔️', '⛰️', '🔻', '🔺', '🎪']
    },
    {
      'name': 'Rectangle',
      'emoji': '📱',
      'color': Colors.orange,
      'sides': '4 sides',
      'examples': ['📱', '💳', '📄', '🚪', '📺']
    },
    {
      'name': 'Diamond',
      'emoji': '💎',
      'color': Colors.purple,
      'sides': '4 points',
      'examples': ['💎', '♦️', '🔶', '🔸', '⬥']
    },
    {
      'name': 'Star',
      'emoji': '⭐',
      'color': Colors.yellow,
      'sides': '5 points',
      'examples': ['⭐', '🌟', '✨', '🎖️', '🔯']
    },
    {
      'name': 'Heart',
      'emoji': '❤️',
      'color': Colors.pink,
      'sides': 'Special',
      'examples': ['❤️', '💖', '💝', '💕', '♥️']
    },
    {
      'name': 'Oval',
      'emoji': '🥚',
      'color': Colors.teal,
      'sides': 'Round',
      'examples': ['🥚', '🏈', '🫒', '🔵', '⭕']
    },
    {
      'name': 'Pentagon',
      'emoji': '⬟',
      'color': Colors.indigo,
      'sides': '5 sides',
      'examples': ['🏠', '⬟', '🔷', '🏛️', '🎪']
    },
    {
      'name': 'Hexagon',
      'emoji': '⬡',
      'color': Colors.amber,
      'sides': '6 sides',
      'examples': ['⬡', '🔩', '🍯', '⚡', '🔸']
    }
  ];

  @override
  void initState() {
    super.initState();
    _playCurrentShapeAudio();
  }

  Future<void> _playCurrentShapeAudio() async {
    if (_isPlayingAudio) return;
    
    setState(() {
      _isPlayingAudio = true;
    });

    try {
      final currentShape = _shapes[_currentShapeIndex];
      final shapeName = currentShape['name'].toLowerCase();
      
      // Play audio for the shape pronunciation
      await _audioPlayer.play(AssetSource('audio/sounds/shape_$shapeName.mp3'));
      
      
    } catch (e) {
      // If audio file doesn't exist, we'll just show a visual feedback
      print('Audio file not found for shape ${_shapes[_currentShapeIndex]['name']}');
    }

    setState(() {
      _isPlayingAudio = false;
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentShape = _shapes[_currentShapeIndex];
    final progress = (_currentShapeIndex + 1) / _shapes.length;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              currentShape['color'].withOpacity(0.2),
              currentShape['color'].withOpacity(0.05),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              _buildHeader(),
              
              // Main content - either grid or shape detail
              Expanded(
                child: _showGrid 
                  ? _buildGrid() 
                  : Center(child: _buildShapeDisplay(currentShape)),
              ),
              
              // Controls - different based on view
              if (_showGrid) 
                _buildGridControls()
              else 
                _buildShapeControls(progress),
              
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_back,
                color: Color(0xFF58CC02),
                size: 20,
              ),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Title
          Expanded(
            child: Text(
              _showGrid ? '🔷 Choose a Shape' : '🔷 Shape Learning',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF58CC02),
                letterSpacing: 0.5,
              ),
            ),
          ),
          
          // View toggle button
          GestureDetector(
            onTap: () {
              setState(() {
                _showGrid = !_showGrid;
              });
            },
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _showGrid ? Icons.list : Icons.grid_view,
                color: const Color(0xFF58CC02),
                size: 20,
              ),
            ),
          ),
          
          const SizedBox(width: 8),
          
          // Learning Icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.green.shade200),
            ),
            child: const Center(
              child: Text(
                '🔷',
                style: TextStyle(fontSize: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        physics: const BouncingScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, // 3 columns for better layout with 10 shapes
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.9, // Slightly taller cards
        ),
        itemCount: _shapes.length,
        itemBuilder: (context, index) {
          final shape = _shapes[index];
          final isSelected = index == _currentShapeIndex;
          
          return GestureDetector(
            onTap: () {
              setState(() {
                _currentShapeIndex = index;
                _showGrid = false; // Switch to detail view
              });
              _playCurrentShapeAudio();
            },
            child: Container(
              decoration: BoxDecoration(
                color: isSelected 
                  ? shape['color'] 
                  : shape['color'].withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected 
                    ? shape['color'] 
                    : shape['color'].withOpacity(0.3),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Emoji
                  Text(
                    shape['emoji'],
                    style: const TextStyle(fontSize: 28),
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Shape name
                  Text(
                    shape['name'],
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: isSelected ? Colors.white : shape['color'],
                      letterSpacing: 0.3,
                    ),
                  ),
                  
                  const SizedBox(height: 4),
                  
                  // Example emojis
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: shape['examples'].take(3).map<Widget>((example) => 
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1),
                        child: Text(example, style: const TextStyle(fontSize: 8)),
                      )
                    ).toList(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildShapeDisplay(Map<String, dynamic> shape) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: shape['color'].withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: shape['color'].withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Large shape emoji
          Text(
            shape['emoji'],
            style: const TextStyle(fontSize: 100),
          ),
          
          const SizedBox(height: 24),
          
          // Shape name
          Text(
            shape['name'],
            style: TextStyle(
              fontSize: 68,
              fontWeight: FontWeight.w900,
              color: shape['color'],
              letterSpacing: 2.0,
              shadows: [
                Shadow(
                  color: Colors.black26,
                  offset: Offset(3, 3),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Sides info
          Text(
            'Has ${shape['sides']}',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: shape['color'].withOpacity(0.8),
              letterSpacing: 0.5,
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Example objects
          Text(
            'Examples:',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: shape['color'],
              letterSpacing: 0.3,
            ),
          ),
          
          const SizedBox(height: 12),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: shape['examples'].map<Widget>((example) => 
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(example, style: const TextStyle(fontSize: 32)),
              )
            ).toList(),
          ),
          
          const SizedBox(height: 24),
          
          // Audio button
          GestureDetector(
            onTap: _playCurrentShapeAudio,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: shape['color'],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _isPlayingAudio ? Icons.volume_up : Icons.play_arrow,
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _isPlayingAudio ? 'Playing...' : 'Listen',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridControls() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Tap any shape to learn!',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _shapes[_currentShapeIndex]['color'],
              letterSpacing: 0.3,
            ),
          ),
          
          const SizedBox(height: 8),
          
          Text(
            'Current: ${_shapes[_currentShapeIndex]['name']}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF58CC02),
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShapeControls(double progress) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Progress text
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Shape ${_currentShapeIndex + 1} of ${_shapes.length}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF58CC02),
                  letterSpacing: 0.3,
                ),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF58CC02),
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Previous and Next buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Previous button
              GestureDetector(
                onTap: _currentShapeIndex > 0 ? _goToPrevious : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: _currentShapeIndex > 0 
                      ? _shapes[_currentShapeIndex]['color']
                      : Colors.grey[300],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.arrow_back,
                        color: _currentShapeIndex > 0 ? Colors.white : Colors.grey[600],
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Previous',
                        style: TextStyle(
                          color: _currentShapeIndex > 0 ? Colors.white : Colors.grey[600],
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Next button
              GestureDetector(
                onTap: _currentShapeIndex < _shapes.length - 1 ? _goToNext : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: _currentShapeIndex < _shapes.length - 1 
                      ? _shapes[_currentShapeIndex]['color']
                      : Colors.grey[300],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Next',
                        style: TextStyle(
                          color: _currentShapeIndex < _shapes.length - 1 ? Colors.white : Colors.grey[600],
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.arrow_forward,
                        color: _currentShapeIndex < _shapes.length - 1 ? Colors.white : Colors.grey[600],
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _goToPrevious() {
    if (_currentShapeIndex > 0) {
      setState(() {
        _currentShapeIndex--;
      });
      _playCurrentShapeAudio();
    }
  }

  void _goToNext() {
    if (_currentShapeIndex < _shapes.length - 1) {
      setState(() {
        _currentShapeIndex++;
      });
      _playCurrentShapeAudio();
    }
  }
}
