import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:video_player/video_player.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../services/background_music_service.dart';
import '../widgets/ui_components.dart';
import '../models/media_item.dart';

class SongsScreen extends StatefulWidget {
  const SongsScreen({super.key});

  @override
  State<SongsScreen> createState() => _SongsScreenState();
}

class _SongsScreenState extends State<SongsScreen> with TickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final BackgroundMusicService _bg = BackgroundMusicService();
  VideoPlayerController? _videoController;
  bool _isPlaying = false;
  String? _currentTitle;
  MediaType? _currentMediaType;
  
  late AnimationController _floatController;
  late Animation<Offset> _floatAnimation;

  List<MediaItem> _mediaItems = [
    const MediaItem(
      title: 'Background Educational',
      assetPath: 'audio/music/background-educational-environment-music-369011.mp3',
      emoji: '🎵',
      description: 'Relaxing background music for learning',
      type: MediaType.audio,
    ),
    const MediaItem(
      title: 'Happy Learning',
      assetPath: 'audio/music/background-educational-environment-music-369011.mp3',
      emoji: '🎶',
      description: 'Upbeat music to boost your mood',
      type: MediaType.audio,
    ),
    const MediaItem(
      title: 'Focus Time',
      assetPath: 'audio/music/background-educational-environment-music-369011.mp3',
      emoji: '🎼',
      description: 'Calm music for concentration',
      type: MediaType.audio,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _floatAnimation = Tween<Offset>(
      begin: const Offset(0, 0),
      end: const Offset(0, -0.1),
    ).animate(CurvedAnimation(parent: _floatController, curve: Curves.easeInOut));
    _floatController.repeat(reverse: true);
    
    _audioPlayer.onPlayerComplete.listen((_) {
      setState(() {
        _isPlaying = false;
      });
      _bg.resumeBackgroundMusic();
    });
  }

  Future<void> _playMedia(MediaItem media) async {
    try {
      await _stopCurrentMedia();
      await _bg.pauseBackgroundMusic();
      
      if (media.isAudio) {
        await _audioPlayer.setSource(AssetSource(media.assetPath));
        await _audioPlayer.setReleaseMode(ReleaseMode.stop);
        await _audioPlayer.setVolume(0.6);
        await _audioPlayer.resume();
      } else if (media.isVideo) {
        if (media.assetPath.startsWith('assets/')) {
          _videoController = VideoPlayerController.asset(media.assetPath);
        } else {
          _videoController = VideoPlayerController.file(File(media.assetPath));
        }
        await _videoController!.initialize();
        await _videoController!.play();
        _videoController!.addListener(_videoListener);
      }
      
      setState(() {
        _isPlaying = true;
        _currentTitle = media.title;
        _currentMediaType = media.type;
      });
    } catch (e) {
      debugPrint('Error playing media: $e');
    }
  }
  
  void _videoListener() {
    if (_videoController != null && !_videoController!.value.isPlaying && _videoController!.value.position == _videoController!.value.duration) {
      setState(() {
        _isPlaying = false;
      });
      _bg.resumeBackgroundMusic();
    }
  }
  
  Future<void> _stopCurrentMedia() async {
    await _audioPlayer.stop();
    if (_videoController != null) {
      await _videoController!.dispose();
      _videoController = null;
    }
  }

  Future<void> _togglePause() async {
    if (_currentMediaType == MediaType.audio) {
      if (_isPlaying) {
        await _audioPlayer.pause();
        setState(() => _isPlaying = false);
      } else {
        await _audioPlayer.resume();
        setState(() => _isPlaying = true);
      }
    } else if (_currentMediaType == MediaType.video && _videoController != null) {
      if (_isPlaying) {
        await _videoController!.pause();
        setState(() => _isPlaying = false);
      } else {
        await _videoController!.play();
        setState(() => _isPlaying = true);
      }
    }
  }

  Future<void> _uploadMedia() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'wav', 'mp4', 'mov', 'avi'],
        allowMultiple: false,
      );
      
      if (result != null && result.files.single.path != null) {
        final file = result.files.single;
        final isVideo = ['mp4', 'mov', 'avi'].contains(file.extension?.toLowerCase());
        
        final newMedia = MediaItem(
          title: file.name.split('.').first,
          assetPath: file.path!,
          emoji: isVideo ? '🎬' : '🎵',
          description: isVideo ? 'Uploaded video' : 'Uploaded audio',
          type: isVideo ? MediaType.video : MediaType.audio,
        );
        
        setState(() {
          _mediaItems.add(newMedia);
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${isVideo ? 'Video' : 'Audio'} uploaded successfully!'),
            backgroundColor: const Color(0xFF58CC02),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error uploading file: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error uploading file'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  @override
  void dispose() {
    _audioPlayer.dispose();
    _videoController?.dispose();
    _bg.resumeBackgroundMusic();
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
                  
                  // Main scrollable content
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Column(
                          children: [
                            _buildSongsContent(),
                            const SizedBox(height: 40),
                            if (_currentTitle != null) ...[
                              _buildNowPlayingCard(),
                              const SizedBox(height: 40),
                            ],
                            _buildSongsList(),
                            const SizedBox(height: 100),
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
              UiComponents.brandPill(text: 'MUSIC', icon: Icons.music_note),
              const Icon(Icons.menu, color: Colors.white70),
            ],
          ),
          
          const SizedBox(height: 18),
          
          const Text(
            'Enjoy Your',
            style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          const Text(
            'MUSIC COLLECTION',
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
            child: const Text('LISTEN & RELAX', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          
          const SizedBox(height: 18),
          
          // Music note mascot
          const Text('🎶', style: TextStyle(fontSize: 120)),
          
          const SizedBox(height: 10),
          
          Text(
            'Beautiful music to enhance your learning!',
            style: TextStyle(color: Colors.white.withOpacity(0.9)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSongsContent() {
    return Column(
      children: [
        const Text(
          'Enjoy Your',
          style: TextStyle(
            color: Colors.white70, 
            fontSize: 20, 
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        const Text(
          'MUSIC COLLECTION',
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
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(25),
          ),
          child: const Text(
            'LISTEN & WATCH', 
            style: TextStyle(
              color: Colors.white, 
              fontWeight: FontWeight.w800, 
              fontSize: 18,
              letterSpacing: 0.8,
            ),
          ),
        ),
        
        const SizedBox(height: 40),
        
        // Large Music Note with floating animation
        AnimatedBuilder(
          animation: _floatAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, _floatAnimation.value.dy * 15),
              child: const Text('🎶', style: TextStyle(fontSize: 140)),
            );
          },
        ),
        
        const SizedBox(height: 20),
        
        Text(
          'Beautiful music and videos to enhance your learning!',
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 20,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildNowPlayingCard() {
    final currentMedia = _mediaItems.firstWhere((media) => media.title == _currentTitle);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF5722), Color(0xFFFF9800)],
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'Now Playing',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 15),
          if (currentMedia.isVideo && _videoController != null) ...[
            Container(
              width: 200,
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: Colors.black,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: AspectRatio(
                  aspectRatio: _videoController!.value.aspectRatio,
                  child: VideoPlayer(_videoController!),
                ),
              ),
            ),
          ] else ...[
            Text(
              currentMedia.emoji,
              style: const TextStyle(fontSize: 60),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            currentMedia.title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 5),
          Text(
            currentMedia.description,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white70,
              letterSpacing: 0.3,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: _togglePause,
                icon: Icon(
                  _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                  size: 60,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSongsList() {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Media Library',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF58CC02),
                  letterSpacing: 0.5,
                ),
              ),
              ElevatedButton.icon(
                onPressed: _uploadMedia,
                icon: const Icon(Icons.upload_file, size: 20),
                label: const Text('Upload'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF58CC02),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...List.generate(_mediaItems.length, (index) {
            final media = _mediaItems[index];
            final isCurrent = _currentTitle == media.title;
            return _buildMediaItem(media, isCurrent, index);
          }),
        ],
      ),
    );
  }

  Widget _buildMediaItem(MediaItem media, bool isCurrent, int index) {
    final colors = [
      const Color(0xFFFF9800),
      const Color(0xFF4CAF50),
      const Color(0xFF9C27B0),
    ];
    final color = colors[index % colors.length];
    
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        gradient: isCurrent ? LinearGradient(
          colors: [color, color.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ) : null,
        color: isCurrent ? null : color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: color,
          width: isCurrent ? 2 : 1,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(15),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: isCurrent ? Colors.white.withOpacity(0.2) : color,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: media.isVideo 
                ? Icon(
                    Icons.play_circle_filled,
                    color: isCurrent ? Colors.white : Colors.white70,
                    size: 28,
                  )
                : Text(
                    media.emoji,
                    style: const TextStyle(fontSize: 24),
                  ),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                media.title,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: isCurrent ? Colors.white : color,
                  fontSize: 18,
                  letterSpacing: 0.3,
                ),
              ),
            ),
            if (media.isVideo)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'VIDEO',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Text(
          isCurrent && _isPlaying ? 'Now Playing' : media.description,
          style: TextStyle(
            color: isCurrent ? Colors.white70 : Colors.grey[600],
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
        trailing: IconButton(
          onPressed: () {
            if (isCurrent) {
              _togglePause();
            } else {
              _playMedia(media);
            }
          },
          icon: Icon(
            isCurrent && _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
            size: 40,
            color: isCurrent ? Colors.white : color,
          ),
        ),
        onTap: () => _playMedia(media),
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
              child: const Text('🎵', style: TextStyle(fontSize: 30))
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
              child: const Text('🎶', style: TextStyle(fontSize: 25))
                  .animate()
                  .shimmer(duration: const Duration(milliseconds: 3000)),
            );
          },
        ),
      ),
    ];
  }
}



