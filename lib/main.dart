import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'data/billing.dart';
import 'data/play_billing.dart';
import 'data/progress.dart';
import 'data/reminders.dart';
import 'screens/home_screen.dart';
import 'theme/kid_theme.dart';

Future<void> main() async {
  // Needed before using shared_preferences at startup.
  WidgetsFlutterBinding.ensureInitialized();
  await Progress.instance.load();
  // Puts the daily reminder back on the phone after a restart or update.
  await Reminders.init();
  _startBilling();
  runApp(const LearningClubApp());
}

/// Wires Google Play's billing on Android.
///
/// It starts before the first frame because the store can replay a purchase
/// that was paid for but never finished last time. The account check runs in
/// the background, so a phone with no Play Store still opens at once.
void _startBilling() {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  final billing = PlayBilling(
    onUnlocked: () => Progress.instance.setOwnsFull(true),
  );
  Billing.instance = billing;
  unawaited(billing.sync());
}

class LearningClubApp extends StatelessWidget {
  const LearningClubApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuilds the whole app when a grown-up changes a setting, so text size
    // and calm animations apply straight away without a restart.
    return ListenableBuilder(
      listenable: Progress.instance,
      builder: (context, _) {
        final scale = Progress.instance.textScale;
        final theme = Progress.instance.appTheme;
        final legible = Progress.instance.highLegibility;
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: "Milo's Learning Club",
          theme: KidTheme.of(
            theme,
            level: Progress.instance.level,
            highLegibility: legible,
          ),
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(textScaler: TextScaler.linear(scale)),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: const HomeScreen(),
        );
      },
    );
  }
}
