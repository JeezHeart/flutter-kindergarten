import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class MatchingGame extends StatefulWidget {
  const MatchingGame({Key? key}) : super(key: key);

  @override
  State<MatchingGame> createState() => _MatchingGameState();
}

class _MatchingCard {
  final String value;
  final bool isRevealed;
  final bool isMatched;

  const _MatchingCard({
    required this.value,
    this.isRevealed = false,
    this.isMatched = false,
  });

  _MatchingCard copyWith({
    String? value,
    bool? isRevealed,
    bool? isMatched,
  }) {
    return _MatchingCard(
      value: value ?? this.value,
      isRevealed: isRevealed ?? this.isRevealed,
      isMatched: isMatched ?? this.isMatched,
    );
  }
}

class _MatchingGameState extends State<MatchingGame> {
  final Random _random = Random();
  final AudioPlayer _audioPlayer = AudioPlayer();

  late List<_MatchingCard> _cards;
  int _score = 0;
  int _moves = 0;
  int _firstSelectedIndex = -1;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playSound(String sound) async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource('audio/sounds/$sound.mp3'));
    } catch (_) {
      // Ignore sound errors so the game still works without audio assets
    }
  }

  void _startNewGame() {
    const values = ['🐶', '🐱', '🦊', '🐻', '🐼', '🐸', '🦁', '🐷'];
    // Pick 6 random values for a 3x4 grid (12 cards)
    final shuffled = List<String>.from(values)..shuffle(_random);
    final selected = shuffled.take(6).toList();

    final cardValues = <String>[];
    for (final v in selected) {
      cardValues.add(v);
      cardValues.add(v);
    }
    cardValues.shuffle(_random);

    _cards = cardValues
        .map((v) => _MatchingCard(value: v))
        .toList(growable: false);

    _score = 0;
    _moves = 0;
    _firstSelectedIndex = -1;
    _isBusy = false;

    setState(() {});
  }

  void _onCardTap(int index) async {
    if (_isBusy) return;
    if (_cards[index].isMatched || _cards[index].isRevealed) return;

    setState(() {
      _cards[index] = _cards[index].copyWith(isRevealed: true);
    });

    if (_firstSelectedIndex == -1) {
      _firstSelectedIndex = index;
      return;
    }

    _moves++;
    final firstIndex = _firstSelectedIndex;
    _firstSelectedIndex = -1;

    if (_cards[firstIndex].value == _cards[index].value) {
      // Match
      await _playSound('correct');
      setState(() {
        _score++;
        _cards[firstIndex] = _cards[firstIndex].copyWith(isMatched: true);
        _cards[index] = _cards[index].copyWith(isMatched: true);
      });

      if (_cards.every((c) => c.isMatched)) {
        _showWinDialog();
      }
    } else {
      // Not a match – briefly show then hide
      await _playSound('wrong');
      _isBusy = true;
      await Future.delayed(const Duration(milliseconds: 700));
      setState(() {
        _cards[firstIndex] = _cards[firstIndex].copyWith(isRevealed: false);
        _cards[index] = _cards[index].copyWith(isRevealed: false);
      });
      _isBusy = false;
    }
  }

  void _showWinDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Great job! 🎉',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text('You matched all pairs!\n\nScore: $_score\nMoves: $_moves'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _startNewGame();
              },
              child: const Text('Play Again'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple,
        title: const Text(
          '🧩 Matching Game',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 20,
            letterSpacing: 0.5,
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE1BEE7), Color(0xFFF3E5F5)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 16),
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
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, color: Colors.amber),
                    const SizedBox(width: 8),
                    Text(
                      'Score: $_score  ·  Moves: $_moves',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                    ),
                    itemCount: _cards.length,
                    itemBuilder: (context, index) {
                      final card = _cards[index];
                      return GestureDetector(
                        onTap: () => _onCardTap(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          decoration: BoxDecoration(
                            color: card.isMatched
                                ? Colors.greenAccent.shade100
                                : card.isRevealed
                                    ? Colors.white
                                    : Colors.purpleAccent,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Center(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              transitionBuilder: (child, anim) {
                                return ScaleTransition(scale: anim, child: child);
                              },
                              child: card.isRevealed || card.isMatched
                                  ? Text(
                                      card.value,
                                      key: ValueKey('front-$index-${card.value}-${card.isMatched}'),
                                      style: const TextStyle(
                                        fontSize: 32,
                                      ),
                                    )
                                  : Icon(
                                      Icons.help_outline,
                                      key: ValueKey('back-$index'),
                                      color: Colors.white,
                                      size: 32,
                                    ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: _startNewGame,
                  icon: const Icon(Icons.refresh),
                  label: const Text(
                    'New Game',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
