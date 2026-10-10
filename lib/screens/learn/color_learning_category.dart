import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../widgets/ui_components.dart';

class ColorLearningCategory extends StatefulWidget {
  const ColorLearningCategory({super.key});

  @override
  State<ColorLearningCategory> createState() => _ColorLearningCategoryState();
}

class _ColorLearningCategoryState extends State<ColorLearningCategory> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  int _currentColorIndex = 0;
  bool _isPlayingAudio = false;
  bool _showGrid = true; // Toggle between grid view and color detail view

  // Color data with names, colors, and emojis
  final List<Map<String, dynamic>> _colors = [
    {'name': 'Red', 'color': const Color(0xFFE53E3E), 'emoji': '🍎'},
    {'name': 'Blue', 'color': const Color(0xFF3182CE), 'emoji': '🌊'},
    {'name': 'Yellow', 'color': const Color(0xFFD69E2E), 'emoji': '🌞'},
    {'name': 'Green', 'color': const Color(0xFF38A169), 'emoji': '🌿'},
    {'name': 'Orange', 'color': const Color(0xFFDD6B20), 'emoji': '🍊'},
    {'name': 'Pink', 'color': const Color(0xFFD53F8C), 'emoji': '🌸'},
    {'name': 'Purple', 'color': const Color(0xFF805AD5), 'emoji': '🍇'},
    {'name': 'Brown', 'color': const Color(0xFF8B4513), 'emoji': '🐻'},
    {'name': 'Black', 'color': const Color(0xFF2D3748), 'emoji': '🕶️'},
    {'name': 'White', 'color': const Color(0xFFF7FAFC), 'emoji': '☁️'},
  ];

  @override
  void initState() {
    super.initState();
    _playCurrentColorAudio();
  }

  Future<void> _playCurrentColorAudio() async {
    if (_isPlayingAudio) return;
    
    setState(() {
      _isPlayingAudio = true;
    });

    try {
      final currentColor = _colors[_currentColorIndex];
      final colorName = currentColor['name'].toLowerCase();
      
      // Play audio for the color pronunciation
      await _audioPlayer.play(AssetSource('audio/sounds/color_$colorName.mp3'));
      
    } catch (e) {
      // If audio file doesn't exist, we'll just show a visual feedback
      print('Audio file not found for color ${_colors[_currentColorIndex]['name']}');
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
    final currentColor = _colors[_currentColorIndex];
    final progress = (_currentColorIndex + 1) / _colors.length;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF43cea2), // teal-green
              Color(0xFF185a9d), // deep blue
            ],
          ),
        ),
        child: Stack(
          children: [
            // Floating background elements for consistency
            ..._buildFloating3DElements(),
            
            // Main content
            SafeArea(
              child: Column(
                children: [
                  // Header
                  _buildHeader(),
                  
                  // Main content - either grid or color detail
                  Expanded(
                    child: _showGrid 
                      ? _buildGrid() 
                      : Center(child: _buildColorDisplay(currentColor)),
                  ),
                  
                  // Controls - different based on view
                  if (_showGrid) 
                    _buildGridControls()
                  else 
                    _buildColorControls(progress),
                  
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back button
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: const Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          
          // Title with brand pill style
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '🎨',
                  style: TextStyle(fontSize: 20),
                ),
                const SizedBox(width: 8),
                Text(
                  _showGrid ? 'CHOOSE COLOR' : 'COLOR LEARNING',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          
          // View toggle buttonf
          GestureDetector(
            onTap: () {
              setState(() {
                _showGrid = !_showGrid;
              });
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: Icon(
                _showGrid ? Icons.view_list : Icons.grid_view,
                color: Colors.white,
                size: 24,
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
          crossAxisCount: 3, // 3 columns for better color display
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.9,
        ),
        itemCount: _colors.length,
        itemBuilder: (context, index) {
          final color = _colors[index];
          final isSelected = index == _currentColorIndex;
          
          return GestureDetector(
            onTap: () {
              setState(() {
                _currentColorIndex = index;
                _showGrid = false; // Switch to detail view
              });
              _playCurrentColorAudio();
            },
            child: Container(
              decoration: BoxDecoration(
                color: isSelected 
                  ? color['color'] 
                  : color['color'].withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected 
                    ? color['color'] 
                    : color['color'].withOpacity(0.3),
                  width: isSelected ? 3 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Color emoji
                  Text(
                    color['emoji'],
                    style: const TextStyle(fontSize: 32),
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Color name
                  Text(
                    color['name'],
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: isSelected ? Colors.white : color['color'],
                      letterSpacing: 0.3,
                    ),
                  ),
                  
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildColorDisplay(Map<String, dynamic> color) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: color['color'].withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color['color'].withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Large color emoji
          Text(
            color['emoji'],
            style: const TextStyle(fontSize: 100),
          ),
          
          const SizedBox(height: 24),
          
          // Color name
          Text(
            color['name'],
            style: TextStyle(
              fontSize: 52,
              fontWeight: FontWeight.w900,
              color: color['color'],
              letterSpacing: 1.0,
              shadows: [
                Shadow(
                  color: Colors.black26,
                  offset: Offset(2, 2),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Audio button
          GestureDetector(
            onTap: _playCurrentColorAudio,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: color['color'],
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
                      fontWeight: FontWeight.w800,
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
            'Tap any color to learn!',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: _colors[_currentColorIndex]['color'],
              letterSpacing: 0.3,
            ),
          ),
          
          const SizedBox(height: 8),
          
          Text(
            'Current: ${_colors[_currentColorIndex]['name']}',
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF58CC02),
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorControls(double progress) {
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
                'Color ${_currentColorIndex + 1} of ${_colors.length}',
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
                onTap: _currentColorIndex > 0 ? _goToPrevious : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: _currentColorIndex > 0 
                      ? _colors[_currentColorIndex]['color']
                      : Colors.grey[300],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.arrow_back,
                        color: _currentColorIndex > 0 ? Colors.white : Colors.grey[600],
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Previous',
                        style: TextStyle(
                          color: _currentColorIndex > 0 ? Colors.white : Colors.grey[600],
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
                onTap: _currentColorIndex < _colors.length - 1 ? _goToNext : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: _currentColorIndex < _colors.length - 1 
                      ? _colors[_currentColorIndex]['color']
                      : Colors.grey[300],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Next',
                        style: TextStyle(
                          color: _currentColorIndex < _colors.length - 1 ? Colors.white : Colors.grey[600],
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.arrow_forward,
                        color: _currentColorIndex < _colors.length - 1 ? Colors.white : Colors.grey[600],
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
    if (_currentColorIndex > 0) {
      setState(() {
        _currentColorIndex--;
      });
      _playCurrentColorAudio();
    }
  }

  void _goToNext() {
    if (_currentColorIndex < _colors.length - 1) {
      setState(() {
        _currentColorIndex++;
      });
      _playCurrentColorAudio();
    }
  }

  List<Widget> _buildFloating3DElements() {
    return [
      // Floating circles and shapes for background ambiance
      Positioned(
        top: 100,
        left: 50,
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
        ),
      ),
      Positioned(
        top: 200,
        right: 80,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      Positioned(
        bottom: 150,
        left: 30,
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            shape: BoxShape.circle,
          ),
        ),
      ),
      Positioned(
        bottom: 300,
        right: 40,
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    ];
  }
}
