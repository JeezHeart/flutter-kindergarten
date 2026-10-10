import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/auth_service.dart';
import '../widgets/ui_components.dart';
import 'avatar_selection_screen.dart';
import '../services/gamification_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  bool _isLoading = false;
  bool _showWelcome = false;
  
  late AnimationController _bounceController;
  late AnimationController _floatController;
  late AnimationController _scaleController;
  late AnimationController _fadeController;
  late Animation<double> _bounceAnimation;
  late Animation<Offset> _floatAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  final GamificationService _gamificationService = GamificationService();

  @override
  void initState() {
    super.initState();
    
    // Initialize animations
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _floatController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _bounceAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );
    _floatAnimation = Tween<Offset>(
      begin: const Offset(0, 0),
      end: const Offset(0, -0.1),
    ).animate(CurvedAnimation(parent: _floatController, curve: Curves.easeInOut));
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );
    
    // Start animations
    _floatController.repeat(reverse: true);
    _scaleController.forward();
    _fadeController.forward();
    
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _bounceController.dispose();
    _floatController.dispose();
    _scaleController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Trigger bounce animation
    _bounceController.forward().then((_) {
      _bounceController.reverse();
    });

    // Simulate login delay
    await Future.delayed(Duration(seconds: 2));

    setState(() {
      _isLoading = false;
    });

    // Navigate to avatar selection screen
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AvatarSelectionScreen(
          name: _nameController.text,
          age: _ageController.text,
        ),
      ),
    );
  }

  void _showErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.sentiment_dissatisfied, color: Colors.red),
            SizedBox(width: 10),
            Text('Oops!'),
          ],
        ),
        content: const Text(
          'Please check your information and try again!',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B6B),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text(
              'Try Again', 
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
    if (_showWelcome) {
      return _buildWelcomeScreen();
    }
    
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
            
            // Main content
            SafeArea(
              child: Column(
                children: [
                  // Top header with brand pill
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(Icons.arrow_back_ios_new, color: Colors.white70, size: 18),
                        ),
                        UiComponents.brandPill(text: 'SMARTKIDS', icon: Icons.school),
                        const Icon(Icons.menu, color: Colors.white70),
                      ],
                    ),
                  ),
                  
                  // Main content area
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 40),
                            _buildLoginContent(),
                            const SizedBox(height: 60),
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

  Widget _buildWelcomeScreen() {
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
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Welcome Icon
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: const Center(
                  child: Text(
                    '🎉',
                    style: TextStyle(fontSize: 100),
                  ),
                ),
              ),
              
              const SizedBox(height: 40),
              
              // 3D Welcome text
                UiComponents.animatedText(
                text: 'Welcome to SmartKids Learn!',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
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
              
              const SizedBox(height: 20),
              
              // Personalized greeting
              UiComponents.card(
                color: Colors.white.withOpacity(0.9),
                elevation: 10,
                borderRadius: 20,
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      'Hi ${_nameController.text}! 👋',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF58CC02),
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    const SizedBox(height: 10),
                    
                    Text(
                      'You are ${_ageController.text} years old! 🎂',
                      style: const TextStyle(
                        fontSize: 18,
                        color: Color(0xFF666666),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),
              
              // 3D Loading animation
              UiComponents.card(
                color: Colors.white.withOpacity(0.9),
                elevation: 10,
                borderRadius: 20,
                padding: const EdgeInsets.all(30),
                child: Column(
                  children: [
                    const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF58CC02)),
                      strokeWidth: 6,
                    ),
                    
                    const SizedBox(height: 20),
                    
                    const Text(
                      'Preparing your learning adventure...',
                      style: TextStyle(
                        fontSize: 18,
                        color: Color(0xFF58CC02),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    const SizedBox(height: 10),
                    
                    Text(
                      'Setting up your profile and achievements! 🏆',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _build3DTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required Color color,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(fontSize: 18),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: color),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(color: color, width: 2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(color: color, width: 3),
          ),
          filled: true,
          fillColor: color.withOpacity(0.05),
        ),
        validator: validator,
      ),
    );
  }

  Widget _build3DStatsPreview() {
    return UiComponents.card(
      color: Colors.white.withOpacity(0.9),
      elevation: 10,
      borderRadius: 20,
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('🎯', 'Level 1', 'Beginner'),
          _buildStatItem('🔥', '0 Day', 'Streak'),
          _buildStatItem('💎', '0', 'Gems'),
        ],
      ),
    );
  }

  Widget _buildStatItem(String emoji, String value, String label) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 30)),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: Color(0xFF58CC02),
            letterSpacing: 0.3,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginContent() {
    return Column(
      children: [
        const Text(
          'Join Your',
          style: TextStyle(
            color: Colors.white70, 
            fontSize: 18, 
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        const Text(
          'LEARNING ADVENTURE',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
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
            'GET STARTED', 
            style: TextStyle(
              color: Colors.white, 
              fontWeight: FontWeight.w800, 
              fontSize: 16,
              letterSpacing: 0.5,
            ),
          ),
        ),
        
        const SizedBox(height: 40),
        
        // Large Mascot
        AnimatedBuilder(
          animation: _floatAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, _floatAnimation.value.dy * 15),
              child: const Text('🌟', style: TextStyle(fontSize: 120)),
            );
          },
        ),
        
        const SizedBox(height: 40),
        
        // Login Form
        Form(
          key: _formKey,
          child: Column(
            children: [
              // Name Field
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                ),
                child: TextFormField(
                  controller: _nameController,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  decoration: InputDecoration(
                    labelText: 'What\'s your name?',
                    labelStyle: TextStyle(color: Colors.white.withOpacity(0.8)),
                    hintText: 'Enter your name',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                    prefixIcon: Icon(Icons.person, color: Colors.white.withOpacity(0.8)),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your name';
                    }
                    return null;
                  },
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Age Field
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                ),
                child: TextFormField(
                  controller: _ageController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  decoration: InputDecoration(
                    labelText: 'How old are you?',
                    labelStyle: TextStyle(color: Colors.white.withOpacity(0.8)),
                    hintText: 'Enter your age (3-12)',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                    prefixIcon: Icon(Icons.cake, color: Colors.white.withOpacity(0.8)),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your age';
                    }
                    final age = int.tryParse(value);
                    if (age == null || age < 3 || age > 12) {
                      return 'Age must be between 3 and 12';
                    }
                    return null;
                  },
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Login Button
              GestureDetector(
                onTap: _isLoading ? null : _handleLogin,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF11998e), // Teal
                        Color(0xFF38ef7d), // Light green
                      ],
                    ),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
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
                        const Icon(Icons.rocket_launch, color: Colors.white, size: 24),
                      const SizedBox(width: 12),
                      Text(
                        _isLoading ? 'Getting Ready...' : 'Start Adventure',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildFloatingElements() {
    return [
      // Floating 3D stars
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
      Positioned(
        bottom: 300,
        right: 40,
        child: AnimatedBuilder(
          animation: _floatAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(-_floatAnimation.value.dx * 35, -_floatAnimation.value.dy * 20),
              child: const Text('🎈', style: TextStyle(fontSize: 38))
                  .animate()
                  .shimmer(duration: const Duration(milliseconds: 4000)),
            );
          },
        ),
      ),
    ];
  }
}
