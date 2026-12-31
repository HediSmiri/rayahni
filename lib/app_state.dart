import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'content/areas.dart';
import 'engine/engine.dart';
import 'engine/models.dart';
import 'services/reminders.dart';
import 'services/store.dart';
import 'services/voice.dart';

/// Everything the app remembers. Each change is saved to the phone.
class AppState extends ChangeNotifier {
  AppState({required this.store, Reminders? reminders, Voice? voice})
    : reminders = reminders ?? Reminders(),
      voice = voice ?? Voice();

  final Store store;
  final Reminders reminders;
  final Voice voice;

  bool loaded = false;
  bool accepted = false;
  bool voiceOn = true;
  String lang = 'ar';
  Profile? profile;
  Program? program;
  ReminderSettings reminder = const ReminderSettings();

  /// [deviceLang] is used until the user picks a language.
  Future<void> load(String deviceLang) async {
    if (const ['ar', 'fr', 'en'].contains(deviceLang)) lang = deviceLang;
    try {
      final data = await store.read();
      if (data != null) _restore(jsonDecode(data) as Map<String, dynamic>);
    } on Object catch (e) {
      // Unreadable data must not lock the user out of the app.
      debugPrint('Could not read saved data: $e');
    }
    loaded = true;
    notifyListeners();
    await _reschedule();
  }

  void _restore(Map<String, dynamic> j) {
    final profile = j['profile'], program = j['program'];
    final newProfile = profile == null
        ? null
        : Profile.fromJson(profile as Map<String, dynamic>);
    final newProgram = program == null
        ? null
        : Program.fromJson(program as Map<String, dynamic>);
    reminder = ReminderSettings.fromJson(j['reminder'] as Map<String, dynamic>);
    lang = j['lang'] as String;
    accepted = j['accepted'] as bool;
    voiceOn = j['voiceOn'] as bool;
    this.profile = newProfile;
    this.program = newProgram;
  }

  Map<String, dynamic> _toJson() => {
    'version': 1,
    'lang': lang,
    'accepted': accepted,
    'voiceOn': voiceOn,
    'profile': profile?.toJson(),
    'program': program?.toJson(),
    'reminder': reminder.toJson(),
  };

  Future<void> _save({bool reschedule = false}) async {
    notifyListeners();
    await store.write(jsonEncode(_toJson()));
    if (reschedule) await _reschedule();
  }

  Future<void> _reschedule() =>
      reminders.reschedule(program: program, settings: reminder, lang: lang);

  Future<void> setLang(String value) {
    lang = value;
    return _save(reschedule: true);
  }

  Future<void> accept() {
    accepted = true;
    return _save();
  }

  Future<void> setVoice({required bool on}) {
    voiceOn = on;
    return _save();
  }

  Future<void> setProfile(Profile p) {
    profile = p;
    return _save();
  }

  Future<void> setReminder(ReminderSettings r) {
    reminder = r;
    return _save(reschedule: true);
  }

  Future<void> startProgram({
    required Map<Area, int> pain,
    required int minutes,
    required Set<int> weekdays,
  }) {
    program = Program(
      start: DateTime.now(),
      startPain: pain,
      minutes: minutes,
      weekdays: weekdays,
    );
    return _save(reschedule: true);
  }

  Future<void> changePlan({int? minutes, Set<int>? weekdays}) {
    program = program?.copyWith(minutes: minutes, weekdays: weekdays);
    return _save(reschedule: true);
  }

  Future<void> avoidExercise(String id) {
    final g = program;
    program = g?.copyWith(avoided: {...g.avoided, id});
    return _save();
  }

  Future<void> addResult(SessionResult r) {
    final g = program;
    if (g != null) program = Engine.applyResult(g, r);
    return _save(reschedule: true);
  }

  Future<void> deleteEverything() async {
    accepted = false;
    voiceOn = true;
    profile = null;
    program = null;
    reminder = const ReminderSettings();
    notifyListeners();
    await store.clear();
    await _reschedule();
  }
}
