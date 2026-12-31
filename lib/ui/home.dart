import 'package:material_ui/material_ui.dart';

import '../content/areas.dart';
import '../content/strings.dart';
import '../engine/engine.dart';
import '../engine/models.dart';
import 'common.dart';
import 'exercise_image.dart';
import 'onboarding.dart';
import 'plan.dart';
import 'progress.dart';
import 'session.dart';
import 'settings.dart';

/// The first screen, chosen from what the user has done so far.
class RootScreen extends StatelessWidget {
  const RootScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    if (!app.loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!app.accepted) return const WelcomeScreen();
    final program = app.program;
    if (program == null || app.profile == null) return const BodyMapScreen();
    return const HomeScreen();
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final titles = [S.appName, S.progress, S.settings];
    return Scaffold(
      appBar: AppBar(title: Text(context.tr(titles[_tab]))),
      body: switch (_tab) {
        0 => const TodayTab(),
        1 => const ProgressTab(),
        _ => const SettingsTab(),
      },
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.today),
            label: context.tr(S.today),
          ),
          NavigationDestination(
            icon: const Icon(Icons.bar_chart),
            label: context.tr(S.progress),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            label: context.tr(S.settings),
          ),
        ],
      ),
    );
  }
}

class TodayTab extends StatelessWidget {
  const TodayTab({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final program = app.program!;
    final profile = app.profile!;
    if (program.stopped) return const _Stopped();
    if (program.finished) return const _Finished();
    if (profile.needsDoctorFirst) {
      return PageBody(
        actions: [
          OutlinedButton(
            onPressed: () => context.push<void>(const ProfileScreen()),
            child: Text(context.tr(S.editProfile)),
          ),
        ],
        children: [
          _Message(
            icon: Icons.medical_services_outlined,
            title: context.tr(S.doctorTitle),
            body: context.tr(S.doctorBody),
          ),
        ],
      );
    }

    final now = DateTime.now();
    final done = program.doneOn(now);
    final training = program.isTrainingDay(now) && !done;
    final session = Engine.buildSession(profile, program);
    final gentle = Engine.buildGentleSession(profile, program);
    final minutes = (Engine.sessionSeconds(session) / 60).ceil();
    final advice = {for (final a in program.areas) ...?tips[a]}.toList();
    final day = now.difference(DateTime(2027)).inDays.abs();
    return PageBody(
      actions: [
        if (session.isNotEmpty && training)
          FilledButton(
            onPressed: () => context.push<void>(SessionScreen(items: session)),
            child: Text(context.tr(S.startSession)),
          ),
        if (gentle.isNotEmpty && !done)
          OutlinedButton(
            onPressed: () =>
                context.push<void>(SessionScreen(items: gentle, gentle: true)),
            child: Text(context.tr(S.hardDay), textAlign: TextAlign.center),
          ),
      ],
      children: [
        const SizedBox(height: 4),
        if (done)
          _Message(
            icon: Icons.check_circle_outline,
            title: context.tr(S.doneToday),
            body: _next(context, program, now),
          )
        else if (!training)
          _Message(
            icon: Icons.self_improvement,
            title: context.tr(S.restDay),
            body:
                '${context.tr(S.restDayBody)}\n${_next(context, program, now)}',
          )
        else if (session.isEmpty)
          _Message(
            icon: Icons.medical_services_outlined,
            title: context.tr(S.doctorTitle),
            body:
                '${context.tr(S.uncovered)}: '
                '${program.areas.map((a) => context.tr(a.label)).join(' · ')}.',
          )
        else ...[
          SectionTitle(
            '${context.tr(S.todaySession)} · ${context.tr(S.aboutTime)} '
            '${context.tr(S.minutesOf(minutes))}',
          ),
          Card(
            child: Column(
              children: [
                for (final i in session)
                  ListTile(
                    leading: ExerciseThumb(i.exercise),
                    title: Text(context.tr(i.exercise.name)),
                    subtitle: Text(doseText(context, i)),
                  ),
              ],
            ),
          ),
        ],
        if (advice.isNotEmpty) ...[
          SectionTitle(context.tr(S.tipToday)),
          TipCard(advice[day % advice.length]),
        ],
      ],
    );
  }

  static String _next(BuildContext context, Program program, DateTime now) {
    for (var i = 1; i <= 7; i++) {
      final d = DateTime(now.year, now.month, now.day + i);
      if (program.isTrainingDay(d)) {
        return '${context.tr(S.nextSession)}: '
            '${context.tr(S.weekdays[d.weekday - 1])}';
      }
    }
    return '';
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        spacing: 10,
        children: [
          Icon(icon, size: 56, color: AppColors.teal),
          Text(
            title,
            textAlign: TextAlign.center,
            style: context.text.titleLarge,
          ),
          Text(body, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

class _Stopped extends StatelessWidget {
  const _Stopped();

  @override
  Widget build(BuildContext context) => PageBody(
    actions: [
      OutlinedButton(
        onPressed: () {
          final program = AppScope.read(context).program!;
          context.push<void>(
            SafetyScreen(
              areas: program.areas,
              onPassed: (context) =>
                  context.push<void>(ProfileScreen(pain: program.currentPain)),
            ),
          );
        },
        child: Text(context.tr(S.recheck)),
      ),
    ],
    children: [
      _Message(
        icon: Icons.pan_tool_outlined,
        title: context.tr(S.stoppedTitle),
        body: context.tr(S.stoppedBody),
      ),
    ],
  );
}

class _Finished extends StatelessWidget {
  const _Finished();

  @override
  Widget build(BuildContext context) {
    final program = context.app.program!;
    int total(Map<Area, int> p) => p.values.fold(0, (a, b) => a + b);
    final better = total(program.currentPain) < total(program.startPain);
    return PageBody(
      actions: [
        FilledButton(
          onPressed: () => context.push<void>(const BodyMapScreen()),
          child: Text(context.tr(S.newProgram)),
        ),
      ],
      children: [
        _Message(
          icon: Icons.emoji_events_outlined,
          title: context.tr(S.finishedTitle),
          body: context.tr(better ? S.finishedBetter : S.finishedSame),
        ),
      ],
    );
  }
}
