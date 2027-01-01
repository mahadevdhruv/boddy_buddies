import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/speech.dart';
import '../data/strings.dart';
import '../theme/kid_theme.dart';
import 'chunky.dart';

/// Opens the maths helpers: a number line and a ten-frame for counting.
///
/// Only the maths subject offers these. They are tap-only and every tap is
/// spoken, so a child can use them without reading. Nothing is scored here: the
/// tools are for thinking, not for earning stars.
Future<void> showMathsTools(
  BuildContext context, {
  required Level level,
  required BuddyCharacter character,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _MathsToolsSheet(level: level, character: character),
  );
}

class _MathsToolsSheet extends StatefulWidget {
  const _MathsToolsSheet({required this.level, required this.character});

  final Level level;
  final BuddyCharacter character;

  @override
  State<_MathsToolsSheet> createState() => _MathsToolsSheetState();
}

class _MathsToolsSheetState extends State<_MathsToolsSheet> {
  /// The number last tapped on the number line, or null before the first tap.
  int? _picked;

  /// Which ten-frame cells are filled. Tapping a cell flips it.
  final List<bool> _filled = List<bool>.filled(10, false);

  int get _count => _filled.where((filled) => filled).length;

  /// Little counts to ten; the older levels can see twenty.
  int get _highest => widget.level == Level.little ? 10 : 20;

  void _speak(String text) =>
      Speech.instance.speakContent(text, as: widget.character);

  void _pickNumber(int number) {
    setState(() => _picked = number);
    _speak('$number');
  }

  void _toggleCell(int index) {
    setState(() => _filled[index] = !_filled[index]);
    _speak(S.countIs(_count));
  }

  void _clear() {
    setState(() {
      _picked = null;
      for (var i = 0; i < _filled.length; i++) {
        _filled[i] = false;
      }
    });
    _speak(S.toolsCleared);
  }

  @override
  Widget build(BuildContext context) {
    final radius = KidColors.levelRadius(widget.level) + 4;
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: Container(
          margin: const EdgeInsets.all(10),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: BoxDecoration(
            color: KidColors.card,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: KidColors.cardBorder, width: 2),
            boxShadow: KidColors.soft,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('🧮', style: TextStyle(fontSize: 26)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        S.mathsTools,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: KidColors.ink,
                        ),
                      ),
                    ),
                    RoundChunkyButton(
                      icon: Icons.close_rounded,
                      tooltip: S.close,
                      onTap: () => Navigator.of(context).pop(),
                      color: KidColors.inkSoft,
                      size: 38,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _label(S.numberLine),
                const SizedBox(height: 8),
                _numberLine(),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _label(S.tenFrame)),
                    Text(
                      S.countIs(_count),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: KidColors.inkSoft,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _tenFrame(),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: ChunkyButton(
                    label: S.clearTools,
                    icon: Icons.refresh_rounded,
                    color: KidColors.teal,
                    onTap: _clear,
                    fontSize: 15,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Text(
    text,
    style: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w800,
      color: KidColors.ink,
    ),
  );

  Widget _numberLine() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var n = 0; n <= _highest; n++)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: _NumberChip(
                key: ValueKey('number-$n'),
                number: n,
                selected: _picked == n,
                onTap: () => _pickNumber(n),
              ),
            ),
        ],
      ),
    );
  }

  Widget _tenFrame() {
    return Column(
      children: [
        for (var row = 0; row < 2; row++)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var column = 0; column < 5; column++)
                _CounterCell(
                  key: ValueKey('counter-${row * 5 + column}'),
                  index: row * 5 + column,
                  filled: _filled[row * 5 + column],
                  onTap: () => _toggleCell(row * 5 + column),
                ),
            ],
          ),
      ],
    );
  }
}

/// One tappable number on the number line.
class _NumberChip extends StatelessWidget {
  const _NumberChip({
    super.key,
    required this.number,
    required this.selected,
    required this.onTap,
  });

  final int number;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final base = selected ? KidColors.blue : KidColors.card;
    final ink = selected ? KidColors.readableOn(base) : KidColors.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: '$number',
      onTap: onTap,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: base,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? KidColors.blue : KidColors.cardBorder,
                width: 2,
              ),
            ),
            child: Text(
              '$number',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One square of the ten-frame. Tapping fills or empties it.
class _CounterCell extends StatelessWidget {
  const _CounterCell({
    super.key,
    required this.index,
    required this.filled,
    required this.onTap,
  });

  final int index;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: filled,
      label: '${index + 1}',
      onTap: onTap,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            width: 48,
            height: 44,
            margin: const EdgeInsets.symmetric(vertical: 2),
            decoration: BoxDecoration(
              color: KidColors.card,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: KidColors.panelEdge, width: 2),
            ),
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: filled ? 28 : 0,
                height: filled ? 28 : 0,
                decoration: BoxDecoration(
                  color: KidColors.orange,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: KidColors.readableOn(KidColors.orange),
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
