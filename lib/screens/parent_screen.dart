import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../data/backup.dart';
import '../data/billing.dart';
import '../data/certificates.dart';
import '../data/content_language.dart';
import '../data/custom_questions.dart';
import '../data/haptics.dart';
import '../data/models.dart';
import '../data/pdf_saver.dart';
import '../data/progress.dart';
import '../data/readings.dart';
import '../data/reminders.dart';
import '../data/review.dart';
import '../data/sounds.dart';
import '../data/speech.dart';
import '../data/strings.dart';
import '../data/subjects.dart';
import '../data/voice_clips.dart';
import '../data/worksheet.dart';
import '../theme/app_theme.dart';
import '../theme/kid_theme.dart';
import '../widgets/buddy_picker.dart';
import '../widgets/chunky.dart';
import '../widgets/kid_scaffold.dart';
import '../widgets/milo.dart';
import 'custom_questions_screen.dart';
import 'session_screen.dart';

/// Shows a maths question that only a grown-up can answer.
/// Returns true when the grown-up got it right.
Future<bool> showParentGate(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => const _ParentGateDialog(),
  );
  return result ?? false;
}

class _ParentGateDialog extends StatefulWidget {
  const _ParentGateDialog();

  @override
  State<_ParentGateDialog> createState() => _ParentGateDialogState();
}

class _ParentGateDialogState extends State<_ParentGateDialog> {
  static final Random _rnd = Random();

  late final int _a;
  late final int _b;
  late final List<int> _choices;
  bool _tryAgain = false;

  int get _answer => _a * _b;

  @override
  void initState() {
    super.initState();
    _a = 3 + _rnd.nextInt(6); // 3 to 8
    _b = 3 + _rnd.nextInt(6); // 3 to 8
    final choices = <int>{_answer};
    while (choices.length < 4) {
      final wrong = _answer + _rnd.nextInt(21) - 10;
      if (wrong > 0) choices.add(wrong);
    }
    _choices = choices.toList()..shuffle(_rnd);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: KidColors.cream,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      titlePadding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
      contentPadding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
      title: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: KidColors.tileGradient(KidColors.orange),
              borderRadius: BorderRadius.circular(14),
              boxShadow: KidColors.lift(KidColors.orange, depth: 3),
            ),
            child: Icon(
              Icons.lock_outline_rounded,
              color: KidColors.card,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              S.gateTitle,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: KidColors.ink,
              ),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.gatePrompt,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: KidColors.inkSoft,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: KidColors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: KidColors.panelEdge, width: 2),
            ),
            child: Text(
              S.gateQuestion(_a, _b),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: KidColors.ink,
              ),
            ),
          ),
          if (_tryAgain) ...[
            const SizedBox(height: 8),
            Text(
              S.gateWrong,
              style: TextStyle(
                color: KidColors.alertInk,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final choice in _choices)
                OutlinedButton(
                  onPressed: () {
                    if (choice == _answer) {
                      Navigator.of(context).pop(true);
                    } else {
                      setState(() => _tryAgain = true);
                    }
                  },
                  child: Text('$choice', style: const TextStyle(fontSize: 20)),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(S.notNow),
        ),
      ],
    );
  }
}

/// The grown-ups area: stars, play time, practice statistics, worksheets,
/// reminders, language and the settings saved on this device.
/// Only opens through [showParentGate].
class ParentScreen extends StatefulWidget {
  const ParentScreen({super.key});

  @override
  State<ParentScreen> createState() => _ParentScreenState();
}

class _ParentScreenState extends State<ParentScreen> {
  Level _level = Progress.instance.level;
  late int _limit = Progress.instance.dailyLimitMinutes;
  late AppLanguage _language = Progress.instance.language;
  Subject _worksheetSubject = allSubjects.first;
  late Level _worksheetLevel = Progress.instance.level;
  bool _makingWorksheet = false;

  // Settings tab values, loaded once so the switches answer taps instantly.
  late bool _soundsOn = Progress.instance.soundsOn;
  late bool _hapticsOn = Progress.instance.hapticsOn;
  late bool _voiceOn = Progress.instance.voiceOn;
  late bool _slowVoice = Progress.instance.slowVoice;
  late bool _calmMotion = Progress.instance.reduceMotion;
  late bool _calmMode = Progress.instance.calmMode;
  late int _dailyGoal = Progress.instance.dailyGoal;
  late bool _highLegibility = Progress.instance.highLegibility;
  late double _textScale = Progress.instance.textScale;
  late AppTheme _theme = Progress.instance.appTheme;

  /// True when the phone has no voice for the chosen language. The note under
  /// the language chips explains how to install it.
  bool _voiceMissing = false;

  /// Which spoken lines have a grown-up recording, so the Settings tab can show
  /// "Your voice" or "Phone voice" without a rebuild flicker.
  final Map<String, bool> _voiceRecorded = {};

  /// The phone's offline voices for the current language, for the storyteller
  /// picker. Empty until the first load, and empty when the phone offers no
  /// choice.
  List<TtsVoice> _voices = const [];
  bool _loadingVoices = true;

  /// The localised price the store gives for the one-time unlock, or null
  /// while it is unknown. Google Play sets the money; the app never guesses.
  String? _unlockPrice;

  /// True while the store sheet is open, so the buttons cannot be tapped twice.
  bool _unlocking = false;

  @override
  void initState() {
    super.initState();
    _checkVoice();
    _refreshVoiceClips();
    _loadVoices();
    _loadUnlockPrice();
    // The offer has been seen once it is shown to a grown-up. Local only.
    if (!Progress.instance.ownsFull) {
      Progress.instance.recordUnlockOfferSeen();
    }
  }

  /// Asks the store for the localised price. A phone with no Play Store, or a
  /// build without billing yet, simply shows the button with no price.
  Future<void> _loadUnlockPrice() async {
    final price = await Billing.instance.price(UnlockProducts.everything);
    if (!mounted) return;
    setState(() => _unlockPrice = price);
  }

  /// Buys the one-time unlock. Only reachable from this tab, which always sits
  /// behind the maths gate, so a child never sees the store.
  Future<void> _unlockEverything() async {
    if (_unlocking) return;
    await Progress.instance.recordUnlockTap();
    setState(() => _unlocking = true);
    final outcome = await Billing.instance.buy(UnlockProducts.everything);
    if (!mounted) return;
    setState(() => _unlocking = false);
    await _handleOutcome(outcome);
  }

  /// Finds an earlier purchase on this Google account.
  Future<void> _restorePurchase() async {
    if (_unlocking) return;
    setState(() => _unlocking = true);
    final outcome = await Billing.instance.restore();
    if (!mounted) return;
    setState(() => _unlocking = false);
    await _handleOutcome(outcome);
  }

  /// Opens everything on a good outcome and explains anything else gently.
  Future<void> _handleOutcome(PurchaseOutcome outcome) async {
    switch (outcome) {
      case PurchaseOutcome.bought:
      case PurchaseOutcome.restored:
      case PurchaseOutcome.alreadyOpen:
        final wasOpen = Progress.instance.ownsFull;
        await Progress.instance.setOwnsFull(true);
        if (outcome == PurchaseOutcome.bought) {
          await Progress.instance.recordPurchaseOk();
        }
        if (!mounted) return;
        setState(() {});
        _snack(wasOpen ? S.unlockAlreadyOpen : S.unlockDone);
      case PurchaseOutcome.unavailable:
        _snack(S.unlockUnavailable);
      case PurchaseOutcome.pending:
        _snack(S.unlockPending);
      case PurchaseOutcome.nothingToRestore:
        _snack(S.restoreNothing);
      case PurchaseOutcome.cancelled:
        // The grown-up closed the store sheet on purpose; say nothing.
        break;
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Reads which lines are recorded. A missing file or a restore onto a new
  /// phone simply reads as "not recorded", so the phone's voice takes over.
  Future<void> _refreshVoiceClips() async {
    final next = <String, bool>{};
    for (final id in VoiceClipId.all) {
      next[id] = await VoiceClips.instance.isRecorded(id);
    }
    if (!mounted) return;
    setState(() {
      _voiceRecorded
        ..clear()
        ..addAll(next);
    });
  }

  Future<void> _pickLevel(Level level) async {
    if (level != Level.little && !Progress.instance.hasAllLevels) return;
    setState(() => _level = level);
    await Progress.instance.setLevel(level);
  }

  Future<void> _setLimit(int minutes) async {
    setState(() => _limit = minutes);
    await Progress.instance.setDailyLimitMinutes(minutes);
  }

  Future<void> _addTenMinutes() async {
    await Progress.instance.addExtraMinutes(10);
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _setLanguage(AppLanguage language) async {
    setState(() => _language = language);
    await Progress.instance.setLanguage(language);
    // The reminder is written in the chosen language, so make it again.
    if (Progress.instance.remindersOn) await Reminders.schedule();
    await _checkVoice();
    await _loadVoices();
  }

  /// Reads the phone's offline voices for the current language. Asking the
  /// platform is slow, so the list is cached by [Speech] and only refreshed
  /// when the grown-up taps refresh.
  Future<void> _loadVoices({bool refresh = false}) async {
    if (mounted) setState(() => _loadingVoices = true);
    final voices = await Speech.instance.offlineVoices(
      Progress.instance.language,
      refresh: refresh,
    );
    if (!mounted) return;
    setState(() {
      _voices = voices;
      _loadingVoices = false;
    });
  }

  /// A phone without the chosen language's voice would read the words with an
  /// English voice, so the grown-ups area says how to install it.
  Future<void> _checkVoice() async {
    final language = Progress.instance.language;
    if (language == AppLanguage.english) {
      if (mounted && _voiceMissing) setState(() => _voiceMissing = false);
      return;
    }
    final has = await Speech.instance.hasVoiceFor(language);
    if (!mounted) return;
    setState(() => _voiceMissing = !has);
  }

  Future<void> _changeGuide() async {
    final buddy = await showBuddyPicker(context);
    if (buddy == null) return;
    await Progress.instance.setHomeBuddy(buddy);
    if (!mounted) return;
    setState(() {});
  }

  // -------------------------------------------------------------------------
  // Settings tab
  // -------------------------------------------------------------------------

  Future<void> _setSounds(bool on) async {
    setState(() => _soundsOn = on);
    await Progress.instance.setSoundsOn(on);
    // Play a sample so a grown-up hears what the switch does.
    if (on) await Sounds.instance.sample();
  }

  Future<void> _setHaptics(bool on) async {
    setState(() => _hapticsOn = on);
    await Progress.instance.setHapticsOn(on);
    if (on) await Haptics.sample();
  }

  Future<void> _setVoice(bool on) async {
    setState(() => _voiceOn = on);
    await Progress.instance.setVoiceOn(on);
  }

  Future<void> _setSlowVoice(bool on) async {
    setState(() => _slowVoice = on);
    await Progress.instance.setSlowVoice(on);
  }

  Future<void> _setCalmMotion(bool on) async {
    setState(() => _calmMotion = on);
    await Progress.instance.setReduceMotion(on);
  }

  Future<void> _setCalmMode(bool on) async {
    setState(() => _calmMode = on);
    await Progress.instance.setCalmMode(on);
  }

  Future<void> _setDailyGoal(int goal) async {
    setState(() => _dailyGoal = goal.clamp(1, 5));
    await Progress.instance.setDailyGoal(goal);
  }

  Future<void> _setTextScale(double scale) async {
    setState(() => _textScale = scale);
    await Progress.instance.setTextScale(scale);
  }

  Future<void> _setHighLegibility(bool on) async {
    setState(() => _highLegibility = on);
    await Progress.instance.setHighLegibility(on);
  }

  Future<void> _setTheme(AppTheme theme) async {
    if (!Progress.instance.isThemeUnlocked(theme.name)) {
      _snack(S.lookLocked);
      return;
    }
    if (theme == _theme) return;
    setState(() => _theme = theme);
    await Progress.instance.setAppTheme(theme);
    if (!mounted) return;
    // Say the name out loud so the choice is confirmed even for a grown-up who
    // cannot see the small preview clearly.
    await Speech.instance.speak(S.themeName(theme));
  }

  Future<bool> _confirm(String title, String message, String action) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(S.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
    return yes ?? false;
  }

  Future<void> _clearStars() async {
    final yes = await _confirm(
      S.clearStarsTitle,
      S.clearStarsBody,
      S.clearStars,
    );
    if (!yes) return;
    await Progress.instance.resetStars(allSubjects.map((s) => s.id));
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _clearHistory() async {
    final yes = await _confirm(
      S.clearHistoryTitle,
      S.clearHistoryBody,
      S.clearHistory,
    );
    if (!yes) return;
    await Progress.instance.resetStats();
    if (!mounted) return;
    setState(() {});
  }

  /// Writes the local backup file and says where it went.
  Future<void> _saveBackup() async {
    final result = await Backup.instance.save();
    if (!mounted) return;
    if (result.outcome == BackupOutcome.saved) {
      await _showMessage(
        S.backupSavedTitle,
        S.backupSavedBody(result.path ?? ''),
      );
    } else {
      await _showMessage(S.backupFailedTitle, S.backupFailedBody);
    }
  }

  /// Replaces this phone's progress with the local backup file.
  Future<void> _restoreBackup() async {
    final yes = await _confirm(
      S.backupRestoreTitle,
      S.backupRestoreBody,
      S.backupRestoreAction,
    );
    if (!yes) return;
    final result = await Backup.instance.restore();
    if (!mounted) return;

    if (result.outcome == BackupOutcome.restored) {
      // The level, language and look may all have changed with the file.
      setState(() {
        _level = Progress.instance.level;
        _limit = Progress.instance.dailyLimitMinutes;
        _language = Progress.instance.language;
        _soundsOn = Progress.instance.soundsOn;
        _hapticsOn = Progress.instance.hapticsOn;
        _voiceOn = Progress.instance.voiceOn;
        _slowVoice = Progress.instance.slowVoice;
        _calmMotion = Progress.instance.reduceMotion;
        _highLegibility = Progress.instance.highLegibility;
        _textScale = Progress.instance.textScale;
        _theme = Progress.instance.appTheme;
      });
      await _checkVoice();
      if (!mounted) return;
      await _showMessage(
        S.backupRestoredTitle,
        S.backupRestoredBody(result.keyCount),
      );
      return;
    }

    if (result.outcome == BackupOutcome.missing) {
      await _showMessage(S.backupMissingTitle, S.backupMissingBody);
    } else if (result.outcome == BackupOutcome.invalid) {
      await _showMessage(S.backupInvalidTitle, S.backupInvalidBody);
    } else {
      await _showMessage(S.backupFailedTitle, S.backupFailedBody);
    }
  }

  /// A plain message with one Close button, used by backup and restore.
  Future<void> _showMessage(String title, String body) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: KidColors.cream,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.w900, color: KidColors.ink),
        ),
        content: Text(
          body,
          style: TextStyle(height: 1.35, color: KidColors.ink),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(S.close),
          ),
        ],
      ),
    );
  }

  /// Builds one sheet and either prints it or saves it as a PDF.
  ///
  /// Printing keeps the Android spooler route, which also offers "Save as
  /// PDF". Saving opens the phone's own file picker, so the grown-up chooses
  /// the folder and file name. Both use the same bytes, so the sheet looks the
  /// same either way.
  Future<void> _deliverSheet({
    required String fileName,
    required Future<Uint8List> Function() build,
    required bool save,
  }) async {
    setState(() => _makingWorksheet = true);
    try {
      final bytes = await build();
      if (save) {
        final outcome = await PdfSaver.save(bytes, fileName);
        if (!mounted) return;
        final message = switch (outcome) {
          PdfSaveOutcome.saved => S.pdfSaved,
          PdfSaveOutcome.cancelled => S.pdfSaveCancelled,
          PdfSaveOutcome.failed => S.pdfSaveFailed,
        };
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      } else {
        if (Platform.isAndroid) {
          await Printing.layoutPdf(
            name: fileName,
            onLayout: (_) async => bytes,
          );
        }
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(S.worksheetReady)));
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.worksheetFailed)));
    } finally {
      if (mounted) setState(() => _makingWorksheet = false);
    }
  }

  /// Prints or saves the sheet for the subject and level chosen on the card.
  Future<void> _makeWorksheet({required bool save}) {
    final language = Progress.instance.language;
    return _deliverSheet(
      fileName:
          '${_worksheetSubject.id}_${_worksheetLevel.name}'
          '_${language.name}.pdf',
      build: () => WorksheetBuilder.build(
        _worksheetSubject,
        _worksheetLevel,
        language: language,
      ),
      save: save,
    );
  }

  /// Prints or saves a sheet made from the child's tricky topics, so the same
  /// practice can happen away from the phone. Questions that need a picture or
  /// the body outline are left out by the worksheet builder.
  Future<void> _printPracticeSheet({required bool save}) async {
    final level = Progress.instance.level;
    final language = Progress.instance.language;
    final questions = reviewQuestions(level)
        .where((q) => WorksheetBuilder.isPaperFriendly(q, language))
        .toList();
    if (questions.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.practiceSheetEmpty)));
      return;
    }

    await _deliverSheet(
      fileName: 'practice_${level.name}_${language.name}.pdf',
      build: () =>
          WorksheetBuilder.buildPractice(questions, level, language: language),
      save: save,
    );
  }

  /// Prints or saves every times table for the chosen level, one page each,
  /// with an answer key at the end.
  Future<void> _makeTableWorksheet({required bool save}) {
    final language = Progress.instance.language;
    return _deliverSheet(
      fileName: 'times_tables_${_worksheetLevel.name}_${language.name}.pdf',
      build: () =>
          WorksheetBuilder.buildTables(_worksheetLevel, language: language),
      save: save,
    );
  }

  /// Opens Review with Milo from the weak-topics card, so a grown-up can hand
  /// the practice straight to the child.
  Future<void> _startReview() async {
    final questions = reviewQuestions(Progress.instance.level);
    if (questions.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.reviewEmpty)));
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SessionScreen(
          subject: reviewSubject(),
          level: Progress.instance.level,
          questions: questions,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _toggleReminders(bool on) async {
    if (on) {
      // Explain the Android permission before it is requested.
      final explained = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(S.reminderPermissionTitle),
          content: Text(S.reminderPermissionBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(S.notNow),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(S.allowNotifications),
            ),
          ],
        ),
      );
      if (explained != true) return;

      final granted = await Reminders.requestPermission();
      if (!granted) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(S.reminderDenied)));
        return;
      }
      await Progress.instance.setReminder(on: true);
      await Reminders.schedule();
    } else {
      await Progress.instance.setReminder(on: false);
      await Reminders.cancel();
    }
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: Progress.instance.reminderHour,
        minute: Progress.instance.reminderMinute,
      ),
    );
    if (picked == null) return;
    await Progress.instance.setReminder(
      on: Progress.instance.remindersOn,
      hour: picked.hour,
      minute: picked.minute,
    );
    if (Progress.instance.remindersOn) await Reminders.schedule();
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: KidScaffold(
        title: S.grownUps,
        mood: SceneMood.calm,
        maxWidth: 900,
        child: Column(
          children: [
            _tabBar(),
            Expanded(
              child: TabBarView(children: [_progressTab(), _settingsTab()]),
            ),
          ],
        ),
      ),
    );
  }

  /// A soft two-part switch at the top of the grown-ups area.
  Widget _tabBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: KidColors.card.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: KidColors.cardBorder, width: 1.5),
          boxShadow: KidColors.soft,
        ),
        child: TabBar(
          dividerColor: Colors.transparent,
          indicatorSize: TabBarIndicatorSize.tab,
          indicator: BoxDecoration(
            gradient: KidColors.tileGradient(KidColors.green),
            borderRadius: BorderRadius.circular(22),
            boxShadow: KidColors.lift(KidColors.green, depth: 3),
          ),
          labelColor: Colors.white,
          unselectedLabelColor: KidColors.ink,
          labelStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
          tabs: [
            Tab(text: S.tabProgress),
            Tab(text: S.settings),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Progress tab
  // -------------------------------------------------------------------------

  Widget _progressTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        _header(),
        const SizedBox(height: 14),
        _todayCard(),
        const SizedBox(height: 14),
        _weekCard(),
        const SizedBox(height: 14),
        _weeklyReportCard(),
        const SizedBox(height: 22),
        _sectionTitle(S.subjectsPractised, emoji: '📚', color: KidColors.blue),
        _subjectStatsCard(),
        const SizedBox(height: 22),
        _sectionTitle(S.funStats, emoji: '🎈', color: KidColors.orange),
        _funStatsCard(),
        const SizedBox(height: 14),
        _starCapCard(),
        const SizedBox(height: 22),
        _sectionTitle(S.needsPractice, emoji: '🎯', color: KidColors.red),
        _weakTopicsCard(),
        const SizedBox(height: 22),
        _sectionTitle(S.worksheets, emoji: '🖨️', color: KidColors.purple),
        _worksheetCard(),
        const SizedBox(height: 22),
        _sectionTitle(S.reminders, emoji: '⏰', color: KidColors.teal),
        _reminderCard(),
        const SizedBox(height: 20),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Settings tab
  // -------------------------------------------------------------------------

  Widget _settingsTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        _sectionTitle(S.settings, emoji: '⚙️', color: KidColors.inkSoft),
        _settingsCard(),
        const SizedBox(height: 22),
        _sectionTitle(S.unlockSection, emoji: '🔓', color: KidColors.green),
        _unlockCard(),
        const SizedBox(height: 22),
        _sectionTitle(S.dailyGoalSetting, emoji: '🎯', color: KidColors.green),
        _goalSettingCard(),
        const SizedBox(height: 22),
        _sectionTitle(S.themeLabel, emoji: '🎨', color: KidColors.purple),
        _themeCard(),
        const SizedBox(height: 22),
        _sectionTitle(S.soundAndVoice, emoji: '🔊', color: KidColors.orange),
        _soundCard(),
        const SizedBox(height: 22),
        _sectionTitle(S.storytellerVoice, emoji: '🗣️', color: KidColors.teal),
        _storytellerCard(),
        const SizedBox(height: 22),
        _sectionTitle(S.yourVoice, emoji: '🎙️', color: KidColors.orangeDeep),
        _voiceCard(),
        const SizedBox(height: 22),
        _sectionTitle(S.yourQuestions, emoji: '✍️', color: KidColors.blue),
        _yourQuestionsCard(),
        const SizedBox(height: 22),
        _sectionTitle(S.textSize, emoji: '🔎', color: KidColors.purple),
        _textSizeCard(),
        const SizedBox(height: 22),
        _sectionTitle(S.backupSection, emoji: '💾', color: KidColors.teal),
        _backupCard(),
        const SizedBox(height: 22),
        _sectionTitle(S.resetSection, emoji: '🧹', color: KidColors.red),
        _resetCard(),
        const SizedBox(height: 22),
        _sectionTitle(S.about, emoji: '💛', color: KidColors.teal),
        _aboutCard(),
        const SizedBox(height: 20),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Dashboard pieces
  // -------------------------------------------------------------------------

  Widget _header() {
    return Row(
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            gradient: RadialGradient(colors: [KidColors.card, KidColors.cream]),
            shape: BoxShape.circle,
            border: Border.all(color: KidColors.cardBorder, width: 2),
            boxShadow: KidColors.soft,
          ),
          child: const Center(child: Milo(size: 62)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            S.parentTitle,
            style: TextStyle(
              fontSize: 20,
              height: 1.15,
              fontWeight: FontWeight.w900,
              color: KidColors.ink,
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String text, {String? emoji, Color? color}) {
    return KidSectionTitle(text: text, emoji: emoji, color: color);
  }

  /// A small rounded icon tile used inside the dashboard cards.
  Widget _iconBadge(IconData icon, Color color) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        gradient: KidColors.tileGradient(color),
        borderRadius: BorderRadius.circular(13),
        boxShadow: KidColors.lift(color, depth: 3),
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }

  Widget _todayCard() {
    final used = Progress.instance.todaySeconds;
    final limit = Progress.instance.todayLimitSeconds;
    final extra = Progress.instance.todayExtraMinutes;
    final timeUp = Progress.instance.timeIsUp;
    final ratio = limit == 0 ? null : (used / limit).clamp(0.0, 1.0);

    return ChunkyCard(
      color: KidColors.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBadge(Icons.timer_outlined, KidColors.blue),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  S.todaysPlayTime,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: KidColors.ink,
                  ),
                ),
              ),
              Text(
                S.minutes((used / 60).round()),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: KidColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (ratio != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 10,
                backgroundColor: KidColors.track,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              timeUp
                  ? S.timeUsedUp
                  : '${S.usedOfLimit(_minutes(used), _minutes(limit))}'
                        '${extra > 0 ? S.includesExtra(extra) : ''}',
              style: TextStyle(
                fontSize: 13,
                color: timeUp ? KidColors.alertInk : KidColors.inkSoft,
                fontWeight: timeUp ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ] else
            Text(
              S.noLimitSet,
              style: TextStyle(
                fontSize: 13,
                color: KidColors.inkSoft,
                fontWeight: FontWeight.w600,
              ),
            ),
          const SizedBox(height: 14),
          Text(
            S.dailyTimeLimit,
            style: TextStyle(fontWeight: FontWeight.w800, color: KidColors.ink),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final minutes in const [0, 15, 20, 30, 45, 60])
                ChoiceChip(
                  label: Text(minutes == 0 ? S.off : S.minutes(minutes)),
                  selected: _limit == minutes,
                  onSelected: (_) => _setLimit(minutes),
                ),
            ],
          ),
          if (_limit > 0)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _addTenMinutes,
                icon: const Icon(Icons.add_alarm),
                label: Text(S.addTenMinutes),
              ),
            ),
        ],
      ),
    );
  }

  Widget _weekCard() {
    final days = Progress.instance.lastSevenDays();
    final maxSeconds = days.fold<int>(
      60,
      (best, day) => day.seconds > best ? day.seconds : best,
    );

    return ChunkyCard(
      color: KidColors.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBadge(Icons.insights_rounded, KidColors.green),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.lastSevenDays,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: KidColors.ink,
                      ),
                    ),
                    Text(
                      S.minutesEachDay,
                      style: TextStyle(fontSize: 12, color: KidColors.inkSoft),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final day in days)
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        day.seconds == 0 ? '' : '${(day.seconds / 60).round()}',
                        style: TextStyle(
                          fontSize: 11,
                          color: KidColors.inkSoft,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        height: 8 + 48 * (day.seconds / maxSeconds),
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        decoration: BoxDecoration(
                          gradient: KidColors.tileGradient(KidColors.green),
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: KidColors.lift(KidColors.green, depth: 2),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        day.label,
                        style: TextStyle(
                          fontSize: 11,
                          color: KidColors.inkSoft,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// A short, encouraging week in numbers: stars earned, questions answered
  /// and the days the child came back. It compares the child only with
  /// yesterday, never with another child.
  Widget _weeklyReportCard() {
    final report = Progress.instance.weekReport();
    final mostStars = report.days.fold<int>(
      1,
      (best, day) => day.stars > best ? day.stars : best,
    );

    return ChunkyCard(
      color: KidColors.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBadge(Icons.calendar_month_rounded, KidColors.blue),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.weeklyReport,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: KidColors.ink,
                      ),
                    ),
                    Text(
                      S.weeklyReportBody,
                      style: TextStyle(fontSize: 12, color: KidColors.inkSoft),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (!report.hasData)
            Text(
              S.weeklyNoData,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: KidColors.inkSoft,
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: _weeklyStat(
                    '⭐',
                    S.weeklyStars,
                    S.weeklyStarsValue(report.stars),
                  ),
                ),
                Expanded(
                  child: _weeklyStat(
                    '❓',
                    S.weeklyAnswered,
                    S.weeklyAnsweredValue(report.answered),
                  ),
                ),
                Expanded(
                  child: _weeklyStat(
                    '📅',
                    S.weeklyDaysPlayed,
                    S.weeklyDaysValue(report.activeDays),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final day in report.days)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    SizedBox(
                      width: 34,
                      child: Text(
                        day.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: KidColors.inkSoft,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: day.stars / mostStars,
                          minHeight: 8,
                          backgroundColor: KidColors.track,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            KidColors.green,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '⭐ ${day.stars}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: KidColors.ink,
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 28,
                      child: Text(
                        '${day.answered}',
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: KidColors.inkSoft,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _weeklyStat(String emoji, String label, String value) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 2),
        Text(
          value,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            color: KidColors.ink,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: KidColors.inkSoft),
        ),
      ],
    );
  }

  Widget _subjectStatsCard() {
    return ChunkyCard(
      color: KidColors.card,
      padding: EdgeInsets.zero,
      child: _tileMaterial(
        Column(
          children: [
            for (var i = 0; i < allSubjects.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              _subjectRow(allSubjects[i]),
            ],
          ],
        ),
      ),
    );
  }

  /// Gives ListTiles their own Material layer, so their ink and background
  /// paint above the card instead of being hidden by it.
  Widget _tileMaterial(Widget child) {
    return Material(
      color: KidColors.card,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  Widget _subjectRow(Subject subject) {
    final sessions = Progress.instance.sessionsFor(subject.id);
    final seconds = Progress.instance.secondsFor(subject.id);
    final accuracy = Progress.instance.accuracyFor(subject.id);

    return ListTile(
      leading: Text(subject.emoji, style: const TextStyle(fontSize: 24)),
      title: Text(S.subjectName(subject)),
      subtitle: Text(
        sessions == 0
            ? S.notPlayedYet
            : '${S.sessionsCount(sessions)} • ${_minutes(seconds)}',
      ),
      trailing: Text(
        accuracy == null ? '—' : '${(accuracy * 100).round()}%',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w900,
          color: accuracy == null
              ? KidColors.inkSoft
              : accuracy >= 0.8
              ? KidColors.okInk
              : KidColors.warmInk,
        ),
      ),
    );
  }

  /// The playful side of progress: streaks, teaching Milo, games and bonus
  /// stars. These are rewards for effort, so they are shown next to learning.
  Widget _funStatsCard() {
    return ChunkyCard(
      color: KidColors.card,
      padding: EdgeInsets.zero,
      child: _tileMaterial(
        Column(
          children: [
            ListTile(
              leading: const Text('🔥', style: TextStyle(fontSize: 24)),
              title: Text(S.bestStreakLabel),
              trailing: Text(
                S.bestStreakValue(Progress.instance.bestStreak),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Text('🎓', style: TextStyle(fontSize: 24)),
              title: Text(S.teachGuide),
              trailing: Text(
                S.taughtGuideCount(Progress.instance.taughtGuide),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Text('🧺', style: TextStyle(fontSize: 24)),
              title: Text(S.fruitGameTitle),
              trailing: Text(
                S.gamesPlayedCount(Progress.instance.gamesPlayed),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Text('📚', style: TextStyle(fontSize: 24)),
              title: Text(S.readCountLabel),
              trailing: Text(
                S.readCountValue(
                  libraryReadCount(Progress.instance.readItems),
                  allReadings.length,
                ),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Text('⭐', style: TextStyle(fontSize: 24)),
              title: Text(S.bonusStarsLabel),
              trailing: Text(
                S.bonusStarCount(Progress.instance.bonusStars),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Explains the cap on the stars that open islands, stickers, outfits,
  /// games and the Challenge, so a grown-up can see why the unlock total is
  /// lower than the stars the child has really earned.
  Widget _starCapCard() {
    final ids = allSubjects.map((subject) => subject.id);
    final unlock = Progress.instance.totalStars(ids);
    final earned = Progress.instance.earnedStars(ids);

    return ChunkyCard(
      color: KidColors.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBadge(Icons.lock_open_rounded, KidColors.gold),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  S.starCapTitle,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: KidColors.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            S.starCapBody,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.35,
              fontWeight: FontWeight.w600,
              color: KidColors.inkSoft,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _starPill('⭐ ${S.unlockStarsLabel}: $unlock'),
              _starPill('✨ ${S.allStarsLabel}: $earned'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _starPill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: KidColors.notice,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: KidColors.panelEdge, width: 1.5),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: KidColors.warmInk,
        ),
      ),
    );
  }

  Widget _weakTopicsCard() {
    final weak = Progress.instance.weakTopics();
    if (weak.isEmpty) {
      return ChunkyCard(
        color: KidColors.card,
        padding: EdgeInsets.zero,
        child: _tileMaterial(
          ListTile(
            leading: const Text('🎉', style: TextStyle(fontSize: 24)),
            title: Text(S.noTricky),
            subtitle: Text(S.keepPlaying),
          ),
        ),
      );
    }

    return ChunkyCard(
      color: KidColors.card,
      padding: EdgeInsets.zero,
      child: _tileMaterial(
        Column(
          children: [
            for (var i = 0; i < weak.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              Builder(
                builder: (context) {
                  final subject = _subjectFor(weak[i].subjectId);
                  return ListTile(
                    leading: Text(
                      subject?.emoji ?? '❓',
                      style: const TextStyle(fontSize: 24),
                    ),
                    title: Text(
                      contentText(weak[i].topic),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      subject == null ? '' : S.subjectName(subject),
                    ),
                    trailing: Text(
                      '${weak[i].misses}×',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  );
                },
              ),
            ],
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: _startReview,
                    icon: const Icon(Icons.replay_rounded),
                    label: Text(S.practiseThese),
                  ),
                  OutlinedButton.icon(
                    onPressed: _makingWorksheet
                        ? null
                        : () => _printPracticeSheet(save: false),
                    icon: _makingWorksheet
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.print_rounded),
                    label: Text(S.printPracticeSheet),
                  ),
                  OutlinedButton.icon(
                    onPressed: _makingWorksheet
                        ? null
                        : () => _printPracticeSheet(save: true),
                    icon: const Icon(Icons.save_alt_rounded),
                    label: Text(S.savePracticeSheet),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _worksheetCard() {
    return ChunkyCard(
      color: KidColors.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.worksheetsBody,
            style: TextStyle(
              fontSize: 14,
              height: 1.3,
              color: KidColors.inkSoft,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: DropdownButton<Subject>(
                  value: _worksheetSubject,
                  isExpanded: true,
                  items: [
                    for (final subject in worksheetSubjects)
                      DropdownMenuItem(
                        value: subject,
                        child: Text(
                          '${subject.emoji}  ${S.subjectName(subject)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (subject) {
                    if (subject == null) return;
                    setState(() => _worksheetSubject = subject);
                  },
                ),
              ),
              DropdownButton<Level>(
                value: _worksheetLevel,
                items: [
                  for (final level in Level.values)
                    DropdownMenuItem(
                      value: level,
                      child: Text(S.levelLabel(level)),
                    ),
                ],
                onChanged: (level) {
                  if (level == null) return;
                  setState(() => _worksheetLevel = level);
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            S.willPrintSheet(_worksheetSubject, _worksheetLevel),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: KidColors.ink,
            ),
          ),
          const SizedBox(height: 10),
          _sheetButtons(
            printLabel: S.printSubjectWorksheet(_worksheetSubject),
            saveLabel: S.saveAsPdf,
            onPrint: () => _makeWorksheet(save: false),
            onSave: () => _makeWorksheet(save: true),
          ),
          if (_worksheetSubject.id == 'maths') ...[
            const SizedBox(height: 16),
            Divider(height: 1, color: KidColors.panelEdge),
            const SizedBox(height: 12),
            Text(
              S.timesTablesOnly,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: KidColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              S.timesTablesForLevel(_worksheetLevel),
              style: TextStyle(fontSize: 12, color: KidColors.inkSoft),
            ),
            const SizedBox(height: 8),
            _sheetButtons(
              printLabel: S.printTimesTables,
              saveLabel: S.saveTimesTables,
              onPrint: () => _makeTableWorksheet(save: false),
              onSave: () => _makeTableWorksheet(save: true),
            ),
          ],
          const SizedBox(height: 16),
          Divider(height: 1, color: KidColors.panelEdge),
          const SizedBox(height: 12),
          _sheetButtons(
            printLabel: S.printCertificate,
            saveLabel: S.saveAsPdf,
            onPrint: () => _makeCertificate(save: false),
            onSave: () => _makeCertificate(save: true),
          ),
        ],
      ),
    );
  }

  /// The print / save pair used by every sheet on the card.
  ///
  /// Both buttons are disabled while one sheet is being built, so a fast
  /// double tap cannot start two PDF jobs.
  Widget _sheetButtons({
    required String printLabel,
    required String saveLabel,
    required VoidCallback onPrint,
    required VoidCallback onSave,
  }) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FilledButton.icon(
          onPressed: _makingWorksheet ? null : onPrint,
          icon: _makingWorksheet
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.print_rounded),
          label: Text(printLabel),
        ),
        OutlinedButton.icon(
          onPressed: _makingWorksheet ? null : onSave,
          icon: const Icon(Icons.save_alt_rounded),
          label: Text(saveLabel),
        ),
      ],
    );
  }

  Future<void> _makeCertificate({required bool save}) => _deliverSheet(
    fileName: 'certificate.pdf',
    build: CertificateBuilder.build,
    save: save,
  );

  Widget _reminderCard() {
    final on = Progress.instance.remindersOn;
    final time = _clock(
      Progress.instance.reminderHour,
      Progress.instance.reminderMinute,
    );

    return ChunkyCard(
      color: KidColors.card,
      padding: EdgeInsets.zero,
      child: _tileMaterial(
        Column(
          children: [
            SwitchListTile(
              value: on,
              onChanged: _toggleReminders,
              secondary: const Icon(Icons.notifications_active_outlined),
              title: Text(on ? S.reminderOn : S.reminderOff),
              subtitle: Text(S.remindersBody),
            ),
            const Divider(height: 1),
            ListTile(
              enabled: on,
              leading: const Icon(Icons.schedule_rounded),
              title: Text(S.reminderTime),
              trailing: Text(
                time,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              onTap: on ? _pickReminderTime : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _settingsCard() {
    return ChunkyCard(
      color: KidColors.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.levelSetting(_level),
            style: TextStyle(fontWeight: FontWeight.w800, color: KidColors.ink),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final level in Level.values)
                ChoiceChip(
                  label: Text(
                    '${level.emoji} ${S.levelLabel(level)} '
                    '(${S.levelAges(level)})',
                  ),
                  selected: _level == level,
                  // A free device may only play Little. The chip stays visible
                  // so the grown-up can see what the unlock adds.
                  onSelected:
                      Progress.instance.hasAllLevels || level == Level.little
                      ? (_) => _pickLevel(level)
                      : null,
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            S.languageLabel,
            style: TextStyle(fontWeight: FontWeight.w800, color: KidColors.ink),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final language in AppLanguage.values)
                ChoiceChip(
                  label: Text(language.label),
                  selected: _language == language,
                  onSelected: (_) => _setLanguage(language),
                ),
            ],
          ),
          if (_voiceMissing) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: KidColors.notice,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: KidColors.panelEdge, width: 2),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.record_voice_over_rounded,
                    color: KidColors.orange,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      S.voiceMissingNote,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: KidColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _changeGuide,
              icon: const Icon(Icons.pets_rounded),
              label: Text(S.changeGuide),
            ),
          ),
        ],
      ),
    );
  }

  /// The one-time unlock. It lives behind the maths gate with the rest of the
  /// grown-ups area, so a child never sees a price or a store sheet.
  Widget _unlockCard() {
    final owned = Progress.instance.ownsFull;
    final noteStyle = TextStyle(
      fontSize: 12.5,
      height: 1.3,
      fontWeight: FontWeight.w600,
      color: KidColors.inkSoft,
    );
    return ChunkyCard(
      color: KidColors.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _iconBadge(
                owned ? Icons.lock_open_rounded : Icons.lock_rounded,
                owned ? KidColors.green : KidColors.gold,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  owned ? S.unlockAlreadyOpen : S.unlockBody,
                  style: noteStyle,
                ),
              ),
            ],
          ),
          if (!owned) ...[
            const SizedBox(height: 10),
            Text(S.freeTierNote, style: noteStyle),
            const SizedBox(height: 12),
            if (_unlockPrice != null) ...[
              Text(
                S.unlockPrice(_unlockPrice!),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: KidColors.ink,
                ),
              ),
              const SizedBox(height: 8),
            ],
            Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ChunkyButton(
                  label: _unlocking ? S.unlockPending : S.unlockButton,
                  icon: Icons.lock_open_rounded,
                  color: KidColors.green,
                  onTap: () {
                    if (!_unlocking) _unlockEverything();
                  },
                ),
                TextButton.icon(
                  onPressed: _unlocking ? null : _restorePurchase,
                  icon: const Icon(Icons.restore_rounded),
                  label: Text(S.restorePurchase),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(S.restoreHint, style: noteStyle),
          ],
        ],
      ),
    );
  }

  /// Three little previews so a grown-up can see a theme before choosing it.
  Widget _themeCard() {
    return ChunkyCard(
      color: KidColors.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.themeBody,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.3,
              fontWeight: FontWeight.w600,
              color: KidColors.inkSoft,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final theme in AppTheme.values)
                _ThemeChip(
                  theme: theme,
                  selected: _theme == theme,
                  locked: !Progress.instance.isThemeUnlocked(theme.name),
                  onTap: () => _setTheme(theme),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _soundCard() {
    return ChunkyCard(
      color: KidColors.card,
      padding: EdgeInsets.zero,
      child: _tileMaterial(
        Column(
          children: [
            _switchRow(
              icon: Icons.spa_rounded,
              color: KidColors.green,
              title: S.calmMode,
              body: S.calmModeBody,
              value: _calmMode,
              onChanged: _setCalmMode,
            ),
            if (_calmMode)
              Padding(
                padding: const EdgeInsets.fromLTRB(60, 0, 16, 10),
                child: Text(
                  S.calmModeOn,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    color: KidColors.okInk,
                  ),
                ),
              ),
            const Divider(height: 1),
            _switchRow(
              icon: Icons.volume_up_rounded,
              color: KidColors.orange,
              title: S.soundEffects,
              body: S.soundEffectsBody,
              value: _soundsOn,
              onChanged: _setSounds,
              onTry: () => Sounds.instance.sample(),
            ),
            const Divider(height: 1),
            _switchRow(
              icon: Icons.vibration_rounded,
              color: KidColors.blue,
              title: S.vibration,
              body: S.vibrationBody,
              value: _hapticsOn,
              onChanged: _setHaptics,
              onTry: Haptics.sample,
            ),
            const Divider(height: 1),
            _switchRow(
              icon: Icons.record_voice_over_rounded,
              color: KidColors.green,
              title: S.spokenQuestions,
              body: S.spokenQuestionsBody,
              value: _voiceOn,
              onChanged: _setVoice,
            ),
            const Divider(height: 1),
            _switchRow(
              icon: Icons.slow_motion_video_rounded,
              color: KidColors.purple,
              title: S.slowerVoice,
              body: S.slowerVoiceBody,
              value: _slowVoice,
              onChanged: _setSlowVoice,
            ),
            const Divider(height: 1),
            _switchRow(
              icon: Icons.spa_rounded,
              color: KidColors.teal,
              title: S.calmAnimations,
              body: S.calmAnimationsBody,
              value: _calmMotion,
              onChanged: _setCalmMotion,
            ),
          ],
        ),
      ),
    );
  }

  /// The grown-up's own recordings, one row per spoken line.
  ///
  /// A row always says whether the line uses the grown-up's voice or the
  /// phone's voice, so nobody has to guess why a recording is not heard.
  Widget _voiceCard() {
    return ChunkyCard(
      color: KidColors.card,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Text(
              S.yourVoiceBody,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.35,
                fontWeight: FontWeight.w600,
                color: KidColors.inkSoft,
              ),
            ),
          ),
          for (var i = 0; i < VoiceClipId.all.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            _voiceRow(VoiceClipId.all[i]),
          ],
        ],
      ),
    );
  }

  Widget _storytellerCard() {
    final locale = Progress.instance.language.ttsLocale;
    final saved = Progress.instance.voiceFor(locale);
    final voices = _voices;
    return ChunkyCard(
      color: KidColors.card,
      padding: EdgeInsets.zero,
      // The rows are ListTiles, so they need their own Material above the
      // card's painted background for taps and ink to show.
      child: _tileMaterial(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Text(
                S.storytellerVoiceBody,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                  color: KidColors.inkSoft,
                ),
              ),
            ),
            const Divider(height: 1),
            _storytellerRow(
              title: S.storytellerPhoneVoice,
              selected: saved == Progress.phoneVoiceValue,
              onSelect: () => _pickVoice(null),
            ),
            if (_loadingVoices)
              const Padding(
                padding: EdgeInsets.all(18),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            else if (voices.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.storytellerNoVoices,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: KidColors.inkSoft,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextButton.icon(
                      onPressed: () => _loadVoices(refresh: true),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: Text(S.storytellerRefresh),
                    ),
                  ],
                ),
              )
            else
              for (final voice in voices) ...[
                const Divider(height: 1),
                _storytellerRow(
                  title: voice.name,
                  detail: voice.detail,
                  selected: saved == voice.name,
                  onSelect: () => _pickVoice(voice.name),
                ),
              ],
          ],
        ),
      ),
    );
  }

  Widget _storytellerRow({
    required String title,
    String? detail,
    required bool selected,
    required VoidCallback onSelect,
  }) {
    return ListTile(
      onTap: onSelect,
      leading: Icon(
        selected ? Icons.check_circle_rounded : Icons.circle_outlined,
        color: selected ? KidColors.green : KidColors.inkSoft,
      ),
      title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: detail == null ? null : Text(detail),
      trailing: IconButton(
        tooltip: S.storytellerHearIt,
        onPressed: onSelect,
        icon: const Icon(Icons.play_arrow_rounded),
      ),
    );
  }

  /// Saves a voice choice and reads the sample straight away. A null [name]
  /// means "use the phone's own voice".
  Future<void> _pickVoice(String? name) async {
    final language = Progress.instance.language;
    await Progress.instance.setVoiceFor(
      language.ttsLocale,
      name ?? Progress.phoneVoiceValue,
    );
    if (!mounted) return;
    setState(() {});
    await Speech.instance.previewVoice(language);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(S.storytellerSaved)));
  }

  Widget _yourQuestionsCard() {
    final count = CustomQuestions.instance.all.length;
    return ChunkyCard(
      color: KidColors.card,
      padding: EdgeInsets.zero,
      child: _tileMaterial(
        ListTile(
          leading: _iconBadge(Icons.edit_note_rounded, KidColors.blue),
          title: Text(
            S.yourQuestionsCount(count),
            style: TextStyle(fontWeight: FontWeight.w800, color: KidColors.ink),
          ),
          subtitle: Text(S.yourQuestionsBody),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: _openCustomQuestions,
        ),
      ),
    );
  }

  Future<void> _openCustomQuestions() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CustomQuestionsScreen()),
    );
    if (mounted) setState(() {});
  }

  Widget _voiceRow(String id) {
    final recorded = _voiceRecorded[id] ?? false;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBadge(
                Icons.mic_rounded,
                recorded ? KidColors.green : KidColors.inkSoft,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.voiceClipTitle(id),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: KidColors.ink,
                      ),
                    ),
                    Text(
                      recorded ? S.voiceClipRecorded : S.voiceClipPhoneVoice,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                        color: recorded ? KidColors.okInk : KidColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChunkyButton(
                label: recorded ? S.voiceClipRecordAgain : S.voiceClipRecord,
                icon: Icons.mic_rounded,
                color: KidColors.orange,
                fontSize: 12,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                onTap: () => _recordVoiceClip(id),
              ),
              if (recorded)
                ChunkyButton(
                  label: S.voiceClipPlay,
                  icon: Icons.play_arrow_rounded,
                  color: KidColors.teal,
                  fontSize: 12,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  onTap: () => _playVoiceClip(id),
                ),
              if (recorded)
                ChunkyButton(
                  label: S.voiceClipDelete,
                  icon: Icons.delete_outline_rounded,
                  color: KidColors.red,
                  fontSize: 12,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  onTap: () => _deleteVoiceClip(id),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _recordVoiceClip(String id) async {
    await VoiceClips.instance.stop();
    if (!mounted) return;
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _VoiceRecordDialog(clipId: id),
    );
    if (!mounted) return;
    if (saved == true) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.voiceClipSaved)));
    }
    await _refreshVoiceClips();
  }

  Future<void> _playVoiceClip(String id) async {
    final played = await VoiceClips.instance.play(id);
    if (played || !mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(S.voiceClipFailed)));
    await _refreshVoiceClips();
  }

  Future<void> _deleteVoiceClip(String id) async {
    await VoiceClips.instance.delete(id);
    if (!mounted) return;
    setState(() => _voiceRecorded[id] = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(S.voiceClipDeleted)));
  }

  /// One labelled switch, with an optional "try it" button underneath so a
  /// grown-up can feel or hear the setting even while it is switched off.
  Widget _switchRow({
    required IconData icon,
    required Color color,
    required String title,
    required String body,
    required bool value,
    required ValueChanged<bool> onChanged,
    VoidCallback? onTry,
  }) {
    return Column(
      children: [
        SwitchListTile(
          secondary: _iconBadge(icon, color),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: KidColors.ink,
            ),
          ),
          subtitle: Text(
            body,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.3,
              color: KidColors.inkSoft,
            ),
          ),
          value: value,
          onChanged: onChanged,
        ),
        if (onTry != null)
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 10, bottom: 4),
              child: TextButton.icon(
                onPressed: onTry,
                icon: const Icon(Icons.play_circle_outline_rounded, size: 18),
                label: Text(S.tryIt),
              ),
            ),
          ),
      ],
    );
  }

  /// A stepper for the daily goal, one to five activities.
  Widget _goalSettingCard() {
    return ChunkyCard(
      color: KidColors.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.dailyGoalSettingBody,
            style: TextStyle(
              fontSize: 13,
              height: 1.3,
              fontWeight: FontWeight.w600,
              color: KidColors.inkSoft,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              RoundChunkyButton(
                icon: Icons.remove_rounded,
                tooltip: S.dailyGoalSetting,
                size: 40,
                color: KidColors.blue,
                onTap: () => _setDailyGoal(_dailyGoal - 1),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    S.dailyGoalValue(_dailyGoal),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: KidColors.ink,
                    ),
                  ),
                ),
              ),
              RoundChunkyButton(
                icon: Icons.add_rounded,
                tooltip: S.dailyGoalSetting,
                size: 40,
                color: KidColors.green,
                onTap: () => _setDailyGoal(_dailyGoal + 1),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _textSizeCard() {
    final options = <(String, double)>[
      (S.textNormal, 1.0),
      (S.textLarge, 1.15),
      (S.textLargest, 1.3),
    ];

    return ChunkyCard(
      color: KidColors.card,
      // The switch paints its ink on its own Material layer, so a tap is
      // visible instead of being hidden by the card behind it.
      child: _tileMaterial(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              S.textSizeBody,
              style: TextStyle(
                fontSize: 13,
                height: 1.3,
                color: KidColors.inkSoft,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in options)
                  ChoiceChip(
                    label: Text(option.$1),
                    selected: (_textScale - option.$2).abs() < 0.01,
                    onSelected: (_) => _setTextScale(option.$2),
                  ),
              ],
            ),
            const Divider(height: 20),
            _switchRow(
              icon: Icons.text_fields_rounded,
              color: KidColors.blue,
              title: S.highLegibility,
              body: S.highLegibilityBody,
              value: _highLegibility,
              onChanged: _setHighLegibility,
            ),
          ],
        ),
      ),
    );
  }

  Widget _backupCard() {
    return ChunkyCard(
      color: KidColors.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.backupBody,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.35,
              fontWeight: FontWeight.w600,
              color: KidColors.inkSoft,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _saveBackup,
                icon: const Icon(Icons.save_alt_rounded),
                label: Text(S.backupSave),
              ),
              OutlinedButton.icon(
                onPressed: _restoreBackup,
                icon: const Icon(Icons.restore_rounded),
                label: Text(S.backupRestore),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _resetCard() {
    return ChunkyCard(
      color: KidColors.card,
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            onPressed: _clearStars,
            icon: const Icon(Icons.star_border_rounded),
            label: Text(S.clearStars),
          ),
          OutlinedButton.icon(
            onPressed: _clearHistory,
            icon: const Icon(Icons.history_rounded),
            label: Text(S.clearHistory),
          ),
        ],
      ),
    );
  }

  Widget _aboutCard() {
    return ChunkyCard(
      color: KidColors.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.aboutBody,
            style: TextStyle(
              fontSize: 13,
              height: 1.35,
              color: KidColors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            S.versionLine,
            style: TextStyle(
              fontSize: 12,
              height: 1.3,
              color: KidColors.inkSoft,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.wifi_off_rounded, size: 18, color: KidColors.inkSoft),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  S.offlineNote,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.3,
                    color: KidColors.inkSoft,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Subject? _subjectFor(String id) {
    for (final subject in allSubjects) {
      if (subject.id == id) return subject;
    }
    return null;
  }

  String _minutes(int seconds) {
    final minutes = seconds ~/ 60;
    if (minutes <= 0) return S.lessThanMinute;
    return S.minutes(minutes);
  }

  static String _clock(int hour, int minute) =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

/// One theme preview in the grown-ups Settings tab.
///
/// It paints a tiny version of the theme's sky, sun and cards, so the choice is
/// visual even before it is applied to the whole app.
class _ThemeChip extends StatelessWidget {
  const _ThemeChip({
    required this.theme,
    required this.selected,
    required this.locked,
    required this.onTap,
  });

  final AppTheme theme;
  final bool selected;

  /// True when this look needs the one-time unlock. A padlock is drawn over
  /// the preview and no price is shown.
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalettes.of(theme);
    final sky = p.scene(SceneMood.day).sky;

    return Semantics(
      button: true,
      selected: selected,
      label: locked
          ? '${S.themeName(theme)}, ${S.lockedLabel}'
          : S.themeName(theme),
      onTap: onTap,
      child: ExcludeSemantics(
        child: Pressable(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 98,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: KidColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? KidColors.green : KidColors.cardBorder,
                width: selected ? 3 : 2,
              ),
              boxShadow: selected
                  ? KidColors.lift(KidColors.green, depth: 3)
                  : KidColors.soft,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: sky,
                    ),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        top: 6,
                        right: 8,
                        child: Container(
                          width: 13,
                          height: 13,
                          decoration: BoxDecoration(
                            color: p.sunCore,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 7,
                        bottom: 22,
                        child: Container(
                          width: 28,
                          height: 8,
                          decoration: BoxDecoration(
                            color: p.accent,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 7,
                        right: 7,
                        bottom: 7,
                        child: Container(
                          height: 12,
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      if (locked)
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.lock_rounded,
                                size: 20,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  S.themeName(theme),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: KidColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Icon(
                  locked
                      ? Icons.lock_rounded
                      : selected
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  size: 13,
                  color: locked
                      ? KidColors.inkSoft
                      : selected
                      ? KidColors.green
                      : KidColors.inkSoft,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Records one short line in the grown-up's voice.
///
/// The take is written beside the old recording and only moved into place when
/// it is long enough, so an early tap or a cough can never erase a good clip.
/// The microphone is asked for on the first record and a refusal is explained
/// in plain words instead of failing silently.
class _VoiceRecordDialog extends StatefulWidget {
  const _VoiceRecordDialog({required this.clipId});

  final String clipId;

  @override
  State<_VoiceRecordDialog> createState() => _VoiceRecordDialogState();
}

class _VoiceRecordDialogState extends State<_VoiceRecordDialog> {
  static const Duration _maxLength = Duration(seconds: 8);
  static const Duration _minLength = Duration(milliseconds: 700);

  final VoiceClipRecorder _recorder = VoiceClipRecorder();
  Timer? _ticker;
  DateTime? _startedAt;
  bool _recording = false;
  bool _saving = false;
  double _progress = 0;
  String? _error;

  @override
  void dispose() {
    _ticker?.cancel();
    // A dialog closed mid-take must not leave the microphone open.
    _recorder.cancel().whenComplete(_recorder.dispose);
    super.dispose();
  }

  Future<void> _start() async {
    setState(() {
      _error = null;
      _saving = false;
    });
    try {
      final path = await VoiceClips.instance.tempPath(widget.clipId);
      final allowed = await _recorder.start(path);
      if (!mounted) return;
      if (!allowed) {
        setState(() => _error = S.voiceClipMicDenied);
        return;
      }
      _startedAt = DateTime.now();
      setState(() {
        _recording = true;
        _progress = 0;
      });
      _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
        final started = _startedAt;
        if (!mounted || started == null) return;
        final elapsed = DateTime.now().difference(started);
        setState(() {
          _progress = (elapsed.inMilliseconds / _maxLength.inMilliseconds)
              .clamp(0.0, 1.0);
        });
        if (elapsed >= _maxLength) _stop();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = S.voiceClipFailed);
    }
  }

  Future<void> _stop() async {
    if (!_recording) return;
    _ticker?.cancel();
    _ticker = null;
    final started = _startedAt;
    setState(() {
      _recording = false;
      _saving = true;
    });

    String? file;
    try {
      file = await _recorder.stop();
    } catch (_) {
      file = null;
    }
    final elapsed = started == null
        ? Duration.zero
        : DateTime.now().difference(started);

    if (!mounted) {
      if (file != null) await _deleteQuietly(file);
      return;
    }
    if (file == null || elapsed < _minLength) {
      if (file != null) await _deleteQuietly(file);
      setState(() {
        _saving = false;
        _progress = 0;
        _error = S.voiceClipTooShort;
      });
      return;
    }

    final saved = await VoiceClips.instance.commit(widget.clipId, file);
    if (!mounted) return;
    if (!saved) {
      setState(() {
        _saving = false;
        _progress = 0;
        _error = S.voiceClipFailed;
      });
      return;
    }
    Navigator.of(context).pop(true);
  }

  Future<void> _deleteQuietly(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // A leftover take in the app folder is harmless.
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(S.voiceClipDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              S.voiceClipTitle(widget.clipId),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: KidColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${S.voiceClipSay} ${S.voiceClipLine(widget.clipId)}',
              style: TextStyle(
                fontSize: 15,
                height: 1.3,
                fontWeight: FontWeight.w700,
                color: KidColors.warmInk,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              S.voiceClipHint,
              style: TextStyle(
                fontSize: 12,
                height: 1.3,
                color: KidColors.inkSoft,
              ),
            ),
            if (_recording) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: _progress,
                  minHeight: 8,
                  color: KidColors.orange,
                  backgroundColor: KidColors.track,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                S.voiceClipRecording,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                  color: KidColors.inkSoft,
                ),
              ),
            ],
            if (_saving) ...[
              const SizedBox(height: 12),
              Text(
                S.voiceClipSaving,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                  color: KidColors.inkSoft,
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                  color: KidColors.alertInk,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _recording ? null : () => Navigator.of(context).pop(false),
          child: Text(S.cancel),
        ),
        FilledButton.icon(
          onPressed: _saving ? null : (_recording ? _stop : _start),
          icon: Icon(_recording ? Icons.stop_rounded : Icons.mic_rounded),
          label: Text(_recording ? S.voiceClipStop : S.voiceClipRecord),
        ),
      ],
    );
  }
}
