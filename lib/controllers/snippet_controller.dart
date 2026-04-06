// models/note_database.dart
import 'package:codesnip/models/snippet.dart';
import 'package:flutter/cupertino.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

class SnippetController extends ChangeNotifier {
  static late final Isar isar;

  List<Snippet> snippetList = [];

  // INIT
  static Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    isar = await Isar.open([SnippetSchema], directory: dir.path);
  }

  // create
  Future<void> addSnippet(
    String title,
    String code,
    List<String>? tags,
    String? description,
    Language language,
    DateTime createdAt,
    DateTime editedAt,
  ) async {
    final newSnippet = Snippet()
      ..title = title
      ..code = code
      ..tags = tags
      ..description = description
      ..language = language
      ..createdAt = DateTime.now()
      ..editedAt = DateTime.now();

    await isar.writeTxn(() async {
      await isar.snippets.put(newSnippet);
    });

    await fetchSnippet();
  }

  // read
  Future<void> fetchSnippet() async {
    final dbSnippetList = await isar.snippets.where().findAll();

    snippetList.clear();
    snippetList.addAll(dbSnippetList);

    notifyListeners();
  }

  // update
  Future<void> updateSnippet(Snippet snippet) async {
    final isExist = await isar.snippets.get(snippet.id);
    if (isExist == null) {
      return;
    }

    snippet.editedAt = DateTime.now();

    await isar.writeTxn(() async {
      final updatedId = await isar.snippets.put(snippet);
      debugPrint('Snippet updated: $updatedId');
    });

    await fetchSnippet();
  }

  // delete
  Future<void> deleteSnippet(Id id) async {
    final existingSnippets = await isar.snippets.get(id);

    if (existingSnippets == null) {
      debugPrint('Snippet with Id $id not found');
      return;
    }

    await isar.writeTxn(() async {
      final success = await isar.snippets.delete(id);
      debugPrint('Snippet deleted: $success');
    });

    await fetchSnippet();
  }
}
