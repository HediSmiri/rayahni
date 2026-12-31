import 'tr.dart';

/// Every text of the interface.
abstract final class S {
  /// "7 minutes", with the Arabic forms for 1, 2 and 3 to 10.
  static Tr minutesOf(int n) =>
      Tr(_ar(n, 'دقيقة', 'دقيقتان', 'دقائق'), '$n min', '$n min');

  static Tr secondsOf(int n) =>
      Tr(_ar(n, 'ثانية', 'ثانيتان', 'ثوانٍ'), '$n s', '$n s');

  static Tr repsOf(int n) => Tr(
    _ar(n, 'مرة', 'مرتان', 'مرات'),
    n == 1 ? '1 répétition' : '$n répétitions',
    n == 1 ? '1 rep' : '$n reps',
  );

  static Tr setsOf(int n) => Tr(
    _ar(n, 'مجموعة', 'مجموعتان', 'مجموعات'),
    n == 1 ? '1 série' : '$n séries',
    n == 1 ? '1 set' : '$n sets',
  );

  static String _ar(int n, String one, String two, String few) => switch (n) {
    1 => '$one واحدة',
    2 => two,
    >= 3 && <= 10 => '$n $few',
    _ => '$n $one',
  };

  static const appName = Tr('ريّحني', 'Rayahni', 'Rayahni');
  static const next = Tr('التالي', 'Suivant', 'Next');
  static const back = Tr('رجوع', 'Retour', 'Back');
  static const cancel = Tr('إلغاء', 'Annuler', 'Cancel');
  static const done = Tr('تم', 'Terminé', 'Done');
  static const source = Tr('المصدر', 'Source', 'Source');
  static const language = Tr('اللغة', 'Langue', 'Language');
  static const welcomeTitle = Tr(
    'تمارين لطيفة لآلام جسمك',
    'Des exercices doux pour vos douleurs',
    'Gentle exercises for body pain',
  );
  static const welcomeBody = Tr(
    'اختر مكان الألم، وأجب عن بعض الأسئلة، واحصل على برنامج يومي قصير يتكيّف معك.',
    'Indiquez où vous avez mal, répondez à quelques questions et recevez un court programme qui s’adapte à vous.',
    'Show where it hurts, answer a few questions, and get a short program that adapts to you.',
  );
  static const disclaimerTitle = Tr(
    'قبل أن تبدأ',
    'Avant de commencer',
    'Before you start',
  );
  static const disclaimer = Tr(
    'هذا التطبيق ليس جهازًا طبيًا، ولا يشخّص المرض ولا يعالجه. التمارين مأخوذة من مصادر صحية رسمية، لكن لم يراجعها مختص. استشر طبيبًا إذا كان لديك شك، وتوقف إذا زاد الألم.',
    'Cette application n’est pas un dispositif médical. Elle ne diagnostique pas et ne soigne pas. Les exercices viennent de sources de santé officielles, mais aucun professionnel n’a relu ce contenu. En cas de doute, consultez un médecin, et arrêtez si la douleur augmente.',
    'This app is not a medical device. It does not diagnose or treat. The exercises come from official health sources, but no health professional has reviewed this content. If in doubt, see a doctor, and stop if the pain gets worse.',
  );
  static const privacy = Tr(
    'بياناتك تبقى مشفّرة على هاتفك ولا تُرسل إلى أي مكان.',
    'Vos données restent chiffrées sur votre téléphone et ne sont envoyées nulle part.',
    'Your data stays encrypted on your phone and is never sent anywhere.',
  );
  static const adultCheck = Tr(
    'عمري 18 سنة أو أكثر وقرأت ما سبق',
    'J’ai 18 ans ou plus et j’ai lu ce qui précède',
    'I am 18 or older and I have read this',
  );
  static const start = Tr('ابدأ', 'Commencer', 'Start');
  static const mapTitle = Tr(
    'أين تشعر بالألم؟',
    'Où avez-vous mal ?',
    'Where does it hurt?',
  );
  static const mapHint = Tr(
    'اضغط على منطقة أو أكثر',
    'Touchez une ou plusieurs zones',
    'Tap one or more areas',
  );
  static const front = Tr('الأمام', 'Face', 'Front');
  static const backView = Tr('الخلف', 'Dos', 'Back');
  static const painTitle = Tr(
    'ما شدة الألم الآن؟',
    'Votre douleur actuelle',
    'How strong is the pain now?',
  );
  static const painHint = Tr(
    '0 يعني لا ألم، و10 أقوى ألم تتخيله',
    '0 : aucune douleur, 10 : la pire imaginable',
    '0 is no pain, 10 is the worst you can imagine',
  );
  static const referralTitle = Tr(
    'هذه المنطقة تحتاج إلى طبيب',
    'Cette zone relève d’un médecin',
    'This area needs a doctor',
  );
  static const referralBody = Tr(
    'لا نقترح تمارين لهذه المناطق لأن أسباب الألم فيها متنوعة وتحتاج إلى فحص',
    'Nous ne proposons pas d’exercices pour ces zones, car leurs causes de douleur sont variées et demandent un examen',
    'We don’t offer exercises for these areas, because their pain has many causes and needs an examination',
  );
  static const referralContinue = Tr(
    'سنتابع مع المناطق الأخرى',
    'Nous continuons avec les autres zones',
    'We will continue with the other areas',
  );
  static const safetyTitle = Tr(
    'فحص السلامة',
    'Vérification de sécurité',
    'Safety check',
  );
  static const safetyAsk = Tr(
    'هل ينطبق عليك أي مما يلي الآن؟',
    'L’un de ces points vous concerne-t-il ?',
    'Do any of these apply to you now?',
  );
  static const safetyNone = Tr(
    'لا، لا شيء منها',
    'Non, aucun',
    'No, none of them',
  );
  static const safetySome = Tr(
    'نعم، واحد على الأقل',
    'Oui, au moins un',
    'Yes, at least one',
  );
  static const emergencyTitle = Tr(
    'اطلب المساعدة الطارئة الآن',
    'Demandez une aide d’urgence maintenant',
    'Get emergency help now',
  );
  static const emergencyBody = Tr(
    'ما وصفته قد يحتاج إلى علاج عاجل. اتصل برقم الإسعاف في بلدك أو اذهب إلى الطوارئ، ولا تقد السيارة بنفسك.',
    'Ce que vous décrivez peut nécessiter des soins immédiats. Appelez les urgences de votre pays ou rendez-vous aux urgences, sans conduire vous-même.',
    'What you describe may need immediate care. Call your country’s emergency number or go to an emergency department. Do not drive yourself.',
  );
  static const urgentTitle = Tr(
    'تواصل مع طبيب اليوم',
    'Contactez un médecin aujourd’hui',
    'Contact a doctor today',
  );
  static const urgentBody = Tr(
    'ما وصفته يحتاج إلى رأي طبي سريع قبل أي تمرين.',
    'Ce que vous décrivez demande un avis médical rapide avant tout exercice.',
    'What you describe needs quick medical advice before any exercise.',
  );
  static const doctorTitle = Tr(
    'استشر طبيبًا أولًا',
    'Consultez d’abord un médecin',
    'See a doctor first',
  );
  static const doctorBody = Tr(
    'من الأفضل أن يفحصك طبيب قبل بدء التمارين. يمكنك العودة بعد موافقته.',
    'Il vaut mieux être examiné avant de commencer. Revenez après son accord.',
    'It is best to be examined before starting. Come back once your doctor agrees.',
  );
  static const stopNoExercise = Tr(
    'لذلك لن نعرض عليك تمارين الآن.',
    'Nous ne proposons donc pas d’exercices pour l’instant.',
    'So we won’t offer exercises for now.',
  );
  static const backToMap = Tr(
    'العودة إلى البداية',
    'Revenir au début',
    'Back to the beginning',
  );
  static const profileTitle = Tr(
    'معلومات عنك',
    'À propos de vous',
    'About you',
  );
  static const age = Tr('العمر', 'Âge', 'Age');
  static const ageError = Tr(
    'أدخل عمرًا بين 18 و110',
    'Entrez un âge entre 18 et 110',
    'Enter an age between 18 and 110',
  );
  static const weight = Tr(
    'الوزن (كغ)، اختياري',
    'Poids (kg), facultatif',
    'Weight (kg), optional',
  );
  static const height = Tr(
    'الطول (سم)، اختياري',
    'Taille (cm), facultatif',
    'Height (cm), optional',
  );
  static const numberError = Tr(
    'أدخل رقمًا صحيحًا',
    'Entrez un nombre valide',
    'Enter a valid number',
  );
  static const conditionsTitle = Tr(
    'هل لديك أي من هذه الحالات؟',
    'Avez-vous l’une de ces situations ?',
    'Do you have any of these?',
  );
  static const heart = Tr('مرض في القلب', 'Maladie cardiaque', 'Heart disease');
  static const osteoporosis = Tr('هشاشة العظام', 'Ostéoporose', 'Osteoporosis');
  static const recentSurgery = Tr(
    'عملية جراحية حديثة',
    'Opération récente',
    'Recent surgery',
  );
  static const pregnancy = Tr('حمل', 'Grossesse', 'Pregnancy');
  static const cancer = Tr(
    'سرطان حالي أو سابق',
    'Cancer actuel ou passé',
    'Cancer now or in the past',
  );
  static const uncontrolled = Tr(
    'مرض مزمن غير مستقر، مثل السكري أو الضغط',
    'Maladie chronique mal contrôlée (diabète, tension…)',
    'A chronic illness that is not under control, such as diabetes or blood pressure',
  );
  static const doctorAgreed = Tr(
    'وافق طبيبي على أن أقوم بتمارين خفيفة',
    'Mon médecin est d’accord pour des exercices doux',
    'My doctor agreed that I can do gentle exercise',
  );
  static const floorAsk = Tr(
    'أستطيع النزول إلى الأرض والنهوض بسهولة',
    'Je peux m’allonger au sol et me relever facilement',
    'I can get down to the floor and up again easily',
  );
  static const balanceAsk = Tr(
    'توازني جيد عندما أقف',
    'J’ai un bon équilibre debout',
    'My balance is good when I stand',
  );
  static const activeAsk = Tr(
    'أتحرك أو أمشي في معظم الأيام',
    'Je bouge ou marche presque tous les jours',
    'I move or walk on most days',
  );
  static const triggerTitle = Tr(
    'ما الذي يزيد ألم ظهرك؟',
    'Qu’est-ce qui augmente votre mal de dos ?',
    'What makes your back pain worse?',
  );
  static const triggerBending = Tr(
    'الجلوس أو الانحناء',
    'Être assis ou se pencher',
    'Sitting or bending',
  );
  static const triggerStanding = Tr(
    'الوقوف أو المشي',
    'Être debout ou marcher',
    'Standing or walking',
  );
  static const triggerUnsure = Tr('لا أعرف', 'Je ne sais pas', 'I’m not sure');
  static const planTitle = Tr(
    'برنامجك المقترح',
    'Votre programme',
    'Your program',
  );
  static const tipsTitle = Tr(
    'نصائح لك أولًا',
    'D’abord, quelques conseils',
    'First, some tips',
  );
  static const sessionLength = Tr(
    'مدة الجلسة',
    'Durée de la séance',
    'Session length',
  );
  static const days = Tr('أيام التمرين', 'Jours d’exercice', 'Exercise days');
  static const planSummary = Tr(
    '4 أسابيع، ثم نراجع النتيجة معًا',
    '4 semaines, puis on fait le point',
    '4 weeks, then we review',
  );
  static const firstSession = Tr(
    'الجلسة الأولى',
    'Première séance',
    'First session',
  );
  static const aboutTime = Tr('حوالي', 'Environ', 'About');
  static const shorter = Tr(
    'التمارين المناسبة لك قليلة، لذلك جلستك أقصر من المدة المختارة.',
    'Peu d’exercices vous conviennent, la séance est donc plus courte que prévu.',
    'Few exercises suit you, so your session is shorter than you chose.',
  );
  static const uncovered = Tr(
    'لم نجد تمرينًا مناسبًا لك في هذه المناطق، فاستشر طبيبًا أو أخصائي علاج طبيعي',
    'Aucun exercice adapté pour ces zones, consultez un médecin ou un kinésithérapeute',
    'We found no suitable exercise for these areas, see a doctor or physiotherapist',
  );
  static const reminderScreen = Tr(
    'متى نذكّرك؟',
    'Quand vous le rappeler ?',
    'When should we remind you?',
  );
  static const reminderOn = Tr(
    'ذكّرني بموعد التمرين',
    'Me rappeler l’heure des exercices',
    'Remind me when it’s time',
  );
  static const reminderTime = Tr(
    'وقت التمرين',
    'Heure des exercices',
    'Exercise time',
  );
  static const reminderSecond = Tr(
    'تذكير ثانٍ بعد ساعة إذا لم أتمرن',
    'Second rappel une heure après si besoin',
    'Remind me again an hour later if I haven’t done it',
  );
  static const ramadan = Tr(
    'وقت مختلف في رمضان',
    'Horaire différent pendant le Ramadan',
    'Different time in Ramadan',
  );
  static const ramadanFirstDay = Tr(
    'أول يوم من رمضان',
    'Premier jour du Ramadan',
    'First day of Ramadan',
  );
  static const ramadanTime = Tr(
    'الوقت في رمضان',
    'Heure pendant le Ramadan',
    'Time in Ramadan',
  );
  static const standUp = Tr(
    'ذكّرني بالوقوف خلال النهار',
    'Me rappeler de me lever en journée',
    'Remind me to stand up during the day',
  );
  static const standUpDetail = Tr(
    'الساعة 10 و12 و15 و17',
    'À 10 h, 12 h, 15 h et 17 h',
    'At 10:00, 12:00, 15:00 and 17:00',
  );
  static const permissionDenied = Tr(
    'لم يُسمح بالإشعارات. يمكنك السماح بها من إعدادات الهاتف.',
    'Notifications refusées. Vous pouvez les autoriser dans les réglages du téléphone.',
    'Notifications are not allowed. You can allow them in your phone’s settings.',
  );
  static const startProgram = Tr(
    'ابدأ البرنامج',
    'Commencer le programme',
    'Start the program',
  );
  static const reminderChannel = Tr(
    'تذكير التمارين',
    'Rappels d’exercices',
    'Exercise reminders',
  );
  static const reminderTitle = Tr(
    'حان وقت تمارينك',
    'C’est l’heure de vos exercices',
    'Time for your exercises',
  );
  static const reminderBody = Tr(
    'دقائق قليلة تكفي. وإذا كان يومك صعبًا فاختر الجلسة الخفيفة.',
    'Quelques minutes suffisent. Journée difficile ? Choisissez la séance douce.',
    'A few minutes are enough. On a hard day, choose the gentle session.',
  );
  static const snooze = Tr('بعد 15 دقيقة', 'Dans 15 minutes', 'In 15 minutes');
  static const standUpChannel = Tr(
    'تذكير الوقوف',
    'Rappels pour se lever',
    'Stand-up reminders',
  );
  static const standUpTitle = Tr(
    'قف قليلًا',
    'Levez-vous un instant',
    'Stand up for a moment',
  );
  static const standUpBody = Tr(
    'امشِ دقيقة وحرّك كتفيك.',
    'Marchez une minute et bougez les épaules.',
    'Walk for a minute and move your shoulders.',
  );
  static const today = Tr('اليوم', 'Aujourd’hui', 'Today');
  static const progress = Tr('التقدم', 'Progrès', 'Progress');
  static const settings = Tr('الإعدادات', 'Réglages', 'Settings');
  static const todaySession = Tr(
    'جلسة اليوم',
    'Séance du jour',
    'Today’s session',
  );
  static const restDay = Tr('اليوم راحة', 'Jour de repos', 'Rest day');
  static const restDayBody = Tr(
    'الراحة جزء من البرنامج. يمكنك القيام بجلسة خفيفة إن أردت.',
    'Le repos fait partie du programme. Une séance douce reste possible.',
    'Rest is part of the program. You can still do a gentle session.',
  );
  static const doneToday = Tr(
    'أنهيت جلسة اليوم، أحسنت',
    'Séance du jour terminée, bravo',
    'Today’s session is done, well done',
  );
  static const nextSession = Tr(
    'الجلسة القادمة',
    'Prochaine séance',
    'Next session',
  );
  static const startSession = Tr(
    'ابدأ الجلسة',
    'Commencer la séance',
    'Start session',
  );
  static const hardDay = Tr(
    'يومي صعب، جلسة خفيفة من 3 دقائق',
    'Journée difficile, séance douce de 3 minutes',
    'Hard day, 3-minute gentle session',
  );
  static const tipToday = Tr(
    'نصيحة اليوم',
    'Conseil du jour',
    'Tip of the day',
  );
  static const getReady = Tr('استعد', 'Préparez-vous', 'Get ready');
  static const otherSide = Tr('بدّل الجهة', 'Changez de côté', 'Switch sides');
  static const eachSide = Tr('لكل جهة', 'de chaque côté', 'each side');
  static const hold = Tr('اثبت', 'Tenez', 'Hold for');
  static const whyThis = Tr(
    'لماذا هذا التمرين؟',
    'Pourquoi cet exercice ?',
    'Why this exercise?',
  );
  static const whyArea = Tr('اخترناه بسبب', 'Choisi pour', 'Chosen for');
  static const lowDose = Tr(
    'المصدر لا يحدد عددًا كاملًا، فاخترنا عددًا قليلًا.',
    'La source ne précise pas toute la dose, nous avons choisi peu de répétitions.',
    'The source does not give a full dose, so we chose a low one.',
  );
  static const reducedDose = Tr(
    'نبدأ بعدد أقل من المصدر ونزيده إذا ارتحت.',
    'Nous commençons sous la dose de la source et augmentons si vous êtes à l’aise.',
    'We start below the source’s dose and build up if you feel comfortable.',
  );
  static const hurts = Tr('هذا يؤلمني', 'Ça me fait mal', 'This hurts me');
  static const hurtsTitle = Tr(
    'توقف عن هذا التمرين',
    'Arrêtez cet exercice',
    'Stop this exercise',
  );
  static const hurtsBody = Tr(
    'لن نعرضه عليك مجددًا. إذا كان الألم حادًا أو في الصدر، أنهِ الجلسة واطلب المساعدة.',
    'Nous ne vous le proposerons plus. Si la douleur est vive ou dans la poitrine, arrêtez la séance et demandez de l’aide.',
    'We won’t offer it again. If the pain is sharp or in your chest, end the session and get help.',
  );
  static const replaceLighter = Tr(
    'بدّله بتمرين أخف',
    'Le remplacer par un exercice plus doux',
    'Swap for a lighter exercise',
  );
  static const skipExercise = Tr(
    'تجاوز التمرين',
    'Passer cet exercice',
    'Skip this exercise',
  );
  static const endSession = Tr(
    'إنهاء الجلسة',
    'Terminer la séance',
    'End session',
  );
  static const endAsk = Tr(
    'هل تريد إنهاء الجلسة؟',
    'Terminer la séance ?',
    'End the session?',
  );
  static const keepGoing = Tr('أتابع', 'Continuer', 'Keep going');
  static const pause = Tr('إيقاف مؤقت', 'Pause', 'Pause');
  static const resume = Tr('متابعة', 'Reprendre', 'Resume');
  static const rateTitle = Tr(
    'كيف كانت الجلسة؟',
    'Comment s’est passée la séance ?',
    'How was the session?',
  );
  static const ratePain = Tr(
    'الألم الآن',
    'La douleur maintenant',
    'Your pain now',
  );
  static const rateEffort = Tr(
    'صعوبة الجلسة',
    'Difficulté de la séance',
    'How hard was it?',
  );
  static const easy = Tr('سهلة', 'Facile', 'Easy');
  static const ok = Tr('مناسبة', 'Bien', 'Just right');
  static const hard = Tr('صعبة', 'Difficile', 'Hard');
  static const save = Tr('حفظ', 'Enregistrer', 'Save');
  static const resultSame = Tr(
    'سنواصل على هذا المستوى.',
    'Nous continuons à ce niveau.',
    'We will keep this level.',
  );
  static const resultUp = Tr(
    'كانت جلستاك الأخيرتان مريحتين، لذلك سنزيد العدد قليلًا.',
    'Vos deux dernières séances étaient confortables, nous augmentons un peu.',
    'Your last two sessions were comfortable, so we will do a little more.',
  );
  static const resultDown = Tr(
    'سنخفف الجلسة القادمة.',
    'La prochaine séance sera plus légère.',
    'Your next session will be lighter.',
  );
  static const resultPain = Tr(
    'زاد الألم، لذلك سنخفف التمارين. إذا زاد مرة أخرى فسنوقف البرنامج.',
    'La douleur a augmenté, nous allégeons. Si cela se répète, nous arrêterons le programme.',
    'Your pain went up, so we will go lighter. If it happens again, we will stop the program.',
  );
  static const stoppedTitle = Tr(
    'أوقفنا برنامجك',
    'Nous avons arrêté votre programme',
    'We stopped your program',
  );
  static const stoppedBody = Tr(
    'زاد ألمك بعد جلستين متتاليتين. ننصحك باستشارة طبيب قبل المتابعة.',
    'Votre douleur a augmenté après deux séances de suite. Consultez un médecin avant de continuer.',
    'Your pain rose after two sessions in a row. Please see a doctor before you continue.',
  );
  static const recheck = Tr(
    'إعادة أسئلة السلامة',
    'Refaire la vérification de sécurité',
    'Repeat the safety check',
  );
  static const finishedTitle = Tr(
    'أكملت أربعة أسابيع',
    'Quatre semaines terminées',
    'You finished four weeks',
  );
  static const finishedBetter = Tr(
    'انخفض ألمك منذ البداية. يمكنك بدء برنامج جديد للحفاظ على التحسن.',
    'Votre douleur a diminué depuis le début. Un nouveau programme aidera à maintenir ce progrès.',
    'Your pain is lower than when you began. A new program can help you keep it that way.',
  );
  static const finishedSame = Tr(
    'لم ينخفض ألمك كما نأمل. ننصحك باستشارة طبيب أو أخصائي علاج طبيعي قبل برنامج جديد.',
    'Votre douleur n’a pas diminué comme espéré. Consultez un médecin ou un kinésithérapeute avant un nouveau programme.',
    'Your pain has not gone down as hoped. See a doctor or physiotherapist before a new program.',
  );
  static const newProgram = Tr(
    'برنامج جديد',
    'Nouveau programme',
    'New program',
  );
  static const sessionsDone = Tr(
    'جلسات منجزة',
    'séances faites',
    'sessions done',
  );
  static const totalMinutes = Tr(
    'دقائق تمرين',
    'minutes d’exercice',
    'minutes of exercise',
  );
  static const painTrend = Tr(
    'تغيّر الألم',
    'Évolution de la douleur',
    'Pain over time',
  );
  static const painStart = Tr('البداية', 'Début', 'Start');
  static const painNow = Tr('الآن', 'Maintenant', 'Now');
  static const noData = Tr(
    'سيظهر تقدمك هنا بعد أول جلسة.',
    'Vos progrès apparaîtront ici après la première séance.',
    'Your progress will appear here after your first session.',
  );
  static const noGuilt = Tr(
    'فاتك يوم؟ لا بأس، تابع من حيث توقفت.',
    'Un jour manqué ? Ce n’est pas grave, reprenez où vous en étiez.',
    'Missed a day? That’s fine, carry on from where you were.',
  );
  static const voice = Tr('الإرشاد الصوتي', 'Guidage vocal', 'Voice guidance');
  static const reminders = Tr('التذكير', 'Rappels', 'Reminders');
  static const program = Tr('البرنامج', 'Programme', 'Program');
  static const editProfile = Tr(
    'تعديل معلوماتي',
    'Modifier mes informations',
    'Edit my details',
  );
  static const changeAreas = Tr(
    'تغيير مناطق الألم',
    'Changer les zones de douleur',
    'Change painful areas',
  );
  static const changeAreasDetail = Tr(
    'يبدأ برنامجًا جديدًا',
    'Démarre un nouveau programme',
    'Starts a new program',
  );
  static const deleteData = Tr(
    'حذف كل بياناتي',
    'Supprimer toutes mes données',
    'Delete all my data',
  );
  static const deleteAsk = Tr(
    'سيُحذف برنامجك وتقدمك ومعلوماتك نهائيًا.',
    'Votre programme, vos progrès et vos informations seront définitivement supprimés.',
    'Your program, progress and details will be permanently deleted.',
  );
  static const delete = Tr('حذف', 'Supprimer', 'Delete');
  static const about = Tr('حول التطبيق', 'À propos', 'About');
  static const imageCredit = Tr(
    'بيانات بعض التمارين من RepDB (repdb.co)',
    'Exercise data by RepDB (repdb.co)',
    'Exercise data by RepDB (repdb.co)',
  );
  static const imageCreditOwn = Tr(
    'بقية الرسوم من إنجازنا.',
    'Les autres dessins sont les nôtres.',
    'The other drawings are our own.',
  );

  /// Monday first, as in [DateTime.weekday].
  static const weekdays = [
    Tr('الاثنين', 'lun.', 'Mon'),
    Tr('الثلاثاء', 'mar.', 'Tue'),
    Tr('الأربعاء', 'mer.', 'Wed'),
    Tr('الخميس', 'jeu.', 'Thu'),
    Tr('الجمعة', 'ven.', 'Fri'),
    Tr('السبت', 'sam.', 'Sat'),
    Tr('الأحد', 'dim.', 'Sun'),
  ];
}
