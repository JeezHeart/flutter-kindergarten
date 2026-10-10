import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../widgets/ui_components.dart';

class NumberLearningCategory extends StatefulWidget {
  const NumberLearningCategory({super.key});

  @override
  State<NumberLearningCategory> createState() => _NumberLearningCategoryState();
}

class _NumberLearningCategoryState extends State<NumberLearningCategory> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  int _currentNumberIndex = 0;
  bool _isPlayingAudio = false;
  bool _showGrid = true; // Toggle between grid view and number detail view

  // Numbers data with colors, emojis, and visual examples
  final List<Map<String, dynamic>> _numbers = [
    {'number': '0', 'color': const Color(0xFF9E9E9E), 'emoji': '⭕', 'examples': ['⭕', '🥯', '🍩'], 'word': 'Zero'},
    {'number': '1', 'color': const Color(0xFFE53E3E), 'emoji': '1️⃣', 'examples': ['☝️', '🕐', '🥇'], 'word': 'One'},
    {'number': '2', 'color': const Color(0xFF3182CE), 'emoji': '2️⃣', 'examples': ['✌️', '👀', '🦆'], 'word': 'Two'},
    {'number': '3', 'color': const Color(0xFF38A169), 'emoji': '3️⃣', 'examples': ['🥉', '🍀', '🔺'], 'word': 'Three'},
    {'number': '4', 'color': const Color(0xFFDD6B20), 'emoji': '4️⃣', 'examples': ['🍀', '🐕', '🚗'], 'word': 'Four'},
    {'number': '5', 'color': const Color(0xFF805AD5), 'emoji': '5️⃣', 'examples': ['🖐️', '⭐', '🌟'], 'word': 'Five'},
    {'number': '6', 'color': const Color(0xFF0BC5EA), 'emoji': '6️⃣', 'examples': ['🎲', '🐛', '❄️'], 'word': 'Six'},
    {'number': '7', 'color': const Color(0xFFD53F8C), 'emoji': '7️⃣', 'examples': ['🌈', '🎯', '🔥'], 'word': 'Seven'},
    {'number': '8', 'color': const Color(0xFFD69E2E), 'emoji': '8️⃣', 'examples': ['🕷️', '🐙', '♾️'], 'word': 'Eight'},
    {'number': '9', 'color': const Color(0xFF8B4513), 'emoji': '9️⃣', 'examples': ['🌙', '🎈', '🔢'], 'word': 'Nine'},
    {'number': '10', 'color': const Color(0xFF2D3748), 'emoji': '🔟', 'examples': ['👐', '🦶', '💯'], 'word': 'Ten'},
  ];

  @override
  void initState() {
    super.initState();
    _playCurrentNumberAudio();
  }

  Future<void> _playCurrentNumberAudio() async {
    if (_isPlayingAudio) return;
    
    setState(() {
      _isPlayingAudio = true;
    });

    try {
      final currentNumber = _numbers[_currentNumberIndex];
      final number = currentNumber['number'];
      
      // Play audio for the number pronunciation
      await _audioPlayer.play(AssetSource('audio/sounds/number_$number.mp3'));
      
      
    } catch (e) {
      // If audio file doesn't exist, we'll just show a visual feedback
      print('Audio file not found for number ${_numbers[_currentNumberIndex]['number']}');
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
    final currentNumber = _numbers[_currentNumberIndex];
    final progress = (_currentNumberIndex + 1) / _numbers.length;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              currentNumber['color'].withOpacity(0.2),
              currentNumber['color'].withOpacity(0.05),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              _buildHeader(),
              
              // Main content - either grid or number detail
              Expanded(
                child: _showGrid 
                  ? _buildGrid() 
                  : Center(child: _buildNumberDisplay(currentNumber)),
              ),
              
              // Controls - different based on view
              if (_showGrid) 
                _buildGridControls()
              else 
                _buildNumberControls(progress),
              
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
              _showGrid ? '🔢 Choose a Number' : '🔢 Number Learning',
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
                '🔢',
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
          crossAxisCount: 4, // 4 columns for better layout with 11 numbers
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.9, // Slightly taller cards
        ),
        itemCount: _numbers.length,
        itemBuilder: (context, index) {
          final number = _numbers[index];
          final isSelected = index == _currentNumberIndex;
          
          return GestureDetector(
            onTap: () {
              setState(() {
                _currentNumberIndex = index;
                _showGrid = false; // Switch to detail view
              });
              _playCurrentNumberAudio();
            },
            child: Container(
              decoration: BoxDecoration(
                color: isSelected 
                  ? number['color'] 
                  : number['color'].withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected 
                    ? number['color'] 
                    : number['color'].withOpacity(0.3),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Emoji
                  Text(
                    number['emoji'],
                    style: const TextStyle(fontSize: 28),
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Number
                  Text(
                    number['number'],
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: isSelected ? Colors.white : number['color'],
                      letterSpacing: 0.5,
                    ),
                  ),
                  
                  const SizedBox(height: 4),
                  
                  // Example emojis
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: number['examples'].take(3).map<Widget>((example) => 
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1),
                        child: Text(example, style: const TextStyle(fontSize: 10)),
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

  Widget _buildNumberDisplay(Map<String, dynamic> number) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: number['color'].withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: number['color'].withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Large number emoji
          Text(
            number['emoji'],
            style: const TextStyle(fontSize: 100),
          ),
          
          const SizedBox(height: 24),
          
          // Number and word side by side
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Number
              Text(
                number['number'],
                style: TextStyle(
                  fontSize: 120,
                  fontWeight: FontWeight.w900,
                  color: number['color'],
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
              
              const SizedBox(width: 16),
              
              // Word
              Text(
                number['word'],
                style: TextStyle(
                  fontSize: 52,
                  fontWeight: FontWeight.w800,
                  color: number['color'].withOpacity(0.7),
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
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Example objects
          Text(
            'Examples:',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: number['color'],
              letterSpacing: 0.3,
            ),
          ),
          
          const SizedBox(height: 12),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: number['examples'].map<Widget>((example) => 
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(example, style: const TextStyle(fontSize: 32)),
              )
            ).toList(),
          ),
          
          const SizedBox(height: 24),
          
          // Audio button
          GestureDetector(
            onTap: _playCurrentNumberAudio,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: number['color'],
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
      padding: const EdgeInsets.all(16),
      child: Text(
        'Tap any number to learn more!',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.grey[600],
          letterSpacing: 0.3,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildNumberControls(double progress) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Previous button
          GestureDetector(
            onTap: _currentNumberIndex > 0 ? _goToPrevious : null,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: _currentNumberIndex > 0 ? const Color(0xFF58CC02) : Colors.grey,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Text(
                'Previous',
                style: TextStyle(
                  color: _currentNumberIndex > 0 ? Colors.white : Colors.grey[300],
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
          
          // Grid view button
          GestureDetector(
            onTap: () {
              setState(() {
                _showGrid = true;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF58CC02),
                borderRadius: BorderRadius.circular(25),
              ),
              child: const Text(
                'All Numbers',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
          
          // Next button
          GestureDetector(
            onTap: _currentNumberIndex < _numbers.length - 1 ? _goToNext : null,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: _currentNumberIndex < _numbers.length - 1 ? const Color(0xFF58CC02) : Colors.grey,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Text(
                'Next',
                style: TextStyle(
                  color: _currentNumberIndex < _numbers.length - 1 ? Colors.white : Colors.grey[300],
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _goToPrevious() {
    if (_currentNumberIndex > 0) {
      setState(() {
        _currentNumberIndex--;
      });
    }
  }

  void _goToNext() {
    if (_currentNumberIndex < _numbers.length - 1) {
      setState(() {
        _currentNumberIndex++;
      });
    }
  }
}
