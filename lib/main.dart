import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'content/strings.dart';
import 'services/store.dart';
import 'ui/common.dart';
import 'ui/home.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState(store: SecureStore());
  state.load(WidgetsBinding.instance.platformDispatcher.locale.languageCode);
  runApp(RayahniApp(state: state));
}

class RayahniApp extends StatelessWidget {
  const RayahniApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) => AppScope(
    state: state,
    child: Builder(
      builder: (context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        onGenerateTitle: (context) => context.tr(S.appName),
        theme: buildTheme(),
        locale: Locale(context.app.lang),
        supportedLocales: const [Locale('ar'), Locale('fr'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const RootScreen(),
      ),
    ),
  );
}
