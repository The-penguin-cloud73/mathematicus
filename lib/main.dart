import 'updater.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(MathematicusApp(prefs: prefs));
}

enum AppThemePreset {
  indigo('Talasia Indigo', Colors.indigo),
  emerald('Forest Emerald', Colors.teal),
  sunset('Sunset Coral', Colors.deepOrange),
  royal('Royal Violet', Colors.deepPurple),
  ocean('Deep Ocean', Colors.blue),
  berry('Berry Rose', Colors.pink),
  amber('Golden Amber', Colors.amber),
  lime('Meadow Lime', Colors.lightGreen),
  cyan('Arctic Cyan', Colors.cyan),
  slate('Nordic Slate', Colors.blueGrey);

  final String label;
  final MaterialColor seedColor;
  const AppThemePreset(this.label, this.seedColor);
}

enum TalasiaDomain {
  basic('1. Basic Number Processing', Colors.orange),
  complex('2. Complex Number Processing', Colors.teal),
  calculation('3. Calculation', Colors.blue),
  memory('4. Working Memory', Colors.purple),
  leerjaar2('5. 2de Leerjaar (Lagere School)', Colors.amber),
  leerjaar3('6. 3de Leerjaar (Lagere School)', Colors.indigo);

  final String title;
  final MaterialColor color;
  const TalasiaDomain(this.title, this.color);
}

enum MathTopic {
  dotCounting('Dot Counting', 'Count the dots quickly', Icons.blur_on, TalasiaDomain.basic),
  quantityCompare('Number Comparison', 'Which number is bigger?', Icons.compare_arrows, TalasiaDomain.basic),
  numberBonds('Number Bonds to 20', 'Part + ? = 20', Icons.link, TalasiaDomain.complex),
  numberLine('Number Line', 'Estimate the position (0–100)', Icons.linear_scale, TalasiaDomain.complex),
  placeValue('Place Value', 'Tens and ones breakdown', Icons.grid_4x4, TalasiaDomain.complex),
  twoDigitAddSub('2-Digit Add & Sub', 'Mental addition & subtraction', Icons.calculate, TalasiaDomain.calculation),
  timesTables('Times Tables', 'Multiplication up to 12×12', Icons.close, TalasiaDomain.calculation),
  division('Division', 'Equal sharing & division facts', Icons.percent, TalasiaDomain.calculation),
  digitSpan('Number Memory', 'Remember the sequence', Icons.psychology, TalasiaDomain.memory),

  // 2de leerjaar
  splitsingen20('Splitsingen tot 20', 'Vul het ontbrekende deel aan', Icons.call_split, TalasiaDomain.leerjaar2),
  sprongen100('Sprongen tot 100', 'Schuif naar het getal op 0–100', Icons.straighten, TalasiaDomain.leerjaar2),
  dubbelsHelften('Dubbels & helften', 'Bereken het dubbele of de helft', Icons.content_copy, TalasiaDomain.leerjaar2),

  // 3de leerjaar
  bewerkingen1000('Bewerkingen tot 1000', 'Hoofdrekenen +, - tot 1000', Icons.exposure, TalasiaDomain.leerjaar3),
  maaltafels3('Maaltafels (×1–×10)', 'Vermenigvuldigen tot 100', Icons.close_fullscreen, TalasiaDomain.leerjaar3),
  breukenBasis('Breuken (½, ⅓, ¼)', 'Deel van een geheel', Icons.pie_chart, TalasiaDomain.leerjaar3),
  kloklezen('Kloklezen (minuten)', 'Hoeveel minuten na het uur?', Icons.schedule, TalasiaDomain.leerjaar3);

  final String title;
  final String subtitle;
  final IconData icon;
  final TalasiaDomain domain;
  const MathTopic(this.title, this.subtitle, this.icon, this.domain);
}

enum RewardBadge {
  firstSpark('First Spark', 'Answer your first question correctly', Icons.bolt, 1, 0),
  streak5('Hot Streak', 'Reach a 5-answer streak', Icons.local_fire_department, 0, 5),
  scholar25('Talasia Scholar', 'Earn 25 total stars', Icons.school, 25, 0),
  mastery80('Sharp Mind', '80%+ average across 3+ answered topics', Icons.workspace_premium, 0, 0),
  collector('Badge Collector', 'Unlock 4 reward badges', Icons.military_tech, 0, 0);

  final String title;
  final String description;
  final IconData icon;
  final int starsReq;
  final int streakReq;
  const RewardBadge(this.title, this.description, this.icon, this.starsReq, this.streakReq);
}

enum StickerCategory {
  space('Space'),
  animals('Animals'),
  school('School & Math'),
  treasures('Treasures'),
  nature('Nature');

  final String label;
  const StickerCategory(this.label);
}

enum StickerItem {
  // Space
  rocket('🚀', 'Rocket', 3, StickerCategory.space),
  star('🌟', 'Super Star', 5, StickerCategory.space),
  ufo('🛸', 'UFO', 14, StickerCategory.space),
  planet('🪐', 'Saturn', 19, StickerCategory.space),
  astronaut('🧑‍🚀', 'Astronaut', 24, StickerCategory.space),
  comet('☄️', 'Comet', 28, StickerCategory.space),

  // Animals
  dino('🦖', 'Math Dino', 8, StickerCategory.animals),
  cat('🐱', 'Clever Cat', 10, StickerCategory.animals),
  owl('🦉', 'Wise Owl', 18, StickerCategory.animals),
  unicorn('🦄', 'Unicorn', 26, StickerCategory.animals),
  fox('🦊', 'Quick Fox', 11, StickerCategory.animals),
  octopus('🐙', 'Octo Brain', 16, StickerCategory.animals),
  panda('🐼', 'Panda', 13, StickerCategory.animals),
  dragon('🐉', 'Dragon', 32, StickerCategory.animals),

  // School & Math
  abacus('🧮', 'Abacus', 6, StickerCategory.school),
  ruler('📏', 'Ruler', 7, StickerCategory.school),
  pencil('✏️', 'Pencil', 4, StickerCategory.school),
  brain('🧠', 'Brainiac', 17, StickerCategory.school),
  bulb('💡', 'Bright Idea', 9, StickerCategory.school),
  books('📚', 'Book Stack', 12, StickerCategory.school),

  // Treasures
  trophy('🏆', 'Golden Cup', 12, StickerCategory.treasures),
  crown('👑', 'Math Crown', 22, StickerCategory.treasures),
  diamond('💎', 'Diamond', 30, StickerCategory.treasures),
  medal('🥇', 'Gold Medal', 15, StickerCategory.treasures),
  gem('💠', 'Crystal', 20, StickerCategory.treasures),
  chest('🧰', 'Tool Box', 25, StickerCategory.treasures),

  // Nature
  rainbow('🌈', 'Rainbow', 15, StickerCategory.nature),
  clover('🍀', 'Lucky Clover', 9, StickerCategory.nature),
  sunflower('🌻', 'Sunflower', 6, StickerCategory.nature),
  snowflake('❄️', 'Snowflake', 11, StickerCategory.nature),
  volcano('🌋', 'Volcano', 21, StickerCategory.nature),
  firework('🎆', 'Firework', 27, StickerCategory.nature);

  final String emoji;
  final String name;
  final int cost;
  final StickerCategory category;
  const StickerItem(this.emoji, this.name, this.cost, this.category);
}

enum GiftBoxTier {
  bronze(
    'Bronze Gift',
    '🎁',
    8,
    2,
    1,
    '1 sticker + 2 bonus stars',
    Colors.brown,
  ),
  silver(
    'Silver Gift',
    '🎀',
    14,
    4,
    1,
    '1 sticker + 4 bonus stars',
    Colors.blueGrey,
  ),
  gold(
    'Gold Gift',
    '👑',
    22,
    6,
    2,
    '2 stickers + 6 bonus stars',
    Colors.amber,
  ),
  cosmic(
    'Cosmic Vault',
    '🌌',
    32,
    10,
    2,
    '2 stickers (Space/Treasures favored) + 10 bonus stars',
    Colors.deepPurple,
  ),
  megaPack(
    'Mega Party Pack',
    '🎊',
    45,
    14,
    3,
    '3 stickers + 14 bonus stars',
    Colors.pink,
  );

  final String label;
  final String emoji;
  final int cost;
  final int bonusStars;
  final int stickerCount;
  final String subtitle;
  final MaterialColor color;
  const GiftBoxTier(
    this.label,
    this.emoji,
    this.cost,
    this.bonusStars,
    this.stickerCount,
    this.subtitle,
    this.color,
  );
}

enum MiniGameItem {
  balloonPop(
    'Balloon Pop',
    'Pop the bubble with the right answer before time runs out!',
    '🎈',
    10,
    Colors.pink,
  ),
  speedBlitz(
    'Speed Blitz',
    '30-second rapid-fire math arcade with combo multipliers!',
    '⚡',
    15,
    Colors.amber,
  ),
  memoryGrid(
    'Memory Pairs',
    'Classic CD-ROM style card matching: sum ↔ answer!',
    '🃏',
    20,
    Colors.teal,
  ),
  balanceScale(
    'Balance Scale',
    'Pick the missing weight so both sides stay equal!',
    '⚖️',
    18,
    Colors.blue,
  ),
  targetChain(
    'Target Chain',
    'Hit the exact target total by chaining operations!',
    '🎯',
    24,
    Colors.deepPurple,
  );

  final String title;
  final String description;
  final String emoji;
  final int cost;
  final MaterialColor color;
  const MiniGameItem(this.title, this.description, this.emoji, this.cost, this.color);
}

class TopicStats {
  int good = 0;
  int bad = 0;

  int get total => good + bad;
  double get accuracy => total == 0 ? 0.0 : good / total;
}

class RewardStore extends ChangeNotifier {
  int stars = 0;
  int spendableStars = 0;
  int currentStreak = 0;
  int bestStreak = 0;
  int giftsOpened = 0;
  final Set<RewardBadge> unlockedBadges = {};
  final Set<StickerItem> ownedStickers = {};
  final Set<MiniGameItem> ownedGames = {};
  final Map<MiniGameItem, int> highScores = {};
  final List<RewardBadge> _pendingAnnouncements = [];
  final Random _random = Random();

  List<RewardBadge> consumeAnnouncements() {
    if (_pendingAnnouncements.isEmpty) return const [];
    final copy = List<RewardBadge>.from(_pendingAnnouncements);
    _pendingAnnouncements.clear();
    return copy;
  }

  void recordResult({
    required bool isCorrect,
    required ProgressStore progress,
  }) {
    if (isCorrect) {
      currentStreak++;
      if (currentStreak > bestStreak) bestStreak = currentStreak;
      final bonus = (currentStreak % 5 == 0) ? 5 : 0;
      final earned = 1 + bonus;
      stars += earned;
      spendableStars += earned;
    } else {
      currentStreak = 0;
    }

    _evaluateBadges(progress);
    notifyListeners();
  }

  void awardMiniGameStars(MiniGameItem game, int score, int bonusStars) {
    final prev = highScores[game] ?? 0;
    if (score > prev) highScores[game] = score;
    stars += bonusStars;
    spendableStars += bonusStars;
    _checkStarBadges();
    notifyListeners();
  }

  bool buyMiniGame(MiniGameItem game) {
    if (ownedGames.contains(game) || spendableStars < game.cost) {
      return false;
    }
    spendableStars -= game.cost;
    ownedGames.add(game);
    notifyListeners();
    return true;
  }

  bool buySticker(StickerItem sticker) {
    if (ownedStickers.contains(sticker) || spendableStars < sticker.cost) {
      return false;
    }
    spendableStars -= sticker.cost;
    ownedStickers.add(sticker);
    notifyListeners();
    return true;
  }

  String? openGiftBox(GiftBoxTier tier) {
    if (spendableStars < tier.cost) return null;
    spendableStars -= tier.cost;
    giftsOpened++;

    final wonStickers = <StickerItem>[];
    int duplicateRefund = 0;

    for (int i = 0; i < tier.stickerCount; i++) {
      final unowned = StickerItem.values.where((s) => !ownedStickers.contains(s)).toList();
      if (unowned.isEmpty) {
        duplicateRefund += 5;
        continue;
      }

      List<StickerItem> pool = unowned;
      if (tier == GiftBoxTier.cosmic) {
        final favored = unowned
            .where((s) => s.category == StickerCategory.space || s.category == StickerCategory.treasures)
            .toList();
        if (favored.isNotEmpty) pool = favored;
      }

      final won = pool[_random.nextInt(pool.length)];
      ownedStickers.add(won);
      wonStickers.add(won);
    }

    final totalStarsAwarded = tier.bonusStars + duplicateRefund;
    stars += totalStarsAwarded;
    spendableStars += totalStarsAwarded;
    _checkStarBadges();
    notifyListeners();

    if (wonStickers.isEmpty) {
      return 'All stickers owned! You won +$totalStarsAwarded bonus stars!';
    }
    final names = wonStickers.map((s) => '${s.emoji} ${s.name}').join(', ');
    return 'You won $names + $totalStarsAwarded bonus stars!';
  }

  void _checkStarBadges() {
    void unlock(RewardBadge b) {
      if (unlockedBadges.add(b)) _pendingAnnouncements.add(b);
    }

    if (stars >= 25) unlock(RewardBadge.scholar25);
    if (unlockedBadges.length >= 4) unlock(RewardBadge.collector);
  }

  void _evaluateBadges(ProgressStore progress) {
    void unlock(RewardBadge badge) {
      if (unlockedBadges.add(badge)) {
        _pendingAnnouncements.add(badge);
      }
    }

    if (stars >= 1) unlock(RewardBadge.firstSpark);
    if (bestStreak >= 5) unlock(RewardBadge.streak5);
    if (stars >= 25) unlock(RewardBadge.scholar25);

    final activeTopics = MathTopic.values.where((t) => progress.statsFor(t).total > 0).toList();
    final overallAvg = progress.averageOfAllAverages();
    if (activeTopics.length >= 3 && overallAvg != null && overallAvg >= 0.8) {
      unlock(RewardBadge.mastery80);
    }

    if (unlockedBadges.length >= 4) {
      unlock(RewardBadge.collector);
    }
  }

  int get level => (stars ~/ 15) + 1;
  int get starsInCurrentLevel => stars % 15;
  double get levelProgress => starsInCurrentLevel / 15.0;
}

class AppSettings extends ChangeNotifier {
  AppThemePreset _preset = AppThemePreset.indigo;
  ThemeMode _themeMode = ThemeMode.system;

  AppThemePreset get preset => _preset;
  ThemeMode get themeMode => _themeMode;

  void setPreset(AppThemePreset preset) {
    if (_preset == preset) return;
    _preset = preset;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }
}

class ProgressStore extends ChangeNotifier {
  final Map<MathTopic, TopicStats> _stats = {
    for (final topic in MathTopic.values) topic: TopicStats(),
  };

  TopicStats statsFor(MathTopic topic) => _stats[topic]!;

  void recordAnswer(MathTopic topic, {required bool isCorrect}) {
    final s = _stats[topic]!;
    if (isCorrect) {
      s.good++;
    } else {
      s.bad++;
    }
    notifyListeners();
  }

  double? domainAverage(TalasiaDomain domain) {
    final domainTopics = MathTopic.values.where((t) => t.domain == domain).toList();
    final active = domainTopics.where((t) => _stats[t]!.total > 0).toList();
    if (active.isEmpty) return null;
    final sum = active.fold<double>(0.0, (acc, t) => acc + _stats[t]!.accuracy);
    return sum / active.length;
  }

  double? averageOfAllAverages() {
    final active = MathTopic.values.where((t) => _stats[t]!.total > 0).toList();
    if (active.isEmpty) return null;
    final sum = active.fold<double>(0.0, (acc, t) => acc + _stats[t]!.accuracy);
    return sum / active.length;
  }

  int get totalGood => _stats.values.fold(0, (acc, s) => acc + s.good);
  int get totalBad => _stats.values.fold(0, (acc, s) => acc + s.bad);
}

class AppState {
  final ProgressStore progress;
  final AppSettings settings;
  final RewardStore rewards;

  const AppState({
    required this.progress,
    required this.settings,
    required this.rewards,
  });
}

class AppScope extends InheritedWidget {
  final AppState state;

  const AppScope({
    super.key,
    required this.state,
    required super.child,
  });

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found in context');
    return scope!.state;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => state != oldWidget.state;
}

class MathematicusApp extends StatefulWidget {
  final SharedPreferences? prefs;
  const MathematicusApp({super.key, this.prefs});

  @override
  State<MathematicusApp> createState() => _MathematicusAppState();
}

class _MathematicusAppState extends State<MathematicusApp> {
  final ProgressStore _progress = ProgressStore();
  final AppSettings _settings = AppSettings();
  final RewardStore _rewards = RewardStore();

  @override
  void initState() {
    super.initState();
    _load();
    _progress.addListener(_onStateChanged);
    _settings.addListener(_onStateChanged);
    _rewards.addListener(_onStateChanged);
  }

  static const _saveKey = 'mathematicus_save';

  void _onStateChanged() {
    _save();
    setState(() {});
  }

  // Enums are saved by their code name (toString), so reordering them is safe.
  T? _find<T>(List<T> values, Object? key) {
    for (final v in values) {
      if (v.toString() == key) return v;
    }
    return null;
  }

  Set<T> _findAll<T extends Object>(List<T> values, Object? keys) =>
      (keys as List? ?? []).map((k) => _find(values, k)).whereType<T>().toSet();

  void _save() {
    final data = {
      'stars': _rewards.stars,
      'spendable': _rewards.spendableStars,
      'streak': _rewards.currentStreak,
      'best': _rewards.bestStreak,
      'gifts': _rewards.giftsOpened,
      'badges': _rewards.unlockedBadges.map((e) => '$e').toList(),
      'stickers': _rewards.ownedStickers.map((e) => '$e').toList(),
      'games': _rewards.ownedGames.map((e) => '$e').toList(),
      'scores': {for (final e in _rewards.highScores.entries) '${e.key}': e.value},
      'topics': {
        for (final t in MathTopic.values)
          '$t': [_progress.statsFor(t).good, _progress.statsFor(t).bad],
      },
      'theme': '${_settings.preset}',
      'mode': '${_settings.themeMode}',
    };
    widget.prefs?.setString(_saveKey, jsonEncode(data));
  }

  void _load() {
    final raw = widget.prefs?.getString(_saveKey);
    if (raw == null) return;
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      _rewards.stars = data['stars'] as int? ?? 0;
      _rewards.spendableStars = data['spendable'] as int? ?? 0;
      _rewards.currentStreak = data['streak'] as int? ?? 0;
      _rewards.bestStreak = data['best'] as int? ?? 0;
      _rewards.giftsOpened = data['gifts'] as int? ?? 0;
      _rewards.unlockedBadges.addAll(_findAll(RewardBadge.values, data['badges']));
      _rewards.ownedStickers.addAll(_findAll(StickerItem.values, data['stickers']));
      _rewards.ownedGames.addAll(_findAll(MiniGameItem.values, data['games']));
      final scores = data['scores'] as Map<String, dynamic>? ?? {};
      for (final game in MiniGameItem.values) {
        final score = scores['$game'] as int?;
        if (score != null) _rewards.highScores[game] = score;
      }
      final topics = data['topics'] as Map<String, dynamic>? ?? {};
      for (final topic in MathTopic.values) {
        final counts = topics['$topic'] as List?;
        if (counts == null) continue;
        _progress.statsFor(topic)
          ..good = counts[0] as int
          ..bad = counts[1] as int;
      }
      _settings.setPreset(_find(AppThemePreset.values, data['theme']) ?? AppThemePreset.indigo);
      _settings.setThemeMode(_find(ThemeMode.values, data['mode']) ?? ThemeMode.system);
    } catch (e) {
      debugPrint('Could not load saved progress: $e');
    }
  }

  @override
  void dispose() {
    _progress.removeListener(_onStateChanged);
    _settings.removeListener(_onStateChanged);
    _rewards.removeListener(_onStateChanged);
    _progress.dispose();
    _settings.dispose();
    _rewards.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final seed = _settings.preset.seedColor;

    return AppScope(
      state: AppState(progress: _progress, settings: _settings, rewards: _rewards),
      child: MaterialApp(
        title: 'Mathematicus',
        debugShowCheckedModeBanner: false,
        themeMode: _settings.themeMode,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          colorSchemeSeed: seed,
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorSchemeSeed: seed,
        ),
        home: const UpdateChecker(child: HomeScreen()),
      ),
    );
  }
}

class MathematicusLogoBadge extends StatelessWidget {
  final double size;
  const MathematicusLogoBadge({super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final seed = AppScope.of(context).settings.preset.seedColor;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [seed.shade400, seed.shade800],
        ),
        boxShadow: [
          BoxShadow(
            color: seed.withValues(alpha: 0.35),
            blurRadius: size * 0.2,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.functions_rounded, color: Colors.white, size: size * 0.56),
          Positioned(
            top: size * 0.14,
            right: size * 0.16,
            child: Container(
              width: size * 0.2,
              height: size * 0.2,
              decoration: const BoxDecoration(color: Colors.amber, shape: BoxShape.circle),
            ),
          ),
        ],
      ),
    );
  }
}

class GoodBadProgressBar extends StatelessWidget {
  final int good;
  final int bad;
  final double? averageOverride;
  final double height;
  final String label;
  final String trailingText;
  final bool isHero;

  const GoodBadProgressBar({
    super.key,
    required this.good,
    required this.bad,
    this.averageOverride,
    this.height = 10,
    required this.label,
    required this.trailingText,
    this.isHero = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final total = good + bad;
    final double ratio = averageOverride ?? (total == 0 ? 0.0 : good / total);
    final double goodFlex = total == 0 ? 0 : ratio;
    final double badFlex = total == 0 ? 0 : (1.0 - ratio).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: isHero ? 16 : 13,
                  fontWeight: isHero ? FontWeight.bold : FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              trailingText,
              style: TextStyle(
                fontSize: isHero ? 14 : 12,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        SizedBox(height: isHero ? 8 : 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: Container(
            height: height,
            width: double.infinity,
            color: isDark ? Colors.white12 : Colors.grey.shade300,
            child: total == 0 && averageOverride == null
                ? null
                : Row(
                    children: [
                      if (goodFlex > 0)
                        Expanded(
                          flex: max(1, (goodFlex * 1000).round()),
                          child: Container(color: Colors.green.shade600),
                        ),
                      if (badFlex > 0)
                        Expanded(
                          flex: max(1, (badFlex * 1000).round()),
                          child: Container(color: Colors.red.shade500),
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Color _domainCardColor(BuildContext context, MaterialColor color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? color.shade900.withValues(alpha: 0.45) : color.shade50;
  }

  Color _domainHeadingColor(BuildContext context, MaterialColor color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? color.shade200 : color.shade800;
  }

  void _launchMiniGame(BuildContext context, MiniGameItem game) {
    final Widget screen = switch (game) {
      MiniGameItem.balloonPop => const BalloonPopGameScreen(),
      MiniGameItem.speedBlitz => const SpeedBlitzGameScreen(),
      MiniGameItem.memoryGrid => const MemoryPairsGameScreen(),
      MiniGameItem.balanceScale => const BalanceScaleGameScreen(),
      MiniGameItem.targetChain => const TargetChainGameScreen(),
    };
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  void _openRewardsSheet(BuildContext context, {int initialTab = 0}) {
    final rewards = AppScope.of(context).rewards;
    StickerCategory? selectedCategory;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return DefaultTabController(
          length: 4,
          initialIndex: initialTab,
          child: StatefulBuilder(
            builder: (context, setSheetState) {
              void refresh(VoidCallback fn) {
                fn();
                setSheetState(() {});
              }

              final filteredStickers = selectedCategory == null
                  ? StickerItem.values
                  : StickerItem.values.where((s) => s.category == selectedCategory).toList();

              return SizedBox(
                height: MediaQuery.of(context).size.height * 0.80,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Level ${rewards.level} • ${rewards.stars} Total Stars',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  'Spendable: ★ ${rewards.spendableStars}  •  Games: ${rewards.ownedGames.length}/${MiniGameItem.values.length}  •  Stickers: ${rewards.ownedStickers.length}/${StickerItem.values.length}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: LinearProgressIndicator(value: rewards.levelProgress, minHeight: 8),
                    ),
                    const SizedBox(height: 10),
                    const TabBar(
                      isScrollable: true,
                      tabs: [
                        Tab(icon: Icon(Icons.sports_esports_outlined), text: 'Mini-Games'),
                        Tab(icon: Icon(Icons.emoji_events_outlined), text: 'Badges'),
                        Tab(icon: Icon(Icons.sticky_note_2_outlined), text: 'Stickers'),
                        Tab(icon: Icon(Icons.card_giftcard_outlined), text: 'Gifts'),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          // Tab 1: Mini-Games Arcade Shop (5 games)
                          ListView(
                            padding: const EdgeInsets.all(16),
                            children: MiniGameItem.values.map((game) {
                              final owned = rewards.ownedGames.contains(game);
                              final canAfford = rewards.spendableStars >= game.cost;
                              final best = rewards.highScores[game];

                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                color: _domainCardColor(context, game.color),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.all(14),
                                  leading: CircleAvatar(
                                    radius: 26,
                                    backgroundColor: game.color.shade200,
                                    child: Text(game.emoji, style: const TextStyle(fontSize: 26)),
                                  ),
                                  title: Text(game.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 4),
                                      Text(game.description),
                                      if (best != null)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 4),
                                          child: Text(
                                            'Best score: $best',
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                          ),
                                        ),
                                    ],
                                  ),
                                  trailing: owned
                                      ? FilledButton.icon(
                                          icon: const Icon(Icons.play_arrow_rounded),
                                          label: const Text('Play'),
                                          onPressed: () {
                                            Navigator.pop(sheetContext);
                                            _launchMiniGame(context, game);
                                          },
                                        )
                                      : FilledButton.tonal(
                                          onPressed: canAfford
                                              ? () => refresh(() => rewards.buyMiniGame(game))
                                              : null,
                                          child: Text('Buy ★ ${game.cost}'),
                                        ),
                                ),
                              );
                            }).toList(),
                          ),

                          // Tab 2: Badges
                          ListView(
                            padding: const EdgeInsets.all(16),
                            children: RewardBadge.values.map((badge) {
                              final unlocked = rewards.unlockedBadges.contains(badge);
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: unlocked ? Colors.amber.shade200 : Colors.grey.shade300,
                                    foregroundColor: unlocked ? Colors.amber.shade900 : Colors.grey.shade700,
                                    child: Icon(badge.icon),
                                  ),
                                  title: Text(badge.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  subtitle: Text(badge.description),
                                  trailing: Icon(
                                    unlocked ? Icons.check_circle : Icons.lock_outline,
                                    color: unlocked ? Colors.green.shade600 : Colors.grey,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),

                          // Tab 3: Sticker Shop & Album
                          Column(
                            children: [
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                                child: Row(
                                  children: [
                                    ChoiceChip(
                                      label: Text('All (${StickerItem.values.length})'),
                                      selected: selectedCategory == null,
                                      onSelected: (_) => refresh(() => selectedCategory = null),
                                    ),
                                    const SizedBox(width: 8),
                                    ...StickerCategory.values.map((cat) {
                                      final ownedInCat = StickerItem.values
                                          .where((s) => s.category == cat && rewards.ownedStickers.contains(s))
                                          .length;
                                      final totalInCat = StickerItem.values.where((s) => s.category == cat).length;
                                      return Padding(
                                        padding: const EdgeInsets.only(right: 8),
                                        child: ChoiceChip(
                                          label: Text('${cat.label} ($ownedInCat/$totalInCat)'),
                                          selected: selectedCategory == cat,
                                          onSelected: (_) => refresh(() => selectedCategory = cat),
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: GridView.builder(
                                  padding: const EdgeInsets.all(16),
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 10,
                                    crossAxisSpacing: 10,
                                    childAspectRatio: 0.8,
                                  ),
                                  itemCount: filteredStickers.length,
                                  itemBuilder: (context, index) {
                                    final sticker = filteredStickers[index];
                                    final owned = rewards.ownedStickers.contains(sticker);
                                    final canAfford = rewards.spendableStars >= sticker.cost;
                                    return Card(
                                      child: Padding(
                                        padding: const EdgeInsets.all(10),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(sticker.emoji, style: const TextStyle(fontSize: 36)),
                                            const SizedBox(height: 4),
                                            Text(sticker.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                            Text(
                                              sticker.category.label,
                                              style: Theme.of(context).textTheme.labelSmall,
                                            ),
                                            const SizedBox(height: 6),
                                            if (owned)
                                              Chip(
                                                label: const Text('Owned'),
                                                avatar: Icon(Icons.check, size: 16, color: Colors.green.shade700),
                                              )
                                            else
                                              FilledButton.tonal(
                                                onPressed: canAfford
                                                    ? () => refresh(() => rewards.buySticker(sticker))
                                                    : null,
                                                child: Text('Buy ★ ${sticker.cost}'),
                                              ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),

                          // Tab 4: Mystery Gift Boxes (5 tiers)
                          ListView(
                            padding: const EdgeInsets.all(16),
                            children: [
                              Text(
                                'Gifts opened: ${rewards.giftsOpened}',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 10),
                              ...GiftBoxTier.values.map((tier) {
                                final canAfford = rewards.spendableStars >= tier.cost;
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  color: _domainCardColor(context, tier.color),
                                  child: ListTile(
                                    leading: Text(tier.emoji, style: const TextStyle(fontSize: 32)),
                                    title: Text(tier.label, style: const TextStyle(fontWeight: FontWeight.bold)),
                                    subtitle: Text(tier.subtitle),
                                    trailing: FilledButton(
                                      onPressed: canAfford
                                          ? () {
                                              String? message;
                                              refresh(() => message = rewards.openGiftBox(tier));
                                              if (message != null) {
                                                showDialog<void>(
                                                  context: context,
                                                  builder: (_) => AlertDialog(content: Text(message!)),
                                                );
                                              }
                                            }
                                          : null,
                                      child: Text('Open ★ ${tier.cost}'),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _openThemeSheet(BuildContext context) {
    final settings = AppScope.of(context).settings;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            void update(VoidCallback fn) {
              fn();
              setSheetState(() {});
            }

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const MathematicusLogoBadge(size: 36),
                      const SizedBox(width: 12),
                      Text(
                        'Appearance & Themes',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Dark Mode', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(value: ThemeMode.system, label: Text('System'), icon: Icon(Icons.brightness_auto)),
                      ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode)),
                      ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode)),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (selection) => update(() => settings.setThemeMode(selection.first)),
                  ),
                  const SizedBox(height: 20),
                  Text('Color Theme (${AppThemePreset.values.length} Themes)', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: AppThemePreset.values.map((preset) {
                      final selected = settings.preset == preset;
                      return ChoiceChip(
                        avatar: CircleAvatar(backgroundColor: preset.seedColor, radius: 10),
                        label: Text(preset.label),
                        selected: selected,
                        onSelected: (_) => update(() => settings.setPreset(preset)),
                      );
                    }).toList(),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final store = appState.progress;
    final rewards = appState.rewards;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final overallAvg = store.averageOfAllAverages();
    final overallPct = overallAvg == null ? '—' : '${(overallAvg * 100).round()}%';

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            MathematicusLogoBadge(size: 32),
            SizedBox(width: 10),
            Flexible(
              child: Text(
                'Mathematicus — Talasia Curriculum',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Mini-Games Arcade',
            icon: const Icon(Icons.sports_esports_outlined),
            onPressed: () => _openRewardsSheet(context, initialTab: 0),
          ),
          IconButton(
            tooltip: 'Rewards, Stickers & Gifts',
            icon: Badge(
              isLabelVisible: rewards.unlockedBadges.isNotEmpty || rewards.ownedStickers.isNotEmpty,
              label: Text('${rewards.unlockedBadges.length + rewards.ownedStickers.length}'),
              child: const Icon(Icons.card_giftcard_outlined),
            ),
            onPressed: () => _openRewardsSheet(context, initialTab: 2),
          ),
          IconButton(
            tooltip: 'Themes & Dark Mode',
            icon: const Icon(Icons.palette_outlined),
            onPressed: () => _openThemeSheet(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Card(
            elevation: 2,
            color: theme.colorScheme.primaryContainer.withValues(alpha: isDark ? 0.55 : 0.7),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const MathematicusLogoBadge(size: 48),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Level ${rewards.level} • ★ ${rewards.spendableStars} to spend',
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'Streak: ${rewards.currentStreak} • Games: ${rewards.ownedGames.length}/${MiniGameItem.values.length} • Stickers: ${rewards.ownedStickers.length}/${StickerItem.values.length}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => _openRewardsSheet(context, initialTab: 0),
                        child: const Text('Arcade'),
                      ),
                    ],
                  ),
                  if (rewards.ownedStickers.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: rewards.ownedStickers
                          .map((s) => Text(s.emoji, style: const TextStyle(fontSize: 22)))
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: rewards.levelProgress, minHeight: 7),
                  const SizedBox(height: 14),
                  GoodBadProgressBar(
                    good: store.totalGood,
                    bad: store.totalBad,
                    averageOverride: overallAvg,
                    height: 22,
                    isHero: true,
                    label: 'Overall Average (Avg of All Averages)',
                    trailingText: '$overallPct  •  ${store.totalGood}✓ / ${store.totalBad}✗',
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _LegendDot(color: Colors.green.shade600, text: 'Good (${store.totalGood})'),
                      const SizedBox(width: 16),
                      _LegendDot(color: Colors.red.shade500, text: 'Bad (${store.totalBad})'),
                      const SizedBox(width: 16),
                      _LegendDot(
                        color: isDark ? Colors.white24 : Colors.grey.shade300,
                        text: 'No data',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...TalasiaDomain.values.map((domain) {
            final topics = MathTopic.values.where((t) => t.domain == domain).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                  child: Text(
                    domain.title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _domainHeadingColor(context, domain.color),
                    ),
                  ),
                ),
                ...topics.map((topic) {
                  final stats = store.statsFor(topic);
                  final avgText = stats.total == 0
                      ? 'No answers yet'
                      : '${(stats.accuracy * 100).round()}% (${stats.good}✓ / ${stats.bad}✗)';

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    color: _domainCardColor(context, domain.color),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => QuizScreen(topic: topic)),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: domain.color.shade200,
                                  foregroundColor: domain.color.shade900,
                                  child: Icon(topic.icon),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        topic.title,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                      ),
                                      Text(
                                        topic.subtitle,
                                        style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.play_arrow_rounded),
                              ],
                            ),
                            const SizedBox(height: 10),
                            GoodBadProgressBar(
                              good: stats.good,
                              bad: stats.bad,
                              height: 9,
                              label: 'Good vs Bad average',
                              trailingText: avgText,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 12),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String text;
  const _LegendDot({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// MINI-GAME 1: BALLOON POP
// ---------------------------------------------------------------------------
class BalloonPopGameScreen extends StatefulWidget {
  const BalloonPopGameScreen({super.key});

  @override
  State<BalloonPopGameScreen> createState() => _BalloonPopGameScreenState();
}

class _BalloonPopGameScreenState extends State<BalloonPopGameScreen> {
  final Random _random = Random();
  Timer? _timer;
  int _secondsLeft = 30;
  int _score = 0;
  bool _finished = false;

  String _prompt = '';
  int _answer = 0;
  List<int> _options = [];
  bool _awarded = false;

  @override
  void initState() {
    super.initState();
    _nextRound();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        _secondsLeft--;
        if (_secondsLeft <= 0) {
          _finished = true;
          t.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _nextRound() {
    final a = _random.nextInt(10) + 1;
    final b = _random.nextInt(10) + 1;
    final isMul = _random.nextBool();
    if (isMul) {
      _prompt = '$a × $b = ?';
      _answer = a * b;
    } else {
      _prompt = '${a * 2} + ${b * 2} = ?';
      _answer = (a + b) * 2;
    }

    final set = <int>{_answer};
    while (set.length < 6) {
      final offset = _random.nextInt(11) - 5;
      final candidate = _answer + offset;
      if (candidate > 0) set.add(candidate);
    }
    _options = set.toList()..shuffle(_random);
  }

  void _pop(int choice) {
    if (_finished) return;
    setState(() {
      if (choice == _answer) {
        _score += 10;
        _nextRound();
      } else {
        _score = max(0, _score - 3);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_finished && !_awarded) {
      _awarded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final bonus = max(1, _score ~/ 20);
        AppScope.of(context).rewards.awardMiniGameStars(MiniGameItem.balloonPop, _score, bonus);
      });
    }

    return Scaffold(
      appBar: AppBar(title: const Text('🎈 Balloon Pop')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _finished
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('🎈 Time Up!', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Text('Score: $_score', style: const TextStyle(fontSize: 24)),
                    const SizedBox(height: 8),
                    Text('Bonus earned: ★ ${max(1, _score ~/ 20)}'),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Back to Arcade'),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Time: ${_secondsLeft}s', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('Score: $_score', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text(_prompt, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 32),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 3,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      children: _options.map((val) {
                        return InkWell(
                          borderRadius: BorderRadius.circular(60),
                          onTap: () => _pop(val),
                          child: CircleAvatar(
                            backgroundColor: Colors.pink.shade300,
                            child: Text(
                              '$val',
                              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// MINI-GAME 2: SPEED BLITZ
// ---------------------------------------------------------------------------
class SpeedBlitzGameScreen extends StatefulWidget {
  const SpeedBlitzGameScreen({super.key});

  @override
  State<SpeedBlitzGameScreen> createState() => _SpeedBlitzGameScreenState();
}

class _SpeedBlitzGameScreenState extends State<SpeedBlitzGameScreen> {
  final Random _random = Random();
  Timer? _timer;
  int _secondsLeft = 30;
  int _score = 0;
  int _combo = 1;
  bool _finished = false;
  bool _awarded = false;

  String _prompt = '';
  int _answer = 0;
  List<int> _choices = [];

  @override
  void initState() {
    super.initState();
    _nextQuestion();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        _secondsLeft--;
        if (_secondsLeft <= 0) {
          _finished = true;
          t.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _nextQuestion() {
    final op = _random.nextInt(3);
    if (op == 0) {
      final a = _random.nextInt(25) + 5;
      final b = _random.nextInt(25) + 5;
      _prompt = '$a + $b';
      _answer = a + b;
    } else if (op == 1) {
      final a = _random.nextInt(30) + 15;
      final b = _random.nextInt(a);
      _prompt = '$a - $b';
      _answer = a - b;
    } else {
      final a = _random.nextInt(10) + 1;
      final b = _random.nextInt(10) + 1;
      _prompt = '$a × $b';
      _answer = a * b;
    }

    final set = <int>{_answer};
    while (set.length < 4) {
      final candidate = _answer + (_random.nextInt(9) - 4);
      if (candidate >= 0) set.add(candidate);
    }
    _choices = set.toList()..shuffle(_random);
  }

  void _pick(int value) {
    if (_finished) return;
    setState(() {
      if (value == _answer) {
        _score += 5 * _combo;
        _combo = min(5, _combo + 1);
      } else {
        _combo = 1;
      }
      _nextQuestion();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_finished && !_awarded) {
      _awarded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final bonus = max(1, _score ~/ 25);
        AppScope.of(context).rewards.awardMiniGameStars(MiniGameItem.speedBlitz, _score, bonus);
      });
    }

    return Scaffold(
      appBar: AppBar(title: const Text('⚡ Speed Blitz')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _finished
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('⚡ Blitz Complete!', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Text('Score: $_score', style: const TextStyle(fontSize: 24)),
                    const SizedBox(height: 8),
                    Text('Bonus earned: ★ ${max(1, _score ~/ 25)}'),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Back to Arcade'),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Time: ${_secondsLeft}s', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Chip(label: Text('Combo x$_combo')),
                      Text('Score: $_score', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const Spacer(),
                  Text(_prompt, style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 32),
                  GridView.count(
                    shrinkWrap: true,
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 2.0,
                    children: _choices.map((val) {
                      return FilledButton.tonal(
                        onPressed: () => _pick(val),
                        child: Text('$val', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                      );
                    }).toList(),
                  ),
                  const Spacer(),
                ],
              ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// MINI-GAME 3: MEMORY PAIRS
// ---------------------------------------------------------------------------
class _MemoryCardData {
  final int pairId;
  final String label;
  bool flipped = false;
  bool matched = false;
  _MemoryCardData(this.pairId, this.label);
}

class MemoryPairsGameScreen extends StatefulWidget {
  const MemoryPairsGameScreen({super.key});

  @override
  State<MemoryPairsGameScreen> createState() => _MemoryPairsGameScreenState();
}

class _MemoryPairsGameScreenState extends State<MemoryPairsGameScreen> {
  final Random _random = Random();
  late List<_MemoryCardData> _cards;
  int? _firstIndex;
  bool _lock = false;
  int _moves = 0;
  int _matchedPairs = 0;
  bool _awarded = false;

  @override
  void initState() {
    super.initState();
    _setupCards();
  }

  void _setupCards() {
    final usedAnswers = <int>{};
    final list = <_MemoryCardData>[];
    int pairId = 0;
    while (pairId < 6) {
      final a = _random.nextInt(9) + 2;
      final b = _random.nextInt(9) + 2;
      final ans = a * b;
      if (usedAnswers.add(ans)) {
        list.add(_MemoryCardData(pairId, '$a × $b'));
        list.add(_MemoryCardData(pairId, '$ans'));
        pairId++;
      }
    }
    list.shuffle(_random);
    _cards = list;
  }

  void _tapCard(int index) {
    if (_lock || _cards[index].flipped || _cards[index].matched) return;
    setState(() => _cards[index].flipped = true);

    if (_firstIndex == null) {
      _firstIndex = index;
      return;
    }

    _moves++;
    final prev = _firstIndex!;
    _firstIndex = null;

    if (_cards[prev].pairId == _cards[index].pairId) {
      setState(() {
        _cards[prev].matched = true;
        _cards[index].matched = true;
        _matchedPairs++;
      });
    } else {
      _lock = true;
      Future.delayed(const Duration(milliseconds: 650), () {
        if (!mounted) return;
        setState(() {
          _cards[prev].flipped = false;
          _cards[index].flipped = false;
          _lock = false;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final won = _matchedPairs == 6;
    final score = max(10, 120 - (_moves * 6));
    if (won && !_awarded) {
      _awarded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        AppScope.of(context).rewards.awardMiniGameStars(MiniGameItem.memoryGrid, score, 4);
      });
    }

    return Scaffold(
      appBar: AppBar(title: const Text('🃏 Memory Pairs')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: won
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('🎉 All Pairs Found!', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Text('Moves: $_moves • Score: $score', style: const TextStyle(fontSize: 20)),
                    const SizedBox(height: 8),
                    const Text('Bonus earned: ★ 4'),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Back to Arcade'),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Pairs: $_matchedPairs / 6', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('Moves: $_moves', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                      ),
                      itemCount: _cards.length,
                      itemBuilder: (context, index) {
                        final card = _cards[index];
                        final showFace = card.flipped || card.matched;
                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _tapCard(index),
                          child: Card(
                            color: card.matched
                                ? Colors.green.shade200
                                : showFace
                                    ? Colors.teal.shade100
                                    : Colors.teal.shade600,
                            child: Center(
                              child: Text(
                                showFace ? card.label : '?',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: showFace ? Colors.black87 : Colors.white,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// MINI-GAME 4: BALANCE SCALE
// ---------------------------------------------------------------------------
class BalanceScaleGameScreen extends StatefulWidget {
  const BalanceScaleGameScreen({super.key});

  @override
  State<BalanceScaleGameScreen> createState() => _BalanceScaleGameScreenState();
}

class _BalanceScaleGameScreenState extends State<BalanceScaleGameScreen> {
  final Random _random = Random();
  int _round = 1;
  static const int _maxRounds = 6;
  int _score = 0;
  int _leftTotal = 0;
  int _rightKnown = 0;
  int _missingWeight = 0;
  List<int> _options = [];
  String _status = 'Choose the weight that balances the scale.';
  bool _finished = false;
  bool _awarded = false;

  @override
  void initState() {
    super.initState();
    _setupRound();
  }

  void _setupRound() {
    final a = _random.nextInt(18) + 6;
    final b = _random.nextInt(18) + 6;
    _leftTotal = a + b;
    _rightKnown = _random.nextInt(_leftTotal - 3) + 2;
    _missingWeight = _leftTotal - _rightKnown;

    final choices = <int>{_missingWeight};
    while (choices.length < 4) {
      final delta = _random.nextInt(9) - 4;
      final candidate = _missingWeight + delta;
      if (candidate > 0) choices.add(candidate);
    }
    _options = choices.toList()..shuffle(_random);
  }

  void _choose(int weight) {
    if (_finished) return;
    setState(() {
      if (weight == _missingWeight) {
        _score += 20;
        _status = 'Balanced! $_rightKnown + $weight = $_leftTotal';
      } else {
        _status = 'Not quite — needed $_missingWeight to match $_leftTotal';
      }

      if (_round >= _maxRounds) {
        _finished = true;
      } else {
        _round++;
        _setupRound();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_finished && !_awarded) {
      _awarded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final bonus = max(2, _score ~/ 30);
        AppScope.of(context).rewards.awardMiniGameStars(MiniGameItem.balanceScale, _score, bonus);
      });
    }

    return Scaffold(
      appBar: AppBar(title: const Text('⚖️ Balance Scale')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _finished
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('⚖️ Scale Mastered!', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Text('Score: $_score', style: const TextStyle(fontSize: 24)),
                    const SizedBox(height: 8),
                    Text('Bonus earned: ★ ${max(2, _score ~/ 30)}'),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Back to Arcade'),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Round $_round / $_maxRounds', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('Score: $_score', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Card(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                const Text('LEFT PAN', style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                Text('$_leftTotal', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text('=', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                      ),
                      Expanded(
                        child: Card(
                          color: Theme.of(context).colorScheme.secondaryContainer,
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                const Text('RIGHT PAN', style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                Text('$_rightKnown + ?', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(_status, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
                  const Spacer(),
                  GridView.count(
                    shrinkWrap: true,
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 2.1,
                    children: _options.map((w) {
                      return FilledButton.tonal(
                        onPressed: () => _choose(w),
                        child: Text('$w kg', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      );
                    }).toList(),
                  ),
                  const Spacer(),
                ],
              ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// MINI-GAME 5: TARGET CHAIN
// ---------------------------------------------------------------------------
class TargetChainGameScreen extends StatefulWidget {
  const TargetChainGameScreen({super.key});

  @override
  State<TargetChainGameScreen> createState() => _TargetChainGameScreenState();
}

class _TargetChainGameScreenState extends State<TargetChainGameScreen> {
  final Random _random = Random();
  int _round = 1;
  static const int _maxRounds = 5;
  int _score = 0;
  int _current = 0;
  int _target = 0;
  int _stepsLeft = 3;
  List<String> _ops = [];
  bool _finished = false;
  bool _awarded = false;

  @override
  void initState() {
    super.initState();
    _setupRound();
  }

  int _start = 0;

  int _apply(int v, String op) {
    final n = int.parse(op.substring(1));
    if (op.startsWith('+')) return v + n;
    if (op.startsWith('-')) return max(0, v - n);
    return v * n;
  }

  void _setupRound() {
    _ops = ['+3', '+5', '+8', '×2', '-4'];
    _start = _random.nextInt(15) + 5;
    // Build the target from real moves, so it is always reachable.
    do {
      var v = _start;
      for (var i = 0; i < 3; i++) {
        v = _apply(v, _ops[_random.nextInt(_ops.length)]);
      }
      _target = v;
    } while (_target <= _start + 8);
    _current = _start;
    _stepsLeft = 3;
  }

  void _applyOp(String op) {
    if (_finished) return;
    setState(() {
      _current = _apply(_current, op);
      _stepsLeft--;

      if (_current == _target) {
        _score += 30 + (_stepsLeft * 10);
        if (_round >= _maxRounds) {
          _finished = true;
        } else {
          _round++;
          _setupRound();
        }
      } else if (_stepsLeft <= 0) {
        if (_round >= _maxRounds) {
          _finished = true;
        } else {
          _round++;
          _setupRound();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_finished && !_awarded) {
      _awarded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final bonus = max(2, _score ~/ 35);
        AppScope.of(context).rewards.awardMiniGameStars(MiniGameItem.targetChain, _score, bonus);
      });
    }

    return Scaffold(
      appBar: AppBar(title: const Text('🎯 Target Chain')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _finished
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('🎯 Chain Complete!', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Text('Score: $_score', style: const TextStyle(fontSize: 24)),
                    const SizedBox(height: 8),
                    Text('Bonus earned: ★ ${max(2, _score ~/ 35)}'),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Back to Arcade'),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Round $_round / $_maxRounds', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('Steps left: $_stepsLeft', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('Score: $_score', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const Spacer(),
                  Text('Target: $_target', style: const TextStyle(fontSize: 38, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Current: $_current', style: const TextStyle(fontSize: 28)),
                  const SizedBox(height: 32),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: _ops.map((op) {
                      return FilledButton.tonal(
                        style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16)),
                        onPressed: () => _applyOp(op),
                        child: Text(op, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () => setState(() {
                      _current = _start;
                      _stepsLeft = 3;
                    }),
                    child: const Text('Reset Round'),
                  ),
                  const Spacer(),
                ],
              ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// QUIZ SCREEN
// ---------------------------------------------------------------------------
class QuizScreen extends StatefulWidget {
  final MathTopic topic;
  const QuizScreen({super.key, required this.topic});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final Random _random = Random();
  final TextEditingController _controller = TextEditingController();

  final FocusNode _focus = FocusNode();
  Timer? _memoryTimer;
  Timer? _advanceTimer;
  bool _isAdvancing = false;

  String _questionText = '';
  int _correctAnswer = 0;
  int _score = 0;
  String _feedback = '';
  Color _feedbackColor = Colors.transparent;

  int _dotCount = 0;
  int _compareLeft = 0;
  int _compareRight = 0;
  double _sliderValue = 50.0;
  bool _hideMemoryPrompt = false;

  @override
  void initState() {
    super.initState();
    _generateQuestion();
  }

  @override
  void dispose() {
    _memoryTimer?.cancel();
    _advanceTimer?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _generateQuestion() {
    _memoryTimer?.cancel();
    _advanceTimer?.cancel();
    _isAdvancing = false;
    _controller.clear();

    setState(() {
      _feedback = '';
      _feedbackColor = Colors.transparent;
      _hideMemoryPrompt = false;

      switch (widget.topic) {
        case MathTopic.dotCounting:
          _dotCount = _random.nextInt(12) + 3;
          _correctAnswer = _dotCount;
          _questionText = 'How many dots?';
          break;

        case MathTopic.quantityCompare:
          _compareLeft = _random.nextInt(90) + 10;
          do {
            _compareRight = _random.nextInt(90) + 10;
          } while (_compareRight == _compareLeft);
          _correctAnswer = max(_compareLeft, _compareRight);
          _questionText = 'Tap the LARGER number:';
          break;

        case MathTopic.numberBonds:
        case MathTopic.splitsingen20:
          const target = 20;
          final part = _random.nextInt(target + 1);
          _correctAnswer = target - part;
          _questionText = widget.topic == MathTopic.splitsingen20
              ? 'Splits $target: $part en ?'
              : '$part + ? = $target';
          break;

        case MathTopic.numberLine:
        case MathTopic.sprongen100:
          _correctAnswer = _random.nextInt(91) + 5;
          _sliderValue = 50.0;
          _questionText = widget.topic == MathTopic.sprongen100
              ? 'Zet de schuiver op $_correctAnswer'
              : 'Place the slider at: $_correctAnswer';
          break;

        case MathTopic.placeValue:
          final tens = _random.nextInt(9) + 1;
          final ones = _random.nextInt(10);
          _correctAnswer = (tens * 10) + ones;
          _questionText = '$tens Tens + $ones Ones = ?';
          break;

        case MathTopic.twoDigitAddSub:
          final isAdd = _random.nextBool();
          final a = _random.nextInt(80) + 10;
          final b = _random.nextInt(80) + 10;
          if (isAdd) {
            _correctAnswer = a + b;
            _questionText = '$a + $b = ?';
          } else {
            final top = max(a, b);
            final bot = min(a, b);
            _correctAnswer = top - bot;
            _questionText = '$top - $bot = ?';
          }
          break;

        case MathTopic.timesTables:
          final a = _random.nextInt(12) + 1;
          final b = _random.nextInt(12) + 1;
          _correctAnswer = a * b;
          _questionText = '$a × $b = ?';
          break;

        case MathTopic.division:
          final divisor = _random.nextInt(11) + 2;
          final quotient = _random.nextInt(12) + 1;
          final dividend = divisor * quotient;
          _correctAnswer = quotient;
          _questionText = '$dividend ÷ $divisor = ?';
          break;

        case MathTopic.digitSpan:
          final d1 = _random.nextInt(9) + 1;
          final d2 = _random.nextInt(10);
          final d3 = _random.nextInt(10);
          _correctAnswer = (d1 * 100) + (d2 * 10) + d3;
          _questionText = '$d1  $d2  $d3';
          _memoryTimer = Timer(const Duration(seconds: 2), () {
            if (mounted) {
              setState(() => _hideMemoryPrompt = true);
            }
          });
          break;

        case MathTopic.dubbelsHelften:
          final isDouble = _random.nextBool();
          if (isDouble) {
            final n = _random.nextInt(50) + 1;
            _correctAnswer = n * 2;
            _questionText = 'Dubbel van $n = ?';
          } else {
            final half = _random.nextInt(50) + 1;
            _correctAnswer = half;
            _questionText = 'Helft van ${half * 2} = ?';
          }
          break;

        case MathTopic.bewerkingen1000:
          final isAdd = _random.nextBool();
          if (isAdd) {
            final a = (_random.nextInt(60) + 10) * 10;
            final b = (_random.nextInt(25) + 5) * 10;
            _correctAnswer = a + b;
            _questionText = '$a + $b = ?';
          } else {
            final a = (_random.nextInt(70) + 25) * 10;
            final b = (_random.nextInt(20) + 5) * 10;
            _correctAnswer = a - b;
            _questionText = '$a - $b = ?';
          }
          break;

        case MathTopic.maaltafels3:
          final a = _random.nextInt(10) + 1;
          final b = _random.nextInt(10) + 1;
          _correctAnswer = a * b;
          _questionText = '$a × $b = ?';
          break;

        case MathTopic.breukenBasis:
          const denoms = [2, 3, 4];
          final denom = denoms[_random.nextInt(denoms.length)];
          final result = _random.nextInt(12) + 2;
          final whole = result * denom;
          _correctAnswer = result;
          _questionText = '1/$denom van $whole = ?';
          break;

        case MathTopic.kloklezen:
          final minutes = _random.nextInt(12) * 5;
          _correctAnswer = minutes;
          _questionText = 'Grote wijzer op ${minutes == 0 ? 12 : minutes ~/ 5} → minuten?';
          break;
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  bool get _isSliderTopic =>
      widget.topic == MathTopic.numberLine || widget.topic == MathTopic.sprongen100;

  void _submitAnswer(int userAnswer) {
    if (_isAdvancing) return;
    if (widget.topic == MathTopic.digitSpan && !_hideMemoryPrompt) return;

    final appState = AppScope.of(context);
    final store = appState.progress;
    final rewards = appState.rewards;

    final bool isCorrect = _isSliderTopic
        ? (userAnswer - _correctAnswer).abs() <= 4
        : userAnswer == _correctAnswer;

    store.recordAnswer(widget.topic, isCorrect: isCorrect);
    rewards.recordResult(isCorrect: isCorrect, progress: store);

    final unlockedNow = rewards.consumeAnnouncements();
    if (unlockedNow.isNotEmpty && mounted) {
      final names = unlockedNow.map((b) => b.title).join(', ');
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Badge unlocked: $names'),
          ),
        );
    }

    setState(() {
      if (isCorrect) {
        _isAdvancing = true;
        _memoryTimer?.cancel();
        _score++;
        final streakNote = rewards.currentStreak > 1 ? ' (Streak ${rewards.currentStreak})' : '';
        _feedback = _isSliderTopic
            ? 'Goed! Exacte plek was $_correctAnswer$streakNote'
            : 'Juist!$streakNote';
        _feedbackColor = Colors.green;
        _advanceTimer = Timer(const Duration(milliseconds: 900), () {
          if (mounted) _generateQuestion();
        });
      } else {
        _feedback = _isSliderTopic
            ? 'Je koos $userAnswer — probeer dichter bij $_correctAnswer!'
            : 'Probeer opnieuw!';
        _feedbackColor = Colors.red;
        _controller.clear();
        _focus.requestFocus();
      }
    });
  }

  Widget _buildInteractiveArea() {
    switch (widget.topic) {
      case MathTopic.dotCounting:
        return Column(
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: List.generate(
                _dotCount,
                (_) => const CircleAvatar(radius: 14, backgroundColor: Colors.orange),
              ),
            ),
            const SizedBox(height: 24),
            _buildTextInput(),
          ],
        );

      case MathTopic.quantityCompare:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [_compareLeft, _compareRight].map((numValue) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 24),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () => _submitAnswer(numValue),
                child: Text('$numValue', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
              ),
            );
          }).toList(),
        );

      case MathTopic.numberLine:
      case MathTopic.sprongen100:
        return Column(
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('0', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text('50', style: TextStyle(fontSize: 16, color: Colors.grey)),
                Text('100', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
            Slider(
              value: _sliderValue,
              min: 0,
              max: 100,
              divisions: 100,
              onChanged: (val) => setState(() => _sliderValue = val),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _submitAnswer(_sliderValue.round()),
              child: const Text('Lock In Position', style: TextStyle(fontSize: 18)),
            ),
          ],
        );

      default:
        return _buildTextInput();
    }
  }

  Widget _buildTextInput() {
    return Column(
      children: [
        SizedBox(
          width: 180,
          child: TextField(
            controller: _controller,
            focusNode: _focus,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            autofocus: true,
            style: const TextStyle(fontSize: 32),
            decoration: const InputDecoration(border: OutlineInputBorder(), hintText: '?'),
            onSubmitted: (_) {
              final val = int.tryParse(_controller.text.trim());
              if (val != null) _submitAnswer(val);
            },
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () {
            final val = int.tryParse(_controller.text.trim());
            if (val != null) _submitAnswer(val);
          },
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14)),
          child: const Text('Check', style: TextStyle(fontSize: 20)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final store = appState.progress;
    final rewards = appState.rewards;
    final stats = store.statsFor(widget.topic);
    final overallAvg = store.averageOfAllAverages();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final displayPrompt = (widget.topic == MathTopic.digitSpan && _hideMemoryPrompt)
        ? 'Type the 3 numbers you saw!'
        : _questionText;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(widget.topic.icon, size: 22),
            const SizedBox(width: 8),
            Flexible(child: Text(widget.topic.title, overflow: TextOverflow.ellipsis)),
          ],
        ),
        backgroundColor: isDark
            ? widget.topic.domain.color.shade900.withValues(alpha: 0.65)
            : widget.topic.domain.color.shade100,
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Text(
                '★ ${rewards.spendableStars}  •  $_score',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            GoodBadProgressBar(
              good: stats.good,
              bad: stats.bad,
              height: 10,
              label: '${widget.topic.title} average',
              trailingText: stats.total == 0
                  ? '—'
                  : '${(stats.accuracy * 100).round()}% (${stats.good}✓ / ${stats.bad}✗)',
            ),
            const SizedBox(height: 10),
            GoodBadProgressBar(
              good: store.totalGood,
              bad: store.totalBad,
              averageOverride: overallAvg,
              height: 14,
              label: 'Avg of all averages',
              trailingText: overallAvg == null ? '—' : '${(overallAvg * 100).round()}%',
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        displayPrompt,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 32),
                      _buildInteractiveArea(),
                      const SizedBox(height: 24),
                      Text(
                        _feedback,
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _feedbackColor),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}