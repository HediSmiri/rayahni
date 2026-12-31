import 'tr.dart';

enum Area {
  head,
  neck,
  shoulder,
  chest,
  upperBack,
  lowerBack,
  abdomen,
  elbow,
  wrist,
  hip,
  knee,
  ankle;

  /// Head, chest and abdomen get a referral and never exercises.
  bool get hasExercises =>
      this != Area.head && this != Area.chest && this != Area.abdomen;

  Tr get label => switch (this) {
    Area.head => const Tr('الرأس', 'Tête', 'Head'),
    Area.neck => const Tr('الرقبة', 'Cou', 'Neck'),
    Area.shoulder => const Tr('الكتف', 'Épaule', 'Shoulder'),
    Area.chest => const Tr('الصدر', 'Poitrine', 'Chest'),
    Area.upperBack => const Tr('أعلى الظهر', 'Haut du dos', 'Upper back'),
    Area.lowerBack => const Tr('أسفل الظهر', 'Bas du dos', 'Lower back'),
    Area.abdomen => const Tr('البطن', 'Ventre', 'Abdomen'),
    Area.elbow => const Tr('المرفق', 'Coude', 'Elbow'),
    Area.wrist => const Tr('المعصم واليد', 'Poignet et main', 'Wrist and hand'),
    Area.hip => const Tr('الورك', 'Hanche', 'Hip'),
    Area.knee => const Tr('الركبة', 'Genou', 'Knee'),
    Area.ankle => const Tr(
      'الكاحل والقدم',
      'Cheville et pied',
      'Ankle and foot',
    ),
  };
}

/// How quickly someone who answers "yes" needs care, most urgent first.
enum Urgency { emergency, urgent, doctor }

/// One yes/no question: "do any of these apply to you?"
class SafetyQuestion {
  const SafetyQuestion(this.urgency, this.items, this.source);

  final Urgency urgency;
  final List<Tr> items;
  final String source;
}

const _chest = 'https://www.nhs.uk/symptoms/chest-pain/';
const _back = 'https://www.nhs.uk/conditions/back-pain/';
const _neck = 'https://www.nhs.uk/conditions/neck-pain/';
const _neckInform =
    'https://nhsinform.scot/illnesses-and-conditions/muscle-bone-and-joints/neck-and-back-problems-and-conditions/neck-problems';
const _neckElht =
    'https://www.elht.nhs.uk/application/files/4615/2293/8231/Neck_Pain_-_Patient_Information_and_Exercises_-_PHYSIO_001.pdf';
const _shoulder = 'https://www.nhs.uk/symptoms/shoulder-pain/';
const _elbow = 'https://www.nhs.uk/symptoms/elbow-and-arm-pain/';
const _wrist = 'https://www.nhs.uk/symptoms/hand-pain/wrist-pain/';
const _hip = 'https://www.nhs.uk/symptoms/hip-pain/';
const _knee = 'https://www.nhs.uk/symptoms/knee-pain/';
const _ankle = 'https://www.nhs.uk/conditions/foot-pain/ankle-pain/';

/// Asked to everyone, before any area.
const generalQuestions = <SafetyQuestion>[
  SafetyQuestion(Urgency.emergency, [
    Tr(
      'ألم أو ضغط في الصدر مفاجئ أو لا يزول',
      'Douleur ou pression dans la poitrine, soudaine ou persistante',
      'Sudden or persistent chest pain or pressure',
    ),
    Tr(
      'ألم في الصدر ينتشر إلى الذراع أو الرقبة أو الفك أو البطن أو الظهر',
      'Douleur de la poitrine qui irradie vers le bras, le cou, la mâchoire, le ventre ou le dos',
      'Chest pain spreading to your arm, neck, jaw, stomach or back',
    ),
    Tr(
      'ألم في الصدر مع تعرّق أو غثيان أو دوخة أو ضيق تنفس',
      'Douleur de la poitrine avec sueurs, nausées, vertiges ou essoufflement',
      'Chest pain with sweating, sickness, light-headedness or breathlessness',
    ),
  ], _chest),
];

const _spine = <SafetyQuestion>[
  SafetyQuestion(Urgency.emergency, [
    Tr(
      'ألم أو وخز أو ضعف أو خدر في الساقين معًا',
      'Douleur, fourmillements, faiblesse ou engourdissement dans les deux jambes',
      'Pain, tingling, weakness or numbness in both legs',
    ),
    Tr(
      'فقدان الإحساس حول الأعضاء التناسلية أو الشرج',
      'Perte de sensibilité autour des organes génitaux ou de l’anus',
      'Loss of feeling around your genitals or anus',
    ),
    Tr(
      'تغيّر جديد في التحكم بالبول أو البراز',
      'Changement récent du contrôle de la vessie ou des intestins',
      'A new change in bladder or bowel control',
    ),
    Tr(
      'بدأ الألم بعد حادث خطير',
      'La douleur a commencé après un accident grave',
      'The pain started after a serious accident',
    ),
  ], _back),
  SafetyQuestion(Urgency.urgent, [
    Tr(
      'ألم شديد بدأ فجأة أو يزداد بسرعة',
      'Douleur forte apparue soudainement ou qui s’aggrave vite',
      'Severe pain that started suddenly or is quickly getting worse',
    ),
    Tr(
      'حمى أو قشعريرة أو شعور عام بالمرض',
      'Fièvre, frissons ou sensation générale de maladie',
      'Fever, shivering or feeling generally unwell',
    ),
  ], _back),
  SafetyQuestion(Urgency.doctor, [
    Tr(
      'نقص في الوزن دون سبب واضح',
      'Perte de poids inexpliquée',
      'Unexplained weight loss',
    ),
    Tr(
      'كتلة أو انتفاخ في الظهر',
      'Une bosse ou un gonflement dans le dos',
      'A lump or swelling in your back',
    ),
    Tr(
      'ألم يزداد ليلًا أو عند السعال أو العطس',
      'Douleur pire la nuit, ou en toussant ou éternuant',
      'Pain that is worse at night, or when coughing or sneezing',
    ),
  ], _back),
];

const safetyQuestions = <Area, List<SafetyQuestion>>{
  Area.upperBack: _spine,
  Area.lowerBack: _spine,
  Area.neck: [
    SafetyQuestion(Urgency.emergency, [
      Tr(
        'فقدان الإحساس أو وخز أو ضعف في الساقين أو الذراعين معًا',
        'Perte de sensibilité, fourmillements ou faiblesse dans les deux jambes ou les deux bras',
        'Loss of feeling, tingling or weakness in both legs or both arms',
      ),
      Tr(
        'صعوبة جديدة في استعمال اليدين أو تحريك الساقين',
        'Difficulté récente à utiliser les mains ou à bouger les jambes',
        'New difficulty using your hands or moving your legs',
      ),
      Tr(
        'تغيّر جديد في التحكم بالبول أو البراز',
        'Changement récent du contrôle de la vessie ou des intestins',
        'A new change in bladder or bowel control',
      ),
      Tr(
        'بدأ الألم بعد حادث أو سقوط قوي',
        'La douleur a commencé après un accident ou une chute violente',
        'The pain started after an accident or a hard fall',
      ),
    ], _neckElht),
    SafetyQuestion(Urgency.urgent, [
      Tr(
        'مشاكل في التوازن أو المشي منذ بدء الألم',
        'Troubles de l’équilibre ou de la marche depuis le début de la douleur',
        'Problems with balance or walking since the pain started',
      ),
      Tr(
        'خدر أو وخز أو ضعف يزداد في ذراع، أو ذراع باردة',
        'Engourdissement, fourmillements ou faiblesse croissante d’un bras, ou bras froid',
        'Worsening numbness, tingling or weakness in an arm, or a cold arm',
      ),
      Tr(
        'صداع شديد مع ألم الرقبة',
        'Fort mal de tête avec la douleur au cou',
        'A severe headache with the neck pain',
      ),
    ], _neckInform),
    SafetyQuestion(Urgency.doctor, [
      Tr(
        'شعور عام بالمرض أو حمى مع ألم الرقبة',
        'Sensation de maladie ou fièvre avec la douleur au cou',
        'Feeling unwell or feverish with the neck pain',
      ),
      Tr(
        'تشوش الرؤية أو طنين في الأذن أو دوخة',
        'Vision floue, bourdonnements d’oreille ou vertiges',
        'Blurred vision, ringing in your ears or dizziness',
      ),
    ], _neckInform),
  ],
  Area.shoulder: [
    SafetyQuestion(Urgency.urgent, [
      Tr(
        'ألم مفاجئ أو شديد جدًا، أو ألم شديد في الكتفين معًا',
        'Douleur soudaine ou très forte, ou forte douleur aux deux épaules',
        'Sudden or very bad pain, or severe pain in both shoulders',
      ),
      Tr(
        'لا تستطيع تحريك ذراعك، أو بدأ الألم بعد سقوط أو إصابة',
        'Impossible de bouger le bras, ou douleur après une chute ou une blessure',
        'You cannot move your arm, or it started after a fall or injury',
      ),
      Tr(
        'تغيّر شكل الذراع أو الكتف أو تورّم شديد',
        'Bras ou épaule déformé ou très enflé',
        'Your arm or shoulder has changed shape or is badly swollen',
      ),
      Tr(
        'وخز لا يزول، أو فقدان الإحساس، أو سخونة أو برودة عند اللمس',
        'Fourmillements persistants, perte de sensibilité, ou zone chaude ou froide au toucher',
        'Tingling that stays, no feeling, or hot or cold to touch',
      ),
      Tr(
        'حمى أو شعور عام بالمرض',
        'Fièvre ou sensation générale de maladie',
        'Fever or feeling unwell',
      ),
    ], _shoulder),
    SafetyQuestion(Urgency.doctor, [
      Tr(
        'الألم يزداد، أو يصعب جدًا تحريك الكتف',
        'La douleur s’aggrave, ou il est très difficile de bouger l’épaule',
        'The pain is getting worse, or moving your shoulder is very difficult',
      ),
    ], _shoulder),
  ],
  Area.elbow: [
    SafetyQuestion(Urgency.emergency, [
      Tr(
        'ألم مفاجئ في الذراع مع ضغط أو ثقل في الصدر',
        'Douleur soudaine au bras avec pression ou lourdeur dans la poitrine',
        'Sudden arm pain with pressure or heaviness across your chest',
      ),
      Tr(
        'سمعت فرقعة عند الإصابة أو تغيّر شكل الذراع',
        'Craquement au moment de la blessure ou bras déformé',
        'You heard a snap when injured, or your arm has changed shape',
      ),
      Tr(
        'ألم شديد مع صعوبة تحريك الذراع، أو خدر أو وخز فيها',
        'Forte douleur avec difficulté à bouger le bras, engourdissement ou fourmillements',
        'Severe pain with difficulty moving the arm, or numbness or tingling',
      ),
    ], _elbow),
    SafetyQuestion(Urgency.urgent, [
      Tr(
        'ألم يظهر مع الجهد ويزول مع الراحة',
        'Douleur à l’effort qui disparaît au repos',
        'Pain that comes with exercise and goes away with rest',
      ),
      Tr(
        'تورّم مع حمى أو قشعريرة',
        'Gonflement avec fièvre ou frissons',
        'Swelling with fever or shivering',
      ),
    ], _elbow),
  ],
  Area.wrist: [
    SafetyQuestion(Urgency.urgent, [
      Tr(
        'ألم شديد، أو لا تستطيع تحريك المعصم أو الإمساك بالأشياء',
        'Douleur intense, ou impossible de bouger le poignet ou de tenir un objet',
        'Severe pain, or you cannot move your wrist or hold things',
      ),
      Tr(
        'سمعت فرقعة أو طقطقة عند الإصابة',
        'Craquement au moment de la blessure',
        'You heard a snap, grinding or popping when injured',
      ),
      Tr(
        'تغيّر شكل المعصم أو لونه',
        'Le poignet a changé de forme ou de couleur',
        'Your wrist has changed shape or colour',
      ),
      Tr(
        'فقدان الإحساس في اليد أو جزء منها',
        'Perte de sensibilité dans la main ou une partie',
        'Loss of feeling in part or all of your hand',
      ),
    ], _wrist),
    SafetyQuestion(Urgency.doctor, [
      Tr(
        'وخز متكرر في اليد أو المعصم',
        'Fourmillements dans la main ou le poignet',
        'Tingling in your hand or wrist',
      ),
      Tr(
        'المعصم مؤلم وساخن ومتورّم ومتيبّس',
        'Poignet douloureux, chaud, enflé et raide',
        'Your wrist is painful, warm, swollen and stiff',
      ),
    ], _wrist),
  ],
  Area.hip: [
    SafetyQuestion(Urgency.emergency, [
      Tr(
        'ألم شديد في الورك بعد سقوط أو إصابة',
        'Forte douleur à la hanche après une chute ou une blessure',
        'Severe hip pain after a fall or injury',
      ),
      Tr(
        'لا تستطيع المشي أو تحميل وزنك على ساقك',
        'Impossible de marcher ou de prendre appui sur la jambe',
        'You cannot walk or put weight on your leg',
      ),
      Tr(
        'وخز أو فقدان الإحساس في الورك أو الساق بعد إصابة',
        'Fourmillements ou perte de sensibilité après une blessure',
        'Tingling or loss of feeling in your hip or leg after an injury',
      ),
    ], _hip),
    SafetyQuestion(Urgency.urgent, [
      Tr(
        'ألم شديد بدأ فجأة دون إصابة',
        'Forte douleur soudaine sans blessure',
        'Severe pain that started suddenly without an injury',
      ),
      Tr(
        'الورك متورّم وساخن أو تغيّر لون الجلد حوله',
        'Hanche enflée et chaude, ou peau qui a changé de couleur',
        'Your hip is swollen and hot, or the skin has changed colour',
      ),
      Tr(
        'حمى أو شعور عام بالمرض مع الألم',
        'Fièvre ou sensation de maladie avec la douleur',
        'Fever or feeling unwell with the pain',
      ),
    ], _hip),
    SafetyQuestion(Urgency.doctor, [
      Tr(
        'تيبّس في الورك يدوم أكثر من 30 دقيقة بعد الاستيقاظ',
        'Raideur de plus de 30 minutes au réveil',
        'Stiffness for more than 30 minutes after waking up',
      ),
      Tr(
        'ألم يزداد أو يتكرر أو يمنعك من نشاطك أو نومك',
        'Douleur qui s’aggrave, revient, ou gêne vos activités ou votre sommeil',
        'Pain that is getting worse, keeps coming back, or stops normal activities or sleep',
      ),
    ], _hip),
  ],
  Area.knee: [
    SafetyQuestion(Urgency.urgent, [
      Tr(
        'ألم شديد جدًا، أو لا تستطيع تحريك الركبة أو الوقوف عليها',
        'Douleur très forte, ou impossible de bouger le genou ou de prendre appui',
        'Very bad pain, or you cannot move the knee or put weight on it',
      ),
      Tr(
        'تورّم شديد أو تغيّر في شكل الركبة',
        'Genou très enflé ou déformé',
        'Your knee is badly swollen or has changed shape',
      ),
      Tr(
        'الركبة تعلق أو تخونك أو تطقطق بألم',
        'Le genou se bloque, lâche ou craque douloureusement',
        'Your knee locks, gives way or clicks painfully',
      ),
      Tr(
        'حمى أو قشعريرة مع احمرار أو سخونة حول الركبة',
        'Fièvre ou frissons avec rougeur ou chaleur autour du genou',
        'Fever or shivering with redness or heat around the knee',
      ),
    ], _knee),
  ],
  Area.ankle: [
    SafetyQuestion(Urgency.urgent, [
      Tr(
        'ألم شديد، أو لا تستطيع المشي',
        'Douleur intense, ou impossible de marcher',
        'Severe pain, or you cannot walk',
      ),
      Tr(
        'تغيّر شكل الكاحل أو القدم أو زاويتها غريبة',
        'Cheville ou pied déformé ou dans un angle anormal',
        'Your ankle or foot has changed shape or is at an odd angle',
      ),
      Tr(
        'سمعت فرقعة أو طقطقة عند الإصابة',
        'Craquement au moment de la blessure',
        'You heard a snap, grinding or popping when injured',
      ),
      Tr(
        'دوخة أو غثيان من شدة الألم',
        'Vertiges ou nausées à cause de la douleur',
        'You feel faint, dizzy or sick from the pain',
      ),
    ], _ankle),
    SafetyQuestion(Urgency.doctor, [
      Tr(
        'وخز أو فقدان الإحساس في القدم',
        'Fourmillements ou perte de sensibilité dans le pied',
        'Tingling or loss of feeling in your foot',
      ),
      Tr(
        'لديك سكري مع ألم في القدم',
        'Vous avez du diabète et mal au pied',
        'You have diabetes and foot pain',
      ),
      Tr(
        'ألم يزداد أو يتكرر أو يمنعك من نشاطك',
        'Douleur qui s’aggrave, revient ou gêne vos activités',
        'Pain that is getting worse, keeps coming back or stops normal activities',
      ),
    ], _ankle),
  ],
};

/// Questions for a selection. Areas sharing a list are asked once, and the
/// most urgent ones come first.
List<SafetyQuestion> questionsFor(Iterable<Area> areas) {
  final seen = <SafetyQuestion>{...generalQuestions};
  for (final a in areas) {
    seen.addAll(safetyQuestions[a] ?? const []);
  }
  final list = seen.toList();
  return [for (final u in Urgency.values) ...list.where((q) => q.urgency == u)];
}

class Tip {
  const Tip(this.text, this.source);

  final Tr text;
  final String source;
}

const _backTips = [
  Tip(
    Tr(
      'ابقَ نشيطًا وواصل حياتك اليومية قدر الإمكان، ولا تلزم السرير طويلًا.',
      'Restez actif et poursuivez vos activités ; évitez de rester longtemps au lit.',
      'Stay active and keep up daily activities. Don’t stay in bed for long periods.',
    ),
    _back,
  ),
  Tip(
    Tr(
      'ضع شيئًا دافئًا ملفوفًا بمنشفة عند التيبّس أو التشنج، وشيئًا باردًا ملفوفًا عند الألم والتورم.',
      'Chaleur enveloppée dans un linge pour la raideur, froid enveloppé pour la douleur et le gonflement.',
      'Use wrapped heat for stiffness or spasm, and wrapped cold for pain and swelling.',
    ),
    _back,
  ),
  Tip(
    Tr(
      'المشي والسباحة قد يساعدان أيضًا. أوقف أي تمرين يزيد الألم.',
      'La marche et la natation peuvent aussi aider. Arrêtez tout exercice qui augmente la douleur.',
      'Walking and swimming may also help. Stop any exercise that makes the pain worse.',
    ),
    _back,
  ),
];

const tips = <Area, List<Tip>>{
  Area.neck: [
    Tip(
      Tr(
        'لا تُبقِ رقبتك في وضع واحد طويلًا، مثل الجلوس أمام المكتب.',
        'Ne gardez pas le cou longtemps dans la même position, par exemple au bureau.',
        'Don’t keep your neck in one position for long, such as at a desk.',
      ),
      _neck,
    ),
    Tip(
      Tr(
        'نم على وسادة منخفضة ومتماسكة، وتجنب النوم على بطنك.',
        'Dormez sur un oreiller bas et ferme, et évitez de dormir sur le ventre.',
        'Sleep on a low, firm pillow and avoid sleeping on your front.',
      ),
      _neck,
    ),
    Tip(
      Tr(
        'لا تقد السيارة أو الدراجة إذا كنت لا تستطيع تدوير رقبتك جيدًا.',
        'Ne conduisez pas et ne faites pas de vélo si vous tournez mal le cou.',
        'Don’t drive or cycle if you find it hard to turn your neck.',
      ),
      _neck,
    ),
  ],
  Area.shoulder: [
    Tip(
      Tr(
        'حرّك كتفك بلطف ولا توقف استعماله تمامًا.',
        'Bougez doucement l’épaule et ne cessez pas complètement de l’utiliser.',
        'Keep gently moving your shoulder and don’t stop using it completely.',
      ),
      _shoulder,
    ),
    Tip(
      Tr(
        'اجلس وخلف أسفل ظهرك وسادة، وأرح ذراعك على وسادة في حضنك.',
        'Asseyez-vous avec un coussin dans le bas du dos et le bras posé sur un coussin.',
        'Sit with a cushion behind your lower back and rest your arm on a cushion in your lap.',
      ),
      _shoulder,
    ),
    Tip(
      Tr(
        'التحسن يحتاج إلى وقت، فالتمارين تُجرى عادة من 6 إلى 8 أسابيع.',
        'Il faut du temps : les exercices se font en général pendant 6 à 8 semaines.',
        'It takes time: exercises are usually done for 6 to 8 weeks.',
      ),
      _shoulder,
    ),
  ],
  Area.upperBack: _backTips,
  Area.lowerBack: _backTips,
  Area.elbow: [
    Tip(
      Tr(
        'ضع كمادة ملفوفة بمنشفة على ذراعك من 10 إلى 15 دقيقة كل بضع ساعات في أول يومين.',
        'Appliquez une compresse enveloppée 10 à 15 minutes toutes les quelques heures, les deux premiers jours.',
        'Apply a wrapped pack to your arm for 10 to 15 minutes every few hours for the first couple of days.',
      ),
      _elbow,
    ),
    Tip(
      Tr(
        'ارفع ذراعك إذا كانت متورمة.',
        'Surélevez le bras s’il est enflé.',
        'Raise your arm if it’s swollen.',
      ),
      _elbow,
    ),
  ],
  Area.wrist: [
    Tip(
      Tr(
        'خفف الأنشطة التي تسبب الألم مثل الكتابة الطويلة على لوحة المفاتيح.',
        'Réduisez les activités douloureuses, comme taper longtemps au clavier.',
        'Cut down on activities that cause pain, such as long typing.',
      ),
      _wrist,
    ),
    Tip(
      Tr(
        'لا ترفع أشياء ثقيلة ولا تشدّ قبضتك بقوة.',
        'Ne portez pas d’objets lourds et ne serrez rien trop fort.',
        'Don’t lift heavy objects or grip anything too tightly.',
      ),
      _wrist,
    ),
  ],
  Area.hip: [
    Tip(
      Tr(
        'واصل الحركة دون إجهاد، وتجنب حمل الأشياء الثقيلة.',
        'Continuez à bouger sans excès et évitez de porter des charges lourdes.',
        'Keep moving without overdoing it, and avoid carrying heavy things.',
      ),
      _hip,
    ),
    Tip(
      Tr(
        'تجنب الكراسي المنخفضة لأنها تزيد الضغط على الورك.',
        'Évitez les sièges bas, qui augmentent la pression sur la hanche.',
        'Avoid low chairs, which put extra pressure on your hips.',
      ),
      _hip,
    ),
    Tip(
      Tr(
        'البس حذاءً مريحًا بنعل ليّن يمتص الصدمات.',
        'Portez des chaussures confortables à semelle souple et amortissante.',
        'Wear comfortable, shock-absorbing shoes with soft soles.',
      ),
      _hip,
    ),
  ],
  Area.knee: [
    Tip(
      Tr(
        'خفف الحمل على الركبة، مثل تجنب الوقوف الطويل.',
        'Soulagez le genou, par exemple en évitant de rester longtemps debout.',
        'Keep weight off your knee, for example by avoiding long periods of standing.',
      ),
      _knee,
    ),
    Tip(
      Tr(
        'ضع كمادة باردة ملفوفة بمنشفة حتى 20 دقيقة كل ساعتين أو ثلاث.',
        'Froid enveloppé dans un linge, 20 minutes maximum, toutes les 2 à 3 heures.',
        'Use a wrapped ice pack for up to 20 minutes every 2 to 3 hours.',
      ),
      _knee,
    ),
  ],
  Area.ankle: [
    Tip(
      Tr(
        'أرح كاحلك وارفعه عندما تستطيع، وتجنب المشي أو الوقوف الطويل.',
        'Reposez et surélevez la cheville quand vous le pouvez ; évitez de marcher ou rester debout longtemps.',
        'Rest and raise your ankle when you can, and avoid long walking or standing.',
      ),
      _ankle,
    ),
    Tip(
      Tr(
        'البس حذاءً واسعًا بكعب منخفض ونعل ليّن.',
        'Portez des chaussures larges, à talon bas et semelle souple.',
        'Wear wide shoes with a low heel and a soft sole.',
      ),
      _ankle,
    ),
  ],
};
