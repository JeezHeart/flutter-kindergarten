import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About SmartKids Learn'),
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
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: const Text(
                    'SmartKids Learn is a child-friendly educational app designed for ages 3–12 to learn through letters, colors, music, and achievements.',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 16),
                _InfoRow(label: 'Version', value: '1.0.0'),
                const SizedBox(height: 8),
                const _InfoRow(label: 'Developers', value: 'SmartKids Team'),
                const SizedBox(height: 8),
                const _InfoRow(label: 'Purpose', value: 'Fun learning with music, games, and achievements'),
                const Spacer(),
                Center(
                  child: Text(
                    '© ${DateTime.now().year} SmartKids',
                    style: const TextStyle(color: Colors.white70),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text('$label: ', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        Expanded(
          child: Text(value, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
        )
      ],
    );
  }
}
