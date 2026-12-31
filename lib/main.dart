import 'package:material_ui/material_ui.dart';

void main() => runApp(const RayahniApp());

class RayahniApp extends StatelessWidget {
  const RayahniApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Rayahni',
    theme: ThemeData(fontFamily: 'Cairo'),
    home: const Scaffold(body: Center(child: Text('ريّحني'))),
  );
}
