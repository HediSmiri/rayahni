import 'package:material_ui/material_ui.dart';

import '../content/areas.dart';
import '../content/strings.dart';
import '../content/tr.dart';
import '../engine/engine.dart';
import '../engine/models.dart';
import '../services/reminders.dart';
import 'common.dart';
import 'exercise_image.dart';
import 'onboarding.dart';

Tr conditionLabel(Condition c) => switch (c) {
  Condition.heart => S.heart,
  Condition.osteoporosis => S.osteoporosis,
  Condition.recentSurgery => S.recentSurgery,
  Condition.pregnancy => S.pregnancy,
  Condition.cancer => S.cancer,
  Condition.uncontrolled => S.uncontrolled,
};

/// Asks about health. With [pain] it leads to the plan, otherwise it saves
/// and closes.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.pain});

  final Map<Area, int>? pain;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final Profile? _old = AppScope.read(context).profile;
  late final _age = TextEditingController(text: _old?.age.toString());
  late final _weight = TextEditingController(text: _number(_old?.weightKg));
  late final _height = TextEditingController(text: _number(_old?.heightCm));
  late final _conditions = {...?_old?.conditions};
  late bool _doctorAgreed = _old?.doctorAgreed ?? false;
  late bool _floor = _old?.canUseFloor ?? true;
  late bool _balance = _old?.goodBalance ?? true;
  late bool _active = _old?.active ?? true;
  late BackTrigger _trigger = _old?.backTrigger ?? BackTrigger.unsure;

  static String _number(double? v) =>
      v == null ? '' : v.toString().replaceFirst(RegExp(r'\.0$'), '');

  /// Accepts Arabic digits and a decimal comma.
  static double? _parse(String s) {
    final latin = s.trim().replaceAllMapped(
      RegExp('[٠-٩]'),
      (m) => '${m[0]!.codeUnitAt(0) - 0x660}',
    );
    return double.tryParse(latin.replaceAll(RegExp('[,٫]'), '.'));
  }

  @override
  void dispose() {
    _age.dispose();
    _weight.dispose();
    _height.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final profile = Profile(
      age: _parse(_age.text)!.round(),
      weightKg: _parse(_weight.text),
      heightCm: _parse(_height.text),
      conditions: _conditions,
      doctorAgreed: _conditions.isNotEmpty && _doctorAgreed,
      canUseFloor: _floor,
      goodBalance: _balance,
      active: _active,
      backTrigger: _trigger,
    );
    AppScope.read(context).setProfile(profile);
    final pain = widget.pain;
    if (profile.needsDoctorFirst) {
      context.push<void>(const StopScreen(urgency: Urgency.doctor));
    } else if (pain == null) {
      Navigator.of(context).pop();
    } else {
      context.push<void>(PlanScreen(profile: profile, pain: pain));
    }
  }

  Widget _numberField(
    TextEditingController controller,
    Tr label,
    double min,
    double max, {
    bool optional = true,
    Tr error = S.numberError,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: context.tr(label),
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: (s) {
        if (optional && (s ?? '').trim().isEmpty) return null;
        final v = _parse(s ?? '');
        return v == null || v < min || v > max ? context.tr(error) : null;
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final areas = widget.pain?.keys ?? context.app.program?.areas ?? const {};
    return Scaffold(
      appBar: AppBar(title: Text(context.tr(S.profileTitle))),
      body: Form(
        key: _form,
        child: PageBody(
          actions: [
            FilledButton(
              onPressed: _submit,
              child: Text(context.tr(widget.pain == null ? S.save : S.next)),
            ),
          ],
          children: [
            const SizedBox(height: 8),
            _numberField(
              _age,
              S.age,
              Engine.minAge.toDouble(),
              110,
              optional: false,
              error: S.ageError,
            ),
            _numberField(_weight, S.weight, 25, 350),
            _numberField(_height, S.height, 100, 250),
            if (areas.contains(Area.lowerBack)) ...[
              SectionTitle(context.tr(S.triggerTitle)),
              RadioGroup<BackTrigger>(
                groupValue: _trigger,
                onChanged: (v) => setState(() => _trigger = v!),
                child: Column(
                  children: [
                    for (final (value, label) in [
                      (BackTrigger.bending, S.triggerBending),
                      (BackTrigger.standing, S.triggerStanding),
                      (BackTrigger.unsure, S.triggerUnsure),
                    ])
                      RadioListTile(
                        contentPadding: EdgeInsets.zero,
                        value: value,
                        title: Text(context.tr(label)),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            for (final (label, value, set) in <(Tr, bool, ValueSetter<bool>)>[
              (S.floorAsk, _floor, (v) => _floor = v),
              (S.balanceAsk, _balance, (v) => _balance = v),
              (S.activeAsk, _active, (v) => _active = v),
            ])
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.tr(label)),
                value: value,
                onChanged: (v) => setState(() => set(v)),
              ),
            SectionTitle(context.tr(S.conditionsTitle)),
            for (final c in Condition.values)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _conditions.contains(c),
                title: Text(context.tr(conditionLabel(c))),
                onChanged: (v) => setState(
                  () => v! ? _conditions.add(c) : _conditions.remove(c),
                ),
              ),
            if (_conditions.isNotEmpty)
              Card(
                child: CheckboxListTile(
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _doctorAgreed,
                  title: Text(context.tr(S.doctorAgreed)),
                  onChanged: (v) => setState(() => _doctorAgreed = v!),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Session length and training days.
class PlanFields extends StatelessWidget {
  const PlanFields({
    super.key,
    required this.minutes,
    required this.weekdays,
    required this.onChanged,
  });

  final int minutes;
  final Set<int> weekdays;
  final void Function(int minutes, Set<int> weekdays) onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SectionTitle(context.tr(S.sessionLength)),
      Wrap(
        spacing: 8,
        children: [
          for (final m in const [5, 10, 15, 20])
            ChoiceChip(
              label: Text(context.tr(S.minutesOf(m))),
              selected: minutes == m,
              onSelected: (_) => onChanged(m, weekdays),
            ),
        ],
      ),
      SectionTitle(context.tr(S.days)),
      Wrap(
        spacing: 8,
        children: [
          for (var d = 1; d <= 7; d++)
            FilterChip(
              label: Text(context.tr(S.weekdays[d - 1])),
              selected: weekdays.contains(d),
              onSelected: (on) {
                final next = {...weekdays};
                on ? next.add(d) : next.remove(d);
                // A program needs at least one day.
                if (next.isNotEmpty) onChanged(minutes, next);
              },
            ),
        ],
      ),
    ],
  );
}

class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key, required this.profile, required this.pain});

  final Profile profile;
  final Map<Area, int> pain;

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  int _minutes = 10;
  Set<int> _weekdays = {1, 2, 3, 4, 5};

  @override
  Widget build(BuildContext context) {
    final program = Program(
      start: DateTime.now(),
      startPain: widget.pain,
      minutes: _minutes,
      weekdays: _weekdays,
    );
    final session = Engine.buildSession(widget.profile, program);
    final uncovered = Engine.uncoveredAreas(widget.profile, program);
    final minutes = (Engine.sessionSeconds(session) / 60).ceil();
    final advice = {for (final a in widget.pain.keys) ...?tips[a]};
    return Scaffold(
      appBar: AppBar(title: Text(context.tr(S.planTitle))),
      body: PageBody(
        actions: [
          FilledButton(
            onPressed: session.isEmpty
                ? null
                : () => context.push<void>(
                    ReminderScreen(
                      pain: widget.pain,
                      minutes: _minutes,
                      weekdays: _weekdays,
                    ),
                  ),
            child: Text(context.tr(S.next)),
          ),
        ],
        children: [
          SectionTitle(context.tr(S.tipsTitle)),
          for (final t in advice)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TipCard(t),
            ),
          if (uncovered.isNotEmpty)
            InfoCard(
              icon: Icons.medical_services_outlined,
              color: AppColors.coral,
              child: Text(
                '${context.tr(S.uncovered)}: '
                '${uncovered.map((a) => context.tr(a.label)).join(' · ')}.',
              ),
            ),
          if (session.isNotEmpty) ...[
            PlanFields(
              minutes: _minutes,
              weekdays: _weekdays,
              onChanged: (m, d) => setState(() {
                _minutes = m;
                _weekdays = d;
              }),
            ),
            const SizedBox(height: 8),
            Text('${context.tr(S.planSummary)}.'),
            SectionTitle(
              '${context.tr(S.firstSession)} · ${context.tr(S.aboutTime)} '
              '${context.tr(S.minutesOf(minutes))}',
            ),
            if (minutes < _minutes - 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(context.tr(S.shorter)),
              ),
            Card(
              child: Column(
                children: [
                  for (final i in session)
                    ListTile(
                      leading: ExerciseThumb(i.exercise),
                      title: Text(context.tr(i.exercise.name)),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class TipCard extends StatelessWidget {
  const TipCard(this.tip, {super.key});

  final Tip tip;

  @override
  Widget build(BuildContext context) => InfoCard(
    icon: Icons.lightbulb_outline,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr(tip.text)),
        SourceLink(
          '${context.tr(S.source)}: ${Uri.parse(tip.source).host}',
          tip.source,
        ),
      ],
    ),
  );
}

/// Reminder choices, used when starting and in the settings.
class ReminderFields extends StatelessWidget {
  const ReminderFields({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final ReminderSettings value;
  final ValueChanged<ReminderSettings> onChanged;

  Widget _switch(
    BuildContext context,
    Tr label,
    ValueChanged<bool> onChanged, {
    required bool on,
    Tr? detail,
  }) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(context.tr(label)),
    subtitle: detail == null ? null : Text(context.tr(detail)),
    value: on,
    onChanged: onChanged,
  );

  Widget _time(
    BuildContext context,
    Tr label,
    int minute,
    ValueChanged<int> onPicked,
  ) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(context.tr(label)),
    trailing: Text(
      formatMinuteOfDay(context, minute),
      style: context.text.titleLarge?.copyWith(color: AppColors.teal),
    ),
    onTap: () async {
      final m = await pickMinuteOfDay(context, minute);
      if (m != null) onPicked(m);
    },
  );

  @override
  Widget build(BuildContext context) {
    final first = value.ramadanStart;
    return Column(
      children: [
        _switch(
          context,
          S.reminderOn,
          (v) => onChanged(value.copyWith(enabled: v)),
          on: value.enabled,
        ),
        if (value.enabled) ...[
          _time(
            context,
            S.reminderTime,
            value.minuteOfDay,
            (m) => onChanged(value.copyWith(minuteOfDay: m)),
          ),
          _switch(
            context,
            S.reminderSecond,
            (v) => onChanged(value.copyWith(second: v)),
            on: value.second,
          ),
          _switch(
            context,
            S.standUp,
            (v) => onChanged(value.copyWith(standUp: v)),
            on: value.standUp,
            detail: S.standUpDetail,
          ),
          _switch(
            context,
            S.ramadan,
            (v) => onChanged(
              value.copyWith(ramadanStart: () => v ? DateTime.now() : null),
            ),
            on: first != null,
          ),
          if (first != null) ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr(S.ramadanFirstDay)),
              trailing: Text(
                '${first.day}/${first.month}/${first.year}',
                textDirection: TextDirection.ltr,
                style: context.text.titleLarge?.copyWith(color: AppColors.teal),
              ),
              onTap: () async {
                final now = DateTime.now();
                final d = await showDatePicker(
                  context: context,
                  initialDate: first,
                  firstDate: DateTime(now.year - 1),
                  lastDate: DateTime(now.year + 2),
                );
                if (d != null) onChanged(value.copyWith(ramadanStart: () => d));
              },
            ),
            _time(
              context,
              S.ramadanTime,
              value.ramadanMinuteOfDay,
              (m) => onChanged(value.copyWith(ramadanMinuteOfDay: m)),
            ),
          ],
        ],
      ],
    );
  }
}

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({
    super.key,
    required this.pain,
    required this.minutes,
    required this.weekdays,
  });

  final Map<Area, int> pain;
  final int minutes;
  final Set<int> weekdays;

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  late ReminderSettings _reminder = AppScope.read(context).reminder
      .copyWith(enabled: true);
  bool _busy = false;

  Future<void> _start() async {
    setState(() => _busy = true);
    final app = AppScope.read(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    var reminder = _reminder;
    if (reminder.enabled && !await app.reminders.requestPermission()) {
      reminder = reminder.copyWith(enabled: false);
      messenger.showSnackBar(
        SnackBar(content: Text(S.permissionDenied.of(app.lang))),
      );
    }
    await app.setReminder(reminder);
    await app.startProgram(
      pain: widget.pain,
      minutes: widget.minutes,
      weekdays: widget.weekdays,
    );
    navigator.popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.tr(S.reminderScreen))),
    body: PageBody(
      actions: [
        FilledButton(
          onPressed: _busy ? null : _start,
          child: Text(context.tr(S.startProgram)),
        ),
      ],
      children: [
        ReminderFields(
          value: _reminder,
          onChanged: (r) => setState(() => _reminder = r),
        ),
      ],
    ),
  );
}
