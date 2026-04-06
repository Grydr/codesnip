import 'package:isar/isar.dart';

part 'snippet.g.dart';

@collection
class Snippet {
  Id id = Isar.autoIncrement;

  late String title;

  late String code;

  List<String>? tags;

  String? description;

  @Enumerated(EnumType.name)
  late Language language;

  late DateTime createdAt;

  late DateTime editedAt;
}

enum Language {
  javascript,
  typescript,
  python,
  c,
  cpp,
  go,
  java,
  rust,
  dart,
  lua,
  shell,
  html,
  css,
  sql,
  kotlin,
  swift,
  other
}