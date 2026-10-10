import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';
import '../../widgets/ui_components.dart';

class AlphabetLearningCategory extends StatefulWidget {
  const AlphabetLearningCategory({super.key});

  @override
  State<AlphabetLearningCategory> createState() => _AlphabetLearningCategoryState();
}

class _AlphabetLearningCategoryState extends State<AlphabetLearningCategory> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  StreamSubscription<void>? _onCompleteSub;

  int _currentLetterIndex = 0;
  bool _isPlayingAudio = false;
  bool _showGrid = true; // Toggle between grid view and letter detail view

  // Alphabet data with uppercase, lowercase, and colors
  final List<Map<String, dynamic>> _alphabet = [
    {'upper': 'A', 'lower': 'a', 'color': Colors.red, 'emoji': '🍎'},
    
    {'upper': 'B', 'lower': 'b', 'color': Colors.blue, 'emoji': '🏀'},
    {'upper': 'C', 'lower': 'c', 'color': Colors.green, 'emoji': '🐱'},
    {'upper': 'D', 'lower': 'd', 'color': Colors.orange, 'emoji': '🐕'},
    {'upper': 'E', 'lower': 'e', 'color': Colors.purple, 'emoji': '🐘'},
    {'upper': 'F', 'lower': 'f', 'color': Colors.pink, 'emoji': '🐟'},
    {'upper': 'G', 'lower': 'g', 'color': Colors.teal, 'emoji': '👩🏻'},
    {'upper': 'H', 'lower': 'h', 'color': Colors.indigo, 'emoji': '🧢'},
    {'upper': 'I', 'lower': 'i', 'color': Colors.amber, 'emoji': '❄️'},
    {'upper': 'J', 'lower': 'j', 'color': Colors.cyan, 'emoji': '🧃'},
    {'upper': 'K', 'lower': 'k', 'color': Colors.deepOrange, 'emoji': '🦘'},
    {'upper': 'L', 'lower': 'l', 'color': Colors.lightGreen, 'emoji': '🦁'},
    {'upper': 'M', 'lower': 'm', 'color': Colors.deepPurple, 'emoji': '🐒'},
    {'upper': 'N', 'lower': 'n', 'color': Colors.brown, 'emoji': '👃🏻'},
    {'upper': 'O', 'lower': 'o', 'color': Colors.redAccent, 'emoji': '🦑'},
    {'upper': 'P', 'lower': 'p', 'color': Colors.blueAccent, 'emoji': '🐷'},
    {'upper': 'Q', 'lower': 'q', 'color': Colors.greenAccent, 'emoji': '👸🏻'},
    {'upper': 'R', 'lower': 'r', 'color': Colors.orangeAccent, 'emoji': '💍'},
    {'upper': 'S', 'lower': 's', 'color': Colors.purpleAccent, 'emoji': '🌤️'},
    {'upper': 'T', 'lower': 't', 'color': Colors.tealAccent, 'emoji': '🚂'},
    {'upper': 'U', 'lower': 'u', 'color': Colors.indigoAccent, 'emoji': '☔'},
    {'upper': 'V', 'lower': 'v', 'color': Colors.amberAccent, 'emoji': '🚐'},
    {'upper': 'W', 'lower': 'w', 'color': Colors.cyanAccent, 'emoji': '⌚'},
    {'upper': 'X', 'lower': 'x', 'color': Colors.deepOrangeAccent, 'emoji': '📦'},
    {'upper': 'Y', 'lower': 'y', 'color': Colors.lightGreenAccent, 'emoji': '🪀'},
    {'upper': 'Z', 'lower': 'z', 'color': Colors.deepPurpleAccent, 'emoji': '🦏'},
  ];

  @override
  void initState() {
    super.initState();
    // Remove auto-play on init
  }

  Future<void> _playCurrentLetterAudio() async {
    // Stop any currently playing audio
    await _audioPlayer.stop();
    
    if (_isPlayingAudio) {
      // If already playing, stop and reset state
      setState(() {
        _isPlayingAudio = false;
      });
      return;
    }
    
    setState(() {
      _isPlayingAudio = true;
    });

    try {
      final currentLetter = _alphabet[_currentLetterIndex];
      final letter = currentLetter['upper'].toLowerCase();
      
      // Play audio for the letter pronunciation
      await _audioPlayer.play(AssetSource('audio/sounds/alphabet_$letter.mp3'));
      // Listen for completion to reset state
      await _onCompleteSub?.cancel();
      _onCompleteSub = _audioPlayer.onPlayerComplete.listen((_) {
        if (!mounted) return;
        setState(() {
          _isPlayingAudio = false;
        });
      });
    } catch (e) {
      // If audio file doesn't exist, we'll just show a visual feedback
      print('Audio file not found for letter ${_alphabet[_currentLetterIndex]['upper']}');
      if (mounted) {
        setState(() {
          _isPlayingAudio = false;
        });
      }
    }
  }


  @override
  void dispose() {
    _audioPlayer.dispose();
    _onCompleteSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentLetter = _alphabet[_currentLetterIndex];
    final progress = (_currentLetterIndex + 1) / _alphabet.length;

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
                  
                  // Main content - either grid or letter detail
                  Expanded(
                    child: _showGrid 
                      ? _buildGrid() 
                      : Center(child: _buildLetterDisplay(currentLetter)),
                  ),
                  
                  // Controls - different based on view
                  if (_showGrid) 
                    _buildGridControls()
                  else 
                    _buildLetterControls(progress),
                  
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
                  '📚',
                  style: TextStyle(fontSize: 20),
                ),
                const SizedBox(width: 8),
                Text(
                  _showGrid ? 'CHOOSE LETTER' : 'ALPHABET LEARNING',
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
          
          // View toggle button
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
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;
    final isTablet = width >= 600;
    final columns = isTablet ? 6 : (isSmall ? 3 : 4);
    final aspect = isTablet ? 1.0 : 0.9;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: GridView.builder(
        physics: const BouncingScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: aspect,
        ),
        itemCount: _alphabet.length,
        itemBuilder: (context, index) {
          final letter = _alphabet[index];
          final isSelected = index == _currentLetterIndex;
          
          return GestureDetector(
            onTap: () {
              // Stop any playing audio when selecting a new letter
              _audioPlayer.stop();
              setState(() {
                _currentLetterIndex = index;
                _showGrid = false; // Switch to detail view
                _isPlayingAudio = false;
              });
              // Don't auto-play audio, let user press Listen button
            },
            child: Container(
              decoration: BoxDecoration(
                color: isSelected 
                  ? letter['color'] 
                  : Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected 
                    ? letter['color'] 
                    : letter['color'].withOpacity(0.3),
                  width: isSelected ? 3 : 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Emoji
                  Text(
                    letter['emoji'],
                    style: const TextStyle(fontSize: 32),
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Letters
                  Text(
                    '${letter['upper']} ${letter['lower']}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: isSelected ? Colors.white : letter['color'],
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

  Widget _buildLetterDisplay(Map<String, dynamic> letter) {
    final width = MediaQuery.of(context).size.width;
    final emojiSize = width.clamp(280.0, 800.0) * 0.25; // responsive emoji size
    final letterSize = width.clamp(280.0, 800.0) * 0.30; // responsive letter size
    final pad = (width * 0.08).clamp(16.0, 40.0);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24.0),
      padding: EdgeInsets.all(pad),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Emoji
          Text(
            letter['emoji'],
            style: TextStyle(fontSize: emojiSize),
          ),
          
          const SizedBox(height: 24),

          
          // Side-by-side letters
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Uppercase letter
              Text(
                letter['upper'],
                style: TextStyle(
                  fontSize: letterSize,
                  fontWeight: FontWeight.w900,
                  color: letter['color'],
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
              
              const SizedBox(width: 24),
              
              // Lowercase letter
              Text(
                letter['lower'],
                style: TextStyle(
                  fontSize: letterSize,
                  fontWeight: FontWeight.w900,
                  color: letter['color'].withOpacity(0.7),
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
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Audio button 
          GestureDetector(
            onTap: _playCurrentLetterAudio,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: letter['color'],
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
                  const Text(
                    'Listen',
                    style: TextStyle(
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
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Tap any letter to learn!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: _alphabet[_currentLetterIndex]['color'],
              letterSpacing: 0.3,
            ),
          ),
          
          const SizedBox(height: 8),
          
          Text(
            'Current: ${_alphabet[_currentLetterIndex]['upper']} ${_alphabet[_currentLetterIndex]['lower']}',
            style: const TextStyle(
              fontSize: 18,
              color: Color(0xFF185a9d),
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLetterControls(double progress) {
    final width = MediaQuery.of(context).size.width;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Progress text
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Letter ${_currentLetterIndex + 1} of ${_alphabet.length}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF185a9d),
                  letterSpacing: 0.3,
                ),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF43cea2),
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Previous and Next buttons (match Color category)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Previous button
              GestureDetector(
                onTap: _currentLetterIndex > 0 ? _goToPrevious : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: _currentLetterIndex > 0 
                      ? _alphabet[_currentLetterIndex]['color']
                      : Colors.grey[300],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.arrow_back,
                        color: _currentLetterIndex > 0 ? Colors.white : Colors.grey[600],
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Previous',
                        style: TextStyle(
                          color: _currentLetterIndex > 0 ? Colors.white : Colors.grey[600],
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
                onTap: _currentLetterIndex < _alphabet.length - 1 ? _goToNext : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: _currentLetterIndex < _alphabet.length - 1 
                      ? _alphabet[_currentLetterIndex]['color']
                      : Colors.grey[300],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Next',
                        style: TextStyle(
                          color: _currentLetterIndex < _alphabet.length - 1 ? Colors.white : Colors.grey[600],
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.arrow_forward,
                        color: _currentLetterIndex < _alphabet.length - 1 ? Colors.white : Colors.grey[600],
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
    if (_currentLetterIndex > 0) {
      // Stop any playing audio when changing letters
      _audioPlayer.stop();
      setState(() {
        _currentLetterIndex--;
        _isPlayingAudio = false;
      });
      // Don't auto-play audio, let user press Listen button
    }
  }

  void _goToNext() {
    if (_currentLetterIndex < _alphabet.length - 1) {
      // Stop any playing audio when changing letters
      _audioPlayer.stop();
      setState(() {
        _currentLetterIndex++;
        _isPlayingAudio = false;
      });
      // Don't auto-play audio, let user press Listen button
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
