import 'areas.dart';
import 'tr.dart';

/// Order of a session: warm-up, stretch, strengthening, cool-down.
enum Phase { mobility, stretch, strength }

enum Position { sitting, standing, floor }

/// Properties the program engine uses to exclude exercises.
enum Tag { flexion, extension, highLoad, balance }

class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.how,
    required this.why,
    required this.areas,
    required this.phase,
    required this.position,
    required this.reps,
    required this.source,
    required this.sourceName,
    this.holdSeconds = 0,
    this.sets = 1,
    this.perSide = false,
    this.doseFromSource = true,
    this.frames = 0,
    this.stresses = const {},
    this.tags = const {},
  });

  final String id;
  final Tr name;
  final Tr how;
  final Tr why;
  final Set<Area> areas;
  final Phase phase;
  final Position position;

  /// Full dose in the source. The engine never goes above it.
  final int reps;
  final int holdSeconds;
  final int sets;
  final bool perSide;

  /// False when the source describes the exercise without a full dose, in
  /// which case a deliberately low one is used and the user is told so.
  final bool doseFromSource;

  final String source;
  final String sourceName;

  /// Number of still images. Zero means one animated image.
  final int frames;

  /// Areas that carry load here: skipped when they hurt and the exercise is
  /// not meant for them.
  final Set<Area> stresses;
  final Set<Tag> tags;

  String get thumbnail => 'assets/ex/thumb/$id.webp';

  List<String> get images => frames == 0
      ? ['assets/ex/$id.webp']
      : [for (var i = 0; i < frames; i++) 'assets/ex/${id}_$i.webp'];
}

const _nhsFlex =
    'https://www.nhs.uk/live-well/exercise/strength-and-flexibility-exercises/flexibility-exercises/';
const _aaosShoulder =
    'https://www.orthoinfo.org/recovery/rotator-cuff-and-shoulder-conditioning-program';
const _aaosSpine =
    'https://www.orthoinfo.org/bodypart/back/spine-conditioning-program';
const _aaosKnee =
    'https://www.orthoinfo.org/bodypart/kneelower-leg/knee-conditioning-program';
const _aaosHip =
    'https://www.orthoinfo.org/globalassets/pdfs/hip-conditioning-program-2026.pdf';
const _aaosFoot =
    'https://www.orthoinfo.org/recovery/foot-and-ankle-conditioning-program/';
const _berkshire =
    'https://www.berkshirehealthcare.nhs.uk/media/i3zle0z3/bh1165t-mid-back-pain-v1-feb-2026.pdf';
const _elht =
    'https://elht.nhs.uk/services/integrated-msk-pain-and-rheumatology-service/back-pain-general-mobility-exercises';
const _cuhBack =
    'https://www.cuh.nhs.uk/patient-information/back-mobility-exercises/';
const _cuhWrist =
    'https://www.cuh.nhs.uk/patient-information/wrist-range-of-movement-exercises/';
const _kchNeck =
    'https://www.kch.nhs.uk/wp-content/uploads/2023/01/pl-951.1-neck-pain.pdf';
const _kchBack =
    'https://www.kch.nhs.uk/wp-content/uploads/2023/01/pl-950.1-lower-back-pain.pdf';
const _uhsPosture =
    'https://www.uhs.nhs.uk/Media/UHS-website-2019/Patientinformation/Respiratory/Exercises-to-improve-your-posture-562-PIL.pdf';
const _uhsAnkle =
    'https://www.uhs.nhs.uk/Media/UHS-website-2019/Patientinformation/Medicinestherapiesandanaesthetics/Ankle-mobilising-exercises-3889-PIL.pdf';
const _leeds = 'https://www.leedsth.nhs.uk/patients/resources/elbow-exercises/';
const _sussex =
    'https://www.uhsussex.nhs.uk/wp-content/uploads/2025/05/2521-Elbow-and-wrist-exercises-2025.pdf';

const _aaos = 'AAOS OrthoInfo';

const exercises = <Exercise>[
  // Neck and shoulders
  Exercise(
    id: 'neck_tilt',
    name: Tr('إمالة الرأس جانبًا', 'Inclinaison de la tête', 'Head side tilt'),
    how: Tr(
      'اجلس أو قف مستقيمًا وأرخِ كتفيك. أمِل رأسك ببطء نحو كتفك دون رفع الكتف، اثبت قليلًا، ثم عد وبدّل الجهة.',
      'Tenez-vous droit, épaules relâchées. Inclinez lentement la tête vers une épaule sans la lever, tenez, revenez, puis changez de côté.',
      'Sit or stand tall with relaxed shoulders. Slowly tilt your head towards one shoulder without lifting it, hold, return, then switch sides.',
    ),
    why: Tr(
      'يمدّ عضلات جانب الرقبة التي تتيبّس من الثبات طويلًا أمام الشاشة.',
      'Étire les muscles latéraux du cou, raidis par une position prolongée.',
      'Stretches the sides of the neck, which stiffen when you hold one position for long.',
    ),
    areas: {Area.neck, Area.shoulder},
    phase: Phase.stretch,
    position: Position.sitting,
    reps: 3,
    holdSeconds: 5,
    perSide: true,
    source: _nhsFlex,
    sourceName: 'NHS',
  ),
  Exercise(
    id: 'neck_turn',
    name: Tr('تدوير الرأس', 'Rotation de la tête', 'Head turn'),
    how: Tr(
      'انظر إلى الأمام وأبقِ كتفيك ثابتتين. أدر رأسك ببطء نحو اليمين قدر ما يريحك، اثبت، ثم عد وأدره نحو اليسار.',
      'Regardez devant vous, épaules immobiles. Tournez lentement la tête d’un côté sans forcer, tenez, puis de l’autre côté.',
      'Look ahead and keep your shoulders still. Slowly turn your head to one side as far as is comfortable, hold, then the other side.',
    ),
    why: Tr(
      'يحافظ على حركة الرقبة، والحركة اللطيفة أفضل لها من التثبيت.',
      'Entretient la mobilité du cou ; bouger doucement vaut mieux que l’immobiliser.',
      'Keeps the neck moving, which helps it more than holding it still.',
    ),
    areas: {Area.neck},
    phase: Phase.mobility,
    position: Position.sitting,
    reps: 3,
    holdSeconds: 5,
    perSide: true,
    source: _nhsFlex,
    sourceName: 'NHS',
  ),
  Exercise(
    id: 'chin_tuck',
    name: Tr('إرجاع الذقن', 'Rentré du menton', 'Chin tuck'),
    how: Tr(
      'اجلس مستقيمًا وانظر إلى الأمام. أرجع ذقنك بلطف إلى الخلف كأنك تصنع ذقنًا مزدوجة، دون خفض رأسك، ثم أرخِ.',
      'Assis bien droit, regard devant. Reculez doucement le menton comme pour faire un double menton, sans baisser la tête, puis relâchez.',
      'Sit tall and look ahead. Gently draw your chin back as if making a double chin, without looking down, then relax.',
    ),
    why: Tr(
      'يدرّب العضلات العميقة التي تُبقي الرأس فوق الكتفين بدل اندفاعه إلى الأمام.',
      'Fait travailler les muscles profonds qui gardent la tête au-dessus des épaules.',
      'Trains the deep muscles that keep the head above the shoulders instead of forward.',
    ),
    areas: {Area.neck, Area.upperBack},
    phase: Phase.strength,
    position: Position.sitting,
    reps: 10,
    holdSeconds: 10,
    source: _kchNeck,
    sourceName: 'King’s College Hospital (NHS)',
  ),
  Exercise(
    id: 'crossover_arm',
    name: Tr(
      'مدّ الذراع أمام الصدر',
      'Bras croisé devant la poitrine',
      'Crossover arm stretch',
    ),
    how: Tr(
      'أرخِ كتفيك. اسحب ذراعك بلطف أمام صدرك وأمسكها من أعلى الذراع، ولا تضغط على المرفق. اثبت ثم بدّل الجهة.',
      'Épaules relâchées, ramenez un bras devant la poitrine en le tenant au-dessus du coude, sans appuyer sur le coude. Tenez puis changez de côté.',
      'Relax your shoulders. Gently pull one arm across your chest, holding the upper arm and not the elbow. Hold, then switch sides.',
    ),
    why: Tr(
      'يمدّ الجزء الخلفي من الكتف ويخفف الشد حوله.',
      'Étire l’arrière de l’épaule et réduit la tension autour.',
      'Stretches the back of the shoulder and eases tightness around it.',
    ),
    areas: {Area.shoulder, Area.upperBack},
    phase: Phase.stretch,
    position: Position.sitting,
    reps: 4,
    holdSeconds: 30,
    perSide: true,
    source: _aaosShoulder,
    sourceName: _aaos,
  ),
  Exercise(
    id: 'pendulum',
    name: Tr('البندول', 'Pendule', 'Pendulum'),
    how: Tr(
      'انحنِ إلى الأمام مستندًا بيد على طاولة، ودع الذراع الأخرى تتدلى. أرجحها بلطف إلى الأمام والخلف، ثم بدّل الجهة.',
      'Penché en avant, une main sur une table, laissez pendre l’autre bras. Balancez-le doucement d’avant en arrière, puis changez de côté.',
      'Lean forward with one hand on a table and let the other arm hang. Swing it gently forward and back, then switch sides.',
    ),
    why: Tr(
      'يحرّك مفصل الكتف دون أن يحمل وزنًا، لذلك يناسب البداية.',
      'Mobilise l’épaule sans la charger, idéal pour commencer.',
      'Moves the shoulder joint without loading it, a good way to begin.',
    ),
    areas: {Area.shoulder},
    phase: Phase.mobility,
    position: Position.standing,
    reps: 10,
    sets: 2,
    perSide: true,
    source: _aaosShoulder,
    sourceName: _aaos,
    stresses: {Area.lowerBack},
  ),
  Exercise(
    id: 'scapula_set',
    name: Tr('ضمّ لوحي الكتف', 'Serrage des omoplates', 'Scapula setting'),
    how: Tr(
      'استلقِ على بطنك وذراعاك بجانبك، وضع وسادة تحت جبينك إن أراحك ذلك. قرّب لوحي كتفيك أحدهما من الآخر وإلى الأسفل، اثبت، ثم أرخِ.',
      'Allongé sur le ventre, bras le long du corps, un coussin sous le front si besoin. Rapprochez les omoplates et abaissez-les, tenez, relâchez.',
      'Lie on your stomach with arms by your sides, a pillow under your forehead if you like. Draw your shoulder blades together and down, hold, relax.',
    ),
    why: Tr(
      'يقوّي العضلات التي تثبّت لوح الكتف وتسند أعلى الظهر.',
      'Renforce les muscles qui stabilisent l’omoplate et soutiennent le haut du dos.',
      'Strengthens the muscles that steady the shoulder blade and support the upper back.',
    ),
    areas: {Area.shoulder, Area.upperBack},
    phase: Phase.strength,
    position: Position.floor,
    reps: 10,
    holdSeconds: 10,
    source: _aaosShoulder,
    sourceName: _aaos,
  ),

  // Back
  Exercise(
    id: 'cat_cow',
    name: Tr('القطة والجمل', 'Chat et vache', 'Cat and cow'),
    how: Tr(
      'اتكئ على يديك وركبتيك. قوّس ظهرك إلى الأعلى ببطء، ثم دعه ينخفض بلطف، وتنفّس بهدوء.',
      'À quatre pattes, arrondissez lentement le dos vers le haut, puis laissez-le descendre doucement en respirant calmement.',
      'On hands and knees, slowly round your back upwards, then let it sink gently, breathing calmly.',
    ),
    why: Tr(
      'يحرّك العمود الفقري كله بلطف ويخفف التيبّس.',
      'Mobilise toute la colonne en douceur et réduit la raideur.',
      'Moves the whole spine gently and eases stiffness.',
    ),
    areas: {Area.upperBack, Area.lowerBack},
    phase: Phase.mobility,
    position: Position.floor,
    reps: 15,
    frames: 2,
    source: _berkshire,
    sourceName: 'Berkshire Healthcare (NHS)',
    stresses: {Area.wrist, Area.knee, Area.elbow, Area.shoulder},
  ),
  Exercise(
    id: 'seated_rotation',
    name: Tr(
      'دوران الجذع جالسًا',
      'Rotation du buste assis',
      'Seated trunk rotation',
    ),
    how: Tr(
      'اجلس على كرسي ثابت وقدماك على الأرض، واضمم ذراعيك على صدرك. أدر جذعك ببطء إلى جهة ثم إلى الأخرى وحوضك ثابت.',
      'Assis sur une chaise stable, pieds au sol, bras croisés sur la poitrine. Tournez lentement le buste d’un côté puis de l’autre, bassin immobile.',
      'Sit on a steady chair, feet flat, arms crossed on your chest. Slowly turn your trunk one way then the other, keeping your hips still.',
    ),
    why: Tr(
      'يعيد الحركة إلى وسط الظهر الذي يتيبّس من الجلوس.',
      'Redonne de la mobilité au milieu du dos, raidi par la position assise.',
      'Brings movement back to the mid back, which stiffens with sitting.',
    ),
    areas: {Area.upperBack, Area.lowerBack},
    phase: Phase.mobility,
    position: Position.sitting,
    reps: 10,
    perSide: true,
    source: _berkshire,
    sourceName: 'Berkshire Healthcare (NHS)',
  ),
  Exercise(
    id: 'childs_pose',
    name: Tr('وضعية الطفل', 'Posture de l’enfant', 'Child’s pose'),
    how: Tr(
      'من وضع الركوع على اليدين والركبتين، ارجع ببطء حتى تجلس على كعبيك ومدّ ذراعيك أمامك. اثبت وتنفّس بعمق.',
      'À quatre pattes, reculez lentement pour vous asseoir sur les talons, bras allongés devant. Tenez en respirant profondément.',
      'From hands and knees, slowly sit back on your heels with your arms stretched ahead. Hold and breathe deeply.',
    ),
    why: Tr(
      'يمدّ عضلات الظهر بلطف ويساعد على الاسترخاء.',
      'Étire doucement le dos et aide à se détendre.',
      'Gently stretches the back and helps you relax.',
    ),
    areas: {Area.upperBack, Area.lowerBack},
    phase: Phase.stretch,
    position: Position.floor,
    reps: 1,
    holdSeconds: 45,
    frames: 1,
    source: _kchBack,
    sourceName: 'King’s College Hospital (NHS)',
    stresses: {Area.knee, Area.ankle, Area.shoulder, Area.hip},
    tags: {Tag.flexion},
  ),
  Exercise(
    id: 'knee_to_chest',
    name: Tr('الركبة إلى الصدر', 'Genou vers la poitrine', 'Knee to chest'),
    how: Tr(
      'استلقِ على ظهرك. اسحب ركبة واحدة بلطف نحو صدرك بيديك، اثبت، ثم أنزلها وبدّل الساق.',
      'Sur le dos, ramenez doucement un genou vers la poitrine avec les mains, tenez, reposez puis changez de jambe.',
      'Lie on your back. Gently bring one knee towards your chest with your hands, hold, lower it and switch legs.',
    ),
    why: Tr(
      'يمدّ أسفل الظهر والأرداف، ويريح غالبًا من يؤلمه الوقوف.',
      'Étire le bas du dos et les fessiers ; soulage souvent si la station debout fait mal.',
      'Stretches the lower back and buttocks, often easing pain that comes with standing.',
    ),
    areas: {Area.lowerBack, Area.hip},
    phase: Phase.stretch,
    position: Position.floor,
    reps: 10,
    sets: 3,
    holdSeconds: 5,
    frames: 1,
    source: _aaosSpine,
    sourceName: _aaos,
    tags: {Tag.flexion},
  ),
  Exercise(
    id: 'bird_dog',
    name: Tr('الذراع والساق المتعاكستان', 'Bras et jambe opposés', 'Bird dog'),
    how: Tr(
      'اتكئ على يديك وركبتيك وظهرك مستقيم. مدّ ذراعًا والساق المقابلة معًا ببطء، اثبت دون أن يتقوّس ظهرك، ثم بدّل.',
      'À quatre pattes, dos plat. Tendez lentement un bras et la jambe opposée, tenez sans creuser le dos, puis alternez.',
      'On hands and knees with a flat back, slowly reach one arm and the opposite leg out. Hold without arching, then switch.',
    ),
    why: Tr(
      'يقوّي عضلات الظهر والبطن التي تثبّت العمود الفقري.',
      'Renforce les muscles du dos et du ventre qui stabilisent la colonne.',
      'Strengthens the back and tummy muscles that steady the spine.',
    ),
    areas: {Area.lowerBack, Area.upperBack},
    phase: Phase.strength,
    position: Position.floor,
    reps: 5,
    holdSeconds: 15,
    frames: 2,
    source: _aaosSpine,
    sourceName: _aaos,
    stresses: {Area.wrist, Area.knee, Area.elbow, Area.shoulder, Area.neck},
    tags: {Tag.balance},
  ),
  Exercise(
    id: 'bridge',
    name: Tr('رفع الحوض', 'Pont fessier', 'Bridge'),
    how: Tr(
      'استلقِ على ظهرك واثنِ ركبتيك. شدّ بطنك وأردافك وارفع حوضك حتى يستقيم جسمك من الكتف إلى الركبة، اثبت، ثم انزل ببطء.',
      'Sur le dos, genoux pliés. Serrez ventre et fessiers, levez le bassin jusqu’à l’alignement épaules-genoux, tenez, redescendez lentement.',
      'Lie on your back, knees bent. Tighten tummy and buttocks and lift your hips until shoulders and knees line up, hold, lower slowly.',
    ),
    why: Tr(
      'يقوّي الأرداف وأسفل الظهر فيخف الحمل على الفقرات.',
      'Renforce fessiers et bas du dos, ce qui soulage les vertèbres.',
      'Strengthens the buttocks and lower back so the spine carries less.',
    ),
    areas: {Area.lowerBack, Area.hip},
    phase: Phase.strength,
    position: Position.floor,
    reps: 5,
    holdSeconds: 15,
    frames: 2,
    source: _aaosSpine,
    sourceName: _aaos,
    stresses: {Area.neck},
  ),
  Exercise(
    id: 'sphinx',
    name: Tr(
      'الاستناد على الساعدين',
      'Appui sur les avant-bras',
      'Lying on your forearms',
    ),
    how: Tr(
      'استلقِ على بطنك، ثم ارفع صدرك مستندًا على ساعديك وحوضك على الأرض. اثبت وتنفّس بهدوء، ثم انزل.',
      'Sur le ventre, redressez la poitrine en appui sur les avant-bras, bassin au sol. Tenez en respirant calmement, puis redescendez.',
      'Lie on your stomach and prop your chest up on your forearms, hips on the floor. Hold and breathe calmly, then lower.',
    ),
    why: Tr(
      'يفرد أسفل الظهر بلطف، ويناسب غالبًا من يؤلمه الجلوس والانحناء.',
      'Étend doucement le bas du dos ; utile si s’asseoir ou se pencher fait mal.',
      'Gently extends the lower back, often useful when sitting and bending hurt.',
    ),
    areas: {Area.lowerBack},
    phase: Phase.stretch,
    position: Position.floor,
    reps: 3,
    holdSeconds: 10,
    doseFromSource: false,
    frames: 1,
    source: _cuhBack,
    sourceName: 'Cambridge University Hospitals (NHS)',
    stresses: {Area.neck, Area.shoulder, Area.elbow, Area.upperBack},
    tags: {Tag.extension},
  ),
  Exercise(
    id: 'press_up',
    name: Tr(
      'فرد الظهر على البطن',
      'Extension du dos allongé',
      'Extension in lying',
    ),
    how: Tr(
      'استلقِ على بطنك ويداك تحت كتفيك. ادفع بيديك لرفع صدرك وأبقِ حوضك على الأرض، ثم انزل ببطء.',
      'Sur le ventre, mains sous les épaules. Poussez pour soulever la poitrine en gardant le bassin au sol, puis redescendez lentement.',
      'Lie on your stomach, hands under your shoulders. Push to lift your chest while your hips stay down, then lower slowly.',
    ),
    why: Tr(
      'يحرّك أسفل الظهر إلى الخلف، ويعاكس وضعية الجلوس الطويل.',
      'Mobilise le bas du dos en extension, à l’inverse de la position assise.',
      'Moves the lower back into extension, the opposite of long sitting.',
    ),
    areas: {Area.lowerBack},
    phase: Phase.mobility,
    position: Position.floor,
    reps: 10,
    frames: 1,
    source: _elht,
    sourceName: 'East Lancashire Hospitals (NHS)',
    stresses: {
      Area.wrist,
      Area.elbow,
      Area.shoulder,
      Area.neck,
      Area.upperBack,
    },
    tags: {Tag.extension},
  ),
  Exercise(
    id: 'pelvic_tilt',
    name: Tr('إمالة الحوض', 'Bascule du bassin', 'Pelvic tilt'),
    how: Tr(
      'استلقِ على ظهرك واثنِ ركبتيك. شدّ بطنك واضغط أسفل ظهرك نحو الأرض بلطف، ثم أرخِ.',
      'Sur le dos, genoux pliés. Contractez le ventre et plaquez doucement le bas du dos au sol, puis relâchez.',
      'Lie on your back, knees bent. Tighten your tummy and gently press your lower back into the floor, then relax.',
    ),
    why: Tr(
      'حركة صغيرة وآمنة تنشّط عضلات البطن وتليّن أسفل الظهر.',
      'Petit mouvement doux qui active le ventre et assouplit le bas du dos.',
      'A small, gentle movement that wakes up the tummy muscles and loosens the lower back.',
    ),
    areas: {Area.lowerBack, Area.hip},
    phase: Phase.mobility,
    position: Position.floor,
    reps: 10,
    source: _elht,
    sourceName: 'East Lancashire Hospitals (NHS)',
  ),
  Exercise(
    id: 'knee_rolls',
    name: Tr('إمالة الركبتين', 'Bascule des genoux', 'Knee rolls'),
    how: Tr(
      'استلقِ على ظهرك وركبتاك مثنيتان ومضمومتان. دعهما تميلان ببطء إلى جهة ثم إلى الأخرى وكتفاك على الأرض.',
      'Sur le dos, genoux pliés et serrés. Laissez-les basculer lentement d’un côté puis de l’autre, épaules au sol.',
      'Lie on your back, knees bent and together. Let them roll slowly to one side then the other, shoulders on the floor.',
    ),
    why: Tr(
      'يليّن أسفل الظهر بدوران لطيف دون حمل.',
      'Assouplit le bas du dos par une rotation douce, sans charge.',
      'Loosens the lower back with gentle rotation and no load.',
    ),
    areas: {Area.lowerBack, Area.hip},
    phase: Phase.mobility,
    position: Position.floor,
    reps: 10,
    perSide: true,
    source: _elht,
    sourceName: 'East Lancashire Hospitals (NHS)',
  ),
  Exercise(
    id: 'side_bend',
    name: Tr('ميل الجذع جانبًا', 'Inclinaison latérale', 'Standing side bend'),
    how: Tr(
      'قف وقدماك متباعدتان بعرض الحوض. مرّر يدك على جانب فخذك نحو الأسفل، اثبت، ثم عد وبدّل الجهة.',
      'Debout, pieds écartés de la largeur du bassin. Glissez une main le long de la cuisse, tenez, revenez puis changez de côté.',
      'Stand with feet hip-width apart. Slide one hand down the side of your thigh, hold, return, then switch sides.',
    ),
    why: Tr(
      'يمدّ جانبي الجذع ويخفف تيبّس الظهر أثناء اليوم.',
      'Étire les côtés du tronc et réduit la raideur du dos.',
      'Stretches the sides of the trunk and eases back stiffness.',
    ),
    areas: {Area.lowerBack, Area.upperBack},
    phase: Phase.stretch,
    position: Position.standing,
    reps: 3,
    holdSeconds: 2,
    perSide: true,
    source: _nhsFlex,
    sourceName: 'NHS',
  ),

  // Hip and knee
  Exercise(
    id: 'clamshell',
    name: Tr('فتح الركبة على الجانب', 'La coquille', 'Clamshell'),
    how: Tr(
      'استلقِ على جانبك وركبتاك مثنيتان وقدماك متلاصقتان. ارفع الركبة العليا دون أن يدور حوضك، ثم أنزلها ببطء وبدّل الجهة.',
      'Sur le côté, genoux pliés, pieds joints. Levez le genou du dessus sans tourner le bassin, redescendez lentement, puis changez de côté.',
      'Lie on your side, knees bent, feet together. Lift the top knee without rolling your hips, lower slowly, then switch sides.',
    ),
    why: Tr(
      'يقوّي جانب الورك الذي يثبّت الحوض والركبة عند المشي.',
      'Renforce le côté de la hanche, qui stabilise bassin et genou à la marche.',
      'Strengthens the side of the hip, which steadies pelvis and knee when walking.',
    ),
    areas: {Area.hip, Area.knee},
    phase: Phase.strength,
    position: Position.floor,
    reps: 10,
    perSide: true,
    frames: 2,
    source: _aaosHip,
    sourceName: _aaos,
    stresses: {Area.shoulder},
  ),
  Exercise(
    id: 'hip_abduction',
    name: Tr('رفع الساق جانبًا', 'Lever de jambe latéral', 'Side leg raise'),
    how: Tr(
      'استلقِ على جانبك واثنِ الساق السفلى إن احتجت إلى توازن. ارفع الساق العليا مستقيمة ببطء، اثبت، ثم أنزلها وبدّل الجهة.',
      'Sur le côté, pliez la jambe du dessous si besoin. Levez lentement la jambe du dessus tendue, tenez, redescendez puis changez de côté.',
      'Lie on your side, bending the lower leg for support if needed. Slowly raise the straight top leg, hold, lower it, then switch sides.',
    ),
    why: Tr(
      'يقوّي عضلات الورك الخارجية فتتحسن سيطرتك على الركبة.',
      'Renforce les muscles externes de la hanche et le contrôle du genou.',
      'Strengthens the outer hip muscles and improves knee control.',
    ),
    areas: {Area.hip, Area.knee},
    phase: Phase.strength,
    position: Position.floor,
    reps: 8,
    holdSeconds: 5,
    perSide: true,
    frames: 2,
    source: _aaosHip,
    sourceName: _aaos,
    stresses: {Area.shoulder},
  ),
  Exercise(
    id: 'hip_adduction',
    name: Tr(
      'رفع الساق السفلى',
      'Lever de la jambe du dessous',
      'Inner thigh raise',
    ),
    how: Tr(
      'استلقِ على جانبك وضع قدم الساق العليا أمامك. ارفع الساق السفلى مستقيمة قليلًا، اثبت، ثم أنزلها وبدّل الجهة.',
      'Sur le côté, pied de la jambe du dessus posé devant. Levez un peu la jambe du dessous tendue, tenez, redescendez puis changez de côté.',
      'Lie on your side with the top foot placed in front. Raise the straight lower leg a little, hold, lower it, then switch sides.',
    ),
    why: Tr(
      'يقوّي العضلات الداخلية للفخذ التي تساند الورك والركبة.',
      'Renforce l’intérieur de la cuisse, qui soutient hanche et genou.',
      'Strengthens the inner thigh, which supports hip and knee.',
    ),
    areas: {Area.hip, Area.knee},
    phase: Phase.strength,
    position: Position.floor,
    reps: 8,
    holdSeconds: 5,
    perSide: true,
    frames: 2,
    source: _aaosHip,
    sourceName: _aaos,
    stresses: {Area.shoulder},
  ),
  Exercise(
    id: 'hip_flexor',
    name: Tr(
      'مدّ مقدمة الورك',
      'Étirement de l’avant de la hanche',
      'Hip flexor stretch',
    ),
    how: Tr(
      'اركع على ركبة واحدة فوق شيء ليّن والقدم الأخرى أمامك. ادفع حوضك بلطف إلى الأمام وظهرك مستقيم، اثبت، ثم بدّل.',
      'Un genou au sol sur un support mou, l’autre pied devant. Avancez doucement le bassin, dos droit, tenez, puis changez.',
      'Kneel on one knee on something soft, the other foot in front. Gently push your hips forward with a tall back, hold, then switch.',
    ),
    why: Tr(
      'يمدّ مقدمة الورك التي تقصر من الجلوس الطويل.',
      'Étire l’avant de la hanche, raccourci par la position assise.',
      'Stretches the front of the hip, which tightens with long sitting.',
    ),
    areas: {Area.hip, Area.lowerBack},
    phase: Phase.stretch,
    position: Position.floor,
    reps: 2,
    holdSeconds: 10,
    perSide: true,
    doseFromSource: false,
    frames: 1,
    source: _uhsPosture,
    sourceName: 'University Hospital Southampton (NHS)',
    stresses: {Area.knee, Area.ankle},
    tags: {Tag.balance},
  ),
  Exercise(
    id: 'quad_stretch',
    name: Tr(
      'مدّ مقدمة الفخذ واقفًا',
      'Étirement du quadriceps debout',
      'Standing thigh stretch',
    ),
    how: Tr(
      'أمسك ظهر كرسي ثابت. اثنِ ركبتك وقرّب كعبك من أردافك بيدك وركبتاك متجاورتان، اثبت، ثم بدّل الساق.',
      'Tenez le dossier d’une chaise stable. Pliez le genou et rapprochez le talon de la fesse, genoux côte à côte, tenez, puis changez.',
      'Hold a steady chair. Bend your knee and bring your heel towards your buttock, knees close together, hold, then switch legs.',
    ),
    why: Tr(
      'يمدّ عضلة الفخذ الأمامية فيخف الشد حول الركبة.',
      'Étire l’avant de la cuisse et détend le tour du genou.',
      'Stretches the front thigh and eases tension around the knee.',
    ),
    areas: {Area.knee, Area.hip},
    phase: Phase.stretch,
    position: Position.standing,
    reps: 2,
    holdSeconds: 30,
    perSide: true,
    source: _aaosKnee,
    sourceName: _aaos,
    tags: {Tag.balance},
  ),
  Exercise(
    id: 'half_squat',
    name: Tr('نصف قرفصاء', 'Demi-squat', 'Half squat'),
    how: Tr(
      'أمسك ظهر كرسي ثابت. انزل ببطء كأنك ستجلس، مسافة قصيرة فقط، وكعباك على الأرض. اثبت ثم اصعد.',
      'Tenez le dossier d’une chaise stable. Descendez lentement un peu, comme pour vous asseoir, talons au sol. Tenez puis remontez.',
      'Hold a steady chair. Slowly lower a little as if to sit, heels on the floor. Hold, then rise.',
    ),
    why: Tr(
      'يقوّي الفخذين والأرداف فتتحمل الركبة أقل.',
      'Renforce cuisses et fessiers pour décharger le genou.',
      'Strengthens thighs and buttocks so the knee carries less.',
    ),
    areas: {Area.knee, Area.hip},
    phase: Phase.strength,
    position: Position.standing,
    reps: 10,
    sets: 3,
    holdSeconds: 5,
    source: _aaosKnee,
    sourceName: _aaos,
    stresses: {Area.ankle},
    tags: {Tag.highLoad},
  ),
  Exercise(
    id: 'hamstring_supine',
    name: Tr(
      'مدّ خلف الفخذ مستلقيًا',
      'Étirement des ischio-jambiers',
      'Lying hamstring stretch',
    ),
    how: Tr(
      'استلقِ على ظهرك. أمسك خلف فخذك بيديك وارفع ساقك حتى تشعر بشد خفيف خلف الفخذ، اثبت، ثم بدّل.',
      'Sur le dos, tenez l’arrière de la cuisse et levez la jambe jusqu’à un léger étirement, tenez, puis changez.',
      'Lie on your back. Hold behind your thigh and raise the leg until you feel a mild stretch, hold, then switch.',
    ),
    why: Tr(
      'يمدّ خلف الفخذ، وشدّه يزيد الضغط على الركبة وأسفل الظهر.',
      'Étire l’arrière de la cuisse, dont la raideur sollicite genou et bas du dos.',
      'Stretches the back of the thigh; tightness there strains the knee and lower back.',
    ),
    areas: {Area.knee, Area.hip},
    phase: Phase.stretch,
    position: Position.floor,
    reps: 2,
    holdSeconds: 30,
    perSide: true,
    source: _aaosKnee,
    sourceName: _aaos,
  ),
  Exercise(
    id: 'leg_raise',
    name: Tr(
      'رفع الساق مستقيمة',
      'Lever de jambe tendue',
      'Straight leg raise',
    ),
    how: Tr(
      'استلقِ على ظهرك، ساق مثنية وأخرى ممدودة. شدّ فخذ الساق الممدودة وارفعها قليلًا، اثبت، ثم أنزلها ببطء وبدّل الجهة.',
      'Sur le dos, une jambe pliée, l’autre tendue. Contractez la cuisse et levez un peu la jambe tendue, tenez, redescendez lentement, puis changez.',
      'Lie on your back, one leg bent, one straight. Tighten the thigh and lift the straight leg a little, hold, lower slowly, then switch.',
    ),
    why: Tr(
      'يقوّي عضلة الفخذ الأمامية دون ثني الركبة المتألمة.',
      'Renforce le quadriceps sans plier le genou douloureux.',
      'Strengthens the thigh without bending the painful knee.',
    ),
    areas: {Area.knee, Area.hip},
    phase: Phase.strength,
    position: Position.floor,
    reps: 10,
    sets: 3,
    holdSeconds: 5,
    perSide: true,
    source: _aaosKnee,
    sourceName: _aaos,
    stresses: {Area.lowerBack},
  ),

  // Ankle and foot
  Exercise(
    id: 'calf_wall',
    name: Tr(
      'مدّ الساق على الحائط',
      'Étirement du mollet au mur',
      'Calf stretch at a wall',
    ),
    how: Tr(
      'ضع يديك على الحائط وقدّم ساقًا مثنية. أبقِ الساق الخلفية مستقيمة وكعبها على الأرض، اثبت، ثم بدّل.',
      'Mains au mur, une jambe fléchie devant. Gardez la jambe arrière tendue, talon au sol, tenez, puis changez.',
      'Hands on the wall, one bent leg in front. Keep the back leg straight with its heel down, hold, then switch.',
    ),
    why: Tr(
      'يمدّ عضلة الساق التي تشدّ الكاحل ووتر الكعب.',
      'Étire le mollet, qui tire sur la cheville et le talon.',
      'Stretches the calf, which pulls on the ankle and heel.',
    ),
    areas: {Area.ankle, Area.knee},
    phase: Phase.stretch,
    position: Position.standing,
    reps: 3,
    holdSeconds: 30,
    perSide: true,
    source: _uhsAnkle,
    sourceName: 'University Hospital Southampton (NHS)',
    stresses: {Area.wrist},
  ),
  Exercise(
    id: 'calf_raise',
    name: Tr(
      'رفع الكعبين مع سند',
      'Montée sur la pointe avec appui',
      'Supported calf raise',
    ),
    how: Tr(
      'أمسك ظهر كرسي ثابت. ارفع كعبيك ببطء حتى تقف على مقدمة قدميك، ثم انزل ببطء.',
      'Tenez le dossier d’une chaise stable. Montez lentement sur l’avant des pieds, puis redescendez lentement.',
      'Hold a steady chair. Slowly rise onto the balls of your feet, then lower slowly.',
    ),
    why: Tr(
      'يقوّي عضلات الساق التي تسند الكاحل.',
      'Renforce les mollets, qui soutiennent la cheville.',
      'Strengthens the calves, which support the ankle.',
    ),
    areas: {Area.ankle},
    phase: Phase.strength,
    position: Position.standing,
    reps: 10,
    sets: 2,
    source: _aaosFoot,
    sourceName: _aaos,
    tags: {Tag.highLoad},
  ),
  Exercise(
    id: 'single_leg',
    name: Tr(
      'التوازن على ساق مع سند',
      'Équilibre sur une jambe avec appui',
      'Supported one-leg balance',
    ),
    how: Tr(
      'قف بجانب كرسي ثابت ويدك عليه. ارفع قدمًا عن الأرض وحافظ على توازنك، ثم بدّل الساق.',
      'Debout près d’une chaise stable, une main dessus. Levez un pied et gardez l’équilibre, puis changez de jambe.',
      'Stand by a steady chair with a hand on it. Lift one foot and keep your balance, then switch legs.',
    ),
    why: Tr(
      'يدرّب الكاحل على الثبات ويقلل التواءه.',
      'Entraîne la stabilité de la cheville.',
      'Trains the ankle to stay steady.',
    ),
    areas: {Area.ankle, Area.hip},
    phase: Phase.strength,
    position: Position.standing,
    reps: 3,
    holdSeconds: 30,
    perSide: true,
    frames: 1,
    source: _aaosFoot,
    sourceName: _aaos,
    stresses: {Area.knee},
    tags: {Tag.balance, Tag.highLoad},
  ),
  Exercise(
    id: 'ankle_bend',
    name: Tr('ثني الكاحل ومدّه', 'Flexion de la cheville', 'Ankle bend'),
    how: Tr(
      'اجلس أو استلقِ وساقك مسنودة. اسحب مقدمة قدمك نحوك ببطء، ثم ادفعها بعيدًا عنك.',
      'Assis ou allongé, jambe soutenue. Ramenez lentement la pointe du pied vers vous, puis éloignez-la.',
      'Sit or lie with your leg supported. Slowly pull your foot towards you, then point it away.',
    ),
    why: Tr(
      'يحافظ على حركة الكاحل دون وزن عليه.',
      'Entretient la mobilité de la cheville sans appui.',
      'Keeps the ankle moving with no weight on it.',
    ),
    areas: {Area.ankle},
    phase: Phase.mobility,
    position: Position.sitting,
    reps: 15,
    source: _uhsAnkle,
    sourceName: 'University Hospital Southampton (NHS)',
  ),
  Exercise(
    id: 'foot_edges',
    name: Tr('تدوير باطن القدم', 'Bords du pied', 'Foot edges'),
    how: Tr(
      'اجلس أو استلقِ. أدر قدميك حتى يتقابل باطناهما، ثم أدرهما إلى الخارج ببطء.',
      'Assis ou allongé, tournez les plantes des pieds l’une vers l’autre, puis lentement vers l’extérieur.',
      'Sit or lie. Turn your feet so the soles face each other, then slowly turn them outwards.',
    ),
    why: Tr(
      'يليّن جانبي الكاحل ويحضّرهما للمشي.',
      'Assouplit les côtés de la cheville.',
      'Loosens both sides of the ankle.',
    ),
    areas: {Area.ankle},
    phase: Phase.mobility,
    position: Position.sitting,
    reps: 15,
    source: _uhsAnkle,
    sourceName: 'University Hospital Southampton (NHS)',
  ),

  // Elbow, wrist and hand
  Exercise(
    id: 'elbow_bend',
    name: Tr('ثني المرفق ومدّه', 'Flexion du coude', 'Elbow bend'),
    how: Tr(
      'دع ذراعك بجانبك. اثنِ مرفقك ببطء حتى تقترب يدك من كتفك، ثم مدّه ببطء، وبدّل الذراع.',
      'Bras le long du corps, pliez lentement le coude pour approcher la main de l’épaule, tendez lentement, puis changez.',
      'Arm by your side. Slowly bend your elbow to bring your hand towards your shoulder, straighten slowly, then switch.',
    ),
    why: Tr(
      'يحافظ على مدى حركة المرفق بلطف.',
      'Entretient en douceur l’amplitude du coude.',
      'Gently keeps the elbow’s range of movement.',
    ),
    areas: {Area.elbow},
    phase: Phase.mobility,
    position: Position.sitting,
    reps: 10,
    perSide: true,
    source: _leeds,
    sourceName: 'Leeds Teaching Hospitals (NHS)',
  ),
  Exercise(
    id: 'forearm_turn',
    name: Tr('تدوير الساعد', 'Rotation de l’avant-bras', 'Forearm turn'),
    how: Tr(
      'ألصق مرفقك بجانبك واثنه بزاوية قائمة. أدر كفك إلى الأعلى ببطء ثم إلى الأسفل، وبدّل الذراع.',
      'Coude contre le corps, plié à angle droit. Tournez lentement la paume vers le haut puis vers le bas, et changez de bras.',
      'Elbow at your side, bent at a right angle. Slowly turn your palm up, then down, then switch arms.',
    ),
    why: Tr(
      'يحرّك عضلات الساعد التي تتعب من الكتابة والفأرة.',
      'Mobilise l’avant-bras, fatigué par le clavier et la souris.',
      'Moves the forearm muscles that tire with typing and mouse use.',
    ),
    areas: {Area.elbow, Area.wrist},
    phase: Phase.mobility,
    position: Position.sitting,
    reps: 10,
    perSide: true,
    source: _leeds,
    sourceName: 'Leeds Teaching Hospitals (NHS)',
  ),
  Exercise(
    id: 'wrist_updown',
    name: Tr('ثني المعصم ورفعه', 'Flexion du poignet', 'Wrist up and down'),
    how: Tr(
      'أسند ساعدك على طاولة ويدك خارج حافتها. ارفع يدك ببطء ثم أنزلها، وبدّل اليد.',
      'Avant-bras posé sur une table, main dans le vide. Levez lentement la main, abaissez-la, puis changez.',
      'Rest your forearm on a table with your hand over the edge. Slowly raise your hand, lower it, then switch.',
    ),
    why: Tr(
      'يخفف تيبّس المعصم بحركة دون حمل.',
      'Réduit la raideur du poignet sans charge.',
      'Eases wrist stiffness with movement and no load.',
    ),
    areas: {Area.wrist, Area.elbow},
    phase: Phase.mobility,
    position: Position.sitting,
    reps: 10,
    perSide: true,
    source: _sussex,
    sourceName: 'University Hospitals Sussex (NHS)',
  ),
  Exercise(
    id: 'wrist_side',
    name: Tr(
      'إمالة المعصم جانبًا',
      'Inclinaison du poignet',
      'Wrist side to side',
    ),
    how: Tr(
      'ضع ساعدك وكفك على الطاولة. حرّك يدك نحو الإبهام ثم نحو الخنصر وساعدك ثابت، وبدّل اليد.',
      'Avant-bras et paume sur la table. Glissez la main vers le pouce puis vers l’auriculaire, avant-bras immobile, puis changez.',
      'Rest your forearm and palm on a table. Slide your hand towards the thumb, then the little finger, forearm still, then switch.',
    ),
    why: Tr(
      'يكمل حركة المعصم في كل الاتجاهات.',
      'Complète la mobilité du poignet dans toutes les directions.',
      'Completes the wrist’s movement in every direction.',
    ),
    areas: {Area.wrist},
    phase: Phase.mobility,
    position: Position.sitting,
    reps: 5,
    perSide: true,
    doseFromSource: false,
    source: _cuhWrist,
    sourceName: 'Cambridge University Hospitals (NHS)',
  ),
  Exercise(
    id: 'hand_open',
    name: Tr(
      'فتح اليد وإغلاقها',
      'Ouvrir et fermer la main',
      'Open and close the hand',
    ),
    how: Tr(
      'اقبض يدك بلطف دون شد، ثم افتحها وباعد بين أصابعك ببطء، وبدّل اليد.',
      'Fermez doucement le poing sans serrer, puis ouvrez la main en écartant lentement les doigts, et changez.',
      'Gently make a loose fist, then open your hand and slowly spread your fingers, then switch.',
    ),
    why: Tr(
      'يليّن الأصابع ويحرّك أوتار اليد.',
      'Assouplit les doigts et mobilise les tendons de la main.',
      'Loosens the fingers and moves the hand’s tendons.',
    ),
    areas: {Area.wrist},
    phase: Phase.mobility,
    position: Position.sitting,
    reps: 10,
    perSide: true,
    source: _sussex,
    sourceName: 'University Hospitals Sussex (NHS)',
  ),
];

final exerciseById = {for (final e in exercises) e.id: e};
