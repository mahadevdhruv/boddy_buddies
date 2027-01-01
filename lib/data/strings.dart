import 'models.dart';
import 'progress.dart';
import 'reading_model.dart';
import 'stickers.dart';

/// Every piece of interface text lives here, in every language.
///
/// Learning content (the questions in `questions/`) is written in English and
/// translated by `content_language.dart`, so a question is never rewritten
/// here. Subject names, buttons, feedback, the grown-ups area and the world map
/// are translated here. To add another language, add a value to [AppLanguage],
/// one more argument to [t], and one line to each getter below.
class Strings {
  const Strings(this.language);

  final AppLanguage language;

  /// Picks the text for the chosen language. Hindi falls back to English when a
  /// line has not been written yet, so a missing line never shows a blank.
  String t(String en, String gu, [String? hi]) => switch (language) {
    AppLanguage.english => en,
    AppLanguage.gujarati => gu,
    AppLanguage.hindi => hi ?? en,
  };

  // -------------------------------------------------------------------------
  // General
  // -------------------------------------------------------------------------

  String get appTitle {
    final name = buddyName(Progress.instance.homeBuddy);
    return switch (language) {
      AppLanguage.english => "$name's Learning Club",
      AppLanguage.gujarati => '$nameની શીખવાની ક્લબ',
      AppLanguage.hindi => '$name का लर्निंग क्लब',
    };
  }

  String get grownUps => t('Grown-ups', 'મોટા લોકો', "वयस्क");
  String get okay => t('Okay', 'ઠીક છે', "ठीक है");
  String get notNow => t('Not now', 'હમણાં નહીં', "अभी नहीं");
  String get cancel => t('Cancel', 'રદ કરો', "रद्द करें");
  String get bedtimeLabel => t('Bedtime', 'સૂવાનો સમય', 'सोने का समय');
  String get languageLabel => t('Language', 'ભાષા', "भाषा");

  String get themeLabel => t('Theme', 'થીમ', "रूप");
  String get themeBody => t(
    "Choose how Milo's world looks. The words, stars and voice stay the same.",
    'મિલોની દુનિયા કેવી દેખાય તે પસંદ કરો. શબ્દો, તારા અને અવાજ એ જ રહે છે.',
    "चुनें कि मिलो की दुनिया कैसी दिखती है। शब्द, सितारे और आवाज़ वही रहते हैं।",
  );
  String themeName(AppTheme theme) => switch (theme) {
    AppTheme.meadow => t('Meadow Light', 'હરિયાળું અજવાળું', "हरा उजाला"),
    AppTheme.night => t('Night Garden', 'રાતનો બગીચો', "रात्रि उद्यान"),
    AppTheme.sunset => t('Sunset Pop', 'સાંજનો રંગ', "सूर्यास्त पॉप"),
  };

  /// Shown in the grown-ups area when the phone has no voice for the chosen
  /// language, so questions would be read with the English voice.
  String get voiceMissingNote {
    final name = switch (language) {
      AppLanguage.english => 'English',
      AppLanguage.gujarati => t('Gujarati', 'ગુજરાતી', 'गुजराती'),
      AppLanguage.hindi => t('Hindi', 'હિન્દી', 'हिन्दी'),
    };
    return t(
      'No $name voice on this phone yet, so $name is read with the English '
          'voice. To install it, open Android Settings, then System, then '
          'Languages and input, then Text-to-speech output, then Install '
          'voice data.',
      'આ ફોનમાં હજુ $name અવાજ નથી, તેથી $name અંગ્રેજી અવાજમાં વંચાય છે. '
          'ઇન્સ્ટોલ કરવા Android Settings, પછી System, પછી Languages and input, '
          'પછી Text-to-speech output, પછી Install voice data ખોલો.',
      'इस फ़ोन में अभी $name आवाज़ नहीं है, इसलिए $name अंग्रेज़ी आवाज़ में पढ़ा '
          'जाता है। इसे इंस्टॉल करने के लिए Android Settings, फिर System, फिर '
          'Languages and input, फिर Text-to-speech output, फिर Install voice '
          'data खोलें।',
    );
  }

  String get home => t('Home', 'ઘર', "घर");
  String get close => t('Close', 'બંધ કરો', "बंद करें");
  String get stars => t('stars', 'સ્ટાર', "सितारे");

  String starsCount(int n) => t('$n stars', '$n સ્ટાર', "$n सितारे");

  // -------------------------------------------------------------------------
  // Levels
  // -------------------------------------------------------------------------

  String levelLabel(Level level) => switch (level) {
    Level.little => t('Little', 'નાનું', "छोटा"),
    Level.middle => t('Middle', 'મધ્યમ', "मध्य"),
    Level.big => t('Big', 'મોટું', "बड़ा"),
  };

  String levelAges(Level level) => switch (level) {
    Level.little => t('3 to 5', '3 થી 5', "3 से 5"),
    Level.middle => t('6 to 7', '6 થી 7', "6 से 7"),
    Level.big => t('8 to 9', '8 થી 9', "8 से 9"),
  };

  String agesLine(Level level) => t(
    'Ages ${levelAges(level)}',
    'ઉંમર ${levelAges(level)} વર્ષ',
    "आयु ${levelAges(level)}",
  );

  String levelSpeech(Level level) => switch (level) {
    Level.little => t(
      'Little level. For ages three to five.',
      'નાનું સ્તર. ત્રણ થી પાંચ વર્ષના બાળકો માટે.',
      "छोटा स्तर. तीन से पांच साल की उम्र के लिए.",
    ),
    Level.middle => t(
      'Middle level. For ages six to seven.',
      'મધ્યમ સ્તર. છ થી સાત વર્ષના બાળકો માટે.',
      "मध्य स्तर. छह से सात साल की उम्र के लिए.",
    ),
    Level.big => t(
      'Big level. For ages eight to nine.',
      'મોટું સ્તર. આઠ થી નવ વર્ષના બાળકો માટે.',
      "बड़ा स्तर. आठ से नौ साल की उम्र के लिए.",
    ),
  };

  String levelSetting(Level level) => t(
    'Level: ${levelLabel(level)} (ages ${levelAges(level)})',
    'સ્તર: ${levelLabel(level)} (ઉંમર ${levelAges(level)} વર્ષ)',
    "स्तर: ${levelLabel(level)} (उम्र ${levelAges(level)})",
  );

  // -------------------------------------------------------------------------
  // Home screen
  // -------------------------------------------------------------------------

  String get greeting => t(
    'Hi there! Pick a subject to learn with me!',
    'નમસ્તે! મારી સાથે શીખવા માટે વિષય પસંદ કરો!',
    "नमस्ते! मेरे साथ सीखने के लिए एक विषय चुनें!",
  );

  String get timeUpGreeting => t(
    'You have finished your play time for today. See you tomorrow!',
    'આજનો રમવાનો સમય પૂરો થઈ ગયો છે. કાલે મળીએ!',
    "आपने आज के लिए अपना खेल का समय समाप्त कर लिया है। कल मिलते हैं!",
  );

  String get timeUpBanner => t(
    'Time for a break! $guide will see you tomorrow.',
    'વિરામ લેવાનો સમય! $guide કાલે મળશે.',
    "विश्राम का समय! $guide कल मिलेंगे।",
  );

  String get timeUpSpeech => t(
    'Time for a break! See you tomorrow.',
    'વિરામ લો! કાલે મળીએ.',
    "विश्राम का समय! कल मिलते हैं।",
  );

  String get timeUpTitle =>
      t('Time for a break!', 'વિરામ લેવાનો સમય!', "विश्राम का समय!");

  String get timeUpBody => t(
    'You have used all your play time for today. $guide will see you tomorrow.',
    'તમે આજનો બધો રમવાનો સમય વાપરી લીધો છે. $guide કાલે મળશે.',
    "आपने आज के खेल का सारा समय उपयोग कर लिया है। $guide कल मिलेंगे।",
  );

  String get worldTooltip =>
      t("Milo's World", 'મિલોની દુનિયા', "मिलो की दुनिया");

  // -------------------------------------------------------------------------
  // Session
  // -------------------------------------------------------------------------

  String questionOf(int n, int total) =>
      t('Question $n of $total', 'પ્રશ્ન $n / $total', "प्रश्न $n / $total");

  String get brilliant =>
      t('Brilliant! Well done!', 'શાબાશ! ખૂબ સરસ!', "शानदार! बहुत अच्छा!");
  String get tryAgain =>
      t('Hmm, try again!', 'હમ્મ, ફરી પ્રયત્ન કરો!', "हम्म, पुनः प्रयास करें!");
  String get greenAnswer => t(
    'Look, the green one is the answer!',
    'જુઓ, લીલો જવાબ છે!',
    "देखो, हरे रंग वाला उत्तर है!",
  );

  String sessionDone(int stars) => t(
    'You did it! You got $stars stars!',
    'તમે કરી લીધું! તમને $stars સ્ટાર મળ્યા!',
    "तुमने यह किया! आपको $stars सितारे मिले!",
  );

  String totalStarsFor(String subject, int total) => t(
    'Total stars for $subject: $total',
    '$subject માટે કુલ સ્ટાર: $total',
    "$subject के लिए कुल सितारे: $total",
  );

  String get replayTooltip => t('Play again', 'ફરી રમો', "फिर से खेलें");
  String get nextTooltip => t('Next question', 'આગળનો પ્રશ્ન', "अगला सवाल");
  String get tapToHear => t(
    'Tap to hear the question again',
    'પ્રશ્ન ફરી સાંભળવા ટેપ કરો',
    "प्रश्न दोबारा सुनने के लिए टैप करें",
  );

  // -------------------------------------------------------------------------
  // Hints
  // -------------------------------------------------------------------------

  String get hintButton => t('Hint', 'સંકેત', "संकेत");
  String get hintTooltip =>
      t('Hear a little hint', 'થોડો સંકેત સાંભળો', "थोड़ा संकेत सुनो");
  String get hintBody => t(
    'Look at the body picture, then tap the part the question asks about.',
    'શરીરનું ચિત્ર જુઓ, પછી પ્રશ્ન જે ભાગ વિશે પૂછે છે તેના પર ટેપ કરો.',
    "शरीर का चित्र देखें, फिर उस हिस्से पर टैप करें जिसके बारे में प्रश्न पूछा गया है।",
  );
  String hintBiggerThan(int n) => t(
    'The answer is bigger than $n.',
    'જવાબ $n કરતાં મોટો છે.',
    "उत्तर $n से बड़ा है।",
  );
  String hintSmallerThan(int n) => t(
    'The answer is smaller than $n.',
    'જવાબ $n કરતાં નાનો છે.',
    "उत्तर $n से छोटा है।",
  );
  String hintStartsWith(String letter) => t(
    'The answer starts with "$letter".',
    'જવાબ "$letter" થી શરૂ થાય છે.',
    "उत्तर \"$letter\" से शुरू होता है।",
  );
  String get hintListen => t(
    'Listen to the question once more, then pick the answer you like best.',
    'પ્રશ્ન ફરી એક વાર સાંભળો, પછી તમને ઠીક લાગે તે જવાબ પસંદ કરો.',
    "प्रश्न को एक बार फिर से सुनें, फिर वह उत्तर चुनें जो आपको सबसे अच्छा लगे।",
  );
  String get hintLookAtPictures => t(
    'Look at the pictures, then tap the one that fits.',
    'ચિત્રો જુઓ, પછી જે યોગ્ય લાગે તેના પર ટેપ કરો.',
    "चित्र देखें, फिर जो सही लगे उसे दबाएँ।",
  );

  // -------------------------------------------------------------------------
  // Maths tools
  // -------------------------------------------------------------------------

  String get mathsTools => t('Maths tools', 'ગણિતના સાધનો', "गणित उपकरण");
  String get mathsToolsTooltip =>
      t('Open maths tools', 'ગણિતના સાધનો ખોલો', "गणित उपकरण खोलें");
  String get numberLine => t('Number line', 'સંખ્યા રેખા', "संख्या रेखा");
  String get tenFrame => t('Counters', 'ગોળા ગણો', "गिनने के गोले");
  String get clearTools => t('Clear', 'સાફ કરો', "साफ़ करें");
  String countIs(int n) => t('$n counted', '$n ગણાયા', "$n गिना गया");
  String get toolsCleared => t('All clear!', 'બધું સાફ!', "सब साफ!");

  // -------------------------------------------------------------------------
  // Times tables (a part of Maths)
  // -------------------------------------------------------------------------

  String get mathsHubBody => t(
    'What would you like to do?',
    'તમે શું કરવા માંગો છો?',
    "आप क्या करना चाहेंगे?",
  );

  String get practiceSums =>
      t('Practice sums', 'સરવાળા કરો', "योगों का अभ्यास करें");
  String get practiceSumsBody => t(
    'Add, subtract and count.',
    'સરવાળા, બાદબાકી અને ગણતરી.',
    "जोड़ें, घटाएँ और गिनें।",
  );

  String get timesTables => t('Times tables', 'પાડા', "पहाड़े");
  String get timesTablesBody => t(
    'Learn one table, then try its quiz.',
    'એક પાડો શીખો, પછી તેની ક્વિઝ કરો.',
    "एक पहाड़ा सीखें, फिर उसकी प्रश्नोत्तरी आज़माएँ।",
  );

  String get tablesPrompt => t('Which table?', 'કયો પાડો?', "कौन-सा पहाड़ा?");
  String tableOf(int n) => t('$n times table', '$n નો પાડો', "$n का पहाड़ा");
  String get tableRange => t('×1 to ×10', '×1 થી ×10', "×1 से ×10");

  String get tablesLearnBody => t(
    'Tap a line to hear it.',
    'સાંભળવા માટે લીટી પર ટેપ કરો.',
    "सुनने के लिए किसी पंक्ति पर टैप करें।",
  );
  String get tablesQuizMe => t('Quiz me', 'ક્વિઝ લો', "मुझसे पूछो");

  String get tablesMixed =>
      t('Mixed tables quiz', 'મિક્સ પાડા ક્વિઝ', "मिले-जुले पहाड़े");
  String get tablesMixedBody => t(
    'Questions from all your tables.',
    'તમારા બધા પાડામાંથી પ્રશ્નો.',
    "आपके सभी पहाड़ों से प्रश्न।",
  );

  String tableLearnSpeech(int n) => t(
    "Let's learn the $n times table.",
    'ચાલો $n નો પાડો શીખીએ.',
    "चलो $n का पहाड़ा सीखें।",
  );

  String tableCount(int n) => t('$n tables', '$n પાડા', "$n पहाड़े");

  /// A table card's small badge once its quiz has been finished.
  String get tableLearned => t('Learned', 'શીખ્યો', "सीखा");

  /// The best quiz score on one table, out of seven.
  String tableBest(int stars) =>
      t('Best $stars/7', 'શ્રેષ્ઠ $stars/7', "सबसे अच्छा $stars/7");

  /// "4 of 12 tables learned" on the tables screen.
  String tablesLearnedCount(int done, int total) => t(
    '$done of $total tables learned',
    '$total માંથી $done પાડા શીખ્યા',
    "$total में से $done पहाड़े सीखे",
  );

  String get tableNext => t('Next table', 'આગળનો પાડો', "अगला पहाड़ा");
  String get tableBackToAll => t('Back to tables', 'બધા પાડા', "सभी पहाड़े");
  String get tableDoneSpeech => t('Well done!', 'શાબાશ!', "बहुत अच्छा!");
  String tableDoneTitle(int n) =>
      t('Table $n done!', '$n નો પાડો પૂરો!', "पहाड़ा $n पूरा!");
  String tableDoneBody(int next) => t(
    'Try the $next times table next?',
    'આગળ $next નો પાડો પ્રયત્ન કરીએ?',
    "आगे $next का पहाड़ा आज़माएँ?",
  );
  String get tablesAllDone => t(
    'You finished every table for your level!',
    'તમે તમારા સ્તરના બધા પાડા પૂરા કર્યા!',
    "आपने अपने स्तर के सभी पहाड़े पूरे कर लिए!",
  );
  String get printCertificate =>
      t('Print certificate', 'પ્રમાણપત્ર છાપો', 'प्रमाणपत्र छापें');

  // -------------------------------------------------------------------------
  // Review with the guide (practice built from weak topics)
  // -------------------------------------------------------------------------

  String get reviewTitle => t(
    'Review with $guide',
    '$guide સાથે ફરી જુઓ',
    "$guide के साथ समीक्षा करें",
  );

  String get reviewSubjectName => t('Review', 'ફરી જુઓ', "समीक्षा");

  String reviewBody(int n) => t(
    '$guide noticed $n ${n == 1 ? 'tricky topic' : 'tricky topics'}. Practise together?',
    '$guide ને $n અઘરા વિષય લાગ્યા. સાથે પ્રયત્ન કરીએ?',
    '$guide ने $n मुश्किल विषय देखे। साथ में अभ्यास करें?',
  );

  String get reviewIntroSpeech => t(
    "$guide noticed a few things were tricky. Let's try them together!",
    '$guide ને થોડી વસ્તુઓ અઘરી લાગી. ચાલો સાથે પ્રયત્ન કરીએ!',
    '$guide ने देखा कि कुछ चीजें पेचीदा थीं। आइए उन्हें एक साथ आज़माएँ!',
  );

  String get reviewEmpty => t(
    'Nothing to review yet. Play a subject first!',
    'હજી ફરી જોવા જેવું કંઈ નથી. પહેલા કોઈ વિષય રમો!',
    "अभी समीक्षा करने के लिए कुछ भी नहीं है। पहले एक विषय खेलें!",
  );

  String get practiseThese =>
      t('Practise these', 'આનો અભ્યાસ કરો', "इनका अभ्यास करें");

  // -------------------------------------------------------------------------
  // Daily goal
  // -------------------------------------------------------------------------

  String get dailyGoalTitle => t('Today', 'આજે', "आज");

  String dailyGoalProgress(int done, int goal) => t(
    '$done of $goal done',
    '$goal માંથી $done પૂરા',
    "$goal में से $done पूरे",
  );

  String get goalMet => t('Goal met!', 'લક્ષ્ય પૂરું!', "लक्ष्य पूरा हुआ!");

  String get goalMetSpeech => t(
    "You did it! Today's goal is done!",
    'તમે કરી શક્યા! આજનું લક્ષ્ય પૂરું થયું!',
    "तुमने यह किया! आज का लक्ष्य पूरा हो गया!",
  );

  String get goalOneMore => t('One more to go!', 'હજી એક બાકી!', "एक और बाकी!");

  String get goalSpeech => t(
    'One more activity to reach your goal!',
    'લક્ષ્ય સુધી પહોંચવા હજી એક પ્રવૃત્તિ!',
    "अपने लक्ष्य तक पहुँचने के लिए एक और गतिविधि!",
  );

  String get goalKeepGoing => t(
    'Keep going, you can do it!',
    'ચાલુ રાખો, તમે કરી શકશો!',
    "चलते रहो, तुम यह कर सकते हो!",
  );

  String get dailyGoalSetting =>
      t('Daily goal', 'દૈનિક લક્ષ્ય', "दैनिक लक्ष्य");

  String get dailyGoalSettingBody => t(
    'How many activities to hope for each day.',
    'દરરોજ કેટલી પ્રવૃત્તિઓ કરવી.',
    "हर दिन कितनी गतिविधियाँ करनी हैं।",
  );

  String dailyGoalValue(int n) => t(
    '$n ${n == 1 ? 'activity' : 'activities'}',
    '$n પ્રવૃત્તિ',
    '$n ${n == 1 ? 'गतिविधि' : 'गतिविधियाँ'}',
  );

  String get weekTicks =>
      t('Last seven days', 'છેલ્લા સાત દિવસ', "पिछले सात दिन");

  // -------------------------------------------------------------------------
  // Challenge round
  // -------------------------------------------------------------------------

  String get challenge => t('Challenge', 'ચેલેન્જ', "चुनौती");
  String get challengeBody => t(
    '7 questions from all your subjects!',
    'તમારા બધા વિષયોમાંથી 7 પ્રશ્નો!',
    "आपके सभी विषयों से 7 प्रश्न!",
  );
  String get champion => t('Champion!', 'ચેમ્પિયન!', "चैंपियन!");
  String get championBody => t(
    'You answered questions from every subject. Amazing!',
    'તમે દરેક વિષયના પ્રશ્નોના જવાબ આપ્યા. અદ્ભુત!',
    "आपने हर विषय के प्रश्नों का उत्तर दिया। अद्भुत!",
  );
  String get championSpeech => t(
    'You are a champion! You answered questions from every subject!',
    'તમે ચેમ્પિયન છો! તમે દરેક વિષયના પ્રશ્નોના જવાબ આપ્યા!',
    "आप एक चैंपियन हैं! आपने हर विषय के प्रश्नों का उत्तर दिया!",
  );

  // -------------------------------------------------------------------------
  // Streaks and bonus stars
  // -------------------------------------------------------------------------

  String streakBanner(int n) => t('$n in a row!', '$n સળંગ!', "$n लगातार!");

  String streakSpeech(int n) => t(
    '$n in a row! Brilliant! Here is a bonus star!',
    '$n સળંગ! શાબાશ! આ એક બોનસ સ્ટાર!',
    "$n लगातार! शानदार! यहाँ एक बोनस स्टार है!",
  );

  String get bonusStarEarned =>
      t('+1 bonus star!', '+1 બોનસ સ્ટાર!', "+1 बोनस स्टार!");

  String bonusEarned(int n) =>
      t('$n bonus stars', '$n બોનસ સ્ટાર', "$n बोनस स्टार");

  String get playGame => t('Play a game', 'રમત રમો', "एक खेल खेलो");

  // -------------------------------------------------------------------------
  // Teach the guide (Teach Milo, Teach Lulu, ...)
  // -------------------------------------------------------------------------

  String get teachGuide =>
      t('Teach $guide', '$guideને શીખવો', "$guide को सिखाओ");

  String get teachGuideIntro => t(
    '$guide will try to answer. Tap the answer you think is right and help '
        'your friend learn!',
    '$guide જવાબ આપવાનો પ્રયત્ન કરશે. તમને સાચો લાગે તે જવાબ ટેપ કરો અને '
        'તમારા મિત્રને શીખવો!',
    "$guide उत्तर देने का प्रयास करेगा। जो उत्तर आपको सही लगे उसे टैप करें और "
        "अपने दोस्त को सीखने में मदद करें!",
  );

  String guideTurn(int n, int total) => t(
    "$guide's turn $n of $total",
    '$guideનો વારો $n / $total',
    "$guide की बारी $n / $total",
  );

  String guideSays(String option) => t(
    '$guide says: "$option". Is that right?',
    '$guide કહે છે: "$option". શું તે સાચો છે?',
    "$guide कहते हैं: \"$option\"। क्या वह सही है?",
  );

  String guideSaysSpeech(String option) => t(
    'I think it is $option. Am I right?',
    'મને લાગે છે કે $option છે. શું હું સાચો છું?',
    "मुझे लगता है कि यह $option है। क्या मैं सही हूँ?",
  );

  /// Spoken with the English content voice, because the answer is English.
  String guideGuessContent(String option) =>
      'I think it is $option. Am I right?';

  String get youTaughtGuide => t(
    'You taught $guide!',
    'તમે $guideને શીખવ્યું!',
    "आपने $guide को सिखाया!",
  );

  String guideKnows(String option) => t(
    'Now $guide knows: $option',
    'હવે $guide શીખ્યું: $option',
    "अब $guide को पता है: $option",
  );

  String get guideWasWrong => t(
    "Hmm, that is $guide's answer. Look again!",
    'હમ્મ, એ $guideનો જવાબ છે. ફરી જુઓ!',
    "हम्म, यह $guide का उत्तर है। फिर देखो!",
  );

  String get teachReveal => t(
    'Look, the green one is the answer. Tap it to teach $guide!',
    'જુઓ, લીલો જવાબ છે. $guideને શીખવવા તેને ટેપ કરો!',
    "देखो, हरे रंग वाला उत्तर है। $guide को सिखाने के लिए इसे टैप करें!",
  );

  String teachSummary(int n) => t(
    'You taught $guide $n ${n == 1 ? 'thing' : 'things'}!',
    'તમે $guideને $n વસ્તુ શીખવી!',
    'आपने $guide को $n चीज़ सिखाई!',
  );

  String get teachAgain => t('Teach again', 'ફરી શીખવો', "फिर से सिखाओ");

  // -------------------------------------------------------------------------
  // One-time unlock (Grown-ups > Settings). No ads, no subscription.
  // -------------------------------------------------------------------------

  String get unlockSection =>
      t('One-time unlock', 'એક વખતનું અનલૉક', "एक बार का अनलॉक");

  String get unlockBody => t(
    'One payment opens every subject, every level, every game, every island, '
        'all three looks and every poem and story. No ads, no subscription, '
        'and everything keeps working without internet.',
    'એક જ ચુકવણીથી બધા વિષય, બધા સ્તર, બધી રમત, બધા ટાપુ, ત્રણેય દેખાવ અને '
        'બધી કવિતા તથા વાર્તા ખૂલી જશે. જાહેરાત નહીં, સભ્યપદ નહીં, અને બધું '
        'ઇન્ટરનેટ વગર ચાલુ રહેશે.',
    'एक भुगतान से सभी विषय, सभी स्तर, सभी खेल, सभी द्वीप, तीनों रूप और '
        'सभी कविताएँ तथा कहानियाँ खुल जाएँगी। कोई विज्ञापन नहीं, कोई सदस्यता '
        'नहीं, और सब कुछ बिना इंटरनेट के चलता रहेगा।',
  );

  String get freeTierNote => t(
    'The Little level, three subjects and two games stay free for ever.',
    'લિટલ સ્તર, ત્રણ વિષય અને બે રમત હંમેશા મફત રહેશે.',
    'लिटिल स्तर, तीन विषय और दो खेल हमेशा मुफ़्त रहेंगे।',
  );

  String unlockPrice(String price) =>
      t('$price once', 'એક વાર $price', 'एक बार $price');

  String get unlockButton =>
      t('Unlock everything', 'બધું ખોલો', "सब कुछ खोलें");

  String get restorePurchase =>
      t('Restore purchase', 'ખરીદી પાછી લાવો', "खरीदारी बहाल करें");

  String get restoreHint => t(
    'Bought it before? Restore it here.',
    'પહેલાં ખરીદ્યું છે? અહીં પાછું લાવો.',
    'पहले खरीदा था? यहाँ बहाल करें।',
  );

  String get restoreNothing => t(
    'No earlier purchase was found on this Google account.',
    'આ Google ખાતા પર પહેલાંની કોઈ ખરીદી મળી નહીં.',
    'इस Google खाते पर पहले की कोई खरीदारी नहीं मिली।',
  );

  String get unlockDone => t(
    'Everything is open now. Thank you!',
    'હવે બધું ખૂલી ગયું છે. આભાર!',
    'अब सब कुछ खुल गया है। धन्यवाद!',
  );

  String get unlockAlreadyOpen => t(
    'Everything is already open on this device.',
    'આ ફોનમાં બધું પહેલેથી ખૂલેલું છે.',
    'इस फ़ोन पर सब कुछ पहले से खुला है।',
  );

  String get unlockUnavailable => t(
    'The Play Store cannot be reached right now. Please try again when the '
        'phone is online.',
    'Play Store અત્યારે પહોંચમાં નથી. ફોન ઇન્ટરનેટ પર હોય ત્યારે ફરી પ્રયત્ન કરો.',
    'Play Store अभी उपलब्ध नहीं है। फ़ोन इंटरनेट पर होने पर फिर कोशिश करें।',
  );

  String get unlockPending => t(
    'Waiting for the Play Store...',
    'Play Store ની રાહ જોઈએ છીએ...',
    'Play Store की प्रतीक्षा हो रही है...',
  );

  /// Said by the guide when a child taps something that is not open yet. It
  /// never shows a price or a shop to a child.
  String get askAGrownUp => t(
    'Ask a grown-up to open this one.',
    'આ ખોલવા મોટી વ્યક્તિને કહો.',
    'इसे खोलने के लिए किसी बड़े को बुलाएँ।',
  );

  String get lockedLabel => t('Locked', 'બંધ છે', "बंद है");

  String get lookLocked => t(
    'This look comes with the one-time unlock.',
    'આ દેખાવ એક વખતની ચુકવણી સાથે મળે છે.',
    'यह रूप एक बार के भुगतान के साथ मिलता है।',
  );

  // -------------------------------------------------------------------------
  // Catch the fruit
  // -------------------------------------------------------------------------

  String get fruitGameTitle => t('Catch the fruit', 'ફળ પકડો', "फल पकड़ो");

  String get fruitGameBody => t(
    'Tap the falling fruit to catch it and earn bonus stars!',
    'પડતાં ફળને ટેપ કરીને પકડો અને બોનસ સ્ટાર મેળવો!',
    "गिरते फल को पकड़ने और बोनस सितारे अर्जित करने के लिए उस पर टैप करें!",
  );

  String get fruitGameStart => t('Start', 'શરૂ કરો', "शुरू");

  String fruitCaught(int n) => t('$n caught', '$n પકડ્યાં', "$n पकड़ा गया");

  String fruitTimeLeft(int seconds) =>
      t('$seconds s', '$seconds સે', "$seconds सेकंड");

  String fruitGameDone(int n) => t(
    'You caught $n ${n == 1 ? 'fruit' : 'fruits'}!',
    'તમે $n ફળ પકડ્યાં!',
    'आपने $n फल पकड़े!',
  );

  String fruitBonus(int n) => t(
    'You earned $n bonus ${n == 1 ? 'star' : 'stars'}!',
    'તમે $n બોનસ સ્ટાર મેળવ્યા!',
    'आपने $n बोनस स्टार कमाए!',
  );

  String get fruitGameHint => t(
    'Tap the fruit as it falls.',
    'ફળ પડે ત્યારે ટેપ કરો.',
    "फल गिरते ही उसे थपथपाएं।",
  );

  String get fruitLabel => t('Fruit', 'ફળ', "फल");

  // -------------------------------------------------------------------------
  // Play Park and mini games
  // -------------------------------------------------------------------------

  String get playPark => t('Play Park', 'રમત બગીચો', "खेल पार्क");
  String get playParkBody => t(
    'Pick a game and earn bonus stars!',
    'રમત પસંદ કરો અને બોનસ સ્ટાર મેળવો!',
    "कोई खेल चुनें और बोनस स्टार कमाएँ!",
  );
  String get gamesTooltip => t('Games', 'રમતો', "खेल");
  String get gameStart => t('Start', 'શરૂ કરો', "शुरू");
  String get gameFinished =>
      t('Game finished!', 'રમત પૂરી થઈ!', "खेल पूरा हुआ!");
  String get gameYourTurn => t('Your turn!', 'તમારો વારો!', "आपकी बारी!");
  String get gameWatch =>
      t('Watch carefully!', 'ધ્યાનથી જુઓ!', "ध्यान से देखो!");
  String gameRound(int n, int total) =>
      t('Round $n of $total', 'રાઉન્ડ $n / $total', "दौर $n / $total");
  String gameBonus(int n) => t(
    'You earned $n bonus ${n == 1 ? 'star' : 'stars'}!',
    'તમે $n બોનસ સ્ટાર મેળવ્યા!',
    'आपने $n बोनस स्टार कमाए!',
  );
  String gamePairsFound(int n, int total) =>
      t('$n of $total pairs', '$n / $total જોડ', "$total में से $n जोड़े");
  String get gameMatch => t('A match!', 'જોડ મળી!', "जोड़ी मिली!");
  String get gameNoMatch => t(
    'Not a match. Look again!',
    'જોડ નથી મળી. ફરી જુઓ!',
    "जोड़ी नहीं मिली। फिर देखो!",
  );
  String get gameBoardDone =>
      t('Board complete!', 'બોર્ડ પૂરું થયું!', "बोर्ड पूरा!");
  String get gameNextBoard => t('Next board', 'આગળનું બોર્ડ', "अगला बोर्ड");
  String get memoryPairs => t('Memory Pairs', 'યાદશક્તિની જોડ', "स्मृति युग्म");
  String get memoryPairsBody => t(
    'Flip two cards and find the matching pairs.',
    'બે કાર્ડ ફેરવો અને મળતી જોડ શોધો.',
    "दो कार्ड पलटें और मेल खाने वाले जोड़े ढूंढें।",
  );
  String get patternParade =>
      t('Pattern Parade', 'નમૂનાની પરેડ', "पैटर्न परेड");
  String get patternParadeBody => t(
    'Look at the pattern and tap what comes next.',
    'નમૂનો જુઓ અને આગળ શું આવશે તે ટેપ કરો.',
    "पैटर्न को देखें और आगे जो आता है उस पर टैप करें।",
  );
  String get patternQuestion =>
      t('What comes next?', 'આગળ શું આવશે?', "आगे क्या आता है?");
  String get oddOneOut => t('Odd One Out', 'અલગ વસ્તુ', "अलग वस्तु");
  String get oddOneOutBody => t(
    'Tap the one that does not belong.',
    'જે બીજા સાથે મેળ ન ખાય તેને ટેપ કરો.',
    "जो बाकियों से अलग है उसे टैप करें।",
  );
  String get oddOneOutQuestion => t(
    'Which one does not belong?',
    'કઈ વસ્તુ બીજા સાથે મેળ ખાતી નથી?',
    "कौन-सी चीज़ बाकियों से मेल नहीं खाती?",
  );
  String get listenAndFind =>
      t('Listen & Find', 'સાંભળો અને શોધો', "सुनें और ढूंढें");
  String get listenAndFindBody => t(
    'Listen to the word and tap its picture.',
    'શબ્દ સાંભળો અને તેનું ચિત્ર ટેપ કરો.',
    "शब्द सुनें और उसके चित्र पर टैप करें।",
  );
  String get listenAndFindQuestion =>
      t('Find this:', 'આને શોધો:', "इसे ढूँढ़ो:");
  String listenFindSpeak(String word) =>
      t('Find the $word', '$word શોધો', "$word खोजें");
  String get hearAgain => t('Hear it again', 'ફરી સાંભળો', "इसे फिर से सुनें");
  String get bubbleCount => t('Bubble Count', 'પરપોટા ગણો', "बुलबुले गिनो");
  String get bubbleCountBody => t(
    'Pop the bubbles, then say how many.',
    'પરપોટા ફોડો અને પછી કહો કેટલા હતા.',
    "बुलबुले फोड़ें, फिर बताएँ कितने थे।",
  );
  String get bubblePopAll =>
      t('Pop every bubble!', 'બધા પરપોટા ફોડો!', "हर बुलबुले को फोड़ें!");
  String get bubbleHowMany =>
      t('How many did you pop?', 'તમે કેટલા ફોડ્યા?', "आपने कितने फोड़े?");
  String bubblesPopped(int n) => t(
    'You popped $n bubbles!',
    'તમે $n પરપોટા ફોડ્યા!',
    "आपने $n बुलबुले फोड़े!",
  );
  String bubbleNumber(int n) => t('Bubble $n', 'પરપોટો $n', "बुलबुला $n");
  String cardNumber(int n) => t('Card $n', 'કાર્ડ $n', "कार्ड $n");
  String padNumber(int n) => t('Pad $n', 'પેડ $n', "पैड $n");
  String get beatEcho => t('Beat Echo', 'તાલનો પડઘો', "ताल की गूँज");
  String get beatEchoBody => t(
    'Watch the pads light up, then tap them in the same order.',
    'પેડ ઝળકે તે જુઓ, પછી એ જ ક્રમમાં ટેપ કરો.',
    "पैड को जलते हुए देखें, फिर उन्हें उसी क्रम में टैप करें।",
  );
  String get beatEchoWatch =>
      t('Watch the beat...', 'તાલ જુઓ...', "ताल देखो...");
  String get beatEchoYourTurn => t(
    'Now tap it back!',
    'હવે એ જ ક્રમમાં ટેપ કરો!',
    "अब उसी क्रम में टैप करें!",
  );
  String get beatEchoWrong =>
      t('Almost! Watch again.', 'લગભગ! ફરી જુઓ.', "बस थोड़ा और! फिर देखो।");
  String get gamePlay => t('Play', 'રમો', "खेल");
  String gameLocked(int stars) => t(
    'Earn $stars stars to unlock',
    '$stars સ્ટાર મેળવીને ખોલો',
    "अनलॉक करने के लिए $stars सितारे अर्जित करें",
  );

  // -------------------------------------------------------------------------
  // Milo's Market (money and adding)
  // -------------------------------------------------------------------------

  String get marketTitle => t("Milo's Market", 'મિલોની બજાર', "मिलो का बाज़ार");
  String get marketBody => t(
    'Pay the exact price with coins and notes. Tap one to add it, and tap it '
        'again to take it back.',
    'સિક્કા અને નોટથી બરાબર કિંમત ચૂકવો. ઉમેરવા ટેપ કરો, પાછું લેવા ફરી ટેપ કરો.',
    "सिक्कों और नोटों से ठीक कीमत चुकाएँ। जोड़ने के लिए टैप करें, वापस लेने के लिए फिर टैप करें।",
  );
  String marketPayFor(String item, int price) => t(
    'Pay ₹$price for the $item.',
    '$item માટે ₹$price ચૂકવો.',
    "$item के लिए ₹$price चुकाएँ।",
  );
  String marketPaidOf(int paid, int price) => t(
    'Paid ₹$paid of ₹$price',
    '₹$price માંથી ₹$paid ચૂકવ્યા',
    "₹$price में से ₹$paid चुकाए",
  );
  String marketThankYou(int price) => t(
    'Thank you! ₹$price is just right.',
    'આભાર! ₹$price બરાબર છે.',
    "धन्यवाद! ₹$price बिलकुल सही है।",
  );
  String get marketTooMuch => t(
    'That is too much. Tap a coin to take it back.',
    'એ તો વધારે થઈ ગયું. પાછું લેવા સિક્કા પર ટેપ કરો.',
    "यह ज़्यादा हो गया। वापस लेने के लिए सिक्के पर टैप करें।",
  );
  String marketHint(String coins) =>
      t('Try $coins.', '$coins અજમાવો.', "$coins आज़माएँ।");
  String marketCoin(int value) => t('₹$value', '₹$value', '₹$value');
  String marketCoinLabel(int value) =>
      t('₹$value coin', '₹$value નો સિક્કો', '₹$value का सिक्का');
  String marketTakeBack(int value) =>
      t('Take back ₹$value', '₹$value પાછા લો', '₹$value वापस लें');

  /// The thing Milo is buying. Kept here so every word is in one place.
  String marketItem(String key) => switch (key) {
    'carrot' => t('carrot', 'ગાજર', "गाजर"),
    'apple' => t('apple', 'સેબ', "सेब"),
    'sweet' => t('sweet', 'મીઠાઈ', "मिठाई"),
    'banana' => t('banana', 'કેળું', "केला"),
    'milk' => t('milk', 'દૂધ', "दूध"),
    'tomato' => t('tomato', 'ટામેટું', "टमाटर"),
    'potato' => t('potato', 'બટાકું', "आलू"),
    'kite' => t('kite string', 'પતંગની દોરી', "पतंग की डोर"),
    'bread' => t('bread', 'બ્રેડ', "ब्रेड"),
    'mango' => t('mango', 'કેરી', "आम"),
    'diya' => t('diya', 'દીવો', "दीया"),
    'colours' => t('colour box', 'રંગનું ખોખું', "रंग का डिब्बा"),
    'bat' => t('bat', 'બેટ', "बल्ला"),
    'ball' => t('ball', 'દડો', "गेंद"),
    _ => t('thing', 'વસ્તુ', "चीज़"),
  };

  // -------------------------------------------------------------------------
  // Flag Match (countries and their flags)
  // -------------------------------------------------------------------------

  String get flagMatchTitle => t('Flag Match', 'ધ્વજની જોડ', "झंडा मिलाएँ");
  String get flagMatchBody => t(
    'Look at the flag and tap the country it belongs to.',
    'ધ્વજ જુઓ અને તે કયા દેશનો છે તે ટેપ કરો.',
    "झंडा देखें और बताएँ वह किस देश का है।",
  );
  String get flagMatchQuestion => t(
    'Which country does this flag belong to?',
    'આ ધ્વજ કયા દેશનો છે?',
    "यह झंडा किस देश का है?",
  );
  String flagMatchRight(String country) => t(
    'Yes! This is the flag of $country.',
    'હા! આ $country નો ધ્વજ છે.',
    "हाँ! यह $country का झंडा है।",
  );
  String get flagMatchWrong => t(
    'Not this one. Look at the colours and try again.',
    'આ નહીં. રંગો જુઓ અને ફરી પ્રયત્ન કરો.',
    "यह नहीं। रंग देखें और फिर कोशिश करें।",
  );
  String flagMatchHint(String letter) => t(
    'Its name starts with $letter.',
    'તેનું નામ $letter થી શરૂ થાય છે.',
    "इसका नाम $letter से शुरू होता है।",
  );
  String get flagMatchNext => t('Next flag', 'આગળનો ધ્વજ', "अगला झंडा");
  String get flagMatchFlagLabel => t('Flag', 'ધ્વજ', "झंडा");

  /// The country's name in the app language. The ids match `lib/data/flags.dart`.
  String flagCountryName(String id) => switch (id) {
    'india' => t('India', 'ભારત', "भारत"),
    'france' => t('France', 'ફ્રાન્સ', "फ़्रांस"),
    'italy' => t('Italy', 'ઇટાલી', "इटली"),
    'germany' => t('Germany', 'જર્મની', "जर्मनी"),
    'japan' => t('Japan', 'જાપાન', "जापान"),
    'bangladesh' => t('Bangladesh', 'બાંગ્લાદેશ', "बांग्लादेश"),
    'indonesia' => t('Indonesia', 'ઇન્ડોનેશિયા', "इंडोनेशिया"),
    'poland' => t('Poland', 'પોલેન્ડ', "पोलैंड"),
    'netherlands' => t('Netherlands', 'નેધરલેન્ડ', "नीदरलैंड"),
    'ireland' => t('Ireland', 'આયર્લેન્ડ', "आयरलैंड"),
    'nigeria' => t('Nigeria', 'નાઇજીરિયા', "नाइजीरिया"),
    'ghana' => t('Ghana', 'ઘાના', "घाना"),
    _ => t('Country', 'દેશ', "देश"),
  };

  // -------------------------------------------------------------------------
  // Sorting Baskets (categories)
  // -------------------------------------------------------------------------

  String get sortingTitle =>
      t('Sorting Baskets', 'ગોઠવણીની ટોપલીઓ', "छँटाई की टोकरियाँ");
  String get sortingBody => t(
    'Put each thing in the right basket. Tap a basket to choose it.',
    'દરેક વસ્તુ યોગ્ય ટોપલીમાં મૂકો. પસંદ કરવા ટોપલી પર ટેપ કરો.',
    "हर चीज़ को सही टोकरी में रखें। चुनने के लिए टोकरी पर टैप करें।",
  );
  String get sortingQuestion =>
      t('Where does this go?', 'આ ક્યાં જાય?', "यह कहाँ जाता है?");
  String sortingPrompt(String item) =>
      t('Where does the $item go?', '$item ક્યાં જાય?', "$item कहाँ जाता है?");
  String sortingRight(String item, String basket) => t(
    'Yes! The $item belongs with the $basket.',
    'હા! $item $basket માં જાય છે.',
    "हाँ! $item $basket में जाता है।",
  );
  String get sortingWrong => t(
    'Not this basket. Try the other one.',
    'આ ટોપલી નહીં. બીજી ટોપલી અજમાવો.',
    "यह टोकरी नहीं। दूसरी टोकरी आज़माएँ।",
  );
  String get sortingNextRound => t('Next round', 'આગળનો રાઉન્ડ', "अगला दौर");
  String get sortingFinish =>
      t('See my stars', 'મારા સ્ટાર જુઓ', "मेरे सितारे देखें");

  /// The basket names. The ids match `lib/data/sorting.dart`.
  String sortingBasketName(String id) => switch (id) {
    'fruit' => t('fruit', 'ફળ', "फल"),
    'animals' => t('animals', 'પ્રાણીઓ', "जानवर"),
    'vehicles' => t('vehicles', 'વાહનો', "वाहन"),
    'toys' => t('toys', 'રમકડાં', "खिलौने"),
    'food' => t('food', 'ખોરાક', "खाना"),
    'drinks' => t('drinks', 'પીણાં', "पेय"),
    'landAnimals' => t('land animals', 'જમીનના પ્રાણીઓ', "ज़मीन के जानवर"),
    'seaAnimals' => t('sea animals', 'દરિયાઈ પ્રાણીઓ', "समुद्री जानवर"),
    'plants' => t('plants', 'છોડ', "पौधे"),
    'birds' => t('birds', 'પક્ષીઓ', "पक्षी"),
    'mammals' => t('mammals', 'સસ્તન પ્રાણીઓ', "स्तनधारी"),
    'livingThings' => t('living things', 'જીવંત વસ્તુઓ', "जीवित चीज़ें"),
    'nonLivingThings' => t(
      'non-living things',
      'નિર્જીવ વસ્તુઓ',
      "निर्जीव चीज़ें",
    ),
    'flying' => t('things that fly', 'ઉડતી વસ્તુઓ', "उड़ने वाली चीज़ें"),
    'swimming' => t('things that swim', 'તરતી વસ્તુઓ', "तैरने वाली चीज़ें"),
    _ => t('basket', 'ટોપલી', "टोकरी"),
  };

  /// The thing being sorted. The ids match `lib/data/sorting.dart`.
  String sortingItemName(String id) => switch (id) {
    'apple' => t('apple', 'સેબ', "सेब"),
    'banana' => t('banana', 'કેળું', "केला"),
    'grapes' => t('grapes', 'દ્રાક્ષ', "अंगूर"),
    'dog' => t('dog', 'કૂતરો', "कुत्ता"),
    'cat' => t('cat', 'બિલાડી', "बिल्ली"),
    'car' => t('car', 'કાર', "कार"),
    'bus' => t('bus', 'બસ', "बस"),
    'train' => t('train', 'ટ્રેન', "ट्रेन"),
    'ball' => t('ball', 'દડો', "गेंद"),
    'teddy' => t('teddy', 'ટેડી', "टेडी"),
    'kite' => t('kite', 'પતંગ', "पतंग"),
    'bread' => t('bread', 'બ્રેડ', "ब्रेड"),
    'milk' => t('milk', 'દૂધ', "दूध"),
    'water' => t('water', 'પાણી', "पानी"),
    'juice' => t('juice', 'રસ', "रस"),
    'lion' => t('lion', 'સિંહ', "शेर"),
    'elephant' => t('elephant', 'હાથી', "हाथी"),
    'fish' => t('fish', 'માછલી', "मछली"),
    'octopus' => t('octopus', 'ઓક્ટોપસ', "ऑक्टोपस"),
    'whale' => t('whale', 'વ્હેલ', "व्हेल"),
    'tree' => t('tree', 'વૃક્ષ', "पेड़"),
    'flower' => t('flower', 'ફૂલ', "फूल"),
    'bird' => t('bird', 'પક્ષી', "पक्षी"),
    'owl' => t('owl', 'ઘુવડ', "उल्लू"),
    'parrot' => t('parrot', 'પોપટ', "तोता"),
    'cow' => t('cow', 'ગાય', "गाय"),
    'rock' => t('rock', 'પથ્થર', "पत्थर"),
    'chair' => t('chair', 'ખુરશી', "कुर्सी"),
    'cloud' => t('cloud', 'વાદળ', "बादल"),
    'butterfly' => t('butterfly', 'તિતલી', "तितली"),
    'plane' => t('plane', 'વિમાન', "हवाई जहाज़"),
    _ => t('thing', 'વસ્તુ', "चीज़"),
  };

  // -------------------------------------------------------------------------
  // Rhyme Time (English ending sounds)
  // -------------------------------------------------------------------------

  String get rhymeTimeTitle =>
      t('Rhyme Time', 'તુકબંધીનો સમય', "तुकबंदी का समय");
  String get rhymeTimeBody => t(
    'Listen to the word, then tap the word that rhymes with it.',
    'શબ્દ સાંભળો, પછી તેની સાથે તુક મળતો શબ્દ ટેપ કરો.',
    "शब्द सुनें, फिर उससे मिलती तुक वाला शब्द टैप करें।",
  );
  String rhymeTimeQuestion(String word) => t(
    'Which word rhymes with $word?',
    '$word સાથે કયો શબ્દ તુક મળે છે?',
    "$word से कौन-सा शब्द तुक मिलाता है?",
  );

  // -------------------------------------------------------------------------
  // Badges
  // -------------------------------------------------------------------------

  String get badgesTitle => t('Badges', 'બેજ', "बैज");
  String badgeTitle(String id) => switch (id) {
    'streak3' => t('3 in a row', 'સળંગ ૩', "लगातार 3"),
    'stars10' => t('10 stars', '૧૦ સ્ટાર', "10 सितारे"),
    'maths' => t('Maths champ', 'ગણિત ચેમ્પિયન', "गणित चैंपियन"),
    'reader' => t('Reader', 'વાચક', "पाठक"),
    'explorer' => t('Explorer', 'શોધક', "खोजी"),
    'stars100' => t('100 stars', '૧૦૦ સ્ટાર', "100 सितारे"),
    _ => t('Badge', 'બેજ', "बैज"),
  };

  // -------------------------------------------------------------------------
  // Outfits
  // -------------------------------------------------------------------------

  String get outfitsTitle =>
      t("Milo's outfits", 'મિલોના કપડાં', "मिलो के पहनावे");

  String get outfitsBody => t(
    'Earn stars to unlock outfits for Milo. Nothing is ever bought.',
    'મિલો માટે કપડાં ખોલવા સ્ટાર મેળવો. કંઈ પણ ખરીદવાનું નથી.',
    "मिलो के लिए पोशाक अनलॉक करने के लिए सितारे कमाएँ। कुछ भी खरीदा नहीं जाता।",
  );

  String outfitName(MiloOutfit outfit) => switch (outfit) {
    MiloOutfit.none => t('No outfit', 'કોઈ કપડાં નહીં', "कोई पोशाक नहीं"),
    MiloOutfit.cap => t('Red cap', 'લાલ ટોપી', "लाल टोपी"),
    MiloOutfit.scarf => t('Green scarf', 'લીલો સ્કાર્ફ', "हरा मफ़लर"),
    MiloOutfit.crown => t('Golden crown', 'સોનેરી મુગટ', "सोने का मुकुट"),
    MiloOutfit.glasses => t('Smart glasses', 'ચશ્માં', "चश्मा"),
    MiloOutfit.bowTie => t('Red bow tie', 'લાલ બો ટાઈ', "लाल बो टाई"),
    MiloOutfit.partyHat => t('Party hat', 'પાર્ટી ટોપી', "पार्टी टोपी"),
  };

  String get outfitWearing => t('Wearing', 'પહેરેલું', "पहना हुआ");

  String get outfitWear => t('Wear', 'પહેરો', "पहनो");

  String get playWithMilo =>
      t('Play with $guide', '$guide સાથે રમો', "$guide के साथ खेलें");

  // -------------------------------------------------------------------------
  // Parent gate and grown-ups area
  // -------------------------------------------------------------------------

  String get gateTitle =>
      t('Grown-ups only', 'ફક્ત મોટા લોકો માટે', "केवल वयस्क");
  String get gatePrompt => t(
    'Please answer this to keep little ones out:',
    'નાના બાળકોને બહાર રાખવા માટે આનો જવાબ આપો:',
    "छोटे बच्चों को बाहर रखने के लिए कृपया इसका उत्तर दें:",
  );

  String gateQuestion(int a, int b) =>
      t('What is $a × $b?', '$a × $b = કેટલા?', "$a × $b क्या है?");

  String get gateWrong => t(
    'That is not right. Please try again.',
    'એ સાચું નથી. ફરી પ્રયત્ન કરો.',
    "यह सही नहीं है। कृपया फिर से प्रयास करें।",
  );

  String get parentTitle =>
      t('Progress and settings', 'પ્રગતિ અને સેટિંગ્સ', "प्रगति और सेटिंग्स");
  String get todaysPlayTime =>
      t("Today's play time", 'આજનો રમવાનો સમય', "आज के खेल का समय");
  String get noLimitSet => t(
    'No daily limit set.',
    'કોઈ દૈનિક મર્યાદા નથી.',
    "कोई दैनिक सीमा नहीं।",
  );
  String get timeUsedUp => t(
    "Today's time is used up.",
    'આજનો સમય પૂરો થઈ ગયો છે.',
    "आज का समय समाप्त हो चुका है।",
  );
  String get dailyTimeLimit =>
      t('Daily time limit', 'દૈનિક સમય મર્યાદા', "दैनिक समय सीमा");
  String get off => t('Off', 'બંધ', "बंद");
  String get addTenMinutes => t(
    'Add 10 minutes for today',
    'આજ માટે 10 મિનિટ ઉમેરો',
    "आज के लिए 10 मिनट जोड़ें",
  );
  String get lastSevenDays => t('Last 7 days', 'છેલ્લા 7 દિવસ', "पिछले 7 दिन");
  String get minutesEachDay => t(
    'Minutes played each day',
    'દરરોજ રમેલી મિનિટ',
    "प्रत्येक दिन खेले जाने वाले मिनट",
  );
  String get weeklyReport => t('This week', 'આ અઠવાડિયું', "इस सप्ताह");
  String get weeklyReportBody => t(
    'Stars and questions answered over the last seven days.',
    'છેલ્લા સાત દિવસમાં મળેલા સ્ટાર અને જવાબ આપેલા પ્રશ્નો.',
    "पिछले सात दिनों में सितारे और सवालों के जवाब।",
  );
  String get weeklyStars => t('Stars', 'સ્ટાર', "सितारे");
  String get weeklyAnswered => t('Questions', 'પ્રશ્નો', "प्रश्न");
  String get weeklyDaysPlayed => t('Days played', 'રમ્યાના દિવસ', "दिन खेले");
  String weeklyStarsValue(int n) => t('$n stars', '$n સ્ટાર', "$n सितारे");
  String weeklyAnsweredValue(int n) => t('$n answered', '$n જવાબ', "$n उत्तर");
  String weeklyDaysValue(int n) => t('$n of 7', '7 માંથી $n', "7 में से $n");
  String get weeklyNoData => t(
    'Nothing yet this week. Every little bit counts!',
    'આ અઠવાડિયે હજી કંઈ નથી. થોડું થોડું પણ મહત્વનું છે!',
    "इस सप्ताह अभी तक कुछ भी नहीं। हर छोटा सा अंश मायने रखता है!",
  );
  String get subjectsPractised =>
      t('Subjects practised', 'અભ્યાસ કરેલા વિષયો', "अभ्यास किए विषय");
  String get notPlayedYet =>
      t('Not played yet', 'હજી રમ્યું નથી', "अभी तक नहीं खेला गया");
  String get needsPractice =>
      t('Needs practice', 'વધુ અભ્યાસ જોઈએ', "अभ्यास की जरूरत है");
  String get noTricky => t(
    'No tricky questions yet',
    'હજી કોઈ અઘરા પ્રશ્નો નથી',
    "अभी तक कोई पेचीदा सवाल नहीं है",
  );
  String get keepPlaying => t(
    'Keep playing and tricky topics will show up here.',
    'રમતા રહો, અઘરા વિષયો અહીં દેખાશે.',
    "खेलते रहें और पेचीदा विषय यहां दिखाई देंगे।",
  );
  String get settings => t('Settings', 'સેટિંગ્સ', "सेटिंग्स");
  String get tabProgress => t('Progress', 'પ્રગતિ', "प्रगति");
  String get soundAndVoice =>
      t('Sound and voice', 'અવાજ અને વાણી', "ध्वनि और आवाज़");
  String get lookAndFeel =>
      t('Look and feel', 'દેખાવ અને અનુભવ', "रूप और अहसास");
  String get textSizeBody => t(
    'Make the words bigger for young eyes.',
    'નાની આંખો માટે શબ્દો મોટા કરો.',
    "छोटी आँखों के लिए शब्द बड़े करें।",
  );

  String get soundEffects => t('Sound effects', 'ધ્વનિ અસરો', "ध्वनि प्रभाव");
  String get soundEffectsBody => t(
    'Short sounds for right and wrong answers.',
    'સાચા અને ખોટા જવાબ માટે ટૂંકા અવાજ.',
    "सही और गलत उत्तरों के लिए संक्षिप्त ध्वनियाँ।",
  );
  String get tryIt => t('Try it', 'અજમાવો', "इसे अजमाएं");
  String get vibration => t('Vibration', 'કંપન', "कंपन");
  String get vibrationBody => t(
    'A gentle buzz when an answer is right.',
    'જવાબ સાચો હોય ત્યારે હળવું કંપન.',
    "सही उत्तर पर हल्का कंपन।",
  );
  String get spokenQuestions =>
      t('Spoken questions', 'પ્રશ્નો બોલાય', "बोले गए प्रश्न");
  String get spokenQuestionsBody => t(
    'Every question and answer is read aloud.',
    'દરેક પ્રશ્ન અને જવાબ મોટેથી બોલાય છે.',
    "प्रत्येक प्रश्न और उत्तर को ज़ोर से पढ़ा जाता है।",
  );
  String get slowerVoice => t('Slower voice', 'ધીમો અવાજ', "धीमी आवाज़");
  String get slowerVoiceBody => t(
    '$guide and friends speak more slowly.',
    '$guide અને મિત્રો ધીમેથી બોલે છે.',
    '$guide और दोस्त धीरे-धीरे बोलते हैं।',
  );

  // -------------------------------------------------------------------------
  // The grown-up's own voice recordings
  // -------------------------------------------------------------------------

  String get yourVoice => t('Your voice', 'તમારો અવાજ', "आपकी आवाज़");
  String get yourVoiceBody => t(
    'Record short lines in your own voice. $guide plays your recording instead '
        "of the phone's voice. Leave a line empty to hear the phone again.",
    'તમારા પોતાના અવાજમાં ટૂંકી લીટીઓ રેકોર્ડ કરો. $guide ફોનના અવાજને બદલે તમારું '
        'રેકોર્ડિંગ વગાડશે. ખાલી રાખેલી લીટી માટે ફોનનો અવાજ ફરી વપરાશે.',
    'अपनी आवाज़ में छोटी पंक्तियाँ रिकॉर्ड करें। $guide फ़ोन की आवाज़ की जगह आपकी रिकॉर्डिंग सुनाएँगे। खाली छोड़ी पंक्ति के लिए फ़ोन की आवाज़ फिर चलेगी।',
  );
  String get voiceClipGreeting => t('Hello', 'નમસ્તે', "नमस्ते");
  String get voiceClipCorrect => t('Right answer', 'સાચો જવાબ', "सही जवाब");
  String get voiceClipTryAgain => t('Try again', 'ફરી પ્રયત્ન', "फिर कोशिश");
  String get voiceClipWellDone =>
      t('Session finished', 'સત્ર પૂરું', "सत्र पूरा");

  /// The row name for one recordable line.
  String voiceClipTitle(String id) => switch (id) {
    'greeting' => voiceClipGreeting,
    'correct' => voiceClipCorrect,
    'try_again' => voiceClipTryAgain,
    'well_done' => voiceClipWellDone,
    _ => yourVoice,
  };

  /// The exact words to say for one line. It matches what the phone would say,
  /// so a recording and the fallback always mean the same thing.
  String voiceClipLine(String id) => switch (id) {
    'greeting' => greeting,
    'correct' => brilliant,
    'try_again' => tryAgain,
    'well_done' => t('You did it!', 'તમે કરી લીધું!', "आपने कर लिया!"),
    _ => greeting,
  };

  String get voiceClipRecord => t('Record', 'રેકોર્ડ કરો', "रिकॉर्ड करें");
  String get voiceClipRecordAgain =>
      t('Record again', 'ફરી રેકોર્ડ કરો', "फिर रिकॉर्ड करें");
  String get voiceClipStop => t('Stop', 'બંધ કરો', "रोकें");
  String get voiceClipPlay => t('Play', 'વગાડો', "सुनें");
  String get voiceClipDelete => t('Delete', 'ભૂંસો', "हटाएँ");
  String get voiceClipRecorded => t('Your voice', 'તમારો અવાજ', "आपकी आवाज़");
  String get voiceClipPhoneVoice =>
      t('Phone voice', 'ફોનનો અવાજ', "फ़ोन की आवाज़");
  String get voiceClipRecording => t(
    'Recording… tap Stop when you are done.',
    'રેકોર્ડ થઈ રહ્યું છે… પૂરું થાય ત્યારે બંધ કરો દબાવો.',
    "रिकॉर्ड हो रहा है… पूरा होने पर रोकें दबाएँ।",
  );
  String get voiceClipHint =>
      t('Up to 8 seconds.', '8 સેકન્ડ સુધી.', "8 सेकंड तक।");
  String get voiceClipSay => t('Say:', 'બોલો:', "कहें:");
  String get voiceClipSaving =>
      t('Saving…', 'સાચવી રહ્યું છે…', "सहेजा जा रहा है…");
  String get voiceClipDialogTitle => t(
    'Record your voice',
    'તમારો અવાજ રેકોર્ડ કરો',
    "अपनी आवाज़ रिकॉर्ड करें",
  );
  String get voiceClipSaved => t(
    'Saved. $guide will use your voice.',
    'સાચવ્યું. $guide તમારો અવાજ વાપરશે.',
    'सहेजा गया। $guide आपकी आवाज़ इस्तेमाल करेंगे।',
  );
  String get voiceClipDeleted => t(
    "Deleted. $guide will use the phone's voice.",
    'ભૂંસ્યું. $guide ફોનનો અવાજ વાપરશે.',
    'साफ़ किया गया। $guide फ़ोन की आवाज़ इस्तेमाल करेंगे।',
  );
  String get voiceClipMicDenied => t(
    'The microphone is not allowed. Allow it in the phone settings, then try '
        'again.',
    'માઇક્રોફોનની પરવાનગી નથી. ફોનની સેટિંગ્સમાં પરવાનગી આપો, પછી ફરી પ્રયત્ન '
        'કરો.',
    "माइक्रोफ़ोन की अनुमति नहीं है। फ़ोन की सेटिंग्स में अनुमति दें, फिर कोशिश करें।",
  );
  String get voiceClipTooShort => t(
    'That was very short. Hold the phone close and say the whole line.',
    'એ ખૂબ ટૂંકું હતું. ફોન નજીક રાખો અને આખી લીટી બોલો.',
    "वह बहुत छोटा था। फ़ोन पास रखें और पूरी पंक्ति बोलें।",
  );
  String get voiceClipFailed => t(
    'That did not record. Please try again.',
    'રેકોર્ડ થયું નહીં. ફરી પ્રયત્ન કરો.',
    "रिकॉर्ड नहीं हुआ। कृपया फिर कोशिश करें।",
  );

  /// Spoken after the grown-up's "well done" recording, so the child still
  /// hears how many stars the session earned.
  String starsEarnedSpeech(int stars) => t(
    'You got $stars stars!',
    'તમને $stars સ્ટાર મળ્યા!',
    "आपको $stars सितारे मिले!",
  );

  String get calmAnimations =>
      t('Calm animations', 'શાંત એનિમેશન', "शांत एनिमेशन");
  String get calmAnimationsBody => t(
    'The background stays still for less movement.',
    'પૃષ્ઠભૂમિ હલતી નથી, જેથી ઓછી હલચલ થાય.',
    "कम हलचल के लिए पृष्ठभूमि स्थिर रहती है।",
  );
  String get calmMode => t('Calm mode', 'શાંત મોડ', "शांत अवस्था");
  String get calmModeBody => t(
    'A quieter app: slower voice, still background, no sounds or buzzes and '
        'no big celebration. The learning stays the same.',
    'શાંત એપ: ધીમો અવાજ, સ્થિર પૃષ્ઠભૂમિ, અવાજ કે કંપન નહીં અને મોટો '
        'ઉજવણી સંદેશ નહીં. શીખવાનું એવું જ રહે છે.',
    "एक शांत ऐप: धीमी आवाज़, स्थिर पृष्ठभूमि, कोई आवाज़ या गुंजन नहीं और कोई बड़ा उत्सव नहीं। सीखना वही रहता है।",
  );
  String get calmModeOn => t(
    'Calm mode is on, so sound, vibration and motion stay quiet.',
    'શાંત મોડ ચાલુ છે, તેથી અવાજ, કંપન અને હલચલ શાંત રહે છે.',
    "शांत मोड चालू है, इसलिए ध्वनि, कंपन और गति शांत रहें।",
  );
  String get textSize => t('Text size', 'લખાણનું આકાર', "टेक्स्ट का साइज़");
  String get textNormal => t('Normal', 'સામાન્ય', "सामान्य");
  String get textLarge => t('Large', 'મોટું', "बड़ा");
  String get textLargest => t('Extra large', 'ખૂબ મોટું', "एक्स्ट्रा लार्ज");
  String get highLegibility =>
      t('Roomier letters', 'અક્ષરોમાં વધુ જગ્યા', "चौड़े अक्षर");
  String get highLegibilityBody => t(
    'Wider spaces between letters and words, and taller lines. This helps '
        'some children read more easily. The phone keeps its own font, so '
        'Gujarati looks the same.',
    'અક્ષરો અને શબ્દો વચ્ચે વધુ જગ્યા અને લીટીઓ વચ્ચે વધુ અંતર. આ કેટલાક '
        'બાળકોને વાંચવામાં મદદ કરે છે. ફોનનો પોતાનો ફોન્ટ રહે છે, જેથી '
        'ગુજરાતી એવું જ દેખાય.',
    "अक्षरों और शब्दों के बीच अधिक रिक्त स्थान और लम्बी रेखाएँ। इससे कुछ बच्चों को अधिक आसानी से पढ़ने में मदद मिलती है। फ़ोन अपना स्वयं का फ़ॉन्ट रखता है, इसलिए गुजराती वही दिखता है।",
  );
  String get resetSection =>
      t('Start again', 'ફરી શરૂ કરો', "फिर से शुरू करें");
  String get about => t('About', 'વિશે', "के बारे में");
  String get aboutBody => t(
    '$appTitle is made for children aged 3 to 9. It works fully '
        'offline, with no ads, no accounts and no tracking.',
    '$appTitle 3 થી 9 વર્ષના બાળકો માટે બનાવી છે. તે સંપૂર્ણ '
        'ઑફલાઇન ચાલે છે, જાહેરાત નથી, એકાઉન્ટ નથી અને ટ્રેકિંગ નથી.',
    '$appTitle 3 से 9 वर्ष की आयु के बच्चों के लिए बनाया गया है। यह पूरी तरह से ऑफ़लाइन काम करता है, जिसमें कोई विज्ञापन नहीं, कोई खाता नहीं और कोई ट्रैकिंग नहीं है।',
  );
  String get versionLine => t(
    'Version 1.0 • Made with love for little learners',
    'આવૃત્તિ 1.0 • નાના શીખનારાઓ માટે પ્રેમથી બનાવેલું',
    "संस्करण 1.0 • छोटे शिक्षार्थियों के लिए प्यार से बनाया गया",
  );
  String get clearStars =>
      t('Clear all stars', 'બધા સ્ટાર ભૂંસો', "सभी सितारे साफ़ करें");
  String get clearHistory => t(
    'Clear learning history',
    'શીખવાનો ઇતિહાસ ભૂંસો',
    "सीखने का इतिहास साफ़ करें",
  );
  String get clearStarsTitle =>
      t('Clear all stars?', 'બધા સ્ટાર ભૂંસવા?', "सभी सितारे साफ़ करें?");
  String get clearStarsBody => t(
    'Every subject will start again from zero.',
    'દરેક વિષય ફરીથી શૂન્યથી શરૂ થશે.',
    "हर विषय फिर से शून्य से शुरू होगा।",
  );
  String get clearHistoryTitle => t(
    'Clear learning history?',
    'શીખવાનો ઇતિહાસ ભૂંસવો?',
    "सीखने का इतिहास साफ़ करें?",
  );
  String get clearHistoryBody => t(
    'Play time, sessions, tricky questions and finished poems and stories '
        'will be cleared. Stars are kept.',
    'રમવાનો સમય, સેશન, અઘરા પ્રશ્નો અને પૂરી કરેલી કવિતા-વાર્તાઓ ભૂંસાશે. '
        'સ્ટાર રહેશે.',
    "खेल का समय, सत्र, मुश्किल प्रश्न और पूरी की गई कविताएँ और कहानियाँ साफ़ कर दी जाएँगी। सितारे बने रहेंगे।",
  );
  String get clearAction => t('Clear', 'ભૂંસો', "साफ़ करें");
  String get backupSection => t('Backup', 'બેકઅપ', "बैकअप");
  String get backupBody => t(
    'Save a copy of the stars, ticks and settings to this phone, or bring '
        'them back from a copy. The file never leaves the phone.',
    'સ્ટાર, ટિક અને સેટિંગની નકલ આ ફોનમાં સાચવો, અથવા નકલમાંથી પાછા લાવો. '
        'ફાઇલ ફોનની બહાર જતી નથી.',
    "सितारों, टिकों और सेटिंग्स की एक प्रति इस फ़ोन में सहेजें, या उन्हें एक प्रति से वापस लाएँ। फ़ाइल कभी भी फ़ोन से बाहर नहीं जाती।",
  );
  String get backupSave => t('Save a backup', 'બેકઅપ સાચવો', "बैकअप सहेजें");
  String get backupRestore =>
      t('Restore a backup', 'બેકઅપ પાછું લાવો', "बैकअप पुनर्स्थापित करें");
  String get backupSavedTitle =>
      t('Backup saved', 'બેકઅપ સાચવ્યું', "बैकअप सहेजा गया");
  String backupSavedBody(String path) => t(
    'A copy is now in the app folder:\n$path',
    'નકલ હવે એપ ફોલ્ડરમાં છે:\n$path',
    "एक प्रति अब ऐप फ़ोल्डर में है:\n$path",
  );
  String get backupRestoredTitle =>
      t('Backup restored', 'બેકઅપ પાછું આવ્યું', "बैकअप पुनर्स्थापित किया गया");
  String backupRestoredBody(int n) => t(
    'The saved stars, ticks and settings are back ($n items).',
    'સાચવેલા સ્ટાર, ટિક અને સેટિંગ પાછા આવ્યા ($n વસ્તુઓ).',
    "सहेजे गए सितारे, टिक और सेटिंग्स वापस आ गए हैं ($n चीज़ें)।",
  );
  String get backupMissingTitle =>
      t('No backup found', 'બેકઅપ મળ્યું નથી', "कोई बैकअप नहीं मिला");
  String get backupMissingBody => t(
    'Save a backup first, then try again.',
    'પહેલા બેકઅપ સાચવો, પછી ફરી પ્રયાસ કરો.',
    "पहले बैकअप सहेजें, फिर पुनः प्रयास करें।",
  );
  String get backupInvalidTitle => t(
    'That file is not a backup',
    'એ ફાઇલ બેકઅપ નથી',
    "वह फ़ाइल बैकअप नहीं है",
  );
  String get backupInvalidBody => t(
    'Nothing was changed. Pick a Milo progress file.',
    'કંઈ બદલાયું નથી. મિલોની પ્રોગ્રેસ ફાઇલ પસંદ કરો.',
    "कुछ भी नहीं बदला गया। मिलो की प्रगति फ़ाइल चुनें।",
  );
  String get backupFailedTitle =>
      t('That did not work', 'એ થયું નહીં', "वह काम नहीं आया");
  String get backupFailedBody => t(
    'The phone could not read or write the file. Nothing was changed.',
    'ફોન ફાઇલ વાંચી કે લખી શક્યો નહીં. કંઈ બદલાયું નથી.',
    "फ़ोन फ़ाइल को पढ़ या लिख नहीं सका। कुछ भी नहीं बदला गया।",
  );
  String get backupRestoreTitle => t(
    'Restore this backup?',
    'આ બેકઅપ પાછું લાવવું?',
    "इस बैकअप को पुनर्स्थापित करें?",
  );
  String get backupRestoreBody => t(
    'Stars, ticks and settings on this phone will be replaced by the copy.',
    'આ ફોનના સ્ટાર, ટિક અને સેટિંગ નકલથી બદલાશે.',
    "इस फ़ोन पर सितारे, टिक और सेटिंग्स को कॉपी द्वारा बदल दिया जाएगा।",
  );
  String get backupRestoreAction =>
      t('Restore', 'પાછું લાવો', "पुनर्स्थापित करें");
  String get offlineNote => t(
    'This app works fully offline. There are no ads, no accounts, and no data leaves the phone.',
    'આ એપ સંપૂર્ણ ઑફલાઇન કામ કરે છે. જાહેરાત નથી, એકાઉન્ટ નથી, અને ફોનની બહાર કોઈ માહિતી જતી નથી.',
    "यह ऐप पूरी तरह से ऑफलाइन काम करता है। कोई विज्ञापन नहीं है, कोई खाता नहीं है, और कोई डेटा फ़ोन से बाहर नहीं जाता है।",
  );

  String minutes(int n) => t('$n min', '$n મિનિટ', "$n मिनट");
  String get lessThanMinute =>
      t('less than a minute', 'એક મિનિટથી ઓછું', "एक मिनट से भी कम");

  String usedOfLimit(String used, String limit) => t(
    '$used of $limit used',
    '$limit માંથી $used વપરાયું',
    "$limit में से $used उपयोग हुआ",
  );

  String includesExtra(int minutes) => t(
    ' (includes $minutes min extra)',
    ' ($minutes મિનિટ વધારાની સાથે)',
    " ($minutes मिनट अतिरिक्त सहित)",
  );

  String sessionsCount(int n) =>
      t('$n ${n == 1 ? 'session' : 'sessions'}', '$n સેશન', '$n सत्र');

  String get funStats => t('Play and rewards', 'રમત અને ઇનામ', "खेल और इनाम");
  String get bestStreakLabel =>
      t('Best streak', 'સૌથી લાંબી શ્રેણી', "सबसे लंबी लय");
  String bestStreakValue(int n) => t('$n in a row', '$n સળંગ', "$n लगातार");
  String taughtGuideCount(int n) =>
      t('$n taught to $guide', '$guideને $n શીખવ્યું', "$guide को $n सिखाया");
  String gamesPlayedCount(int n) =>
      t('$n ${n == 1 ? 'game' : 'games'}', '$n રમત', '$n खेल');
  String bonusStarCount(int n) =>
      t('$n bonus stars', '$n બોનસ સ્ટાર', "$n बोनस स्टार");
  String get starCapTitle =>
      t('Stars that open things', 'ખોલતા સ્ટાર', "खोलने वाले सितारे");
  String get starCapBody => t(
    'Islands, stickers, outfits, games and the Challenge use up to 30 stars '
        'from each subject and 40 bonus stars. Every subject still shows all '
        'the stars it has earned. This keeps the map about trying new things.',
    'ટાપુ, સ્ટિકર, પોશાક, રમત અને ચેલેન્જ દરેક વિષયમાંથી 30 સ્ટાર અને 40 '
        'બોનસ સ્ટાર સુધી લે છે. દરેક વિષય પોતાના બધા સ્ટાર બતાવે છે. જેથી '
        'નવી વસ્તુઓ અજમાવવાનું મહત્વ રહે.',
    "द्वीप, स्टिकर, पोशाक, खेल और चुनौती हर विषय से 30 सितारों और 40 बोनस सितारों तक लेते हैं। हर विषय अपने सभी सितारे दिखाता है। इससे नई चीज़ें आज़माने का महत्व बना रहता है।",
  );
  String get unlockStarsLabel =>
      t('Unlock stars', 'ખોલતા સ્ટાર', "खोलने वाले सितारे");
  String get allStarsLabel => t('All stars', 'બધા સ્ટાર', "सभी सितारे");
  String get bonusStarsLabel => t('Bonus stars', 'બોનસ સ્ટાર', "बोनस स्टार");

  // -------------------------------------------------------------------------
  // Subject names
  // -------------------------------------------------------------------------

  String subjectName(Subject subject) =>
      subjectNameForId(subject.id) ?? subject.name;

  /// The translated name for a subject id, or null when the id is unknown.
  ///
  /// Kept separate from [subjectName] so a part of a subject (times tables)
  /// can borrow the name of the subject whose score it adds to.
  String? subjectNameForId(String id) => switch (id) {
    'maths' => t('Maths', 'ગણિત', "गणित"),
    'english' => t('English', 'અંગ્રેજી', "अंग्रेज़ी"),
    'gk' => t('General Knowledge', 'સામાન્ય જ્ઞાન', "सामान्य ज्ञान"),
    'reasoning' => t('Reasoning', 'તર્ક', "तर्क"),
    'science' => t('Science & Body', 'વિજ્ઞાન અને શરીર', "विज्ञान एवं शरीर"),
    'coding' => t('Coding', 'કોડિંગ', "कोडिंग"),
    'music' => t('Music', 'સંગીત', "संगीत"),
    'geography' => t('Geography', 'ભૂગોળ', "भूगोल"),
    'environment' => t('Environment', 'પર્યાવરણ', "पर्यावरण"),
    'culture' => t('Culture', 'સંસ્કૃતિ', "संस्कृति"),
    'history' => t('History', 'ઇતિહાસ', "इतिहास"),
    'computers' => t('Computers', 'કમ્પ્યુટર', "कंप्यूटर"),
    'country' => t('Know your country', 'તમારો દેશ જાણો', "अपना देश जानें"),
    'pictures' => t('Pictures', 'ચિત્રો', "चित्रे"),
    'challenge' => t('Challenge', 'ચેલેન્જ', "चुनौती"),
    'seasonal' => t('Seasonal quiz', 'ઋતુની ક્વિઝ', "मौसमी प्रश्नोत्तरी"),
    'tables' => t('Times tables', 'પાડા', "पहाड़े"),
    'story' => storyQuizSubjectName,
    'review' => reviewSubjectName,
    _ => null,
  };

  // -------------------------------------------------------------------------
  // Worksheets
  // -------------------------------------------------------------------------

  String get worksheets => t(
    'Printable worksheets',
    'પ્રિન્ટ કરી શકાય તેવી વર્કશીટ',
    "मुद्रण योग्य कार्यपत्रक",
  );
  String get worksheetsBody => t(
    "Make a worksheet in the app's language, then print it or save it as a "
        'PDF. The sheet follows the subject and level you pick.',
    'એપની ભાષામાં વર્કશીટ બનાવો, પછી પ્રિન્ટ કરો અથવા PDF તરીકે સાચવો. '
        'પાનું તમે પસંદ કરેલા વિષય અને સ્તર મુજબ બને છે.',
    'ऐप की भाषा में वर्कशीट बनाएं, फिर प्रिंट करें या पीडीएफ के रूप में सहेजें। '
        'पृष्ठ आपके चुने विषय और स्तर के अनुसार बनता है।',
  );

  /// The primary worksheet button, named after the chosen subject so it is
  /// clear the sheet follows the picker above it.
  String printSubjectWorksheet(Subject subject) => t(
    'Print ${subjectName(subject)} worksheet',
    '${subjectName(subject)} વર્કશીટ પ્રિન્ટ કરો',
    '${subjectName(subject)} वर्कशीट प्रिंट करें',
  );

  /// The quiet line under the pickers that repeats what will be printed.
  String willPrintSheet(Subject subject, Level level) => t(
    'Will print: ${subjectName(subject)} · ${levelLabel(level)} level',
    'પ્રિન્ટ થશે: ${subjectName(subject)} · ${levelLabel(level)} સ્તર',
    'प्रिंट होगा: ${subjectName(subject)} · ${levelLabel(level)} स्तर',
  );

  String get printSheet => t('Print', 'પ્રિન્ટ કરો', "प्रिंट करें");
  String get saveAsPdf =>
      t('Save as PDF', 'PDF તરીકે સાચવો', "पीडीएफ के रूप में सहेजें");
  String get pdfSaved =>
      t('Saved as PDF.', 'PDF તરીકે સાચવ્યું.', "पीडीएफ के रूप में सहेजा गया।");
  String get pdfSaveCancelled => t(
    'No file was saved.',
    'કોઈ ફાઇલ સાચવવામાં આવી નથી.',
    "कोई फ़ाइल नहीं सहेजी गई।",
  );
  String get pdfSaveFailed => t(
    'Could not save the PDF. Try printing instead.',
    'PDF સાચવી શકાયું નહીં. પ્રિન્ટ કરવાનો પ્રયાસ કરો.',
    "पीडीएफ नहीं सहेजी जा सकी। प्रिंट करने का प्रयास करें।",
  );
  String get worksheetReady => t(
    'Worksheet ready to print or save.',
    'વર્કશીટ પ્રિન્ટ કરવા અથવા સાચવવા તૈયાર છે.',
    "वर्कशीट प्रिंट या सहेजने के लिए तैयार है।",
  );
  String get worksheetFailed => t(
    'Could not make the worksheet.',
    'વર્કશીટ બનાવી શકાઈ નહીં.',
    "वर्कशीट नहीं बनाई जा सकी.",
  );
  String get printPracticeSheet => t(
    'Print practice sheet',
    'અભ્યાસ પત્રક પ્રિન્ટ કરો',
    "अभ्यास पत्रक प्रिंट करें",
  );
  String get savePracticeSheet => t(
    'Save practice as PDF',
    'અભ્યાસ પત્રક PDF સાચવો',
    "अभ्यास पत्रक पीडीएफ सहेजें",
  );

  /// The times-tables block is Maths only, so it says so plainly.
  String get timesTablesOnly =>
      t('Times tables (Maths only)', 'પાડા (ફક્ત ગણિત)', "पहाड़े (केवल गणित)");
  String timesTablesForLevel(Level level) => switch (level) {
    Level.little => t(
      'Tables 1-5 and 10',
      'પાડા 1-5 અને 10',
      "पहाड़े 1-5 और 10",
    ),
    Level.middle => t('Tables 1-12', 'પાડા 1-12', "पहाड़े 1-12"),
    Level.big => t('Tables 1-30', 'પાડા 1-30', "पहाड़े 1-30"),
  };
  String get printTimesTables =>
      t('Print times tables', 'પાડા પ્રિન્ટ કરો', "पहाड़े प्रिंट करें");
  String get saveTimesTables =>
      t('Save times tables as PDF', 'પાડા PDF સાચવો', "पहाड़े पीडीएफ सहेजें");
  String get practiceSheetEmpty => t(
    'No printable practice questions yet. Play a little more first.',
    'હજી પ્રિન્ટ કરવા જેવા અભ્યાસ પ્રશ્નો નથી. પહેલા થોડું રમો.',
    "अभी प्रिंट करने योग्य अभ्यास प्रश्न नहीं हैं। पहले थोड़ा और खेलें।",
  );

  /// The line under the app name on a practice sheet made from tricky topics.
  String practiceSheetTitle(Level level) => t(
    'Practice sheet - ${levelLabel(level)} level',
    'અભ્યાસ પત્રક - ${levelLabel(level)} સ્તર',
    'अभ्यास पत्रक - ${levelLabel(level)} स्तर',
  );

  /// The line under the app name on a printed sheet, in the sheet's language.
  String worksheetTitleLine(Subject subject, Level level) => t(
    '${subjectName(subject)} worksheet - ${levelLabel(level)} level',
    '${subjectName(subject)} વર્કશીટ - ${levelLabel(level)} સ્તર',
    '${subjectName(subject)} वर्कशीट - ${levelLabel(level)} स्तर',
  );
  String get worksheetNameLine => t(
    'Name: ______________________',
    'નામ: ______________________',
    'नाम: ______________________',
  );
  String get worksheetInstruction => t(
    'Circle or write the best answer.',
    'સાચો જવાબ ગોળ કરો અથવા લખો.',
    "सही उत्तर पर गोला लगाएँ या लिखें।",
  );
  String get worksheetAnswerKey => t('Answer key', 'જવાબો', "उत्तर कुंजी");
  String get worksheetFooter => t(
    'Made offline with $appTitle.',
    '$appTitle સાથે ઑફલાઇન બનાવેલું.',
    '$appTitle के साथ ऑफ़लाइन बनाया गया।',
  );
  String tableWorksheetTitle(int table, Level level) => t(
    '$table times table - ${levelLabel(level)} level',
    '$table નો પાડો - ${levelLabel(level)} સ્તર',
    '$table का पहाड़ा - ${levelLabel(level)} स्तर',
  );
  String get tableWorksheetInstruction => t(
    'Write the answer in each gap.',
    'દરેક ખાલી જગ્યામાં જવાબ લખો.',
    "हर खाली स्थान में उत्तर लिखें।",
  );

  // -------------------------------------------------------------------------
  // Reminders
  // -------------------------------------------------------------------------

  String get reminders => t('Daily reminder', 'દૈનિક યાદ', "दैनिक अनुस्मारक");
  String get remindersBody => t(
    '$guide can send one gentle reminder a day. It stays on this phone.',
    '$guide દિવસમાં એક વાર નમ્ર યાદ મોકલી શકે છે. તે આ ફોનમાં જ રહે છે.',
    '$guide एक दिन में एक सौम्य अनुस्मारक भेज सकते हैं। यह इस फ़ोन पर ही रहता है।',
  );
  String get reminderTitle => t(
    '$guide misses you!',
    '$guide તમને યાદ કરે છે!',
    '$guide तुम्हें याद करते हैं!',
  );
  String get reminderBody => t(
    'Come and play for a little while.',
    'થોડી વાર રમવા આવો.',
    "आओ और थोड़ी देर खेलो.",
  );
  String get reminderOn =>
      t('Reminder is on', 'યાદ ચાલુ છે', "अनुस्मारक चालू है");
  String get reminderOff =>
      t('Reminder is off', 'યાદ બંધ છે', "अनुस्मारक बंद है");
  String get reminderTime =>
      t('Remind me at', 'મને આ સમયે યાદ કરાવો', "मुझे यहां याद दिलाएं");
  String reminderSetAt(String time) => t(
    'Reminder set for $time every day.',
    'દરરોજ $time વાગ્યે યાદ આવશે.',
    "हर दिन $time बजे याद दिलाया जाएगा।",
  );
  String get reminderPermissionTitle => t(
    'Allow notifications?',
    'સૂચનાઓની પરવાનગી આપવી?',
    "सूचनाओं की अनुमति दें?",
  );
  String get reminderPermissionBody => t(
    'Android needs your permission before $guide can send a reminder. '
        'Nothing else is sent, and the app still works without it.',
    '$guide યાદ મોકલે તે પહેલાં Android ની પરવાનગી જરૂરી છે. '
        'બીજું કંઈ મોકલાતું નથી, અને પરવાનગી વિના પણ એપ ચાલશે.',
    '$guide को अनुस्मारक भेजने से पहले एंड्रॉइड को आपकी अनुमति चाहिए। इसके अलावा कुछ नहीं भेजा जाता, और ऐप इसके बिना भी काम करता है।',
  );
  String get allowNotifications => t('Allow', 'પરવાનગી આપો', "अनुमति दें");
  String get reminderDenied => t(
    'Notifications are off in Android settings. You can turn them on there.',
    'Android સેટિંગ્સમાં સૂચનાઓ બંધ છે. ત્યાં ચાલુ કરી શકો છો.',
    "Android सेटिंग्स में सूचनाएँ बंद हैं। आप वहाँ उन्हें चालू कर सकते हैं।",
  );

  // -------------------------------------------------------------------------
  // Poems and stories (the library)
  // -------------------------------------------------------------------------

  String get libraryTitle =>
      t('Poems & Stories', 'કવિતા અને વાર્તાઓ', "कविताएँ और कहानियाँ");
  String get libraryTooltip =>
      t('Poems and stories', 'કવિતા અને વાર્તાઓ', "कविताएँ और कहानियाँ");
  String get libraryBody => t(
    'Listen to a poem or a story, or read it yourself.',
    'કવિતા કે વાર્તા સાંભળો, અથવા જાતે વાંચો.',
    "कोई कविता या कहानी सुनें, या स्वयं पढ़ें।",
  );
  String get libraryPrompt => t(
    'Pick a poem or a story.',
    'કવિતા કે વાર્તા પસંદ કરો.',
    "कोई कविता या कहानी चुनें.",
  );
  String get poemsLabel => t('Poems', 'કવિતાઓ', "कविता");
  String get storiesLabel => t('Stories', 'વાર્તાઓ', "कहानियां");
  String get poemLabel => t('Poem', 'કવિતા', "कविता");
  String get storyLabel => t('Story', 'વાર્તા', "कहानी");
  String readingKindName(ReadingKind kind) =>
      kind == ReadingKind.poem ? poemLabel : storyLabel;
  String get listenButton => t('Listen', 'સાંભળો', "सुनें");
  String get stopButton => t('Stop', 'બંધ કરો', "रोकें");
  String get tapLineHint => t(
    'Tap any line to hear it.',
    'કોઈ પણ લીટી પર ટેપ કરીને સાંભળો.',
    "किसी भी पंक्ति पर टैप करके सुनें।",
  );
  String get moralHeading =>
      t('What we learn', 'આપણે શું શીખીએ', "हम क्या सीखते हैं");
  String get readBadge => t('Read', 'વાંચ્યું', "पढ़ा");
  String readingProgress(int read, int total) => t(
    '$read of $total read',
    '$total માંથી $read વાંચ્યા',
    "$total में से $read पढ़ीं",
  );
  String get allReadingsDone =>
      t('You read them all!', 'તમે બધું વાંચી લીધું!', "आपने वे सभी पढ़ लिए!");
  String get finishedReading => t(
    'Well read! You finished it all.',
    'શાબાશ! તમે આખું વાંચી લીધું.',
    "अच्छा पढ़ा! आपने इसे पूरा पढ़ लिया।",
  );
  String get readCountLabel => t(
    'Poems and stories read',
    'વાંચેલી કવિતા અને વાર્તાઓ',
    "पढ़ी गई कविताएँ और कहानियाँ",
  );
  String readCountValue(int n, int total) =>
      t('$n of $total', '$total માંથી $n', "$total में से $n");
  String get previousReading => t('Previous', 'પાછળનું', "पिछला");
  String get nextReading => t('Next', 'આગળનું', "अगला");
  String get readLanguageHint =>
      t('Switch language', 'ભાષા બદલો', "भाषा बदलें");

  // The story of the week, shown at the top of the library.
  String get weeklyStory =>
      t("This week's story", 'આ અઠવાડિયાની વાર્તા', "इस सप्ताह की कहानी");
  String get weeklyStoryBody => t(
    'A new story every week, picked for your age group.',
    'દર અઠવાડિયે નવી વાર્તા, તમારી ઉંમર માટે પસંદ કરેલી.',
    "हर सप्ताह एक नई कहानी, आपके आयु वर्ग के लिए चुनी गई।",
  );
  String get weeklyStoryRead => t('Read it', 'વાંચો', "इसे पढ़ें");
  String get weeklyStoryDone => t(
    'You read this week!',
    'તમે આ અઠવાડિયે વાંચ્યું!',
    "आपने इस सप्ताह पढ़ा!",
  );

  // Story questions: a short, spoken check that the story was understood.
  String get storyQuiz =>
      t('Story questions', 'વાર્તાના પ્રશ્નો', "कहानी के प्रश्न");
  String get storyQuizBody => t(
    'Answer 3 questions about the story.',
    'વાર્તા વિશે 3 પ્રશ્નોના જવાબ આપો.',
    "कहानी के बारे में 3 प्रश्नों के उत्तर दीजिए।",
  );
  String get storyQuizButton => t(
    'Answer 3 questions',
    '3 પ્રશ્નોના જવાબ આપો',
    "3 प्रश्नों के उत्तर दीजिए",
  );
  String get storyQuizSpeech => t(
    'Well read! Let us answer three questions about the story.',
    'શાબાશ! ચાલો વાર્તા વિશે ત્રણ પ્રશ્નોના જવાબ આપીએ.',
    "अच्छा पढ़ा! आइए कहानी के बारे में तीन सवालों के जवाब दें।",
  );
  String get storyQuizSubjectName =>
      t('Story questions', 'વાર્તાના પ્રશ્નો', "कहानी के प्रश्न");

  // -------------------------------------------------------------------------
  // This season (a bonus quiz and screen-free things to do at home)
  // -------------------------------------------------------------------------

  String get seasonTitle => t('This season', 'આ ઋતુ', "इस मौसम में");

  String seasonHeading(String name) =>
      t('$name is here!', '$name આવી ગયું!', "$name यहाँ है!");

  String get seasonQuizButton => t(
    "Play this season's quiz",
    'આ ઋતુની ક્વિઝ રમો',
    "इस मौसम की प्रश्नोत्तरी खेलें",
  );

  String get seasonQuizBody => t(
    '7 questions, bonus stars only.',
    '7 પ્રશ્નો, ફક્ત બોનસ સ્ટાર.',
    "7 प्रश्न, केवल बोनस सितारे।",
  );

  String get seasonActivitiesTitle =>
      t('Things to do at home', 'ઘરે કરવાની વસ્તુઓ', "घर पर करने लायक चीज़ें");

  String get seasonActivitiesBody => t(
    'Tap the circle when you have done one.',
    'એક કરી લો ત્યારે ગોળ પર ટેપ કરો.',
    "जब आप एक कार्य पूरा कर लें तो वृत्त पर टैप करें।",
  );

  String get seasonActivityDone => t('Done!', 'થઈ ગયું!', "हो गया!");

  String get seasonActivityNotYet =>
      t('Not done yet', 'હજી થયું નથી', "अभी तक नहीं किया");

  String get seasonDoneSpeech => t(
    'Well done! One more thing done.',
    'શાબાશ! એક વધુ વસ્તુ થઈ ગઈ.',
    "बहुत अच्छा! एक और काम किया.",
  );

  String get seasonUndoneSpeech => t(
    'No problem. You can do it another day.',
    'કોઈ વાંધો નહીં. બીજા દિવસે કરી શકો.',
    "कोई बात नहीं। आप इसे किसी और दिन कर सकते हैं।",
  );

  String get bonusOnlyNote => t(
    'These are bonus stars. They never change a subject score.',
    'આ બોનસ સ્ટાર છે. તે કોઈ વિષયનો સ્કોર બદલતા નથી.',
    "ये बोनस स्टार हैं। ये किसी विषय का स्कोर नहीं बदलते।",
  );

  // -------------------------------------------------------------------------
  // Festival packs (a short story and things to do at home)
  // -------------------------------------------------------------------------

  String get festivalTitle =>
      t('Festival time', 'તહેવારનો સમય', "त्योहार का समय");

  String festivalHeading(String name) =>
      t('Happy $name!', '$name ની શુભેચ્છા!', "$name की शुभकामनाएँ!");

  String get festivalStoryLabel =>
      t('Festival story', 'તહેવારની વાર્તા', "त्योहार की कहानी");

  String get festivalStoryButton => t(
    'Read the festival story',
    'તહેવારની વાર્તા વાંચો',
    "त्योहार की कहानी पढ़ें",
  );

  String get festivalStoryBody => t(
    'A short story, read out loud.',
    'એક ટૂંકી વાર્તા, મોટેથી વાંચો.',
    "एक छोटी कहानी, ज़ोर से पढ़ें।",
  );

  // -------------------------------------------------------------------------
  // Milo's World, stickers and buddy picker
  // -------------------------------------------------------------------------

  String get worldTitle => t("Milo's World", 'મિલોની દુનિયા', "मिलो की दुनिया");
  String get worldBody => t(
    'Earn stars to open new islands and collect stickers!',
    'નવા ટાપુ ખોલવા અને સ્ટીકર મેળવવા સ્ટાર મેળવો!',
    "नए द्वीप खोलने और स्टिकर इकट्ठा करने के लिए सितारे अर्जित करें!",
  );
  String get locked => t('Locked', 'બંધ છે', "बंद");
  String unlockMore(int n) => t(
    'Collect $n more stars to unlock',
    'ખોલવા માટે વધુ $n સ્ટાર મેળવો',
    "अनलॉक करने के लिए $n अधिक सितारे एकत्र करें",
  );
  String get unlocked => t('Open', 'ખુલ્લું છે', "खुला");
  String get stickerBook => t('Sticker book', 'સ્ટીકર બુક', "स्टीकर किताब");
  String stickersEarned(int n, int total) => t(
    '$n of $total stickers',
    '$total માંથી $n સ્ટીકર',
    "$total में से $n स्टिकर",
  );
  String get nextSticker => t('Next sticker', 'આગળનું સ્ટીકર', "अगला स्टीकर");
  String get stickerBookPage2 =>
      t('Sticker book page 2', 'સ્ટીકર બુક પાનું 2', "स्टीकर पुस्तक पृष्ठ 2");
  String get pageTwoHint => t(
    'Fill page 1 to open page 2!',
    'પાનું 2 ખોલવા માટે પાનું 1 ભરો!',
    "पेज 2 खोलने के लिए पेज 1 भरें!",
  );
  String get stickerBookPage3 =>
      t('Sticker book page 3', 'સ્ટીકર બુક પાનું 3', "स्टीकर पुस्तक पृष्ठ 3");
  String get pageThreeHint => t(
    'Fill page 2 to open page 3!',
    'પાનું 3 ખોલવા માટે પાનું 2 ભરો!',
    "पेज 3 खोलने के लिए पेज 2 भरें!",
  );

  /// The storybook name of an island on Milo's World.
  String islandName(Island island) => switch (island.id) {
    'mathsMeadow' => t('Maths Meadow', 'ગણિતનું મેદાન', "गणित का मैदान"),
    'storyBay' => t('Story Bay', 'વાર્તાની ખાડી', "कहानी की खाड़ी"),
    'weatherPeak' => t('Weather Peak', 'હવામાનનું શિખર', "मौसम शिखर"),
    'puzzleCove' => t('Puzzle Cove', 'કોયડાની ખાડી', "पहेली की खाड़ी"),
    'knowledgeGrove' => t('Knowledge Grove', 'જ્ઞાનવાટિકા', "ज्ञान वाटिका"),
    'robotRidge' => t('Robot Ridge', 'રોબોટની ટેકરી', "रोबोट की पहाड़ी"),
    'musicShore' => t('Music Shore', 'સંગીતનો કિનારો', "संगीत किनारा"),
    'explorerIsle' => t('Explorer Isle', 'શોધકનો ટાપુ', "खोजी द्वीप"),
    'greenGrove' => t('Green Grove', 'હરિયાળી વાટિકા', "हरी वाटिका"),
    'spaceStation' => t('Space Station', 'અવકાશ સ્ટેશન', "अंतरिक्ष स्टेशन"),
    'celebrationCove' => t(
      'Celebration Cove',
      'ઉત્સવની ખાડી',
      "उत्सव की खाड़ी",
    ),
    'treasureIsle' => t('Treasure Isle', 'ખજાનાનો ટાપુ', "खजाने का द्वीप"),
    'timeCliffs' => t('Time Cliffs', 'સમયની ટેકરીઓ', "समय की चट्टानें"),
    'circuitCity' => t('Circuit City', 'સર્કિટ શહેર', "सर्किट नगर"),
    _ => island.name,
  };

  /// The small book button on an island card, which reads that island's story.
  String get islandStoryLabel =>
      t('Island story', 'ટાપુની વાર્તા', "द्वीप की कहानी");

  String get islandStoryHint => t(
    "Read this island's short story",
    'આ ટાપુની ટૂંકી વાર્તા વાંચો',
    "इस द्वीप की छोटी कहानी पढ़ें",
  );

  String islandStorySpeech(String title) => t(
    'Island story. $title.',
    'ટાપુની વાર્તા. $title.',
    "द्वीप की कहानी। $title।",
  );
  String get buddyPickerTitle => t(
    'Who will be your guide?',
    'તમારો માર્ગદર્શક કોણ હશે?',
    "आपका मार्गदर्शक कौन होगा?",
  );
  String get buddyPickerBody => t(
    'Pick a friend to learn with you.',
    'સાથે શીખવા માટે મિત્ર પસંદ કરો.',
    "अपने साथ सीखने के लिए एक मित्र चुनें।",
  );
  String get chooseGuide =>
      t('Choose guide', 'માર્ગદર્શક પસંદ કરો', "मार्गदर्शक चुनें");
  String get changeGuide =>
      t('Change guide', 'માર્ગદર્શક બદલો', "मार्गदर्शक बदलें");

  // -------------------------------------------------------------------------
  // Buddy names and sounds
  // -------------------------------------------------------------------------

  String buddyName(BuddyCharacter buddy) => switch (buddy) {
    BuddyCharacter.milo => t('Milo', 'મિલો', "मिलो"),
    BuddyCharacter.lulu => t('Lulu', 'લુલુ', "लुलु"),
    BuddyCharacter.bao => t('Bao', 'બાઓ', "बाओ"),
    BuddyCharacter.pip => t('Pip', 'પિપ', "पिप"),
    BuddyCharacter.rosie => t('Rosie', 'રોઝી', "रोजी"),
    BuddyCharacter.tiko => t('Tiko', 'ટીકો', "टिको"),
    BuddyCharacter.ollie => t('Ollie', 'ઓલી', "ओली"),
    BuddyCharacter.kiki => t('Kiki', 'કીકી', "किकी"),
    BuddyCharacter.zuri => t('Zuri', 'ઝુરી', "ज़ूरी"),
    BuddyCharacter.fern => t('Fern', 'ફર્ન', "फ़र्न"),
    BuddyCharacter.nila => t('Nila', 'નીલા', "नीला"),
    BuddyCharacter.coco => t('Coco', 'કોકો', "कोको"),
    BuddyCharacter.pixel => t('Pixel', 'પિક્સેલ', "पिक्सेल"),
  };

  /// The friend the child picked to learn with.
  ///
  /// A sentence that means "the guide" uses this, never a hard-coded "Milo", so
  /// a child who picked Rosie reads "Review with Rosie" and "Teach Rosie" and
  /// not "Review with Milo". Feature names that are not a person stay as they
  /// are: Milo's World, Milo's Market, and the outfit cards, which show Milo
  /// wearing them. `test/guide_strings_test.dart` guards both halves.
  String get guide => buddyName(Progress.instance.homeBuddy);

  String buddyAnimal(BuddyCharacter buddy) => switch (buddy) {
    BuddyCharacter.milo => t('puppy', 'કુરકુરિયું', "पिल्ला"),
    BuddyCharacter.lulu => t('bunny', 'સસલું', "करगोश"),
    BuddyCharacter.bao => t('panda', 'પાંડા', "पांडा"),
    BuddyCharacter.pip => t('penguin', 'પેન્ગ્વિન', "पेंगुइन"),
    BuddyCharacter.rosie => t('robot', 'રોબોટ', "रोबोट"),
    BuddyCharacter.tiko => t('turtle', 'કાચબો', "कछुआ"),
    BuddyCharacter.ollie => t('owl', 'ઘુવડ', "उल्लू"),
    BuddyCharacter.kiki => t('monkey', 'વાંદરો', "बंदर"),
    BuddyCharacter.zuri => t('zebra', 'ઝેબ્રા', "ज़ेबरा"),
    BuddyCharacter.fern => t('deer', 'હરણ', "हिरन"),
    BuddyCharacter.nila => t('peacock', 'મોર', "मोर"),
    BuddyCharacter.coco => t('camel', 'ઊંટ', "ऊंट"),
    BuddyCharacter.pixel => t('cat', 'બિલાડી', "बिल्ली"),
  };

  // -------------------------------------------------------------------------
  // Your own questions (Grown-ups > Settings)
  // -------------------------------------------------------------------------

  String get yourQuestions =>
      t('Your own questions', 'તમારા પોતાના પ્રશ્નો', "आपके अपने प्रश्न");
  String get yourQuestionsBody => t(
    'Write extra questions for one subject and level. A session uses at most '
        'two of them and the app asks its own questions for the rest. Your '
        'questions are always read in English.',
    'એક વિષય અને સ્તર માટે વધારાના પ્રશ્નો લખો. એક સત્રમાં તેમાંથી વધુમાં વધુ બે '
        'વપરાય છે અને બાકીના એપ પોતે પૂછે છે. તમારા પ્રશ્નો હંમેશા અંગ્રેજીમાં '
        'વંચાય છે.',
    'एक विषय और स्तर के लिए अतिरिक्त प्रश्न लिखें। एक सत्र में उनमें से अधिकतम '
        'दो उपयोग होते हैं और बाकी ऐप स्वयं पूछता है। आपके प्रश्न हमेशा अंग्रेज़ी '
        'में पढ़े जाते हैं।',
  );
  String yourQuestionsCount(int n) =>
      t('$n saved', '$n સાચવેલા', "$n सहेजे गए");
  String get openYourQuestions =>
      t('Open your questions', 'તમારા પ્રશ્નો ખોલો', "अपने प्रश्न खोलें");
  String get addQuestion =>
      t('Add a question', 'પ્રશ્ન ઉમેરો', "प्रश्न जोड़ें");
  String get addAnswer => t('Add an answer', 'જવાબ ઉમેરો', "उत्तर जोड़ें");
  String get editQuestion =>
      t('Edit question', 'પ્રશ્ન સંપાદિત કરો', "प्रश्न संपादित करें");
  String get newQuestion => t('New question', 'નવો પ્રશ્ન', "नया प्रश्न");
  String get questionPromptLabel => t('Question', 'પ્રશ્ન', "प्रश्न");
  String get questionPromptHelp => t(
    'For example: Which animal says moo?',
    'ઉદાહરણ: કયું પ્રાણી મૂ કહે છે?',
    "उदाहरण: कौन-सा जानवर मू कहता है?",
  );
  String questionOptionLabel(int n) => t('Answer $n', 'જવાબ $n', "उत्तर $n");
  String get questionCorrectLabel =>
      t('Right answer', 'સાચો જવાબ', "सही उत्तर");
  String get questionHintLabel =>
      t('Hint (optional)', 'સંકેત (વૈકલ્પિક)', "संकेत (वैकल्पिक)");
  String get questionHintHelp => t(
    'A small nudge shown after a first miss. Never give the answer away.',
    'પહેલી ભૂલ પછી દેખાતું નાનું સંકેત. જવાબ કદી ન આપો.',
    "पहली गलती के बाद दिखने वाला छोटा संकेत। उत्तर कभी न दें।",
  );
  String get questionSubjectLabel => t('Subject', 'વિષય', "विषय");
  String get questionLevelLabel => t('Level', 'સ્તર', "स्तर");
  String get saveQuestion =>
      t('Save question', 'પ્રશ્ન સાચવો', "प्रश्न सहेजें");
  String get deleteQuestion => t('Delete', 'કાઢી નાખો', "हटाएं");
  String get deleteQuestionConfirm =>
      t('Delete this question?', 'આ પ્રશ્ન કાઢી નાખવો?', "यह प्रश्न हटाएं?");
  String get noCustomQuestions => t(
    'No questions yet. Add one to get started.',
    'હજી કોઈ પ્રશ્ન નથી. શરૂ કરવા એક ઉમેરો.',
    "अभी कोई प्रश्न नहीं है। शुरू करने के लिए एक जोड़ें।",
  );
  String get questionSaved =>
      t('Question saved.', 'પ્રશ્ન સાચવ્યો.', "प्रश्न सहेजा गया।");
  String get questionDeleted =>
      t('Question deleted.', 'પ્રશ્ન કાઢી નાખ્યો.', "प्रश्न हटा दिया गया।");
  String get questionLimitReached => t(
    'You can keep up to 100 questions. Delete one first.',
    'તમે 100 સુધી પ્રશ્નો રાખી શકો છો. પહેલા એક કાઢી નાખો.',
    "आप 100 तक प्रश्न रख सकते हैं। पहले एक हटाएं।",
  );
  String get questionNeedsPrompt =>
      t('Write the question first.', 'પહેલા પ્રશ્ન લખો.', "पहले प्रश्न लिखें।");
  String get questionPromptTooLong => t(
    'Keep the question short (120 letters or fewer).',
    'પ્રશ્ન ટૂંકો રાખો (120 અક્ષર કે ઓછા).',
    "प्रश्न छोटा रखें (120 अक्षर या कम)।",
  );
  String get questionNeedsTwoOptions => t(
    'Write at least two answers.',
    'ઓછામાં ઓછા બે જવાબ લખો.',
    "कम से कम दो उत्तर लिखें।",
  );
  String get questionTooManyOptions => t(
    'Use four answers at most.',
    'વધુમાં વધુ ચાર જવાબ વાપરો.',
    "अधिकतम चार उत्तर उपयोग करें।",
  );
  String get questionOptionEmpty => t(
    'Every answer needs words.',
    'દરેક જવાબમાં શબ્દો જોઈએ.',
    "हर उत्तर में शब्द होने चाहिए।",
  );
  String get questionOptionTooLong => t(
    'Keep each answer short (40 letters or fewer).',
    'દરેક જવાબ ટૂંકો રાખો (40 અક્ષર કે ઓછા).',
    "हर उत्तर छोटा रखें (40 अक्षर या कम)।",
  );
  String get questionOptionsSame => t(
    'Each answer must be different.',
    'દરેક જવાબ અલગ હોવો જોઈએ.',
    "हर उत्तर अलग होना चाहिए।",
  );
  String get questionHintTooLong => t(
    'Keep the hint short (80 letters or fewer).',
    'સંકેત ટૂંકો રાખો (80 અક્ષર કે ઓછા).',
    "संकेत छोटा रखें (80 अक्षर या कम)।",
  );

  // -------------------------------------------------------------------------
  // Storyteller voice (Grown-ups > Settings)
  // -------------------------------------------------------------------------

  String get storytellerVoice =>
      t('Storyteller voice', 'વાર્તાકારનો અવાજ', "कहानीकार की आवाज़");
  String get storytellerVoiceBody => t(
    'Pick a voice already on this phone. Only voices that work offline are '
        'listed, so nothing is downloaded and the app still works without the '
        'internet.',
    'આ ફોનમાં પહેલેથી રહેલો અવાજ પસંદ કરો. ફક્ત ઑફલાઇન ચાલતા અવાજો દેખાય છે, '
        'તેથી કંઈ ડાઉનલોડ થતું નથી અને ઇન્ટરનેટ વગર પણ એપ ચાલે છે.',
    'इस फ़ोन में पहले से मौजूद आवाज़ चुनें। केवल ऑफ़लाइन चलने वाली आवाज़ें '
        'दिखती हैं, इसलिए कुछ डाउनलोड नहीं होता और इंटरनेट के बिना भी ऐप चलता है।',
  );
  String get storytellerPhoneVoice =>
      t("Phone's own voice", 'ફોનનો પોતાનો અવાજ', "फ़ोन की अपनी आवाज़");
  String get storytellerHearIt => t('Hear it', 'સાંભળો', "सुनें");
  String get storytellerNoVoices => t(
    'This phone has only one offline voice for this language. Install another '
        'voice in the phone’s text-to-speech settings to hear a choice.',
    'આ ભાષા માટે આ ફોનમાં ફક્ત એક ઑફલાઇન અવાજ છે. પસંદગી સાંભળવા ફોનની '
        'ટેક્સ્ટ-ટુ-સ્પીચ સેટિંગમાં બીજો અવાજ ઇન્સ્ટોલ કરો.',
    "इस भाषा के लिए इस फ़ोन में केवल एक ऑफ़लाइन आवाज़ है। विकल्प सुनने के लिए "
        'फ़ोन की टेक्स्ट-टू-स्पीच सेटिंग में दूसरी आवाज़ इंस्टॉल करें।',
  );
  String get storytellerSaved =>
      t('Voice saved.', 'અવાજ સાચવ્યો.', "आवाज़ सहेजी गई।");
  String get storytellerRefresh =>
      t('Look for voices again', 'ફરી અવાજ શોધો', "फिर से आवाज़ें खोजें");
  String get storytellerSample => t(
    "Hello! I am $guide. Let's learn something new together.",
    'નમસ્તે! હું $guide છું. ચાલો સાથે કંઈક નવું શીખીએ.',
    'नमस्ते! मैं $guide हूँ। आइए साथ में कुछ नया सीखें।',
  );
}

/// The interface text for the language picked in the grown-ups area.
Strings get S => Strings(Progress.instance.language);
