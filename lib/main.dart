import 'fun.dart';
import 'updater.dart';
import 'extra_learning_games.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:ui' show PointerDeviceKind;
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
  leerjaar3('6. 3de Leerjaar (Lagere School)', Colors.indigo),
  kidlo('7. Interactive Learning Games', Colors.deepOrange);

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
  kloklezen('Kloklezen (minuten)', 'Hoeveel minuten na het uur?', Icons.schedule, TalasiaDomain.leerjaar3),

  // Interactive Learning Games — Batch 1
  slamDunkMath('Slam Dunk Math', 'Shoot hoops with sums & differences', Icons.sports_basketball, TalasiaDomain.kidlo),
  colorBySum('Color by Sum', 'Solve equations to color tiles', Icons.palette, TalasiaDomain.kidlo),
  monsterTruckAdd('Monster Truck Add', 'Drive past gates with addition', Icons.local_shipping, TalasiaDomain.kidlo),
  brickBreakerSub('Brick Subtraction', 'Clear bricks with subtraction', Icons.grid_view, TalasiaDomain.kidlo),
  patternSort('Pattern Sort', 'Complete the repeating pattern', Icons.extension, TalasiaDomain.kidlo),

  // Interactive Learning Games — Batch 2
  fractionPizza('Fraction Pizza', 'Match shaded slices to fractions', Icons.pie_chart_outline, TalasiaDomain.kidlo),
  placeValueBuilder('Place Value Builder', 'Combine tens & ones blocks', Icons.view_module, TalasiaDomain.kidlo),
  skipCountTrain('Skip Count Train', 'Fill the missing step on the track', Icons.train, TalasiaDomain.kidlo),
  clockHandsLab('Clock Hands Lab', 'Read minutes around the dial', Icons.access_time, TalasiaDomain.kidlo),
  balancePairs('Balance Pairs', 'Make both sides equal', Icons.balance, TalasiaDomain.kidlo),

  // Interactive Learning Games — Batch 3
  tenFrameBuilder('Ten Frame Builder', 'Fill ten-frames to visualize sums', Icons.grid_on, TalasiaDomain.kidlo),
  factorFactory('Factor Factory', 'Find factors that make the target', Icons.factory, TalasiaDomain.kidlo),
  roundingRocket('Rounding Rocket', 'Round numbers to nearest 10', Icons.rocket_launch, TalasiaDomain.kidlo),
  missingSignLab('Missing Sign Lab', 'Pick +, -, or × to complete facts', Icons.exposure_plus_1, TalasiaDomain.kidlo),
  measurementRuler('Measurement Ruler', 'Estimate lengths in centimeters', Icons.straighten, TalasiaDomain.kidlo),

  // Interactive Learning Games — Batch 4
  evenOddSorter('Even or Odd Lab', 'Sort numbers into even and odd baskets', Icons.filter_2, TalasiaDomain.kidlo),
  doubleTrouble('Double Trouble', 'Match numbers to their double', Icons.content_copy, TalasiaDomain.kidlo),
  halfPipe('Half Pipe', 'Split even totals into equal halves', Icons.call_split, TalasiaDomain.kidlo),
  numberNeighbors('Number Neighbors', 'Find before and after numbers', Icons.swap_horiz, TalasiaDomain.kidlo),
  compareCroc('Hungry Crocodile', 'Pick <, =, or > between values', Icons.compare, TalasiaDomain.kidlo),
  missingAddend('Missing Addend', 'Solve a + ? = c equations', Icons.help_outline, TalasiaDomain.kidlo),
  factFamily('Fact Family Ring', 'Spot the related math fact', Icons.hub, TalasiaDomain.kidlo),
  placeSwap('Place Swap', 'Swap tens and ones to match targets', Icons.sync_alt, TalasiaDomain.kidlo),
  coinCounter('Coin Counter', 'Add coins to reach the target cents', Icons.monetization_on, TalasiaDomain.kidlo),
  perimeterPath('Perimeter Path', 'Add side lengths around a rectangle', Icons.crop_square, TalasiaDomain.kidlo),
  areaTiles('Area Tiles', 'Count rows × columns for area', Icons.grid_4x4, TalasiaDomain.kidlo),
  timeJump('Time Jump', 'Add elapsed minutes on a clock', Icons.more_time, TalasiaDomain.kidlo),
  estimateJar('Estimate Jar', 'Pick the closest quantity estimate', Icons.inventory_2, TalasiaDomain.kidlo),
  chainReaction('Chain Reaction', 'Compute two-step mental math', Icons.auto_awesome, TalasiaDomain.kidlo),
  logicGrid('Logic Sequence', 'Spot the arithmetic rule in a row', Icons.psychology_alt, TalasiaDomain.kidlo);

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
  rocket('🚀', 'Rocket', 3, StickerCategory.space),
  star('🌟', 'Super Star', 5, StickerCategory.space),
  ufo('🛸', 'UFO', 14, StickerCategory.space),
  planet('🪐', 'Saturn', 19, StickerCategory.space),
  astronaut('🧑‍🚀', 'Astronaut', 24, StickerCategory.space),
  comet('☄️', 'Comet', 28, StickerCategory.space),
  dino('🦖', 'Math Dino', 8, StickerCategory.animals),
  cat('🐱', 'Clever Cat', 10, StickerCategory.animals),
  owl('🦉', 'Wise Owl', 18, StickerCategory.animals),
  unicorn('🦄', 'Unicorn', 26, StickerCategory.animals),
  fox('🦊', 'Quick Fox', 11, StickerCategory.animals),
  octopus('🐙', 'Octo Brain', 16, StickerCategory.animals),
  panda('🐼', 'Panda', 13, StickerCategory.animals),
  dragon('🐉', 'Dragon', 32, StickerCategory.animals),
  abacus('🧮', 'Abacus', 6, StickerCategory.school),
  ruler('📏', 'Ruler', 7, StickerCategory.school),
  pencil('✏️', 'Pencil', 4, StickerCategory.school),
  brain('🧠', 'Brainiac', 17, StickerCategory.school),
  bulb('💡', 'Bright Idea', 9, StickerCategory.school),
  books('📚', 'Book Stack', 12, StickerCategory.school),
  trophy('🏆', 'Golden Cup', 12, StickerCategory.treasures),
  crown('👑', 'Math Crown', 22, StickerCategory.treasures),
  diamond('💎', 'Diamond', 30, StickerCategory.treasures),
  medal('🥇', 'Gold Medal', 15, StickerCategory.treasures),
  gem('💠', 'Crystal', 20, StickerCategory.treasures),
  chest('🧰', 'Tool Box', 25, StickerCategory.treasures),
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
  bronze('Bronze Gift', '🎁', 8, 2, 1, '1 sticker + 2 bonus stars', Colors.brown),
  silver('Silver Gift', '🎀', 14, 4, 1, '1 sticker + 4 bonus stars', Colors.blueGrey),
  gold('Gold Gift', '👑', 22, 6, 2, '2 stickers + 6 bonus stars', Colors.amber),
  cosmic('Cosmic Vault', '🌌', 32, 10, 2, '2 stickers (Space/Treasures favored) + 10 bonus stars', Colors.deepPurple),
  megaPack('Mega Party Pack', '🎊', 45, 14, 3, '3 stickers + 14 bonus stars', Colors.pink);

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
  static const _legacySaveKey = 'discere_save';

  void _onStateChanged() {
    _save();
    setState(() {});
  }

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
    final raw = widget.prefs?.getString(_saveKey) ?? widget.prefs?.getString(_legacySaveKey);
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
        theme: funTheme(seed, Brightness.light),
        darkTheme: funTheme(seed, Brightness.dark),
        scrollBehavior: const MaterialScrollBehavior().copyWith(
          dragDevices: PointerDeviceKind.values.toSet(),
        ),
        builder: (context, child) => ColoredBox(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: child,
            ),
          ),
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

  Widget _screenForTopic(MathTopic topic) {
    return switch (topic) {
      MathTopic.slamDunkMath => const SlamDunkGameScreen(),
      MathTopic.colorBySum => const ColorBySumGameScreen(),
      MathTopic.monsterTruckAdd => const MonsterTruckAddScreen(),
      MathTopic.brickBreakerSub => const BrickSubGameScreen(),
      MathTopic.patternSort => const PatternSortGameScreen(),
      MathTopic.fractionPizza => const FractionPizzaScreen(),
      MathTopic.placeValueBuilder => const PlaceValueBuilderScreen(),
      MathTopic.skipCountTrain => const SkipCountTrainScreen(),
      MathTopic.clockHandsLab => const ClockHandsLabScreen(),
      MathTopic.balancePairs => const BalancePairsScreen(),
      MathTopic.tenFrameBuilder => const TenFrameBuilderScreen(),
      MathTopic.factorFactory => const FactorFactoryScreen(),
      MathTopic.roundingRocket => const RoundingRocketScreen(),
      MathTopic.missingSignLab => const MissingSignLabScreen(),
      MathTopic.measurementRuler => const MeasurementRulerScreen(),
      MathTopic.evenOddSorter => const EvenOddSorterScreen(),
      MathTopic.doubleTrouble => const DoubleTroubleScreen(),
      MathTopic.halfPipe => const HalfPipeScreen(),
      MathTopic.numberNeighbors => const NumberNeighborsScreen(),
      MathTopic.compareCroc => const CompareCrocScreen(),
      MathTopic.missingAddend => const MissingAddendScreen(),
      MathTopic.factFamily => const FactFamilyScreen(),
      MathTopic.placeSwap => const PlaceSwapScreen(),
      MathTopic.coinCounter => const CoinCounterScreen(),
      MathTopic.perimeterPath => const PerimeterPathScreen(),
      MathTopic.areaTiles => const AreaTilesScreen(),
      MathTopic.timeJump => const TimeJumpScreen(),
      MathTopic.estimateJar => const EstimateJarScreen(),
      MathTopic.chainReaction => const ChainReactionScreen(),
      MathTopic.logicGrid => const LogicGridScreen(),
      _ => QuizScreen(topic: topic),
    };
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
          length: 3,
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Level ${rewards.level} • ${rewards.stars} Total Stars',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Spendable: ★ ${rewards.spendableStars}  •  Stickers: ${rewards.ownedStickers.length}/${StickerItem.values.length}',
                            style: Theme.of(context).textTheme.bodySmall,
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
                      tabs: [
                        Tab(icon: Icon(Icons.emoji_events_outlined), text: 'Badges'),
                        Tab(icon: Icon(Icons.sticky_note_2_outlined), text: 'Stickers'),
                        Tab(icon: Icon(Icons.card_giftcard_outlined), text: 'Gifts'),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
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
                                            Text(sticker.category.label, style: Theme.of(context).textTheme.labelSmall),
                                            const SizedBox(height: 6),
                                            if (owned)
                                              Chip(
                                                label: const Text('Owned'),
                                                avatar: Icon(Icons.check, size: 16, color: Colors.green.shade700),
                                              )
                                            else
                                              FilledButton.tonal(
                                                onPressed: canAfford ? () => refresh(() => rewards.buySticker(sticker)) : null,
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
              child: Text('Mathematicus — Talasia Curriculum', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Rewards, Stickers & Gifts',
            icon: Badge(
              isLabelVisible: rewards.unlockedBadges.isNotEmpty || rewards.ownedStickers.isNotEmpty,
              label: Text('${rewards.unlockedBadges.length + rewards.ownedStickers.length}'),
              child: const Icon(Icons.card_giftcard_outlined),
            ),
            onPressed: () => _openRewardsSheet(context, initialTab: 1),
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
          Buddy(
            mood: rewards.currentStreak >= 5 ? Mood.happy : Mood.hello,
            message: rewards.currentStreak >= 5 ? 'Wow, ${rewards.currentStreak} in a row!' : 'Hi, I am Pip! Pick a lesson!',
          ),
          const SizedBox(height: 12),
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
                              'Streak: ${rewards.currentStreak} • Stickers: ${rewards.ownedStickers.length}/${StickerItem.values.length}',
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => _openRewardsSheet(context, initialTab: 0),
                        child: const Text('Badges'),
                      ),
                    ],
                  ),
                  if (rewards.ownedStickers.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: rewards.ownedStickers.map((s) => Text(s.emoji, style: const TextStyle(fontSize: 22))).toList(),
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

                  return Bouncy(
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      color: _domainCardColor(context, domain.color),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _screenForTopic(topic))),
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
                                        Text(topic.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                        Text(topic.subtitle, style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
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

void _recordLearningResult(BuildContext context, MathTopic topic, bool isCorrect) {
  final state = AppScope.of(context);
  state.progress.recordAnswer(topic, isCorrect: isCorrect);
  state.rewards.recordResult(isCorrect: isCorrect, progress: state.progress);
  final unlocked = state.rewards.consumeAnnouncements();
  if (unlocked.isNotEmpty) {
    final names = unlocked.map((b) => b.title).join(', ');
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(behavior: SnackBarBehavior.floating, content: Text('Badge unlocked: $names')));
  }
}

class SlamDunkGameScreen extends StatefulWidget {
  const SlamDunkGameScreen({super.key});
  @override
  State<SlamDunkGameScreen> createState() => _SlamDunkGameScreenState();
}

class _SlamDunkGameScreenState extends State<SlamDunkGameScreen> {
  final _rng = Random();
  int _round = 1, _score = 0, _answer = 0;
  static const _maxRounds = 6;
  String _prompt = '';
  List<int> _hoops = [];
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _next();
  }

  void _next() {
    final a = _rng.nextInt(15) + 3;
    final b = _rng.nextInt(12) + 2;
    if (_rng.nextBool()) {
      _prompt = '$a + $b';
      _answer = a + b;
    } else {
      final hi = max(a, b);
      final lo = min(a, b);
      _prompt = '$hi - $lo';
      _answer = hi - lo;
    }
    final set = <int>{_answer};
    while (set.length < 4) {
      final c = _answer + _rng.nextInt(9) - 4;
      if (c >= 0) set.add(c);
    }
    _hoops = set.toList()..shuffle(_rng);
  }

  void _shoot(int choice) {
    if (_done) return;
    final ok = choice == _answer;
    _recordLearningResult(context, MathTopic.slamDunkMath, ok);
    setState(() {
      if (ok) _score += 15;
      if (_round >= _maxRounds) {
        _done = true;
      } else {
        _round++;
        _next();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🏀 Slam Dunk Math')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _done
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Score: $_score', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Lessons')),
                  ],
                ),
              )
            : Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Round $_round/$_maxRounds'), Text('Score: $_score')]),
                  const Spacer(),
                  Text(_prompt, style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 28),
                  GridView.count(
                    shrinkWrap: true,
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    children: _hoops
                        .map((h) => FilledButton.tonal(
                              onPressed: () => _shoot(h),
                              child: Text('🏀 $h', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                            ))
                        .toList(),
                  ),
                  const Spacer(),
                ],
              ),
      ),
    );
  }
}

class ColorBySumGameScreen extends StatefulWidget {
  const ColorBySumGameScreen({super.key});
  @override
  State<ColorBySumGameScreen> createState() => _ColorBySumGameScreenState();
}

class _ColorBySumGameScreenState extends State<ColorBySumGameScreen> {
  final _rng = Random();
  static const _palette = [Colors.red, Colors.blue, Colors.amber, Colors.green];
  static const _colorNames = ['Red', 'Blue', 'Amber', 'Green'];

  late List<int> _left;
  late List<int> _right;
  late List<int> _colorIndex;
  late List<Color?> _painted;
  int _activeIndex = 0;
  int _score = 0;
  String _status = 'Pick the matching color from the key below.';

  @override
  void initState() {
    super.initState();
    _left = List.generate(6, (_) => _rng.nextInt(7) + 2);
    _right = List.generate(6, (_) => _rng.nextInt(7) + 2);
    _colorIndex = List.generate(6, (i) => (_left[i] + _right[i]) % _palette.length);
    _painted = List.filled(6, null);
  }

  void _pickColor(int paletteIdx) {
    if (_painted.every((c) => c != null)) return;
    final expectedIdx = _colorIndex[_activeIndex];
    final ok = paletteIdx == expectedIdx;
    _recordLearningResult(context, MathTopic.colorBySum, ok);

    setState(() {
      if (ok) {
        _painted[_activeIndex] = _palette[expectedIdx];
        _score += 15;
        final nextUnpainted = _painted.indexWhere((c) => c == null);
        if (nextUnpainted != -1) {
          _activeIndex = nextUnpainted;
          _status = 'Nice! Now solve tile #${_activeIndex + 1}.';
        } else {
          _status = 'Masterpiece complete!';
        }
      } else {
        _status = 'Try ${_colorNames[expectedIdx]} (swatch ${expectedIdx + 1}).';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final complete = _painted.every((c) => c != null);
    final sum = _left[_activeIndex] + _right[_activeIndex];
    final expectedName = _colorNames[_colorIndex[_activeIndex]];

    return Scaffold(
      appBar: AppBar(title: const Text('🎨 Color by Sum')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Score: $_score', style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('${_painted.where((c) => c != null).length}/6 painted'),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              complete
                  ? 'Masterpiece Complete! Score: $_score'
                  : 'Tile #${_activeIndex + 1}: ${_left[_activeIndex]} + ${_right[_activeIndex]} = $sum  →  $expectedName',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(_status, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 14),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemCount: 6,
                itemBuilder: (context, i) {
                  final total = _left[i] + _right[i];
                  final isDone = _painted[i] != null;
                  return InkWell(
                    onTap: () => setState(() {
                      _activeIndex = i;
                      _status = 'Selected tile #${i + 1}.';
                    }),
                    child: Card(
                      color: _painted[i] ?? Colors.grey.shade200,
                      shape: RoundedRectangleBorder(
                        side: BorderSide(
                          width: i == _activeIndex ? 4 : 1,
                          color: i == _activeIndex ? Colors.black87 : Colors.black26,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${_left[i]}+${_right[i]}=$total',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          if (isDone) const Icon(Icons.check_circle, size: 18),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: List.generate(
                _palette.length,
                (i) => Chip(
                  avatar: CircleAvatar(backgroundColor: _palette[i], radius: 8),
                  label: Text('${i + 1}: ${_colorNames[i]}'),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(
                _palette.length,
                (i) => ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _palette[i],
                    foregroundColor: Colors.white,
                    minimumSize: const Size(68, 54),
                  ),
                  onPressed: complete ? null : () => _pickColor(i),
                  child: Text('${i + 1}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MonsterTruckAddScreen extends StatefulWidget {
  const MonsterTruckAddScreen({super.key});
  @override
  State<MonsterTruckAddScreen> createState() => _MonsterTruckAddScreenState();
}

class _MonsterTruckAddScreenState extends State<MonsterTruckAddScreen> {
  final _rng = Random();
  int _gate = 0, _score = 0, _answer = 0;
  static const _goal = 6;
  String _eq = '';
  List<int> _choices = [];

  @override
  void initState() {
    super.initState();
    _next();
  }

  void _next() {
    final a = _rng.nextInt(30) + 10;
    final b = _rng.nextInt(25) + 5;
    _eq = '$a + $b';
    _answer = a + b;
    final s = <int>{_answer};
    while (s.length < 4) {
      s.add(_answer + _rng.nextInt(15) - 7);
    }
    _choices = s.toList()..shuffle(_rng);
  }

  void _drive(int v) {
    final ok = v == _answer;
    _recordLearningResult(context, MathTopic.monsterTruckAdd, ok);
    setState(() {
      if (ok) {
        _gate++;
        _score += 20;
      }
      if (_gate < _goal) _next();
    });
  }

  @override
  Widget build(BuildContext context) {
    final finished = _gate >= _goal;
    return Scaffold(
      appBar: AppBar(title: const Text('🚚 Monster Truck Add')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            LinearProgressIndicator(value: (_gate / _goal).clamp(0.0, 1.0), minHeight: 16),
            const SizedBox(height: 8),
            Text('🚚 Gate $_gate / $_goal • Score: $_score', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Spacer(),
            Text(finished ? 'Finish Line!' : _eq, style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            if (!finished)
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.2,
                children: _choices
                    .map((c) => FilledButton.tonal(
                          onPressed: () => _drive(c),
                          child: Text('$c', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                        ))
                    .toList(),
              )
            else
              FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Lessons')),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

class BrickSubGameScreen extends StatefulWidget {
  const BrickSubGameScreen({super.key});
  @override
  State<BrickSubGameScreen> createState() => _BrickSubGameScreenState();
}

class _BrickSubGameScreenState extends State<BrickSubGameScreen> {
  final _rng = Random();
  late List<int> _bricks;
  int _target = 0, _score = 0;

  @override
  void initState() {
    super.initState();
    _bricks = List.generate(8, (_) => _rng.nextInt(15) + 5);
    _pickTarget();
  }

  void _pickTarget() {
    final active = _bricks.where((b) => b > 0).toList();
    if (active.isEmpty) return;
    final base = active[_rng.nextInt(active.length)];
    _target = max(1, base - (_rng.nextInt(5) + 1));
  }

  void _smash(int idx) {
    final val = _bricks[idx];
    if (val == 0) return;
    final ok = val > _target;
    _recordLearningResult(context, MathTopic.brickBreakerSub, ok);
    setState(() {
      if (ok) {
        _bricks[idx] = 0;
        _score += 15;
        _pickTarget();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cleared = _bricks.every((b) => b == 0);
    return Scaffold(
      appBar: AppBar(title: const Text('🧱 Brick Subtraction')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              cleared ? 'All Bricks Cleared! Score: $_score' : 'Smash any brick > $_target • Score: $_score',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 10, crossAxisSpacing: 10),
                itemCount: _bricks.length,
                itemBuilder: (context, i) => FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _bricks[i] == 0 ? Colors.grey.shade300 : Colors.red.shade400),
                  onPressed: _bricks[i] == 0 ? null : () => _smash(i),
                  child: Text(_bricks[i] == 0 ? '' : '${_bricks[i]}', style: const TextStyle(fontSize: 22)),
                ),
              ),
            ),
            if (cleared) FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Lessons')),
          ],
        ),
      ),
    );
  }
}

class PatternSortGameScreen extends StatefulWidget {
  const PatternSortGameScreen({super.key});
  @override
  State<PatternSortGameScreen> createState() => _PatternSortGameScreenState();
}

class _PatternSortGameScreenState extends State<PatternSortGameScreen> {
  final _rng = Random();
  static const _symbols = ['🔺', '🟦', '⭐', '🟢'];
  int _round = 1, _score = 0, _answerIdx = 0;
  static const _maxRounds = 6;
  List<String> _seq = [];
  List<int> _options = [];
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _next();
  }

  void _next() {
    final a = _rng.nextInt(_symbols.length);
    final b = _aNext(a);
    _seq = [_symbols[a], _symbols[b], _symbols[a], _symbols[b], _symbols[a]];
    _answerIdx = b;
    final set = <int>{_answerIdx};
    while (set.length < 3) {
      set.add(_rng.nextInt(_symbols.length));
    }
    _options = set.toList()..shuffle(_rng);
  }

  int _aNext(int a) => (a + 1 + _rng.nextInt(_symbols.length - 1)) % _symbols.length;

  void _pick(int idx) {
    if (_done) return;
    final ok = idx == _answerIdx;
    _recordLearningResult(context, MathTopic.patternSort, ok);
    setState(() {
      if (ok) _score += 15;
      if (_round >= _maxRounds) {
        _done = true;
      } else {
        _round++;
        _next();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🧩 Pattern Sort')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _done
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Score: $_score', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Lessons')),
                  ],
                ),
              )
            : Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Round $_round/$_maxRounds'), Text('Score: $_score')]),
                  const Spacer(),
                  Wrap(
                    spacing: 12,
                    children: [
                      ..._seq.map((s) => Text(s, style: const TextStyle(fontSize: 38))),
                      const Text('❓', style: TextStyle(fontSize: 38)),
                    ],
                  ),
                  const SizedBox(height: 36),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: _options
                        .map((idx) => FilledButton.tonal(
                              onPressed: () => _pick(idx),
                              child: Text(_symbols[idx], style: const TextStyle(fontSize: 34)),
                            ))
                        .toList(),
                  ),
                  const Spacer(),
                ],
              ),
      ),
    );
  }
}

class FractionPizzaScreen extends StatefulWidget {
  const FractionPizzaScreen({super.key});
  @override
  State<FractionPizzaScreen> createState() => _FractionPizzaScreenState();
}

class _FractionPizzaScreenState extends State<FractionPizzaScreen> {
  final _rng = Random();
  static const _denoms = [2, 3, 4];
  int _round = 1, _score = 0, _denom = 2;
  static const _maxRounds = 6;
  List<int> _choices = [];
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _next();
  }

  void _next() {
    _denom = _denoms[_rng.nextInt(_denoms.length)];
    _choices = List.of(_denoms)..shuffle(_rng);
  }

  void _pick(int denom) {
    if (_done) return;
    final ok = denom == _denom;
    _recordLearningResult(context, MathTopic.fractionPizza, ok);
    setState(() {
      if (ok) _score += 15;
      if (_round >= _maxRounds) {
        _done = true;
      } else {
        _round++;
        _next();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🍕 Fraction Pizza')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _done
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Score: $_score', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Lessons')),
                  ],
                ),
              )
            : Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Round $_round/$_maxRounds'), Text('Score: $_score')]),
                  const Spacer(),
                  Text('1 slice out of $_denom equal slices', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 28),
                  Wrap(
                    spacing: 14,
                    children: _choices
                        .map((d) => FilledButton.tonal(
                              onPressed: () => _pick(d),
                              child: Text('1/$d', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                            ))
                        .toList(),
                  ),
                  const Spacer(),
                ],
              ),
      ),
    );
  }
}

class PlaceValueBuilderScreen extends StatefulWidget {
  const PlaceValueBuilderScreen({super.key});
  @override
  State<PlaceValueBuilderScreen> createState() => _PlaceValueBuilderScreenState();
}

class _PlaceValueBuilderScreenState extends State<PlaceValueBuilderScreen> {
  final _rng = Random();
  int _round = 1, _score = 0, _tens = 0, _ones = 0, _target = 10;
  static const _maxRounds = 6;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _next();
  }

  void _next() {
    _target = _rng.nextInt(89) + 11;
    _tens = 0;
    _ones = 0;
  }

  void _check() {
    if (_done) return;
    final built = (_tens * 10) + _ones;
    final ok = built == _target;
    _recordLearningResult(context, MathTopic.placeValueBuilder, ok);
    setState(() {
      if (ok) _score += 15;
      if (_round >= _maxRounds) {
        _done = true;
      } else {
        _round++;
        _next();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🧱 Place Value Builder')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _done
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Score: $_score', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Lessons')),
                  ],
                ),
              )
            : Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Round $_round/$_maxRounds'), Text('Score: $_score')]),
                  const Spacer(),
                  Text('Build $_target', style: const TextStyle(fontSize: 38, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Text('Current: ${(_tens * 10) + _ones} ($_tens tens, $_ones ones)', style: const TextStyle(fontSize: 20)),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      FilledButton.tonal(onPressed: () => setState(() => _tens = (_tens + 1) % 10), child: const Text('+10')),
                      FilledButton.tonal(onPressed: () => setState(() => _ones = (_ones + 1) % 10), child: const Text('+1')),
                      FilledButton.tonal(
                        onPressed: () => setState(() {
                          _tens = 0;
                          _ones = 0;
                        }),
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  FilledButton(onPressed: _check, child: const Text('Check Number')),
                  const Spacer(),
                ],
              ),
      ),
    );
  }
}

class SkipCountTrainScreen extends StatefulWidget {
  const SkipCountTrainScreen({super.key});
  @override
  State<SkipCountTrainScreen> createState() => _SkipCountTrainScreenState();
}

class _SkipCountTrainScreenState extends State<SkipCountTrainScreen> {
  final _rng = Random();
  static const _steps = [2, 5, 10];
  int _round = 1, _score = 0, _answer = 0;
  static const _maxRounds = 6;
  List<int> _track = [];
  List<int> _choices = [];
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _next();
  }

  void _next() {
    final step = _steps[_rng.nextInt(_steps.length)];
    final start = step * (_rng.nextInt(5) + 1);
    _track = [start, start + step, start + step * 2, start + step * 3];
    _answer = start + step * 4;
    final set = <int>{_answer, _answer + step, max(step, _answer - step), _answer + step * 2};
    _choices = set.toList()..shuffle(_rng);
  }

  void _pick(int v) {
    if (_done) return;
    final ok = v == _answer;
    _recordLearningResult(context, MathTopic.skipCountTrain, ok);
    setState(() {
      if (ok) _score += 15;
      if (_round >= _maxRounds) {
        _done = true;
      } else {
        _round++;
        _next();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🚆 Skip Count Train')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _done
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Score: $_score', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Lessons')),
                  ],
                ),
              )
            : Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Round $_round/$_maxRounds'), Text('Score: $_score')]),
                  const Spacer(),
                  Wrap(
                    spacing: 10,
                    children: [
                      ..._track.map((n) => Chip(label: Text('$n', style: const TextStyle(fontSize: 22)))),
                      const Chip(label: Text('?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Wrap(
                    spacing: 12,
                    children: _choices
                        .map((c) => FilledButton.tonal(
                              onPressed: () => _pick(c),
                              child: Text('$c', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                            ))
                        .toList(),
                  ),
                  const Spacer(),
                ],
              ),
      ),
    );
  }
}

class ClockHandsLabScreen extends StatefulWidget {
  const ClockHandsLabScreen({super.key});
  @override
  State<ClockHandsLabScreen> createState() => _ClockHandsLabScreenState();
}

class _ClockHandsLabScreenState extends State<ClockHandsLabScreen> {
  final _rng = Random();
  int _round = 1, _score = 0, _minutes = 0;
  static const _maxRounds = 6;
  List<int> _choices = [];
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _next();
  }

  void _next() {
    _minutes = _rng.nextInt(12) * 5;
    final set = <int>{_minutes, (_minutes + 5) % 60, (_minutes + 15) % 60, (_minutes + 45) % 60};
    _choices = set.toList()..shuffle(_rng);
  }

  void _pick(int minVal) {
    if (_done) return;
    final ok = minVal == _minutes;
    _recordLearningResult(context, MathTopic.clockHandsLab, ok);
    setState(() {
      if (ok) _score += 15;
      if (_round >= _maxRounds) {
        _done = true;
      } else {
        _round++;
        _next();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final handPos = _minutes == 0 ? 12 : _minutes ~/ 5;
    return Scaffold(
      appBar: AppBar(title: const Text('🕒 Clock Hands Lab')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _done
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Score: $_score', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Lessons')),
                  ],
                ),
              )
            : Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Round $_round/$_maxRounds'), Text('Score: $_score')]),
                  const Spacer(),
                  Text('Minute hand on $handPos', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 28),
                  Wrap(
                    spacing: 12,
                    children: _choices
                        .map((m) => FilledButton.tonal(
                              onPressed: () => _pick(m),
                              child: Text('$m min', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                            ))
                        .toList(),
                  ),
                  const Spacer(),
                ],
              ),
      ),
    );
  }
}

class BalancePairsScreen extends StatefulWidget {
  const BalancePairsScreen({super.key});
  @override
  State<BalancePairsScreen> createState() => _BalancePairsScreenState();
}

class _BalancePairsScreenState extends State<BalancePairsScreen> {
  final _rng = Random();
  int _round = 1, _score = 0, _left = 0, _rightBase = 0, _missing = 0;
  static const _maxRounds = 6;
  List<int> _choices = [];
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _next();
  }

  void _next() {
    _left = _rng.nextInt(25) + 12;
    _rightBase = _rng.nextInt(_left - 2) + 1;
    _missing = _left - _rightBase;
    final set = <int>{_missing, max(1, _missing - 2), _missing + 2, _missing + 5};
    _choices = set.toList()..shuffle(_rng);
  }

  void _pick(int v) {
    if (_done) return;
    final ok = v == _missing;
    _recordLearningResult(context, MathTopic.balancePairs, ok);
    setState(() {
      if (ok) _score += 15;
      if (_round >= _maxRounds) {
        _done = true;
      } else {
        _round++;
        _next();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('⚖️ Balance Pairs')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _done
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Score: $_score', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Lessons')),
                  ],
                ),
              )
            : Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Round $_round/$_maxRounds'), Text('Score: $_score')]),
                  const Spacer(),
                  Text('$_left = $_rightBase + ?', style: const TextStyle(fontSize: 38, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 28),
                  Wrap(
                    spacing: 12,
                    children: _choices
                        .map((c) => FilledButton.tonal(
                              onPressed: () => _pick(c),
                              child: Text('$c', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                            ))
                        .toList(),
                  ),
                  const Spacer(),
                ],
              ),
      ),
    );
  }
}

class TenFrameBuilderScreen extends StatefulWidget {
  const TenFrameBuilderScreen({super.key});
  @override
  State<TenFrameBuilderScreen> createState() => _TenFrameBuilderScreenState();
}

class _TenFrameBuilderScreenState extends State<TenFrameBuilderScreen> {
  final _rng = Random();
  int _round = 1, _score = 0, _target = 7;
  static const _maxRounds = 6;
  List<bool> _cells = List.filled(10, false);
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _next();
  }

  void _next() {
    _target = _rng.nextInt(9) + 2;
    _cells = List.filled(10, false);
  }

  void _check() {
    if (_done) return;
    final count = _cells.where((c) => c).length;
    final ok = count == _target;
    _recordLearningResult(context, MathTopic.tenFrameBuilder, ok);
    setState(() {
      if (ok) _score += 15;
      if (_round >= _maxRounds) {
        _done = true;
      } else {
        _round++;
        _next();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeCount = _cells.where((c) => c).length;
    return Scaffold(
      appBar: AppBar(title: const Text('🔟 Ten Frame Builder')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _done
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Score: $_score', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Lessons')),
                  ],
                ),
              )
            : Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Round $_round/$_maxRounds'), Text('Score: $_score')]),
                  const Spacer(),
                  Text('Tap $_target dots in the frame', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 18),
                  GridView.builder(
                    shrinkWrap: true,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 5, mainAxisSpacing: 8, crossAxisSpacing: 8),
                    itemCount: 10,
                    itemBuilder: (context, i) => InkWell(
                      onTap: () => setState(() => _cells[i] = !_cells[i]),
                      child: Card(
                        color: _cells[i] ? Colors.orange.shade400 : Colors.grey.shade200,
                        child: Center(child: Text(_cells[i] ? '●' : '○', style: const TextStyle(fontSize: 26))),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('Selected: $activeCount', style: const TextStyle(fontSize: 18)),
                  const SizedBox(height: 14),
                  FilledButton(onPressed: _check, child: const Text('Check Frame')),
                  const Spacer(),
                ],
              ),
      ),
    );
  }
}

class FactorFactoryScreen extends StatefulWidget {
  const FactorFactoryScreen({super.key});
  @override
  State<FactorFactoryScreen> createState() => _FactorFactoryScreenState();
}

class _FactorFactoryScreenState extends State<FactorFactoryScreen> {
  final _rng = Random();
  int _round = 1, _score = 0, _a = 3, _b = 4, _target = 12;
  static const _maxRounds = 6;
  List<int> _choices = [];
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _next();
  }

  void _next() {
    _a = _rng.nextInt(8) + 2;
    _b = _rng.nextInt(8) + 2;
    _target = _a * _b;
    final set = <int>{_b, (_b % 9) + 2, ((_b + 2) % 9) + 2, ((_b + 4) % 9) + 2};
    _choices = set.toList()..shuffle(_rng);
  }

  void _pick(int chosenB) {
    if (_done) return;
    final ok = (_a * chosenB) == _target;
    _recordLearningResult(context, MathTopic.factorFactory, ok);
    setState(() {
      if (ok) _score += 15;
      if (_round >= _maxRounds) {
        _done = true;
      } else {
        _round++;
        _next();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🏭 Factor Factory')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _done
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Score: $_score', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Lessons')),
                  ],
                ),
              )
            : Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Round $_round/$_maxRounds'), Text('Score: $_score')]),
                  const Spacer(),
                  Text('$_a × ? = $_target', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    children: _choices
                        .map((c) => FilledButton.tonal(
                              onPressed: () => _pick(c),
                              child: Text('$c', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                            ))
                        .toList(),
                  ),
                  const Spacer(),
                ],
              ),
      ),
    );
  }
}

class RoundingRocketScreen extends StatefulWidget {
  const RoundingRocketScreen({super.key});
  @override
  State<RoundingRocketScreen> createState() => _RoundingRocketScreenState();
}

class _RoundingRocketScreenState extends State<RoundingRocketScreen> {
  final _rng = Random();
  int _round = 1, _score = 0, _value = 47, _answer = 50;
  static const _maxRounds = 6;
  List<int> _choices = [];
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _next();
  }

  void _next() {
    _value = _rng.nextInt(89) + 11;
    _answer = ((_value + 5) ~/ 10) * 10;
    final base = (_value ~/ 10) * 10;
    final set = <int>{base, base + 10, max(0, base - 10), base + 20};
    _choices = set.toList()..shuffle(_rng);
  }

  void _pick(int v) {
    if (_done) return;
    final ok = v == _answer;
    _recordLearningResult(context, MathTopic.roundingRocket, ok);
    setState(() {
      if (ok) _score += 15;
      if (_round >= _maxRounds) {
        _done = true;
      } else {
        _round++;
        _next();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🚀 Rounding Rocket')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _done
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Score: $_score', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Lessons')),
                  ],
                ),
              )
            : Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Round $_round/$_maxRounds'), Text('Score: $_score')]),
                  const Spacer(),
                  Text('Round $_value to nearest 10', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    children: _choices
                        .map((c) => FilledButton.tonal(
                              onPressed: () => _pick(c),
                              child: Text('$c', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                            ))
                        .toList(),
                  ),
                  const Spacer(),
                ],
              ),
      ),
    );
  }
}

class MissingSignLabScreen extends StatefulWidget {
  const MissingSignLabScreen({super.key});
  @override
  State<MissingSignLabScreen> createState() => _MissingSignLabScreenState();
}

class _MissingSignLabScreenState extends State<MissingSignLabScreen> {
  final _rng = Random();
  static const _ops = ['+', '-', '×'];
  int _round = 1, _score = 0, _a = 6, _b = 3, _result = 9;
  static const _maxRounds = 6;
  String _answerOp = '+';
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _next();
  }

  void _next() {
    _a = _rng.nextInt(9) + 2;
    _b = _rng.nextInt(8) + 2;
    _answerOp = _ops[_rng.nextInt(_ops.length)];
    _result = switch (_answerOp) {
      '+' => _a + _b,
      '-' => _a - _b,
      _ => _a * _b,
    };
  }

  void _pick(String op) {
    if (_done) return;
    final ok = op == _answerOp;
    _recordLearningResult(context, MathTopic.missingSignLab, ok);
    setState(() {
      if (ok) _score += 15;
      if (_round >= _maxRounds) {
        _done = true;
      } else {
        _round++;
        _next();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('➕ Missing Sign Lab')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _done
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Score: $_score', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Lessons')),
                  ],
                ),
              )
            : Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Round $_round/$_maxRounds'), Text('Score: $_score')]),
                  const Spacer(),
                  Text('$_a  ?  $_b = $_result', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: _ops
                        .map((op) => FilledButton.tonal(
                              onPressed: () => _pick(op),
                              child: Text(op, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
                            ))
                        .toList(),
                  ),
                  const Spacer(),
                ],
              ),
      ),
    );
  }
}

class MeasurementRulerScreen extends StatefulWidget {
  const MeasurementRulerScreen({super.key});
  @override
  State<MeasurementRulerScreen> createState() => _MeasurementRulerScreenState();
}

class _MeasurementRulerScreenState extends State<MeasurementRulerScreen> {
  final _rng = Random();
  int _round = 1, _score = 0, _cm = 8;
  static const _maxRounds = 6;
  List<int> _choices = [];
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _next();
  }

  void _next() {
    _cm = _rng.nextInt(15) + 3;
    final set = <int>{_cm, max(1, _cm - 2), _cm + 2, _cm + 4};
    _choices = set.toList()..shuffle(_rng);
  }

  void _pick(int v) {
    if (_done) return;
    final ok = v == _cm;
    _recordLearningResult(context, MathTopic.measurementRuler, ok);
    setState(() {
      if (ok) _score += 15;
      if (_round >= _maxRounds) {
        _done = true;
      } else {
        _round++;
        _next();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('📏 Measurement Ruler')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _done
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Score: $_score', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Lessons')),
                  ],
                ),
              )
            : Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Round $_round/$_maxRounds'), Text('Score: $_score')]),
                  const Spacer(),
                  Container(width: (_cm * 18).toDouble().clamp(60, 320), height: 28, color: Colors.teal),
                  const SizedBox(height: 12),
                  const Text('How long is this bar?', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    children: _choices
                        .map((c) => FilledButton.tonal(
                              onPressed: () => _pick(c),
                              child: Text('$c cm', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                            ))
                        .toList(),
                  ),
                  const Spacer(),
                ],
              ),
      ),
    );
  }
}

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
          _questionText = widget.topic == MathTopic.splitsingen20 ? 'Splits $target: $part en ?' : '$part + ? = $target';
          break;
        case MathTopic.numberLine:
        case MathTopic.sprongen100:
          _correctAnswer = _random.nextInt(91) + 5;
          _sliderValue = 50.0;
          _questionText = widget.topic == MathTopic.sprongen100 ? 'Zet de schuiver op $_correctAnswer' : 'Place the slider at: $_correctAnswer';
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
            if (mounted) setState(() => _hideMemoryPrompt = true);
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
        default:
          break;
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  bool get _isSliderTopic => widget.topic == MathTopic.numberLine || widget.topic == MathTopic.sprongen100;

  void _submitAnswer(int userAnswer) {
    if (_isAdvancing) return;
    if (widget.topic == MathTopic.digitSpan && !_hideMemoryPrompt) return;

    final bool isCorrect = _isSliderTopic ? (userAnswer - _correctAnswer).abs() <= 4 : userAnswer == _correctAnswer;
    _recordLearningResult(context, widget.topic, isCorrect);
    final streak = AppScope.of(context).rewards.currentStreak;

    setState(() {
      if (isCorrect) {
        _isAdvancing = true;
        _memoryTimer?.cancel();
        _score++;
        final streakNote = streak > 1 ? ' (Streak $streak)' : '';
        _feedback = _isSliderTopic ? 'Goed! Exacte plek was $_correctAnswer$streakNote' : 'Juist!$streakNote';
        _feedbackColor = Colors.green;
        _advanceTimer = Timer(const Duration(milliseconds: 900), () {
          if (mounted) _generateQuestion();
        });
      } else {
        _feedback = _isSliderTopic ? 'Je koos $userAnswer — probeer dichter bij $_correctAnswer!' : 'Probeer opnieuw!';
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
              children: List.generate(_dotCount, (_) => const CircleAvatar(radius: 14, backgroundColor: Colors.orange)),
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
            Slider(value: _sliderValue, min: 0, max: 100, divisions: 100, onChanged: (val) => setState(() => _sliderValue = val)),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: () => _submitAnswer(_sliderValue.round()), child: const Text('Lock In Position', style: TextStyle(fontSize: 18))),
          ],
        );
      default:
        return _buildTextInput();
    }
  }

  void _checkTyped() {
    final val = int.tryParse(_controller.text.trim());
    if (val != null) _submitAnswer(val);
  }

  Widget _buildTextInput() {
    return Column(
      children: [
        SizedBox(
          width: 180,
          child: TextField(
            controller: _controller,
            focusNode: _focus,
            keyboardType: TextInputType.none,
            textAlign: TextAlign.center,
            autofocus: true,
            style: const TextStyle(fontSize: 32),
            decoration: const InputDecoration(border: OutlineInputBorder(), hintText: '?'),
            onSubmitted: (_) => _checkTyped(),
          ),
        ),
        const SizedBox(height: 12),
        NumberPad(controller: _controller, onDone: _checkTyped),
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

    final displayPrompt = (widget.topic == MathTopic.digitSpan && _hideMemoryPrompt) ? 'Type the 3 numbers you saw!' : _questionText;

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
        backgroundColor: isDark ? widget.topic.domain.color.shade900.withValues(alpha: 0.65) : widget.topic.domain.color.shade100,
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Text('★ ${rewards.spendableStars}  •  $_score', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
              trailingText: stats.total == 0 ? '—' : '${(stats.accuracy * 100).round()}% (${stats.good}✓ / ${stats.bad}✗)',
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
                      Buddy(
                        mood: _isAdvancing ? Mood.happy : _feedback.isEmpty ? Mood.hello : Mood.oops,
                        message: _isAdvancing ? 'Super gedaan!' : _feedback.isEmpty ? 'Jij kan dit!' : 'Bijna! Nog eens!',
                      ),
                      const SizedBox(height: 16),
                      PopIn(
                        key: ValueKey(displayPrompt),
                        child: Text(displayPrompt, textAlign: TextAlign.center, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(height: 32),
                      _buildInteractiveArea(),
                      const SizedBox(height: 24),
                      Text(_feedback, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _feedbackColor)),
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