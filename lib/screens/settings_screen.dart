import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/ui_components.dart';
import '../services/background_music_service.dart';
import '../services/auth_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with TickerProviderStateMixin {
  final BackgroundMusicService _musicService = BackgroundMusicService();
  final AuthService _authService = AuthService();
  
  late AnimationController _floatController;
  late Animation<Offset> _floatAnimation;

  // Settings state
  bool _musicEnabled = true;
  bool _soundEffectsEnabled = true;
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  String _selectedLanguage = 'English';
  String _selectedDifficulty = 'Easy';
  bool _autoPlayEnabled = true;
  bool _parentalControlsEnabled = false;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadSettings();
  }

  void _initializeAnimations() {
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

  void _loadSettings() {
    setState(() {
      _musicEnabled = _musicService.isEnabled;
    });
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
                    // Header
                    _buildHeader(),
                    
                    const SizedBox(height: 30),
                    
                    // Settings sections
                    _buildAudioSettings(),
                    
                    const SizedBox(height: 20),
                    
                    _buildAppearanceSettings(),
                    
                    const SizedBox(height: 20),
                    
                    _buildLearningSettings(),
                    
                    const SizedBox(height: 20),
                    
                    _buildAccountSettings(),
                    
                    const SizedBox(height: 20),
                    
                    _buildParentalSettings(),
                    
                    const SizedBox(height: 20),
                    
                    _buildAboutSettings(),
                    
                    const SizedBox(height: 30),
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
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white, Color(0xFFF8F9FA)],
      ),
      elevation: 15,
      borderRadius: 25,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: UiComponents.card(
              color: const Color(0xFF58CC02).withOpacity(0.1),
              elevation: 8,
              borderRadius: 15,
              padding: const EdgeInsets.all(12),
              child: const Icon(
                Icons.arrow_back,
                color: Color(0xFF58CC02),
                size: 24,
              ),
            ),
          ),
          
          const SizedBox(width: 15),
          
          // Title
          Expanded(
            child: Column(
              children: [
                UiComponents.animatedText(
                  text: '⚙️ Settings',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF58CC02),
                    letterSpacing: 0.8,
                  ),
                ),
                const Text(
                  'Customize your learning experience!',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF666666),
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          
          // Settings Icon
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.green.shade200),
            ),
            child: const Center(
              child: Text(
                '⚙️',
                style: TextStyle(fontSize: 30),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioSettings() {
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
          _buildSectionTitle('🎵 Audio Settings'),
          const SizedBox(height: 15),
          _buildSwitchSetting(
            'Background Music',
            'Play relaxing music while learning',
            _musicEnabled,
            Icons.music_note,
            (value) {
              setState(() {
                _musicEnabled = value;
              });
              _musicService.toggleMusic();
            },
          ),
          _buildSwitchSetting(
            'Sound Effects',
            'Play sounds for interactions',
            _soundEffectsEnabled,
            Icons.volume_up,
            (value) {
              setState(() {
                _soundEffectsEnabled = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAppearanceSettings() {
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
          _buildSectionTitle('🎨 Appearance'),
          const SizedBox(height: 15),
          _buildSwitchSetting(
            'Dark Mode',
            'Use dark theme for better night viewing',
            _darkModeEnabled,
            Icons.dark_mode,
            (value) {
              setState(() {
                _darkModeEnabled = value;
              });
            },
          ),
          _buildDropdownSetting(
            'Language',
            'Choose your preferred language',
            _selectedLanguage,
            ['English', 'Spanish', 'French', 'German', 'Chinese'],
            Icons.language,
            (value) {
              setState(() {
                _selectedLanguage = value!;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLearningSettings() {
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
          _buildSectionTitle('📚 Learning Preferences'),
          const SizedBox(height: 15),
          _buildDropdownSetting(
            'Difficulty Level',
            'Choose your learning difficulty',
            _selectedDifficulty,
            ['Easy', 'Medium', 'Hard'],
            Icons.school,
            (value) {
              setState(() {
                _selectedDifficulty = value!;
              });
            },
          ),
          _buildSwitchSetting(
            'Auto Play',
            'Automatically start next activity',
            _autoPlayEnabled,
            Icons.play_arrow,
            (value) {
              setState(() {
                _autoPlayEnabled = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSettings() {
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
          _buildSectionTitle('👤 Account'),
          const SizedBox(height: 15),
          if (_authService.currentUser != null) ...[
            _buildUserInfo(),
            const SizedBox(height: 15),
          ],
          _buildActionSetting(
            'Edit Profile',
            'Change your name and avatar',
            Icons.edit,
            () => _showEditProfileDialog(),
          ),
          _buildActionSetting(
            'Reset Progress',
            'Start over with your learning journey',
            Icons.refresh,
            () => _showResetProgressDialog(),
          ),
          _buildActionSetting(
            'Export Data',
            'Save your progress and achievements',
            Icons.download,
            () => _exportData(),
          ),
        ],
      ),
    );
  }

  Widget _buildParentalSettings() {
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
          _buildSectionTitle('👨‍👩‍👧‍👦 Parental Controls'),
          const SizedBox(height: 15),
          _buildSwitchSetting(
            'Parental Controls',
            'Enable restrictions for child safety',
            _parentalControlsEnabled,
            Icons.child_care,
            (value) {
              setState(() {
                _parentalControlsEnabled = value;
              });
            },
          ),
          _buildSwitchSetting(
            'Notifications',
            'Receive learning reminders',
            _notificationsEnabled,
            Icons.notifications,
            (value) {
              setState(() {
                _notificationsEnabled = value;
              });
            },
          ),
          _buildActionSetting(
            'Set Learning Time',
            'Schedule daily learning sessions',
            Icons.schedule,
            () => _showTimeSettingsDialog(),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutSettings() {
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
          _buildSectionTitle('ℹ️ About'),
          const SizedBox(height: 15),
          _buildActionSetting(
            'App Version',
            'SmartKids Learn v1.0.0',
            Icons.info,
            () => _showAboutDialog(),
          ),
          _buildActionSetting(
            'Privacy Policy',
            'Learn how we protect your data',
            Icons.privacy_tip,
            () => _showPrivacyPolicy(),
          ),
          _buildActionSetting(
            'Terms of Service',
            'Read our terms and conditions',
            Icons.description,
            () => _showTermsOfService(),
          ),
          _buildActionSetting(
            'Contact Support',
            'Get help and send feedback',
            Icons.support,
            () => _contactSupport(),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: Color(0xFF58CC02),
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildSwitchSetting(String title, String subtitle, bool value, IconData icon, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF58CC02).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: const Color(0xFF58CC02), size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF58CC02),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownSetting(String title, String subtitle, String value, List<String> options, IconData icon, Function(String?) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF58CC02).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: const Color(0xFF58CC02), size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          DropdownButton<String>(
            value: value,
            onChanged: onChanged,
            underline: Container(),
            items: options.map((String option) {
              return DropdownMenuItem<String>(
                value: option,
                child: Text(option),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildActionSetting(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF58CC02).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: const Color(0xFF58CC02), size: 20),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: Colors.grey,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserInfo() {
    final user = _authService.currentUser;
    if (user == null) return const SizedBox.shrink();
    
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF58CC02).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: const Color(0xFF58CC02),
            child: Text(
              user.avatar,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
                Text(
                  'Age: ${user.age} years old',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Dialog methods
  void _showEditProfileDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profile'),
        content: const Text('Profile editing feature coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showResetProgressDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Progress'),
        content: const Text('Are you sure you want to reset all your progress? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Reset progress logic here
            },
            child: const Text('Reset', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _exportData() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Data export feature coming soon!')),
    );
  }

  void _showTimeSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Learning Time Settings'),
        content: const Text('Time settings feature coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About SmartKids Learn'),
        content: const Text('SmartKids Learn v1.0.0\n\nA fun and educational app for children to learn through interactive games and activities.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const Text('Privacy policy feature coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showTermsOfService() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terms of Service'),
        content: const Text('Terms of service feature coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _contactSupport() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact Support'),
        content: const Text('Support contact feature coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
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
              child: const Text('⚙️', style: TextStyle(fontSize: 30))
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
              child: const Text('🔧', style: TextStyle(fontSize: 25))
                  .animate()
                  .shimmer(duration: const Duration(milliseconds: 3000)),
            );
          },
        ),
      ),
    ];
  }
}
