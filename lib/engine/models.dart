import '../content/areas.dart';

/// Health conditions that need a doctor's agreement before exercising.
enum Condition {
  heart,
  osteoporosis,
  recentSurgery,
  pregnancy,
  cancer,
  uncontrolled,
}

enum BackTrigger { bending, standing, unsure }

enum Effort { easy, ok, hard }

class Profile {
  const Profile({
    this.age = 0,
    this.weightKg,
    this.heightCm,
    this.conditions = const {},
    this.doctorAgreed = false,
    this.canUseFloor = true,
    this.goodBalance = true,
    this.active = true,
    this.backTrigger = BackTrigger.unsure,
  });

  final int age;
  final double? weightKg;
  final double? heightCm;
  final Set<Condition> conditions;
  final bool doctorAgreed;
  final bool canUseFloor;
  final bool goodBalance;
  final bool active;
  final BackTrigger backTrigger;

  bool get needsDoctorFirst => conditions.isNotEmpty && !doctorAgreed;

  double? get bmi {
    final w = weightKg, h = heightCm;
    if (w == null || h == null || h <= 0) return null;
    return w / ((h / 100) * (h / 100));
  }

  Map<String, dynamic> toJson() => {
    'age': age,
    'weightKg': weightKg,
    'heightCm': heightCm,
    'conditions': [for (final c in conditions) c.name],
    'doctorAgreed': doctorAgreed,
    'canUseFloor': canUseFloor,
    'goodBalance': goodBalance,
    'active': active,
    'backTrigger': backTrigger.name,
  };

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
    age: j['age'] as int,
    weightKg: (j['weightKg'] as num?)?.toDouble(),
    heightCm: (j['heightCm'] as num?)?.toDouble(),
    conditions: {
      for (final c in j['conditions'] as List)
        Condition.values.byName(c as String),
    },
    doctorAgreed: j['doctorAgreed'] as bool,
    canUseFloor: j['canUseFloor'] as bool,
    goodBalance: j['goodBalance'] as bool,
    active: j['active'] as bool,
    backTrigger: BackTrigger.values.byName(j['backTrigger'] as String),
  );
}

/// What the user reported after one session.
class SessionResult {
  const SessionResult({
    required this.date,
    required this.pain,
    required this.effort,
    required this.seconds,
    this.gentle = false,
  });

  final DateTime date;
  final Map<Area, int> pain;
  final Effort effort;
  final int seconds;
  final bool gentle;

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'pain': painToJson(pain),
    'effort': effort.name,
    'seconds': seconds,
    'gentle': gentle,
  };

  factory SessionResult.fromJson(Map<String, dynamic> j) => SessionResult(
    date: DateTime.parse(j['date'] as String),
    pain: painFromJson(j['pain'] as Map<String, dynamic>),
    effort: Effort.values.byName(j['effort'] as String),
    seconds: j['seconds'] as int,
    gentle: j['gentle'] as bool,
  );
}

Map<String, int> painToJson(Map<Area, int> p) => {
  for (final e in p.entries) e.key.name: e.value,
};

Map<Area, int> painFromJson(Map<String, dynamic> j) => {
  for (final e in j.entries) Area.values.byName(e.key): e.value as int,
};

/// A four-week program and how it has adapted so far.
class Program {
  const Program({
    required this.start,
    required this.startPain,
    required this.minutes,
    required this.weekdays,
    this.level = 1,
    this.comfortable = 0,
    this.rises = 0,
    this.avoided = const {},
    this.stopped = false,
    this.results = const [],
  });

  static const weeks = 4;

  final DateTime start;

  /// Pain from 0 to 10 for each chosen area when the program began.
  final Map<Area, int> startPain;
  final int minutes;

  /// [DateTime.weekday] values, Monday is 1.
  final Set<int> weekdays;

  /// 1 to 3: how much of the source's dose is used.
  final int level;

  /// Comfortable sessions in a row, and sessions in a row after which the
  /// pain rose.
  final int comfortable;
  final int rises;
  final Set<String> avoided;
  final bool stopped;
  final List<SessionResult> results;

  Set<Area> get areas => startPain.keys.toSet();

  Map<Area, int> get currentPain => {
    ...startPain,
    if (results.isNotEmpty) ...results.last.pain,
  };

  int get plannedSessions => weekdays.length * weeks;

  bool get finished =>
      results.where((r) => !r.gentle).length >= plannedSessions;

  bool isTrainingDay(DateTime d) => weekdays.contains(d.weekday);

  bool doneOn(DateTime d) => results.any(
    (r) =>
        r.date.year == d.year && r.date.month == d.month && r.date.day == d.day,
  );

  Program copyWith({
    int? minutes,
    Set<int>? weekdays,
    int? level,
    int? comfortable,
    int? rises,
    Set<String>? avoided,
    bool? stopped,
    List<SessionResult>? results,
  }) => Program(
    start: start,
    startPain: startPain,
    minutes: minutes ?? this.minutes,
    weekdays: weekdays ?? this.weekdays,
    level: level ?? this.level,
    comfortable: comfortable ?? this.comfortable,
    rises: rises ?? this.rises,
    avoided: avoided ?? this.avoided,
    stopped: stopped ?? this.stopped,
    results: results ?? this.results,
  );

  Map<String, dynamic> toJson() => {
    'start': start.toIso8601String(),
    'startPain': painToJson(startPain),
    'minutes': minutes,
    'weekdays': weekdays.toList(),
    'level': level,
    'comfortable': comfortable,
    'rises': rises,
    'avoided': avoided.toList(),
    'stopped': stopped,
    'results': [for (final r in results) r.toJson()],
  };

  factory Program.fromJson(Map<String, dynamic> j) => Program(
    start: DateTime.parse(j['start'] as String),
    startPain: painFromJson(j['startPain'] as Map<String, dynamic>),
    minutes: j['minutes'] as int,
    weekdays: {...(j['weekdays'] as List).cast<int>()},
    level: j['level'] as int,
    comfortable: j['comfortable'] as int,
    rises: j['rises'] as int,
    avoided: {...(j['avoided'] as List).cast<String>()},
    stopped: j['stopped'] as bool,
    results: [
      for (final r in j['results'] as List)
        SessionResult.fromJson(r as Map<String, dynamic>),
    ],
  );
}
