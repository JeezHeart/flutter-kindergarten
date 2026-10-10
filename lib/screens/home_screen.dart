import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'learn/learn_screen.dart';
import 'achievements_screen.dart';
import 'play/play_screen.dart';
import 'songs_screen.dart';
import 'settings_screen.dart';
import 'profile_screen.dart';
import 'help_screen.dart';
import 'about_screen.dart';
import '../services/auth_service.dart';
import '../services/background_music_service.dart';
import '../services/animation_service.dart';
import '../services/gamification_service.dart';
import '../widgets/ui_components.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final AuthService _authService = AuthService();
  final BackgroundMusicService _musicService = BackgroundMusicService();
  final GamificationService _gamificationService = GamificationService();
  
  late AnimationController _bounceController;
  late AnimationController _scaleController;
  late AnimationController _floatController;
  late Animation<double> _bounceAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _floatAnimation;

  @override
  void initState() {
    super.initState();
    _authService.addListener(_onAuthChanged);
    _musicService.addListener(_onMusicChanged);
    
    // Initialize animations
    _bounceController = AnimationService.createBounceController(this);
    _scaleController = AnimationService.createScaleController(this);
    _floatController = AnimationService.createFloatController(this);
    
    _bounceAnimation = AnimationService.createBounceAnimation(_bounceController);
    _scaleAnimation = AnimationService.createScaleAnimation(_scaleController);
    _floatAnimation = AnimationService.createFloatAnimation(_floatController);
    
    // Start floating animation
    _floatController.repeat(reverse: true);
    
    // Start background music after Home screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _musicService.initialize();
    });
  }

  @override
  void dispose() {
    _authService.removeListener(_onAuthChanged);
    _musicService.removeListener(_onMusicChanged);
    _bounceController.dispose();
    _scaleController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  void _onAuthChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onMusicChanged() {
    if (mounted) {
      setState(() {});
    }
  }
  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text(
          'Logout',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _authService.logout();
              Navigator.of(context).pushReplacementNamed('/');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1976D2),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Logout'),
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
            ..._buildFloating3DElements(),
            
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
                          onTap: () => _showProfileMenu(),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.18),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.4),
                                width: 1.5,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                _authService.currentUser?.avatar ?? '🧒',
                                style: const TextStyle(fontSize: 18),
                              ),
                            ),
                          ),
                        ),
                        UiComponents.brandPill(text: 'SMARTKIDS', icon: Icons.school),
                        GestureDetector(
                          onTap: () => _showHamburgerMenu(),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.18),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.4),
                                width: 1.5,
                              ),
                            ),
                            child: const Center(
                              child: Icon(Icons.menu, color: Colors.white70, size: 18),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Main scrollable content
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Column(
                          children: [
                            _buildHeroContent(),
                            const SizedBox(height: 40),
                            _buildCategoryGrid(),
                            const SizedBox(height: 40),
                            _build3DStatsCard(),
                            const SizedBox(height: 40),
                            _buildQuickActionsSection(),
                            const SizedBox(height: 40),
                            _buildRecentActivitiesSection(),
                            const SizedBox(height: 100),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Floating Settings Button
            Positioned(
              bottom: 30,
              right: 30,
              child: FloatingActionButton(
                onPressed: () {
                  _bounceController.forward().then((_) => _bounceController.reverse());
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SettingsScreen()),
                  );
                },
                backgroundColor: const Color(0xFF9C27B0),
                child: const Icon(Icons.settings, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroContent() {
    return Column(
      children: [
        // Greeting with user name
        if (_authService.currentUser != null) ...[
          Text(
            'Hello, ${_authService.currentUser!.name}! 👋',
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
        ],
        const Text(
          'DREAM ADVENTURE',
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
            'LEARN & PLAY', 
            style: TextStyle(
              color: Colors.white, 
              fontWeight: FontWeight.w800, 
              fontSize: 18,
              letterSpacing: 1.2,
            ),
          ),
        ),
        
        const SizedBox(height: 40),
        
        // User's selected avatar
        if (_authService.currentUser != null)
          Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Center(
              child: Text(
                _authService.currentUser!.avatar,
                style: const TextStyle(fontSize: 100),
              ),
            ),
          )
        else
          const Text('🦖', style: TextStyle(fontSize: 140)),
        
        const SizedBox(height: 20),
        
        Text(
          'Fun learning with games, music and prizes!',
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 20,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
            height: 1.3,
          ),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _dot(bool active) {
    return Container(
      width: active ? 18 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: active ? Colors.white : Colors.white38,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  Widget _buildCategoryGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 20,
      mainAxisSpacing: 20,
      childAspectRatio: 1.1,
      children: [
        _buildCategoryCard(
          title: 'Learn',
          emoji: '📚',
          color: const Color(0xFF4CAF50),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => LearnScreen()),
          ),
        ),
        _buildCategoryCard(
          title: 'Play',
          emoji: '🎮',
          color: const Color(0xFF2196F3),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PlayScreen()),
          ),
        ),
        _buildCategoryCard(
          title: 'Songs',
          emoji: '🎵',
          color: const Color(0xFF9C27B0),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SongsScreen()),
          ),
        ),
        _buildCategoryCard(
          title: 'Achievements',
          emoji: '🏆',
          color: const Color(0xFFFF9800),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AchievementsScreen()),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryCard({
    required String title,
    required String emoji,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        _bounceController.forward().then((_) => _bounceController.reverse());
        onTap();
      },
      child: AnimatedBuilder(
        animation: _bounceAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _bounceAnimation.value,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [color, color.withOpacity(0.7)],
                ),
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    emoji,
                    style: const TextStyle(fontSize: 50),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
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
          );
        },
      ),
    );
  }

  Widget _buildExploreButton() {
    return UiComponents.button(
      text: 'Explore',
      emoji: '🧭',
      onPressed: () {
        _bounceController.forward().then((_) => _bounceController.reverse());
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LearnScreen(),
            settings: const RouteSettings(name: '/learn'),
          ),
        );
      },
      color: Colors.white,
      textColor: const Color(0xFF185a9d),
      height: 60,
      borderRadius: 30,
    );
  }

  Widget _build3DHeader() {
    return UiComponents.card(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white, Color(0xFFF8F9FA)],
      ),
      elevation: 15,
      borderRadius: 25,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // App Icon
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.green.shade200),
            ),
            child: const Center(
              child: Text(
                '🌟',
                style: TextStyle(fontSize: 60),
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // App Title
          UiComponents.animatedText(
            text: '🌟 SmartKids Learn 🌟',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: Color(0xFF58CC02),
              letterSpacing: 1.0,
              height: 1.2,
            ),
          ),
          
          const SizedBox(height: 10),
          
          // Personalized greeting
          if (_authService.currentUser != null)
            Text(
              _authService.greeting,
              style: const TextStyle(
                fontSize: 18,
                color: Color(0xFF666666),
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
              textAlign: TextAlign.center,
            ),
          
          const SizedBox(height: 20),
          
          // Music and Profile controls
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Music toggle
              _build3DControlButton(
                icon: _musicService.isEnabled ? Icons.music_note : Icons.music_off,
                label: 'Music',
                color: _musicService.isEnabled ? const Color(0xFF58CC02) : Colors.grey,
                onTap: () => _musicService.toggleMusic(),
              ),
              
              // Profile
              if (_authService.currentUser != null)
                _build3DControlButton(
                  icon: Icons.person,
                  label: 'Profile',
                  color: const Color(0xFF58CC02),
                  onTap: () => _showProfileMenu(),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _build3DControlButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: UiComponents.card(
        color: color.withOpacity(0.1),
        elevation: 8,
        borderRadius: 15,
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _build3DStatsCard() {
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
          Text(
            'Your Progress',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF58CC02),
              letterSpacing: 0.5,
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Stats row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('🎯', 'Level ${_gamificationService.currentLevel}', '${_gamificationService.getLevelTitle()}'),
              _buildStatItem('🔥', '${_gamificationService.currentStreak} Day', 'Streak'),
              _buildStatItem('❤️', '${_gamificationService.hearts}', 'Hearts'),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Level progress
          UiComponents.levelIndicator(
            level: _gamificationService.currentLevel,
            progress: _gamificationService.levelProgress,
            title: 'Level',
          ),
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
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF58CC02),
            letterSpacing: 0.3,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.grey,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }

  Widget _build3DLearningPath() {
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
          Text(
            'Learning Path',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF58CC02),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Learning modules grid
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            childAspectRatio: 1.2,
            children: [
              _build3DLearningModule(
                'Learn',
                '📚',
                'Study & Explore',
                const Color(0xFFFF9800),
                LearnScreen(),
              ),
              _build3DLearningModule(
                'Play',
                '🎮',
                'Quick fun games',
                const Color(0xFF4CAF50),
                const PlayScreen(),
              ),
              _build3DLearningModule(
                'Songs',
                '🎶',
                'Listen & relax',
                const Color(0xFFFF5722),
                const SongsScreen(),
              ),
              _build3DLearningModule(
                'Achievements',
                '🏆',
                'Your Progress',
                const Color(0xFF9C27B0),
                AchievementsScreen(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _build3DLearningModule(
    String title,
    String emoji,
    String subtitle,
    Color color,
    Widget screen,
  ) {
    return GestureDetector(
      onTap: () {
        _bounceController.forward().then((_) {
          _bounceController.reverse();
        });
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => screen,
            settings: const RouteSettings(name: '/home'),
          ),
        );
      },
      child: AnimatedBuilder(
        animation: _bounceAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _bounceAnimation.value,
            child: UiComponents.card(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color, color.withOpacity(0.8)],
              ),
              elevation: 8,
              borderRadius: 15,
              padding: const EdgeInsets.all(15),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    emoji,
                    style: const TextStyle(fontSize: 40),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black26,
                          offset: Offset(1, 1),
                          blurRadius: 2,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuickActionsSection() {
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
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF58CC02),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionButton(
                  '🎯',
                  'Daily Challenge',
                  const Color(0xFFFF5722),
                  () => Navigator.push(context, MaterialPageRoute(builder: (context) => const LearnScreen())),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: _buildQuickActionButton(
                  '📊',
                  'Progress Report',
                  const Color(0xFF2196F3),
                  () => Navigator.push(context, MaterialPageRoute(builder: (context) => AchievementsScreen())),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton(String emoji, String title, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color, color.withOpacity(0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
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
          children: [
            Text(emoji, style: const TextStyle(fontSize: 30)),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivitiesSection() {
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
          const Text(
            'Recent Activities',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF58CC02),
            ),
          ),
          const SizedBox(height: 20),
          _buildActivityItem('📚', 'Completed Alphabet A-E', '2 hours ago', const Color(0xFF4CAF50)),
          _buildActivityItem('🎮', 'Played Balloon Pop Game', '1 day ago', const Color(0xFF2196F3)),
          _buildActivityItem('🎵', 'Listened to Happy Learning', '2 days ago', const Color(0xFF9C27B0)),
          _buildActivityItem('🏆', 'Earned First Steps Badge', '3 days ago', const Color(0xFFFF9800)),
        ],
      ),
    );
  }

  Widget _buildActivityItem(String emoji, String title, String time, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 20)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  time,
                  style: const TextStyle(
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
  }

  Widget _build3DSettingsButton() {
    return UiComponents.button(
      text: '⚙️ Settings',
      onPressed: () {
        _bounceController.forward().then((_) {
          _bounceController.reverse();
        });
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const SettingsScreen(),
            settings: const RouteSettings(name: '/settings'),
          ),
        );
      },
      color: const Color(0xFF9C27B0),
      width: double.infinity,
      height: 60,
      borderRadius: 20,
    );
  }

  void _showHamburgerMenu() {
    // Get the position of the hamburger button
    final RenderBox button = context.findRenderObject() as RenderBox;
    final buttonPosition = button.localToGlobal(Offset.zero);
    final buttonSize = button.size;
    
    // Calculate position for the menu (below the button, aligned to the right)
    final double menuTop = buttonPosition.dy + buttonSize.height + 8;
    final double menuRight = MediaQuery.of(context).size.width - buttonPosition.dx - buttonSize.width;
    
    // Show the menu as an overlay
    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (BuildContext context) {
        return Stack(
          children: [
            // Semi-transparent overlay
            Positioned.fill(
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(color: Colors.black26),
              ),
            ),
            // Menu positioned below the hamburger button
            Positioned(
              top: menuTop,
              right: menuRight,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  width: 200,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 20,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Menu item - Settings
                      _buildMenuItem(
                        icon: Icons.settings,
                        title: 'Settings',
                        color: const Color(0xFF9C27B0),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
                        },
                      ),
                      
                      // Menu item - Help / Guide
                      _buildMenuItem(
                        icon: Icons.help_outline,
                        title: 'Help / Guide',
                        color: const Color(0xFF2196F3),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpScreen()));
                        },
                      ),
                      
                      // Menu item - About
                      _buildMenuItem(
                        icon: Icons.info_outline,
                        title: 'About',
                        color: const Color(0xFFFF9800),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen()));
                        },
                      ),
                      
                      // Divider
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 5),
                        child: Divider(height: 1, thickness: 1, color: Color(0xFFE0E0E0)),
                      ),
                      
                      // Menu item - Logout
                      _buildMenuItem(
                        icon: Icons.logout,
                        title: 'Logout',
                        color: Colors.red,
                        onTap: () {
                          Navigator.pop(context);
                          _logout();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
  
  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  color: color == Colors.red ? Colors.red : Colors.black87,
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                ),
              ),
              const Spacer(),
              if (color != Colors.red)
                Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  void _showProfileMenu() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => UiComponents.card(
        color: Colors.white,
        elevation: 0,
        borderRadius: 0,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_authService.currentUser != null) ...[
              CircleAvatar(
                radius: 40,
                backgroundColor: const Color(0xFF58CC02),
                child: Text(
                  _authService.currentUser!.avatar,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Text(
                _authService.currentUser!.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Age: ${_authService.currentUser!.age}',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              if (_authService.currentUser != null)
                Text(
                  'Level: ${_authService.currentUser!.kinderLevel}',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
              const SizedBox(height: 20),
            ],
            // Menu entries
            ListTile(
              leading: const Icon(Icons.person, color: Color(0xFF58CC02)),
              title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.w700)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings, color: Color(0xFF9C27B0)),
              title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.w700)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.help_outline, color: Color(0xFF2196F3)),
              title: const Text('Help / Guide', style: TextStyle(fontWeight: FontWeight.w700)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline, color: Color(0xFFFF9800)),
              title: const Text('About', style: TextStyle(fontWeight: FontWeight.w700)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _logout();
              },
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildFloating3DElements() {
    return [
      // Floating 3D stars
      Positioned(
        top: 80,
        left: 40,
        child: AnimatedBuilder(
          animation: _floatAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(_floatAnimation.value.dx * 20, _floatAnimation.value.dy * 15),
              child: const Text('⭐', style: TextStyle(fontSize: 40))
                  .animate()
                  .shimmer(duration: const Duration(milliseconds: 2000)),
            );
          },
        ),
      ),
      Positioned(
        top: 120,
        right: 60,
        child: AnimatedBuilder(
          animation: _floatAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(-_floatAnimation.value.dx * 25, _floatAnimation.value.dy * 20),
              child: const Text('🌟', style: TextStyle(fontSize: 35))
                  .animate()
                  .shimmer(duration: const Duration(milliseconds: 3000)),
            );
          },
        ),
      ),
      Positioned(
        bottom: 200,
        left: 50,
        child: AnimatedBuilder(
          animation: _floatAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(_floatAnimation.value.dx * 15, -_floatAnimation.value.dy * 25),
              child: const Text('✨', style: TextStyle(fontSize: 45))
                  .animate()
                  .shimmer(duration: const Duration(milliseconds: 2500)),
            );
          },
        ),
      ),
      Positioned(
        bottom: 300,
        right: 80,
        child: AnimatedBuilder(
          animation: _floatAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(-_floatAnimation.value.dx * 30, -_floatAnimation.value.dy * 18),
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

class _BrandPill extends StatelessWidget {
  const _BrandPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        children: const [
          Icon(Icons.school, color: Colors.white, size: 16),
          SizedBox(width: 6),
          Text('SMARTKIDS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 0.8)),
        ],
      ),
    );
  }
}
