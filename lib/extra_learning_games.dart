import 'dart:math';
import 'package:flutter/material.dart';
import 'main.dart';

class _BaseGameScaffold extends StatefulWidget {
  final String title;
  final MathTopic topic;
  final Widget Function(
    BuildContext context,
    Random rng,
    int round,
    void Function(bool correct) submit,
  ) builder;

  const _BaseGameScaffold({
    required this.title,
    required this.topic,
    required this.builder,
  });

  @override
  State<_BaseGameScaffold> createState() => _BaseGameScaffoldState();
}

class _BaseGameScaffoldState extends State<_BaseGameScaffold> {
  final _rng = Random();
  int _round = 1;
  int _score = 0;
  bool _done = false;

  void _submit(bool correct) {
    if (_done) return;
    final state = AppScope.of(context);
    state.progress.recordAnswer(widget.topic, isCorrect: correct);
    state.rewards.recordResult(isCorrect: correct, progress: state.progress);
    final unlocked = state.rewards.consumeAnnouncements();
    if (unlocked.isNotEmpty) {
      final names = unlocked.map((b) => b.title).join(', ');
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
      if (correct) _score += 15;
      if (_round >= 6) {
        _done = true;
      } else {
        _round++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _done
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Score: $_score',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Back to Lessons'),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Round $_round/6'),
                      Text('Score: $_score'),
                    ],
                  ),
                  const Spacer(),
                  widget.builder(context, _rng, _round, _submit),
                  const Spacer(),
                ],
              ),
      ),
    );
  }
}

class EvenOddSorterScreen extends StatelessWidget {
  const EvenOddSorterScreen({super.key});
  @override
  Widget build(BuildContext context) => _BaseGameScaffold(
        title: '🔢 Even or Odd Lab',
        topic: MathTopic.evenOddSorter,
        builder: (ctx, rng, round, submit) {
          final n = rng.nextInt(90) + 10;
          final isEven = n.isEven;
          return Column(
            children: [
              Text('$n', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  FilledButton.tonal(onPressed: () => submit(isEven), child: const Text('Even')),
                  FilledButton.tonal(onPressed: () => submit(!isEven), child: const Text('Odd')),
                ],
              ),
            ],
          );
        },
      );
}

class DoubleTroubleScreen extends StatelessWidget {
  const DoubleTroubleScreen({super.key});
  @override
  Widget build(BuildContext context) => _BaseGameScaffold(
        title: '👯 Double Trouble',
        topic: MathTopic.doubleTrouble,
        builder: (ctx, rng, round, submit) {
          final n = rng.nextInt(25) + 2;
          final ans = n * 2;
          final opts = ({ans, ans + 2, max(2, ans - 2), ans + 4}.toList()..shuffle(rng));
          return Column(
            children: [
              Text('Double of $n', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                children: opts
                    .map((o) => FilledButton.tonal(onPressed: () => submit(o == ans), child: Text('$o')))
                    .toList(),
              ),
            ],
          );
        },
      );
}

class HalfPipeScreen extends StatelessWidget {
  const HalfPipeScreen({super.key});
  @override
  Widget build(BuildContext context) => _BaseGameScaffold(
        title: '➗ Half Pipe',
        topic: MathTopic.halfPipe,
        builder: (ctx, rng, round, submit) {
          final half = rng.nextInt(25) + 3;
          final whole = half * 2;
          final opts = ({half, half + 1, max(1, half - 1), half + 3}.toList()..shuffle(rng));
          return Column(
            children: [
              Text('Half of $whole', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                children: opts
                    .map((o) => FilledButton.tonal(onPressed: () => submit(o == half), child: Text('$o')))
                    .toList(),
              ),
            ],
          );
        },
      );
}

class NumberNeighborsScreen extends StatelessWidget {
  const NumberNeighborsScreen({super.key});
  @override
  Widget build(BuildContext context) => _BaseGameScaffold(
        title: '🏘️ Number Neighbors',
        topic: MathTopic.numberNeighbors,
        builder: (ctx, rng, round, submit) {
          final n = rng.nextInt(80) + 10;
          final askAfter = rng.nextBool();
          final ans = askAfter ? n + 1 : n - 1;
          final opts = ({ans, n, ans + 2, ans - 2}.toList()..shuffle(rng));
          return Column(
            children: [
              Text(
                askAfter ? 'After $n?' : 'Before $n?',
                style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                children: opts
                    .map((o) => FilledButton.tonal(onPressed: () => submit(o == ans), child: Text('$o')))
                    .toList(),
              ),
            ],
          );
        },
      );
}

class CompareCrocScreen extends StatelessWidget {
  const CompareCrocScreen({super.key});
  @override
  Widget build(BuildContext context) => _BaseGameScaffold(
        title: '🐊 Hungry Crocodile',
        topic: MathTopic.compareCroc,
        builder: (ctx, rng, round, submit) {
          final a = rng.nextInt(50) + 1;
          final b = rng.nextInt(50) + 1;
          final expected = a < b ? '<' : (a > b ? '>' : '=');
          return Column(
            children: [
              Text('$a   ?   $b', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: ['<', '=', '>']
                    .map(
                      (sym) => FilledButton.tonal(
                        onPressed: () => submit(sym == expected),
                        child: Text(sym, style: const TextStyle(fontSize: 28)),
                      ),
                    )
                    .toList(),
              ),
            ],
          );
        },
      );
}

class MissingAddendScreen extends StatelessWidget {
  const MissingAddendScreen({super.key});
  @override
  Widget build(BuildContext context) => _BaseGameScaffold(
        title: '➕ Missing Addend',
        topic: MathTopic.missingAddend,
        builder: (ctx, rng, round, submit) {
          final a = rng.nextInt(15) + 2;
          final missing = rng.nextInt(15) + 1;
          final total = a + missing;
          final opts = ({missing, missing + 1, max(1, missing - 1), missing + 2}.toList()..shuffle(rng));
          return Column(
            children: [
              Text('$a + ? = $total', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                children: opts
                    .map((o) => FilledButton.tonal(onPressed: () => submit(o == missing), child: Text('$o')))
                    .toList(),
              ),
            ],
          );
        },
      );
}

class FactFamilyScreen extends StatelessWidget {
  const FactFamilyScreen({super.key});
  @override
  Widget build(BuildContext context) => _BaseGameScaffold(
        title: '👨‍👩‍👧 Fact Family Ring',
        topic: MathTopic.factFamily,
        builder: (ctx, rng, round, submit) {
          final a = rng.nextInt(8) + 2;
          final b = rng.nextInt(8) + 2;
          final sum = a + b;
          final correct = '$sum - $a = $b';
          final opts = [correct, '$sum + $a = $b', '$a - $b = $sum', '$sum + $sum = $b']..shuffle(rng);
          return Column(
            children: [
              Text('Family: $a, $b, $sum', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: opts
                    .map((o) => FilledButton.tonal(onPressed: () => submit(o == correct), child: Text(o)))
                    .toList(),
              ),
            ],
          );
        },
      );
}

class PlaceSwapScreen extends StatelessWidget {
  const PlaceSwapScreen({super.key});
  @override
  Widget build(BuildContext context) => _BaseGameScaffold(
        title: '🔄 Place Swap',
        topic: MathTopic.placeSwap,
        builder: (ctx, rng, round, submit) {
          final t = rng.nextInt(8) + 1;
          final o = rng.nextInt(9) + 1;
          final swapped = o * 10 + t;
          final opts = ({swapped, t * 10 + o, swapped + 10, max(10, swapped - 10)}.toList()..shuffle(rng));
          return Column(
            children: [
              Text('Swap $t tens & $o ones', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                children: opts
                    .map((oVal) => FilledButton.tonal(onPressed: () => submit(oVal == swapped), child: Text('$oVal')))
                    .toList(),
              ),
            ],
          );
        },
      );
}

class CoinCounterScreen extends StatelessWidget {
  const CoinCounterScreen({super.key});
  @override
  Widget build(BuildContext context) => _BaseGameScaffold(
        title: '🪙 Coin Counter',
        topic: MathTopic.coinCounter,
        builder: (ctx, rng, round, submit) {
          final coins = [1, 2, 5, 10, 20, 50];
          final picked = [
            coins[rng.nextInt(coins.length)],
            coins[rng.nextInt(coins.length)],
            coins[rng.nextInt(coins.length)],
          ];
          final total = picked.reduce((a, b) => a + b);
          final opts = ({total, total + 5, max(1, total - 2), total + 10}.toList()..shuffle(rng));
          return Column(
            children: [
              Text(
                picked.map((c) => '${c}c').join(' + '),
                style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                children: opts
                    .map((o) => FilledButton.tonal(onPressed: () => submit(o == total), child: Text('${o}c')))
                    .toList(),
              ),
            ],
          );
        },
      );
}

class PerimeterPathScreen extends StatelessWidget {
  const PerimeterPathScreen({super.key});
  @override
  Widget build(BuildContext context) => _BaseGameScaffold(
        title: '📐 Perimeter Path',
        topic: MathTopic.perimeterPath,
        builder: (ctx, rng, round, submit) {
          final w = rng.nextInt(8) + 2;
          final h = rng.nextInt(8) + 2;
          final p = 2 * (w + h);
          final opts = ({p, w * h, p + 2, max(4, p - 2)}.toList()..shuffle(rng));
          return Column(
            children: [
              Text('Rectangle $w × $h perimeter', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                children: opts
                    .map((o) => FilledButton.tonal(onPressed: () => submit(o == p), child: Text('$o')))
                    .toList(),
              ),
            ],
          );
        },
      );
}

class AreaTilesScreen extends StatelessWidget {
  const AreaTilesScreen({super.key});
  @override
  Widget build(BuildContext context) => _BaseGameScaffold(
        title: '🧱 Area Tiles',
        topic: MathTopic.areaTiles,
        builder: (ctx, rng, round, submit) {
          final rows = rng.nextInt(4) + 2;
          final cols = rng.nextInt(4) + 2;
          final area = rows * cols;
          final opts = ({area, rows + cols, area + rows, max(2, area - 1)}.toList()..shuffle(rng));
          return Column(
            children: [
              Text('$rows rows × $cols columns', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                children: opts
                    .map((o) => FilledButton.tonal(onPressed: () => submit(o == area), child: Text('$o')))
                    .toList(),
              ),
            ],
          );
        },
      );
}

class TimeJumpScreen extends StatelessWidget {
  const TimeJumpScreen({super.key});
  @override
  Widget build(BuildContext context) => _BaseGameScaffold(
        title: '⏱️ Time Jump',
        topic: MathTopic.timeJump,
        builder: (ctx, rng, round, submit) {
          final start = rng.nextInt(10) * 5;
          final jump = (rng.nextInt(4) + 1) * 5;
          final end = (start + jump) % 60;
          final opts = ({end, (end + 5) % 60, (end + 10) % 60, start}.toList()..shuffle(rng));
          return Column(
            children: [
              Text('$start min + $jump min', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                children: opts
                    .map((o) => FilledButton.tonal(onPressed: () => submit(o == end), child: Text('$o min')))
                    .toList(),
              ),
            ],
          );
        },
      );
}

class EstimateJarScreen extends StatelessWidget {
  const EstimateJarScreen({super.key});
  @override
  Widget build(BuildContext context) => _BaseGameScaffold(
        title: '🫙 Estimate Jar',
        topic: MathTopic.estimateJar,
        builder: (ctx, rng, round, submit) {
          final actual = rng.nextInt(35) + 12;
          final rounded = ((actual + 5) ~/ 10) * 10;
          final opts = ({rounded, rounded + 20, max(10, rounded - 20), actual + 30}.toList()..shuffle(rng));
          return Column(
            children: [
              Text('About how many in $actual?', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                children: opts
                    .map((o) => FilledButton.tonal(onPressed: () => submit(o == rounded), child: Text('~$o')))
                    .toList(),
              ),
            ],
          );
        },
      );
}

class ChainReactionScreen extends StatelessWidget {
  const ChainReactionScreen({super.key});
  @override
  Widget build(BuildContext context) => _BaseGameScaffold(
        title: '⛓️ Chain Reaction',
        topic: MathTopic.chainReaction,
        builder: (ctx, rng, round, submit) {
          final start = rng.nextInt(12) + 4;
          final add = rng.nextInt(8) + 2;
          final sub = rng.nextInt(5) + 1;
          final ans = start + add - sub;
          final opts = ({ans, ans + 2, max(1, ans - 2), start + add}.toList()..shuffle(rng));
          return Column(
            children: [
              Text('$start + $add - $sub', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                children: opts
                    .map((o) => FilledButton.tonal(onPressed: () => submit(o == ans), child: Text('$o')))
                    .toList(),
              ),
            ],
          );
        },
      );
}

class LogicGridScreen extends StatelessWidget {
  const LogicGridScreen({super.key});
  @override
  Widget build(BuildContext context) => _BaseGameScaffold(
        title: '🧠 Logic Sequence',
        topic: MathTopic.logicGrid,
        builder: (ctx, rng, round, submit) {
          final step = rng.nextInt(6) + 2;
          final start = rng.nextInt(10) + 1;
          final seq = [start, start + step, start + step * 2];
          final next = start + step * 3;
          final opts = ({next, next + step, next - 1, seq.last}.toList()..shuffle(rng));
          return Column(
            children: [
              Text(
                '${seq.join('  →  ')}  →  ?',
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                children: opts
                    .map((o) => FilledButton.tonal(onPressed: () => submit(o == next), child: Text('$o')))
                    .toList(),
              ),
            ],
          );
        },
      );
}
