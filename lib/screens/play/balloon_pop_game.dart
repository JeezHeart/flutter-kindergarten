import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../services/background_music_service.dart';

class Balloon {
  final String letter;
  final bool isPopped;
  final Offset position;
  final Color color;
  final bool isCorrect;
  final double swayOffset;
  final double swaySpeed;

  Balloon({
    required this.letter,
    required this.isPopped,
    required this.position,
    required this.color,
    required this.isCorrect,
    double? swayOffset,
    double? swaySpeed,
  }) : swayOffset = swayOffset ?? (Random().nextDouble() * 20 - 10),
       swaySpeed = swaySpeed ?? (1 + Random().nextDouble() * 0.5);

  Balloon copyWith({
    String? letter,
    bool? isPopped,
    Offset? position,
    Color? color,
    bool? isCorrect,
    double? swayOffset,
    double? swaySpeed,
  }) {
    return Balloon(
      letter: letter ?? this.letter,
      isPopped: isPopped ?? this.isPopped,
      position: position ?? this.position,
      color: color ?? this.color,
      isCorrect: isCorrect ?? this.isCorrect,
      swayOffset: swayOffset ?? this.swayOffset,
      swaySpeed: swaySpeed ?? this.swaySpeed,
    );
  }
}

class BalloonPopGame extends StatefulWidget {
  const BalloonPopGame({Key? key}) : super(key: key);

  @override
  State<BalloonPopGame> createState() => _BalloonPopGameState();
}

class _BalloonPopGameState extends State<BalloonPopGame> with TickerProviderStateMixin {
  final Random _random = Random();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final BackgroundMusicService _bgMusic = BackgroundMusicService();
  
  int score = 0;
  int highScore = 0;
  String currentLetter = 'A';
  List<String> letters = [];
  List<Balloon> balloons = [];
  late AnimationController _controller;
  bool isGameActive = true;

  // Animation controllers for floating effect
  late AnimationController _floatController;
  late Animation<double> _floatAnimation;
  late AnimationController _swayController;
  late Animation<double> _swayAnimation;

  @override
  void initState() {
    super.initState();
    _generateLetters();
    
    // Main game loop controller
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15), // Slower movement for better visibility
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _controller.reset();
          _generateBalloons();
          _controller.forward();
        }
      });

    // Floating animation
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    // Sway animation
    _swayController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _swayAnimation = Tween<double>(begin: -1, end: 1).animate(
      CurvedAnimation(parent: _swayController, curve: Curves.easeInOut),
    );
    
    // Initialize the game
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _generateBalloons();
      _controller.forward();
    });
  }

  void _generateLetters() {
    letters = [];
    // Generate A-Z
    for (int i = 65; i <= 90; i++) {
      letters.add(String.fromCharCode(i));
    }
    // Generate a-z
    for (int i = 97; i <= 122; i++) {
      letters.add(String.fromCharCode(i));
    }
    currentLetter = letters[_random.nextInt(letters.length)];
  }

  void _generateBalloons() {
    setState(() {
      balloons.clear();
      // Create 5-8 balloons with random letters
      int count = 5 + _random.nextInt(4);
      int correctBalloonIndex = _random.nextInt(count);
      
      for (int i = 0; i < count; i++) {
        String letter = i == correctBalloonIndex 
            ? currentLetter 
            : letters[_random.nextInt(letters.length)];
            
        // Random horizontal position (10% - 90% of width)
        double xPos = 0.1 + _random.nextDouble() * 0.8;
        // Use y component as a random speed factor (0.0 - 1.0)
        double yPos = _random.nextDouble();
        
        balloons.add(Balloon(
          letter: letter,
          isPopped: false,
          position: Offset(xPos, yPos),
          color: _getRandomColor(),
          isCorrect: i == correctBalloonIndex,
        ));
      }
    });
  }

  Offset _getRandomPosition() {
    double x = 0.1 + _random.nextDouble() * 0.8; // 10-90% of screen width
    double y = 1.1 + _random.nextDouble() * 0.2; // Vary the starting height slightly
    return Offset(x, y);
  }

  Color _getRandomColor() {
    final colors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.pink,
      Colors.teal,
    ];
    return colors[_random.nextInt(colors.length)];
  }

  Future<void> _playSound(String sound) async {
    await _audioPlayer.stop();
    await _audioPlayer.play(AssetSource('audio/sounds/$sound.mp3'));
  }

  void _onBalloonTap(int index) {
    if (!mounted || !isGameActive || balloons[index].isPopped) return;
    
    setState(() {
      balloons[index] = balloons[index].copyWith(isPopped: true);
      
      if (balloons[index].isCorrect) {
        _playSound('correct');
        // Reward the player but keep the flow continuous
        score++;
        if (score > highScore) highScore = score;
        // Pick a new target letter without resetting all balloons immediately
        currentLetter = letters[_random.nextInt(letters.length)];
        // Immediately generate a fresh group of balloons for the new target
        _generateBalloons();
      } else {
        _playSound('wrong');
        score = 0;
        _showGameOver();
      }
    });
  }

  void _showGameOver() {
    setState(() {
      isGameActive = false;
    });
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Oops!', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('The correct letter was: $currentLetter\nScore: $score\nHigh Score: $highScore'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                score = 0;
                isGameActive = true;
                _generateBalloons();
              });
            },
            child: const Text('Play Again'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _floatController.dispose();
    _swayController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '🎈 Alphabet Balloon Pop',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 20,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: Colors.orange,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 24),
                const SizedBox(width: 4),
                Text(
                  '$score',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF87CEEB), Color(0xFFE0F7FA)],
              ),
            ),
          ),
          
          // Game area
          Column(
            children: [
              const SizedBox(height: 20),
              // Current target letter
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  'Find the letter: $currentLetter',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Balloons area
              Expanded(
                child: Stack(
                  children: List.generate(balloons.length, (index) {
                    final balloon = balloons[index];
                    return AnimatedBuilder(
                      animation: Listenable.merge([_floatAnimation, _swayAnimation]),
                      builder: (context, child) {
                        // Calculate floating offset
                        final double floatOffset = _floatAnimation.value * 5.0; // gentle up/down
                        
                        // Calculate sway offset based on balloon's individual properties
                        final double sway = balloon.swayOffset * _swayAnimation.value * balloon.swaySpeed;

                        // Use the main controller to move balloons from bottom to top.
                        final double screenHeight = MediaQuery.of(context).size.height;
                        // Treat balloon.position.dy as a speed factor between 0.8 and 1.2
                        final double speedFactor = 0.8 + (balloon.position.dy.clamp(0.0, 1.0) * 0.4);
                        final double progress = _controller.value * speedFactor;

                        // Start slightly below the bottom and move above the top
                        final double bottomPosition = -120.0 + progress * (screenHeight + 240.0) + floatOffset;

                        return Positioned(
                          left: MediaQuery.of(context).size.width * balloon.position.dx - 30 + sway,
                          bottom: balloon.isPopped ? screenHeight + 200.0 : bottomPosition,
                          child: GestureDetector(
                            onTap: () => _onBalloonTap(index),
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 300),
                              opacity: balloon.isPopped ? 0 : 1,
                              child: Transform.rotate(
                                angle: sway * 0.01,
                                child: Column(
                                  children: [
                                    Text(
                                      '🎈',
                                      style: TextStyle(
                                        fontSize: 60,
                                        color: balloon.color,
                                        shadows: [
                                          Shadow(
                                            color: Colors.black.withOpacity(0.2),
                                            blurRadius: 4,
                                            offset: const Offset(2, 2),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.black12, width: 2),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.1),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Center(
                                        child: Text(
                                          balloon.letter,
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

