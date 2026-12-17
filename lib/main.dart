
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const HangmanApp());
}

const purple = Color(0xFF7657D5);
const dark = Color(0xFF30234F);
const background = Color(0xFFF5F2FF);

class HangmanApp extends StatelessWidget {
  const HangmanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hangman Pro',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(seedColor: purple),
        fontFamily: 'Arial',
      ),
      home: const HomeScreen(),
    );
  }
}

class LevelData {
  final String name;
  final String description;
  final Color color;
  final IconData icon;
  final int attempts;
  final int hints;
  final int time;
  final List<String> words;

  const LevelData({
    required this.name,
    required this.description,
    required this.color,
    required this.icon,
    required this.attempts,
    required this.hints,
    required this.time,
    required this.words,
  });
}

const levels = [
  LevelData(
    name: 'Beginner',
    description: 'Easy words for beginners',
    color: Color(0xFF36A985),
    icon: Icons.spa_rounded,
    attempts: 10,
    hints: 2,
    time: 90,
    words: ['CAT', 'APPLE', 'HOUSE', 'WATER', 'MANGO', 'FLOWER'],
  ),
  LevelData(
    name: 'Intermediate',
    description: 'Challenge your vocabulary',
    color: Color(0xFFE3A13E),
    icon: Icons.psychology_rounded,
    attempts: 7,
    hints: 1,
    time: 75,
    words: ['PLANET', 'GARDEN', 'PURPLE', 'SCHOOL', 'BRIDGE', 'MONKEY'],
  ),
  LevelData(
    name: 'Difficult',
    description: 'Only for word masters!',
    color: Color(0xFFE05D83),
    icon: Icons.local_fire_department_rounded,
    attempts: 5,
    hints: 0,
    time: 60,
    words: ['COMPUTER', 'ELEPHANT', 'KEYBOARD', 'BUTTERFLY', 'NOTEBOOK'],
  ),
];

class GameStorage {
  static Future<int> getUnlocked() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('unlockedLevel') ?? 0;
  }

  static Future<int> getBest(int level) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('best_$level') ?? 0;
  }

  static Future<void> saveWin(int level, int score) async {
    final prefs = await SharedPreferences.getInstance();
    final oldBest = prefs.getInt('best_$level') ?? 0;

    if (score > oldBest) {
      await prefs.setInt('best_$level', score);
    }

    if (level < 2) {
      final unlocked = prefs.getInt('unlockedLevel') ?? 0;
      if (unlocked < level + 1) {
        await prefs.setInt('unlockedLevel', level + 1);
      }
    }
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8DEFF), Color(0xFFDCEEFF), background],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(27),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(35),
                      boxShadow: [
                        BoxShadow(
                          color: purple.withOpacity(.18),
                          blurRadius: 30,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.extension_rounded,
                      size: 85,
                      color: purple,
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'HANGMAN PRO',
                    style: TextStyle(
                      fontSize: 35,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                      color: dark,
                    ),
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'GUESS THE WORD • SAVE THE MAN',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: purple,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Think smart, guess letters and become the word master!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 35),
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LevelScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.play_arrow_rounded, size: 27),
                      label: const Text(
                        'START PLAYING',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: purple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.emoji_events, color: Color(0xFFE4A52E)),
                      SizedBox(width: 7),
                      Text(
                        '3 Levels  •  Score  •  Hints  •  Rewards',
                        style: TextStyle(
                          color: dark,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LevelScreen extends StatefulWidget {
  const LevelScreen({super.key});

  @override
  State<LevelScreen> createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {
  int unlocked = 0;
  List<int> bestScores = [0, 0, 0];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final u = await GameStorage.getUnlocked();
    final scores = <int>[];
    for (int i = 0; i < 3; i++) {
      scores.add(await GameStorage.getBest(i));
    }

    if (!mounted) return;
    setState(() {
      unlocked = u;
      bestScores = scores;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Choose Your Level',
          style: TextStyle(color: dark, fontWeight: FontWeight.bold),
        ),
        backgroundColor: background,
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'YOUR CHALLENGE',
                  style: TextStyle(
                    color: purple,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Choose your difficulty',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),
                const SizedBox(height: 22),
                ...List.generate(3, (i) {
                  final level = levels[i];
                  final isLocked = i > unlocked;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 17),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(23),
                      border: Border.all(
                        color: level.color.withOpacity(.25),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: level.color.withOpacity(.10),
                          blurRadius: 13,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(23),
                      onTap: isLocked
                          ? null
                          : () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => GameScreen(levelIndex: i),
                                ),
                              );
                              loadData();
                            },
                      child: Padding(
                        padding: const EdgeInsets.all(17),
                        child: Row(
                          children: [
                            Container(
                              width: 57,
                              height: 57,
                              decoration: BoxDecoration(
                                color: level.color.withOpacity(.13),
                                borderRadius: BorderRadius.circular(17),
                              ),
                              child: Icon(
                                level.icon,
                                color: level.color,
                                size: 31,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    level.name,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: level.color,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    level.description,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  Text(
                                    'Best score: ${bestScores[i]}',
                                    style: const TextStyle(
                                      color: dark,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              isLocked
                                  ? Icons.lock_rounded
                                  : Icons.arrow_forward_ios_rounded,
                              color: isLocked ? Colors.grey : level.color,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const Text(
                  'Win a level to unlock the next challenge!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
              ],
            ),
    );
  }
}

class GameScreen extends StatefulWidget {
  final int levelIndex;

  const GameScreen({super.key, required this.levelIndex});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final random = Random();
  final Set<String> guessed = {};

  late LevelData level;
  late String word;

  int mistakes = 0;
  int hintsLeft = 0;
  int secondsLeft = 0;
  int score = 0;
  int bestScore = 0;

  bool gameOver = false;
  bool won = false;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    level = levels[widget.levelIndex];
    hintsLeft = level.hints;
    secondsLeft = level.time;
    chooseWord();
    loadBest();
  }

  Future<void> loadBest() async {
    final value = await GameStorage.getBest(widget.levelIndex);
    if (mounted) setState(() => bestScore = value);
  }

  void chooseWord() {
    final list = level.words;
    word = list[random.nextInt(list.length)];
  }

  Future<void> guessLetter(String letter) async {
    if (gameOver || guessed.contains(letter)) return;

    setState(() {
      guessed.add(letter);
      if (!word.contains(letter)) {
        mistakes++;
      }

      if (word.split('').every((c) => guessed.contains(c))) {
        won = true;
        gameOver = true;
        score = 100 + (level.attempts - mistakes) * 20 + secondsLeft;
      } else if (mistakes >= level.attempts) {
        gameOver = true;
      }
    });

    if (gameOver && won) {
      await saveResult();
    }
  }

  Future<void> saveResult() async {
    setState(() => saving = true);
    await GameStorage.saveWin(widget.levelIndex, score);
    final value = await GameStorage.getBest(widget.levelIndex);

    if (!mounted) return;
    setState(() {
      bestScore = value;
      saving = false;
    });
  }

  void useHint() {
    if (gameOver || hintsLeft <= 0) return;

    final remaining = word
        .split('')
        .where((letter) => !guessed.contains(letter))
        .toList();

    if (remaining.isEmpty) return;

    final letter = remaining[random.nextInt(remaining.length)];
    setState(() {
      hintsLeft--;
      guessed.add(letter);

      if (word.split('').every((c) => guessed.contains(c))) {
        won = true;
        gameOver = true;
        score = 100 + (level.attempts - mistakes) * 20 + secondsLeft;
      }
    });

    if (gameOver && won) saveResult();
  }

  void restartGame() {
    setState(() {
      chooseWord();
      guessed.clear();
      mistakes = 0;
      hintsLeft = level.hints;
      secondsLeft = level.time;
      score = 0;
      gameOver = false;
      won = false;
      saving = false;
    });
  }

  void goNextLevel() {
    if (widget.levelIndex >= 2) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LevelScreen()),
        (route) => route.isFirst,
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(levelIndex: widget.levelIndex + 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final remaining = level.attempts - mistakes;
    final stage = (mistakes * 6 / level.attempts).ceil();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: background,
        centerTitle: true,
        title: Text(
          level.name.toUpperCase(),
          style: TextStyle(
            color: level.color,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Restart game',
            onPressed: restartGame,
            icon: const Icon(Icons.refresh_rounded, color: purple),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [background, Color(0xFFE6EEFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 5, 16, 25),
            child: Column(
              children: [
                Row(
                  children: [
                    statCard(
                      'SCORE',
                      '$score',
                      Icons.stars_rounded,
                      purple,
                    ),
                    const SizedBox(width: 10),
                    statCard(
                      'BEST',
                      '$bestScore',
                      Icons.emoji_events_rounded,
                      const Color(0xFFE0A12D),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: statCard(
                        'CHANCES',
                        '$remaining',
                        Icons.favorite_rounded,
                        Colors.redAccent,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: statCard(
                        'HINTS',
                        '$hintsLeft',
                        Icons.lightbulb_rounded,
                        Colors.orange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: purple.withOpacity(.09),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        'SAVE THE HANGMAN!',
                        style: TextStyle(
                          fontSize: 16,
                          color: level.color,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 5),
                      SizedBox(
                        height: 190,
                        width: double.infinity,
                        child: CustomPaint(
                          painter: HangmanPainter(stage),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'GUESS THE HIDDEN WORD',
                  style: TextStyle(
                    color: dark,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 15),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 7,
                  runSpacing: 9,
                  children: word.split('').map((letter) {
                    final revealed = guessed.contains(letter) || gameOver;
                    return Container(
                      width: 38,
                      height: 47,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border(
                          bottom: BorderSide(
                            color: level.color,
                            width: 4,
                          ),
                        ),
                      ),
                      child: Text(
                        revealed ? letter : '',
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: dark,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                if (!gameOver)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Need help?',
                        style: TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: hintsLeft > 0 ? useHint : null,
                        icon: const Icon(Icons.lightbulb_outline),
                        label: const Text('USE HINT'),
                      ),
                    ],
                  ),
                const SizedBox(height: 5),
                if (!gameOver)
                  const Text(
                    'SELECT A LETTER',
                    style: TextStyle(
                      color: purple,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                const SizedBox(height: 13),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  runSpacing: 8,
                  children: 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('').map((letter) {
                    final used = guessed.contains(letter);
                    final correct = word.contains(letter);

                    return SizedBox(
                      width: 38,
                      height: 41,
                      child: ElevatedButton(
                        onPressed: used || gameOver
                            ? null
                            : () => guessLetter(letter),
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          elevation: used ? 0 : 2,
                          backgroundColor: used
                              ? (correct ? Colors.green : Colors.redAccent)
                              : purple,
                          disabledBackgroundColor: used
                              ? (correct ? Colors.green : Colors.redAccent)
                              : Colors.grey.shade300,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                        child: Text(
                          letter,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (gameOver) ...[
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(19),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: won ? Colors.green.shade200 : Colors.red.shade200,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          won ? Icons.emoji_events_rounded : Icons.sentiment_dissatisfied_rounded,
                          color: won ? Colors.green : Colors.redAccent,
                          size: 48,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          won ? 'LEVEL COMPLETED!' : 'GAME OVER!',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: won ? Colors.green : Colors.redAccent,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          won
                              ? 'Amazing! You guessed $word'
                              : 'The correct word was $word',
                          style: const TextStyle(color: dark, fontSize: 15),
                        ),
                        if (won) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Your score: $score',
                            style: const TextStyle(
                              fontSize: 20,
                              color: purple,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            saving
                                ? 'Saving your score...'
                                : 'Best score: $bestScore',
                            style: const TextStyle(color: Colors.black54),
                          ),
                        ],
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: restartGame,
                            icon: const Icon(Icons.replay_rounded),
                            label: const Text('PLAY AGAIN'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: purple,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.all(14),
                            ),
                          ),
                        ),
                        if (won) ...[
                          const SizedBox(height: 9),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: saving ? null : goNextLevel,
                              icon: Icon(
                                widget.levelIndex == 2
                                    ? Icons.emoji_events
                                    : Icons.arrow_forward_rounded,
                              ),
                              label: Text(
                                widget.levelIndex == 2
                                    ? 'FINISH GAME'
                                    : 'NEXT LEVEL',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: level.color,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.all(14),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget statCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(height: 5),
            Text(
              title,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HangmanPainter extends CustomPainter {
  final int stage;

  HangmanPainter(this.stage);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = min(size.width / 260, size.height / 190);
    canvas.save();
    canvas.translate((size.width - 260 * scale) / 2, 0);
    canvas.scale(scale);

    final wood = Paint()
      ..color = const Color(0xFF66518F)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(const Offset(40, 175), const Offset(220, 175), wood);
    canvas.drawLine(const Offset(80, 175), const Offset(80, 15), wood);
    canvas.drawLine(const Offset(80, 15), const Offset(180, 15), wood);
    canvas.drawLine(const Offset(180, 15), const Offset(180, 32), wood);
    canvas.drawLine(const Offset(80, 55), const Offset(120, 15), wood);

    final person = Paint()
      ..color = const Color(0xFFE05D83)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    if (stage >= 1) {
      canvas.drawCircle(const Offset(180, 50), 18, person);
    }
    if (stage >= 2) {
      canvas.drawLine(const Offset(180, 68), const Offset(180, 118), person);
    }
    if (stage >= 3) {
      canvas.drawLine(const Offset(180, 82), const Offset(150, 103), person);
    }
    if (stage >= 4) {
      canvas.drawLine(const Offset(180, 82), const Offset(210, 103), person);
    }
    if (stage >= 5) {
      canvas.drawLine(const Offset(180, 118), const Offset(153, 151), person);
    }
    if (stage >= 6) {
      canvas.drawLine(const Offset(180, 118), const Offset(207, 151), person);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant HangmanPainter oldDelegate) {
    return oldDelegate.stage != stage;
  }
}