import 'package:flutter/material.dart';

import '../theme/kid_theme.dart';

/// A paper card with a thick, coloured edge, like a piece of a pop-up book.
class ChunkyCard extends StatelessWidget {
  const ChunkyCard({
    super.key,
    required this.child,
    this.color,
    this.gradient,
    this.padding = const EdgeInsets.all(16),
    this.radius = 26,
    this.depth = 6,
    this.borderColor,
  });

  final Widget child;

  /// The card colour. Null uses the theme's warm paper, so Night Garden gets a
  /// dark card without every screen passing a colour.
  final Color? color;
  final Gradient? gradient;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double depth;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final base = color ?? KidColors.cream;
    return Container(
      decoration: BoxDecoration(
        color: gradient == null ? base : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: borderColor ?? KidColors.cardBorder,
          width: 2,
        ),
        boxShadow: KidColors.lift(
          gradient == null ? base : KidColors.shade(base, -0.10),
          depth: depth,
        ),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// A big, pressable button with a coloured face and a darker "side", so it
/// looks like a physical toy key. It keeps a single TalkBack label.
class ChunkyButton extends StatefulWidget {
  const ChunkyButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.color,
    this.textColor,
    this.expand = false,
    this.semanticLabel,
    this.fontSize = 16,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  /// The button colour. Null uses the theme's orange.
  final Color? color;
  final Color? textColor;

  /// Fills the available width, centring the icon and label.
  final bool expand;
  final String? semanticLabel;
  final double fontSize;
  final EdgeInsetsGeometry padding;

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final base = widget.color ?? KidColors.orange;
    final depth = KidColors.pressDepth;
    final radius = KidColors.radius;
    final textColor = widget.textColor ?? KidColors.readableOn(base);

    final face = AnimatedContainer(
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
      transformAlignment: Alignment.center,
      padding: widget.padding,
      decoration: BoxDecoration(
        gradient: KidColors.faceGradient(base),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.38),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.icon != null) ...[
            Icon(widget.icon, color: textColor, size: widget.fontSize + 6),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                widget.label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: widget.fontSize,
                  fontWeight: FontWeight.w900,
                  color: textColor,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    // `container` keeps the button its own TalkBack stop. Without it the label
    // merges into whatever node the card around it builds, so a grown-up hears
    // the whole card ("One payment opens... Unlock everything") as one button.
    return Semantics(
      container: true,
      button: true,
      label: widget.semanticLabel ?? widget.label,
      onTap: widget.onTap,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          onTap: widget.onTap,
          child: Container(
            width: widget.expand ? double.infinity : null,
            padding: EdgeInsets.only(bottom: depth),
            decoration: BoxDecoration(
              color: KidColors.shade(base, -0.28),
              borderRadius: BorderRadius.circular(radius + 2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x26000000),
                  offset: Offset(0, 10),
                  blurRadius: 16,
                  spreadRadius: -6,
                ),
              ],
            ),
            child: face,
          ),
        ),
      ),
    );
  }
}

/// A small round button with a thick edge, used for the map and the grown-ups
/// lock on the home screen.
class RoundChunkyButton extends StatefulWidget {
  const RoundChunkyButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color,
    this.size = 44,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  /// The button colour. Null uses the theme's teal.
  final Color? color;
  final double size;

  @override
  State<RoundChunkyButton> createState() => _RoundChunkyButtonState();
}

class _RoundChunkyButtonState extends State<RoundChunkyButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final base = widget.color ?? KidColors.teal;
    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        label: widget.tooltip,
        onTap: widget.onTap,
        child: ExcludeSemantics(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            onTap: widget.onTap,
            child: Container(
              width: widget.size,
              height: widget.size + 4,
              decoration: BoxDecoration(
                color: KidColors.shade(base, -0.28),
                shape: BoxShape.circle,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    offset: Offset(0, 6),
                    blurRadius: 12,
                    spreadRadius: -4,
                  ),
                ],
              ),
              padding: const EdgeInsets.only(bottom: 4),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 90),
                transform: Matrix4.translationValues(0, _pressed ? 3 : 0, 0),
                transformAlignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: KidColors.faceGradient(base),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.45),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  widget.icon,
                  size: widget.size * 0.5,
                  color: KidColors.readableOn(base),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A star counter in a little paper pill.
class StarPill extends StatelessWidget {
  const StarPill({
    super.key,
    required this.text,
    this.onDark = false,
    this.fontSize = 15,
  });

  final String text;
  final bool onDark;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: onDark ? Colors.black.withValues(alpha: 0.22) : KidColors.card,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: onDark
              ? Colors.white.withValues(alpha: 0.35)
              : KidColors.panelEdge.withValues(alpha: 0.35),
          width: 1.5,
        ),
        boxShadow: onDark ? null : KidColors.soft,
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          color: onDark ? Colors.white : KidColors.ink,
        ),
      ),
    );
  }
}

/// Fades, lifts and gently pops its child into place when it first appears.
/// The delay is a fraction (0 to 1) of [duration], so several children can be
/// staggered without using timers.
class PopIn extends StatelessWidget {
  const PopIn({
    super.key,
    required this.child,
    this.delay = 0,
    this.duration = const Duration(milliseconds: 640),
    this.rise = 18,
  });

  final Widget child;
  final double delay;
  final Duration duration;
  final double rise;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Interval(delay.clamp(0.0, 0.85), 1.0, curve: Curves.easeOutBack),
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, rise * (1 - t)),
          child: Transform.scale(scale: 0.94 + 0.06 * t, child: child),
        ),
      ),
      child: child,
    );
  }
}

/// Wraps a tappable card so it dips slightly when pressed, like a real button.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.97,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool value) {
    if (_down == value) return;
    setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// A friendly section heading with an emoji badge and a short colour bar.
class KidSectionTitle extends StatelessWidget {
  const KidSectionTitle({
    super.key,
    required this.text,
    this.emoji,
    this.color,
  });

  final String text;
  final String? emoji;

  /// The badge colour. Null uses the theme's green.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final base = color ?? KidColors.green;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 2),
      child: Row(
        children: [
          if (emoji != null) ...[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                gradient: KidColors.tileGradient(base),
                shape: BoxShape.circle,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1F000000),
                    offset: Offset(0, 3),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Center(
                child: Text(emoji!, style: const TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: KidColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small white circle used behind an emoji so it reads on any colour.
class EmojiBadge extends StatelessWidget {
  const EmojiBadge({
    super.key,
    required this.emoji,
    this.size = 58,
    this.emojiSize = 32,
    this.background,
  });

  final String emoji;
  final double size;
  final double emojiSize;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? Colors.white.withValues(alpha: 0.92),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.8),
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            offset: Offset(0, 5),
            blurRadius: 10,
            spreadRadius: -3,
          ),
        ],
      ),
      child: Center(
        child: Text(emoji, style: TextStyle(fontSize: emojiSize)),
      ),
    );
  }
}
