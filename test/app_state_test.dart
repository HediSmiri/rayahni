import 'package:flutter_test/flutter_test.dart';
import 'package:rayahni/app_state.dart';
import 'package:rayahni/content/areas.dart';
import 'package:rayahni/engine/models.dart';
import 'package:rayahni/services/reminders.dart';
import 'package:rayahni/services/store.dart';

class SilentReminders extends Reminders {
  int calls = 0;

  @override
  Future<void> reschedule({
    required Program? program,
    required ReminderSettings settings,
    required String lang,
  }) async => calls++;
}

void main() {
  AppState open(Store store) =>
      AppState(store: store, reminders: SilentReminders());

  test('remembers everything after a restart', () async {
    final store = MemoryStore();
    final a = open(store);
    await a.load('fr');
    expect(a.lang, 'fr');
    await a.accept();
    await a.setLang('en');
    await a.setProfile(const Profile(age: 40));
    await a.startProgram(pain: {Area.neck: 6}, minutes: 10, weekdays: {1, 4});
    await a.setReminder(const ReminderSettings(enabled: true));

    final b = open(store);
    await b.load('ar');
    expect(b.lang, 'en');
    expect(b.accepted, isTrue);
    expect(b.profile?.age, 40);
    expect(b.program?.toJson(), a.program?.toJson());
    expect(b.reminder.enabled, isTrue);
  });

  test('still opens when the saved data cannot be read', () async {
    final a = open(MemoryStore('not json'));
    await a.load('ar');
    expect(a.loaded, isTrue);
    expect(a.program, isNull);
  });

  test('deletes everything on request', () async {
    final store = MemoryStore();
    final a = open(store);
    await a.load('ar');
    await a.setProfile(const Profile(age: 40));
    await a.deleteEverything();
    expect(store.data, isNull);
    expect(a.profile, isNull);
  });
}
