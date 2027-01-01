import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/kid_theme.dart';
import 'scene_background.dart';

/// A screen with a painted scene behind it and a soft, floating title pill.
///
/// The scene is drawn behind the app bar too, so the sky runs edge to edge.
/// Content is padded below the app bar so nothing hides underneath it.
class KidScaffold extends StatelessWidget {
  const KidScaffold({
    super.key,
    required this.title,
    required this.child,
    this.mood = SceneMood.day,
    this.tint,
    this.actions = const [],
    this.leading,
    this.maxWidth,
  });

  final String title;
  final Widget child;
  final SceneMood mood;
  final Color? tint;
  final List<Widget> actions;
  final Widget? leading;

  /// Centres the content and keeps it readable on tablets.
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final content = maxWidth == null
        ? child
        : Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth!),
              child: child,
            ),
          );

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: KidColors.skyBottom,
      appBar: AppBar(
        leading: leading,
        titleSpacing: leading == null ? 12 : 0,
        systemOverlayStyle: KidColors.isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        title: _TitlePill(text: title),
        actions: [
          ...actions,
          if (actions.isNotEmpty) const SizedBox(width: 12),
        ],
      ),
      body: SceneBackground(
        mood: mood,
        tint: tint,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(
              top: MediaQuery.paddingOf(context).top + kToolbarHeight,
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}

class _TitlePill extends StatelessWidget {
  const _TitlePill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: KidColors.card.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: KidColors.cardBorder, width: 1.5),
        boxShadow: KidColors.soft,
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w900,
          color: KidColors.ink,
        ),
      ),
    );
  }
}
