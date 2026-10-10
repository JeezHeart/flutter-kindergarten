import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/auth_service.dart';
import '../widgets/ui_components.dart';

class AvatarSelectionScreen extends StatefulWidget {
  final String name;
  final String age;

  const AvatarSelectionScreen({
    super.key,
    required this.name,
    required this.age,
  });

  @override
  State<AvatarSelectionScreen> createState() => _AvatarSelectionScreenState();
}

class _AvatarSelectionScreenState extends State<AvatarSelectionScreen> with TickerProviderStateMixin {
  String? _selectedAvatar;
  bool _isLoading = false;
  
  late AnimationController _bounceController;
  late AnimationController _floatController;
  late Animation<double> _bounceAnimation;
  late Animation<Offset> _floatAnimation;

  // Child-friendly avatar options
  final List<Map<String, String>> _avatars = [
    {'emoji': '🐱', 'name': 'Cat'},
    {'emoji': '🐶', 'name': 'Dog'},
    {'emoji': '🐻', 'name': 'Bear'},
    {'emoji': '🦁', 'name': 'Lion'},
    {'emoji': '🐸', 'name': 'Frog'},
    {'emoji': '🐧', 'name': 'Penguin'},
    {'emoji': '🦄', 'name': 'Unicorn'},
    {'emoji': '🐯', 'name': 'Tiger'},
    {'emoji': '🐰', 'name': 'Rabbit'},
    {'emoji': '🐼', 'name': 'Panda'},
    {'emoji': '🦊', 'name': 'Fox'},
    {'emoji': '🐨', 'name': 'Koala'},
    {'emoji': '🐵', 'name': 'Monkey'},
    {'emoji': '🦋', 'name': 'Butterfly'},
    {'emoji': '🐢', 'name': 'Turtle'},
    {'emoji': '🐙', 'name': 'Octopus'},
  ];

  @override
  void initState() {
    super.initState();
    
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _floatController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    
    _bounceAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );
    _floatAnimation = Tween<Offset>(
      begin: const Offset(0, 0),
      end: const Offset(0, -0.1),
    ).animate(CurvedAnimation(parent: _floatController, curve: Curves.easeInOut));
    
    _floatController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  Future<void> _handleAvatarSelection() async {
    if (_selectedAvatar == null) {
      _showErrorDialog('Please choose your favorite avatar!');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    _bounceController.forward().then((_) {
      _bounceController.reverse();
    });

    await Future.delayed(const Duration(seconds: 1));

    bool success = await AuthService().login(
      widget.name,
      widget.age,
      avatar: _selectedAvatar!,
    );

    setState(() {
      _isLoading = false;
    });

    if (success) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      _showErrorDialog('Something went wrong. Please try again!');
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.sentiment_dissatisfied, color: Colors.orange),
            SizedBox(width: 10),
            Text('Oops!'),
          ],
        ),
        content: Text(
          message,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF43cea2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text(
              'OK', 
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            // Floating background elements
            ..._buildFloatingElements(),
            
            SafeArea(
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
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
                        UiComponents.brandPill(text: 'CHOOSE AVATAR', icon: Icons.face),
                        const SizedBox(width: 48), // Balance the back button
                      ],
                    ),
                  ),
                  
                  // Main content
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Column(
                          children: [
                            const SizedBox(height: 20),
                            
                            // Welcome message - homepage style
                            Column(
                              children: [
                                Text(
                                  'Hi ${widget.name}! 👋',
                                  style: const TextStyle(
                                    color: Colors.white70, 
                                    fontSize: 22, 
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                    height: 1.2,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'CHOOSE YOUR AVATAR',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 36,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 2.0,
                                    height: 1.1,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black26,
                                        offset: Offset(2, 2),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  child: const Text(
                                    'PICK YOUR FAVORITE', 
                                    style: TextStyle(
                                      color: Colors.white, 
                                      fontWeight: FontWeight.w800, 
                                      fontSize: 18,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            
                            const SizedBox(height: 30),
                            
                            // Avatar grid
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 4,
                                crossAxisSpacing: 20,
                                mainAxisSpacing: 20,
                                childAspectRatio: 0.9,
                              ),
                              itemCount: _avatars.length,
                              itemBuilder: (context, index) {
                                final avatar = _avatars[index];
                                final isSelected = _selectedAvatar == avatar['emoji'];
                                
                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedAvatar = avatar['emoji'];
                                    });
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: isSelected 
                                        ? const LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              Color(0xFF43cea2),
                                              Color(0xFF185a9d),
                                            ],
                                          )
                                        : LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              Colors.white.withOpacity(0.9),
                                              Colors.white.withOpacity(0.7),
                                            ],
                                          ),
                                      borderRadius: BorderRadius.circular(25),
                                      boxShadow: [
                                        BoxShadow(
                                          color: isSelected 
                                            ? const Color(0xFF43cea2).withOpacity(0.3)
                                            : Colors.black.withOpacity(0.1),
                                          blurRadius: 15,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Expanded(
                                          flex: 3,
                                          child: Center(
                                            child: Text(
                                              avatar['emoji']!,
                                              style: const TextStyle(fontSize: 45),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 1,
                                          child: Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.symmetric(horizontal: 4),
                                            child: Text(
                                              avatar['name']!,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w800,
                                                color: isSelected ? Colors.white : const Color(0xFF666666),
                                                letterSpacing: 0.3,
                                                height: 1.1,
                                                shadows: isSelected ? [
                                                  const Shadow(
                                                    color: Colors.black26,
                                                    offset: Offset(1, 1),
                                                    blurRadius: 2,
                                                  ),
                                                ] : null,
                                              ),
                                              textAlign: TextAlign.center,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ).animate().scale(
                                  delay: Duration(milliseconds: index * 50),
                                  duration: const Duration(milliseconds: 300),
                                );
                              },
                            ),
                            
                            const SizedBox(height: 40),
                            
                            // Continue button - homepage style
                            GestureDetector(
                              onTap: _isLoading ? null : _handleAvatarSelection,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 18),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: _selectedAvatar != null
                                      ? [
                                          const Color(0xFF43cea2),
                                          const Color(0xFF185a9d),
                                        ]
                                      : [
                                          Colors.grey.shade400,
                                          Colors.grey.shade500,
                                        ],
                                  ),
                                  borderRadius: BorderRadius.circular(25),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _selectedAvatar != null
                                        ? const Color(0xFF43cea2).withOpacity(0.3)
                                        : Colors.black.withOpacity(0.1),
                                      blurRadius: 15,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (_isLoading)
                                      const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        ),
                                      )
                                    else
                                      const Icon(Icons.check_circle, color: Colors.white, size: 24),
                                    const SizedBox(width: 12),
                                    Text(
                                      _isLoading ? 'Creating Profile...' : 'Continue',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.5,
                                        height: 1.2,
                                        shadows: [
                                          Shadow(
                                            color: Colors.black26,
                                            offset: Offset(1, 1),
                                            blurRadius: 2,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildFloatingElements() {
    return [
      Positioned(
        top: 100,
        left: 50,
        child: AnimatedBuilder(
          animation: _floatAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(_floatAnimation.value.dx * 30, _floatAnimation.value.dy * 20),
              child: const Text('⭐', style: TextStyle(fontSize: 30))
                  .animate()
                  .shimmer(duration: const Duration(milliseconds: 2000)),
            );
          },
        ),
      ),
      Positioned(
        top: 200,
        right: 80,
        child: AnimatedBuilder(
          animation: _floatAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(-_floatAnimation.value.dx * 25, _floatAnimation.value.dy * 15),
              child: const Text('🌟', style: TextStyle(fontSize: 35))
                  .animate()
                  .shimmer(duration: const Duration(milliseconds: 3000)),
            );
          },
        ),
      ),
      Positioned(
        bottom: 200,
        left: 30,
        child: AnimatedBuilder(
          animation: _floatAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(_floatAnimation.value.dx * 20, -_floatAnimation.value.dy * 25),
              child: const Text('✨', style: TextStyle(fontSize: 45))
                  .animate()
                  .shimmer(duration: const Duration(milliseconds: 2500)),
            );
          },
        ),
      ),
    ];
  }
}
