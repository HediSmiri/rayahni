import 'package:material_ui/material_ui.dart';

import '../content/strings.dart';
import '../services/reminders.dart';
import 'common.dart';
import 'onboarding.dart';
import 'plan.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  Future<void> _setReminder(BuildContext context, ReminderSettings r) async {
    final app = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    if (r.enabled &&
        !app.reminder.enabled &&
        !await app.reminders.requestPermission()) {
      messenger.showSnackBar(
        SnackBar(content: Text(S.permissionDenied.of(app.lang))),
      );
      return;
    }
    await app.setReminder(r);
  }

  Future<void> _delete(BuildContext context) async {
    final app = AppScope.read(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr(S.deleteData)),
        content: Text(context.tr(S.deleteAsk)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.tr(S.cancel)),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.tr(S.delete)),
          ),
        ],
      ),
    );
    if (yes ?? false) await app.deleteEverything();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final program = app.program!;
    return PageBody(
      children: [
        SectionTitle(context.tr(S.language)),
        const Center(child: LanguagePicker()),
        SectionTitle(context.tr(S.reminders)),
        ReminderFields(
          value: app.reminder,
          onChanged: (r) => _setReminder(context, r),
        ),
        SectionTitle(context.tr(S.program)),
        PlanFields(
          minutes: program.minutes,
          weekdays: program.weekdays,
          onChanged: (m, d) =>
              AppScope.read(context).changePlan(minutes: m, weekdays: d),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.tr(S.voice)),
          value: app.voiceOn,
          onChanged: (v) => AppScope.read(context).setVoice(on: v),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.tr(S.editProfile)),
          onTap: () => context.push<void>(const ProfileScreen()),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.tr(S.changeAreas)),
          subtitle: Text(context.tr(S.changeAreasDetail)),
          onTap: () => context.push<void>(const BodyMapScreen()),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          textColor: AppColors.danger,
          title: Text(context.tr(S.deleteData)),
          onTap: () => _delete(context),
        ),
        SectionTitle(context.tr(S.about)),
        InfoCard(
          icon: Icons.info_outline,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(context.tr(S.disclaimer)),
              Text(context.tr(S.privacy)),
              SourceLink(context.tr(S.imageCredit), 'https://repdb.co'),
              Text(context.tr(S.imageCreditOwn)),
            ],
          ),
        ),
      ],
    );
  }
}
