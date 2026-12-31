/// A text in the three supported languages.
class Tr {
  const Tr(this.ar, this.fr, this.en);

  final String ar;
  final String fr;
  final String en;

  String of(String lang) => switch (lang) {
    'fr' => fr,
    'en' => en,
    _ => ar,
  };

  List<String> get all => [ar, fr, en];
}
