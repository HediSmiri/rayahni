import 'package:material_ui/material_ui.dart';

import '../content/areas.dart';
import '../content/strings.dart';
import '../content/tr.dart';
import 'body_map.dart';
import 'common.dart';
import 'plan.dart';

class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key});

  @override
  Widget build(BuildContext context) => SegmentedButton<String>(
    showSelectedIcon: false,
    segments: const [
      ButtonSegment(value: 'ar', label: Text('العربية')),
      ButtonSegment(value: 'fr', label: Text('Français')),
      ButtonSegment(value: 'en', label: Text('English')),
    ],
    selected: {context.app.lang},
    onSelectionChanged: (s) => AppScope.read(context).setLang(s.single),
  );
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _agreed = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PageBody(
      actions: [
        FilledButton(
          onPressed: _agreed ? AppScope.read(context).accept : null,
          child: Text(context.tr(S.start)),
        ),
      ],
      children: [
        const SizedBox(height: 12),
        const Center(child: LanguagePicker()),
        const SizedBox(height: 28),
        Text(
          context.tr(S.appName),
          textAlign: TextAlign.center,
          style: context.text.displaySmall?.copyWith(
            color: AppColors.teal,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          context.tr(S.welcomeTitle),
          textAlign: TextAlign.center,
          style: context.text.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(context.tr(S.welcomeBody), textAlign: TextAlign.center),
        SectionTitle(context.tr(S.disclaimerTitle)),
        InfoCard(
          icon: Icons.health_and_safety_outlined,
          child: Text(context.tr(S.disclaimer)),
        ),
        const SizedBox(height: 10),
        InfoCard(icon: Icons.lock_outline, child: Text(context.tr(S.privacy))),
        CheckboxListTile(
          contentPadding: const EdgeInsets.only(top: 8),
          controlAffinity: ListTileControlAffinity.leading,
          value: _agreed,
          onChanged: (v) => setState(() => _agreed = v ?? false),
          title: Text(context.tr(S.adultCheck)),
        ),
      ],
    ),
  );
}

class BodyMapScreen extends StatefulWidget {
  const BodyMapScreen({super.key});

  @override
  State<BodyMapScreen> createState() => _BodyMapScreenState();
}

class _BodyMapScreenState extends State<BodyMapScreen> {
  final _selected = <Area>{};

  void _toggle(Area a) => setState(
    () => _selected.contains(a) ? _selected.remove(a) : _selected.add(a),
  );

  void _next() {
    final trainable = _selected.where((a) => a.hasExercises).toSet();
    final referral = _selected.difference(trainable);
    context.push<void>(
      SafetyScreen(
        areas: _selected,
        onPassed: (context) {
          final painScreen = PainScreen(areas: trainable);
          context.push<void>(
            referral.isEmpty
                ? painScreen
                : ReferralScreen(
                    areas: referral,
                    next: trainable.isEmpty ? null : painScreen,
                  ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.tr(S.mapTitle))),
    body: PageBody(
      actions: [
        FilledButton(
          onPressed: _selected.isEmpty ? null : _next,
          child: Text(context.tr(S.next)),
        ),
      ],
      children: [
        Text(context.tr(S.mapHint)),
        const SizedBox(height: 12),
        BodyMap(selected: _selected, onToggle: _toggle),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final a in Area.values)
              FilterChip(
                label: Text(context.tr(a.label)),
                selected: _selected.contains(a),
                onSelected: (_) => _toggle(a),
              ),
          ],
        ),
      ],
    ),
  );
}

/// The safety questions, one per screen.
class SafetyScreen extends StatefulWidget {
  const SafetyScreen({super.key, required this.areas, required this.onPassed});

  final Set<Area> areas;
  final void Function(BuildContext context) onPassed;

  @override
  State<SafetyScreen> createState() => _SafetyScreenState();
}

class _SafetyScreenState extends State<SafetyScreen> {
  late final _questions = questionsFor(widget.areas);
  int _index = 0;

  void _answer({required bool yes}) {
    final q = _questions[_index];
    if (yes) {
      context.push<void>(
        StopScreen(
          urgency: q.urgency,
          onDoctorAgreed: q.urgency == Urgency.doctor ? _advance : null,
        ),
      );
    } else {
      _advance();
    }
  }

  void _advance() {
    if (_index + 1 < _questions.length) {
      setState(() => _index++);
    } else {
      widget.onPassed(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_index];
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _index--);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.tr(S.safetyTitle)),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(
              value: (_index + 1) / _questions.length,
            ),
          ),
        ),
        body: PageBody(
          key: ValueKey(_index),
          actions: [
            FilledButton(
              onPressed: () => _answer(yes: false),
              child: Text(context.tr(S.safetyNone)),
            ),
            OutlinedButton(
              onPressed: () => _answer(yes: true),
              child: Text(context.tr(S.safetySome)),
            ),
          ],
          children: [
            const SizedBox(height: 12),
            Text(context.tr(S.safetyAsk), style: context.text.titleLarge),
            const SizedBox(height: 16),
            for (final item in q.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InfoCard(
                  icon: Icons.circle,
                  color: AppColors.body,
                  child: Text(context.tr(item), style: context.text.bodyLarge),
                ),
              ),
            SourceLink(
              '${context.tr(S.source)}: ${Uri.parse(q.source).host}',
              q.source,
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown after a "yes": where to get help, and no exercises.
class StopScreen extends StatelessWidget {
  const StopScreen({super.key, required this.urgency, this.onDoctorAgreed});

  final Urgency urgency;

  /// Continues for someone whose doctor already agreed. Never offered for
  /// urgent signs.
  final VoidCallback? onDoctorAgreed;

  @override
  Widget build(BuildContext context) {
    final (Tr title, Tr body, IconData icon) = switch (urgency) {
      Urgency.emergency => (S.emergencyTitle, S.emergencyBody, Icons.emergency),
      Urgency.urgent => (S.urgentTitle, S.urgentBody, Icons.phone_in_talk),
      Urgency.doctor => (
        S.doctorTitle,
        S.doctorBody,
        Icons.medical_services_outlined,
      ),
    };
    final color = urgency == Urgency.doctor ? AppColors.teal : AppColors.danger;
    return Scaffold(
      appBar: AppBar(),
      body: PageBody(
        actions: [
          if (onDoctorAgreed != null)
            OutlinedButton(
              onPressed: () {
                Navigator.of(context).pop();
                onDoctorAgreed!();
              },
              child: Text(context.tr(S.doctorAgreed)),
            ),
          OutlinedButton(
            onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
            child: Text(context.tr(S.backToMap)),
          ),
        ],
        children: [
          Icon(icon, size: 72, color: color),
          const SizedBox(height: 16),
          Text(
            context.tr(title),
            textAlign: TextAlign.center,
            style: context.text.headlineSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            context.tr(body),
            textAlign: TextAlign.center,
            style: context.text.bodyLarge,
          ),
          const SizedBox(height: 12),
          Text(context.tr(S.stopNoExercise), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

/// Head, chest and abdomen: a doctor, never exercises.
class ReferralScreen extends StatelessWidget {
  const ReferralScreen({super.key, required this.areas, this.next});

  final Set<Area> areas;
  final Widget? next;

  @override
  Widget build(BuildContext context) {
    final next = this.next;
    return Scaffold(
      appBar: AppBar(),
      body: PageBody(
        actions: [
          if (next != null)
            FilledButton(
              onPressed: () => context.push<void>(next),
              child: Text(context.tr(S.next)),
            )
          else
            OutlinedButton(
              onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              child: Text(context.tr(S.backToMap)),
            ),
        ],
        children: [
          const Icon(
            Icons.medical_services_outlined,
            size: 72,
            color: AppColors.teal,
          ),
          const SizedBox(height: 16),
          Text(
            context.tr(S.referralTitle),
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          const SizedBox(height: 12),
          Text(
            '${context.tr(S.referralBody)}: '
            '${areas.map((a) => context.tr(a.label)).join(' · ')}.',
            textAlign: TextAlign.center,
            style: context.text.bodyLarge,
          ),
          if (next != null) ...[
            const SizedBox(height: 12),
            Text(
              '${context.tr(S.referralContinue)}.',
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

class PainScreen extends StatefulWidget {
  const PainScreen({super.key, required this.areas});

  final Set<Area> areas;

  @override
  State<PainScreen> createState() => _PainScreenState();
}

class _PainScreenState extends State<PainScreen> {
  late final _pain = {for (final a in widget.areas) a: 5};

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.tr(S.painTitle))),
    body: PageBody(
      actions: [
        FilledButton(
          onPressed: () => context.push<void>(ProfileScreen(pain: {..._pain})),
          child: Text(context.tr(S.next)),
        ),
      ],
      children: [
        Text(context.tr(S.painHint)),
        for (final a in widget.areas)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: PainSlider(
              label: context.tr(a.label),
              value: _pain[a]!,
              onChanged: (v) => setState(() => _pain[a] = v),
            ),
          ),
      ],
    ),
  );
}
