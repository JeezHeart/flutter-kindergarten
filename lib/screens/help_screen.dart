import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Guide'),
        backgroundColor: const Color(0xFF185a9d),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF43cea2), Color(0xFF185a9d)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                _HelpCard(
                  emoji: '👶',
                  title: 'Getting Started',
                  lines: [
                    'Enter your name and age to begin.',
                    'Pick a fun avatar you like!',
                    'Tap Learn, Play, Songs, or Achievements to explore.',
                  ],
                  color: Color(0xFFFF9800),
                ),
                SizedBox(height: 16),
                _HelpCard(
                  emoji: '📚',
                  title: 'Learn',
                  lines: [
                    'Tap the arrows to go through lessons.',
                    'Press the sound button to hear letters and colors.',
                    'Finish lessons to earn achievements!',
                  ],
                  color: Color(0xFF4CAF50),
                ),
                SizedBox(height: 16),
                _HelpCard(
                  emoji: '🎵',
                  title: 'Songs & Videos',
                  lines: [
                    'Tap an item to play music or video.',
                    'Use the pause button to stop.',
                    'Upload your own MP4 videos with the Upload button.',
                  ],
                  color: Color(0xFF9C27B0),
                ),
                SizedBox(height: 16),
                _HelpCard(
                  emoji: '⚙️',
                  title: 'Settings',
                  lines: [
                    'Turn music on or off.',
                    'Adjust difficulty level.',
                    'Backup or restore your data.',
                  ],
                  color: Color(0xFF2196F3),
                ),
                SizedBox(height: 16),
                _HelpCard(
                  emoji: '❓',
                  title: 'Tips for Parents',
                  lines: [
                    'Sit with your child for the first few sessions.',
                    'Keep sessions short and fun (10–15 minutes).',
                    'Celebrate achievements to motivate learning!',
                  ],
                  color: Color(0xFF58CC02),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HelpCard extends StatelessWidget {
  final String emoji;
  final String title;
  final List<String> lines;
  final Color color;
  const _HelpCard({required this.emoji, required this.title, required this.lines, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withOpacity(0.95), color.withOpacity(0.75)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 12, offset: const Offset(0, 6)),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...lines.map((l) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  children: [
                    const Text('• ', style: TextStyle(color: Colors.white, fontSize: 18)),
                    Expanded(
                      child: Text(
                        l,
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
