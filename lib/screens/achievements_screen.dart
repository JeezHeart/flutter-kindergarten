import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/ui_components.dart';
import '../services/gamification_service.dart';
import '../services/achievement_service.dart';
import '../models/achievement_model.dart';
import '../config/api_config.dart';
import 'teacher_tracking_screen.dart';

class AchievementsScreen extends StatefulWidget {
  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> with TickerProviderStateMixin {
  final GamificationService _gamificationService = GamificationService();
  final AchievementService _achievementService = AchievementService();
  late AnimationController _floatController;
  late Animation<Offset> _floatAnimation;

  @override
  void initState() {
    super.initState();
    _achievementService.initialize();
    _floatController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _floatAnimation = Tween<Offset>(
      begin: const Offset(0, 0),
      end: const Offset(0, -0.1),
    ).animate(CurvedAnimation(parent: _floatController, curve: Curves.easeInOut));
    _floatController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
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
              Color(0xFF43cea2), // teal-green (match Home/Learn/Play)
              Color(0xFF185a9d), // deep blue
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Floating elements
              ..._buildFloatingElements(),
              
              // Main content
              SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Header matching home screen style
                    _buildHeader(),
                    
                    const SizedBox(height: 30),
                    
                    // Progress Overview
                    _buildProgressOverview(),
                    
                    const SizedBox(height: 25),
                    
                    // Achievement Categories
                    _buildAchievementCategories(),
                    
                    const SizedBox(height: 25),
                    
                    // Teacher Tracking Button
                    _buildTeacherTrackingButton(),
                    
                    const SizedBox(height: 25),
                    
                    // Recent Achievements
                    _buildRecentAchievements(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
              UiComponents.brandPill(text: 'ACHIEVEMENTS', icon: Icons.emoji_events),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => TeacherTrackingScreen()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.school, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 18),
          
          const Text(
            'Your Amazing',
            style: TextStyle(
              color: Colors.white70, 
              fontSize: 20, 
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'ACHIEVEMENTS',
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
              'HALL OF FAME', 
              style: TextStyle(
                color: Colors.white, 
                fontWeight: FontWeight.w800,
                fontSize: 18,
                letterSpacing: 0.8,
              ),
            ),
          ),
          
          const SizedBox(height: 18),
          
          // Trophy mascot
          const Text('🏆', style: TextStyle(fontSize: 120)),
          
          const SizedBox(height: 10),
          
          Text(
            'Keep learning to unlock more achievements!',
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

  Widget _buildProgressOverview() {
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
            'Your Progress',
            style: TextStyle(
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
              _buildStatItem('🎯', 'Level ${_gamificationService.currentLevel}', 'Current Level'),
              _buildStatItem('🏆', '${_achievementService.unlockedAchievements.length}', 'Achievements'),
              _buildStatItem('⭐', '${_achievementService.totalPoints}', 'Total Points'),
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

  Widget _buildAchievementCategories() {
    final categories = _achievementService.getAchievementCategories();
    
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
            'Achievement Categories',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF58CC02),
              letterSpacing: 0.5,
            ),
          ),
          
          const SizedBox(height: 20),
          
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 1.2,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return _buildAchievementCategory(
                category.name,
                category.emoji,
                '${category.unlockedCount}/${category.totalAchievements} Unlocked',
                Color(int.parse(category.color)),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementCategory(String title, String emoji, String progress, Color color) {
    return UiComponents.card(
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
          Text(emoji, style: const TextStyle(fontSize: 40)),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            progress,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTeacherTrackingButton() {
    return Column(
      children: [
        // Track Student Records Button - Opens Website
        GestureDetector(
          onTap: _openTrackingWebsite,
          child: UiComponents.card(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF667eea), // Vibrant blue
                Color(0xFF764ba2), // Purple
              ],
            ),
            elevation: 15,
            borderRadius: 20,
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.web,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                
                const SizedBox(width: 20),
                
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Track Student Records Here',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'View complete records on our website',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withOpacity(0.8),
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const Icon(
                  Icons.launch,
                  color: Colors.white,
                  size: 20,
                ),
              ],
            ),
          ).animate()
            .fadeIn(duration: const Duration(milliseconds: 600))
            .slideX(begin: 0.3, duration: const Duration(milliseconds: 600)),
        ),
        
      ],
    );
  }

  /// Open tracking website in browser
  Future<void> _openTrackingWebsite() async {
    final String websiteUrl = ApiConfig.baseUrl; // tracksz API base URL
    
    try {
      final Uri uri = Uri.parse(websiteUrl);
      
      // Try to launch the URL
      final bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication, // Opens in phone's default browser
      );
      
      if (!launched) {
        _showErrorDialog('Could not open website. Please check your connection.');
      }
    } catch (e) {
      _showErrorDialog('Error opening website: $e');
    }
  }

  /// Show error dialog
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.error_outline, color: Colors.orange),
              SizedBox(width: 10),
              Text('Cannot Open Website'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message),
              const SizedBox(height: 15),
              const Text(
                'Website URL:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 5),
              SelectableText(
                ApiConfig.baseUrl,
                style: const TextStyle(
                  fontSize: 12,
                  fontFamily: 'monospace',
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                '💡 Tips:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Text('• Make sure XAMPP is running'),
              const Text('• Check if your IP is correct'),
              const Text('• Try opening the URL in browser manually'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRecentAchievements() {
    final recentAchievements = _achievementService.achievements.take(6).toList();
    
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
            'Your Achievements',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF58CC02),
              letterSpacing: 0.5,
            ),
          ),
          
          const SizedBox(height: 20),
          
          ...recentAchievements.map((achievement) => 
            _buildAchievementItem(
              achievement.emoji,
              achievement.title,
              achievement.description,
              achievement.isUnlocked,
              achievement.currentProgress,
              achievement.requiredCount,
            )
          ).toList(),
        ],
      ),
    );
  }

  Widget _buildAchievementItem(String emoji, String title, String description, bool unlocked, int currentProgress, int requiredCount) {
    double progressPercentage = requiredCount > 0 ? (currentProgress / requiredCount).clamp(0.0, 1.0) : 0.0;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: unlocked ? const Color(0xFF58CC02).withOpacity(0.1) : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: unlocked ? const Color(0xFF58CC02) : Colors.grey,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: unlocked ? const Color(0xFF58CC02) : Colors.grey,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    emoji,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: unlocked ? const Color(0xFF58CC02) : Colors.grey,
                        letterSpacing: 0.3,
                      ),
                    ),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: unlocked ? Colors.grey[600] : Colors.grey,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
              if (unlocked)
                const Icon(
                  Icons.check_circle,
                  color: Color(0xFF58CC02),
                  size: 24,
                )
              else
                const Icon(
                  Icons.lock,
                  color: Colors.grey,
                  size: 24,
                ),
            ],
          ),
          if (!unlocked && requiredCount > 0) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: progressPercentage,
                    backgroundColor: Colors.grey.withOpacity(0.3),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      unlocked ? const Color(0xFF58CC02) : Colors.grey,
                    ),
                    minHeight: 6,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '$currentProgress/$requiredCount',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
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
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF58CC02),
            letterSpacing: 0.3,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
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
              child: const Text('🏆', style: TextStyle(fontSize: 30))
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
              child: const Text('⭐', style: TextStyle(fontSize: 25))
                  .animate()
                  .shimmer(duration: const Duration(milliseconds: 3000)),
            );
          },
        ),
      ),
    ];
  }
}