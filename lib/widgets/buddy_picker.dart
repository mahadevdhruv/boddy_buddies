import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/strings.dart';
import '../theme/kid_theme.dart';
import 'chunky.dart';
import 'milo.dart';

/// Lets the child pick the friend who sits on the home screen.
/// Returns the chosen buddy, or null when the dialog is closed.
Future<BuddyCharacter?> showBuddyPicker(
  BuildContext context, {
  bool firstTime = false,
}) {
  return showDialog<BuddyCharacter>(
    context: context,
    barrierDismissible: !firstTime,
    builder: (_) => _BuddyPickerDialog(firstTime: firstTime),
  );
}

class _BuddyPickerDialog extends StatelessWidget {
  const _BuddyPickerDialog({required this.firstTime});

  final bool firstTime;

  @override
  Widget build(BuildContext context) {
    final strings = S;
    return AlertDialog(
      backgroundColor: KidColors.cream,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      contentPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      title: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          gradient: KidColors.tileGradient(KidColors.orange),
          borderRadius: BorderRadius.circular(20),
          boxShadow: KidColors.lift(KidColors.orange, depth: 4),
        ),
        child: Row(
          children: [
            const Text('🐾', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                strings.buddyPickerTitle,
                style: TextStyle(
                  fontSize: 19,
                  height: 1.1,
                  fontWeight: FontWeight.w900,
                  color: KidColors.readableOn(KidColors.orange),
                ),
              ),
            ),
          ],
        ),
      ),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                strings.buddyPickerBody,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                  color: KidColors.inkSoft,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 6,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  for (final buddy in BuddyCharacter.values)
                    _BuddyChoice(buddy: buddy),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: firstTime
          ? null
          : [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(strings.notNow),
              ),
            ],
    );
  }
}

class _BuddyChoice extends StatelessWidget {
  const _BuddyChoice({required this.buddy});

  final BuddyCharacter buddy;

  @override
  Widget build(BuildContext context) {
    void choose() => Navigator.of(context).pop(buddy);

    return Semantics(
      button: true,
      label: '${S.buddyName(buddy)}, ${S.buddyAnimal(buddy)}',
      onTap: choose,
      child: ExcludeSemantics(
        child: Pressable(
          onTap: choose,
          scale: 0.92,
          child: SizedBox(
            width: 76,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [KidColors.card, KidColors.cream],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(color: KidColors.cardBorder, width: 2),
                    boxShadow: KidColors.lift(KidColors.orange, depth: 3),
                  ),
                  child: Center(child: Buddy(character: buddy, size: 58)),
                ),
                const SizedBox(height: 4),
                Text(
                  S.buddyName(buddy),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: KidColors.ink,
                  ),
                ),
                Text(
                  S.buddyAnimal(buddy),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: KidColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
