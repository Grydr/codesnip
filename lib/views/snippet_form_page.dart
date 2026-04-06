import 'package:codesnip/controllers/snippet_controller.dart';
import 'package:codesnip/models/snippet.dart';
import 'package:codesnip/components/snippet_ui_components.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class SnippetFormPage extends StatefulWidget {
  const SnippetFormPage({super.key, this.initialSnippet});

  final Snippet? initialSnippet;

  @override
  State<SnippetFormPage> createState() => _SnippetFormPageState();
}

class _SnippetFormPageState extends State<SnippetFormPage> {
  late final TextEditingController _titleController;
  late final TextEditingController _tagsController;
  late final TextEditingController _codeController;
  late final TextEditingController _descriptionController;
  late Language _selectedLanguage;

  bool get _isEditing => widget.initialSnippet != null;

  @override
  void initState() {
    super.initState();
    final snippet = widget.initialSnippet;
    _titleController = TextEditingController(text: snippet?.title ?? '');
    _tagsController = TextEditingController(
      text: (snippet?.tags ?? []).join(', '),
    );
    _codeController = TextEditingController(text: snippet?.code ?? '');
    _descriptionController = TextEditingController(
      text: snippet?.description ?? '',
    );
    _selectedLanguage = snippet?.language ?? Language.javascript;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _tagsController.dispose();
    _codeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  List<String>? _parseTags() {
    final tags = _tagsController.text
        .split(',')
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toList();
    return tags.isEmpty ? null : tags;
  }

  Future<void> _saveSnippet() async {
    final title = _titleController.text.trim();
    final code = _codeController.text.trimRight();
    final description = _descriptionController.text.trim();
    final tags = _parseTags();

    if (title.isEmpty || code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title and code are required.')),
      );
      return;
    }

    final controller = context.read<SnippetController>();

    if (_isEditing) {
      final snippet = widget.initialSnippet!;
      snippet
        ..title = title
        ..code = code
        ..tags = tags
        ..description = description.isEmpty ? null : description
        ..language = _selectedLanguage;
      await controller.updateSnippet(snippet);
    } else {
      await controller.addSnippet(
        title,
        code,
        tags,
        description.isEmpty ? null : description,
        _selectedLanguage,
        DateTime.now(),
        DateTime.now(),
      );
    }

    if (!mounted) {
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111114),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFA78BFA),
                    ),
                    child: const Text('Cancel'),
                  ),
                  Text(
                    _isEditing ? 'Edit Snippet' : 'New Snippet',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFF0F0F0),
                    ),
                  ),
                  TextButton(
                    onPressed: _saveSnippet,
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFA78BFA),
                    ),
                    child: const Text('Save'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                child: Column(
                  children: [
                    SnippetFormFieldGroup(
                      label: 'Title',
                      child: SnippetStyledInputField(
                        controller: _titleController,
                        hintText: 'e.g. Debounce hook',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: SnippetFormFieldGroup(
                            label: 'Language',
                            child: DropdownButtonFormField<Language>(
                              initialValue: _selectedLanguage,
                              style: const TextStyle(
                                color: Color(0xFFCCCCCC),
                                fontSize: 12,
                              ),
                              dropdownColor: const Color(0xFF1B1B22),
                              decoration: snippetInputDecoration(),
                              icon: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: Color(0xFF888888),
                                size: 18,
                              ),
                              items: Language.values
                                  .map(
                                    (language) => DropdownMenuItem<Language>(
                                      value: language,
                                      child: Text(
                                        snippetLanguageLabel(language),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (language) {
                                if (language == null) {
                                  return;
                                }
                                setState(() => _selectedLanguage = language);
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SnippetFormFieldGroup(
                            label: 'Tags',
                            child: SnippetStyledInputField(
                              controller: _tagsController,
                              hintText: 'react, hook, utils',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SnippetFormFieldGroup(
                      label: 'Code',
                      child: TextField(
                        controller: _codeController,
                        maxLines: 10,
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 12,
                          color: const Color(0xFFAAAAAA),
                        ),
                        decoration: snippetInputDecoration(
                          hintText: '// Paste your code here...',
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SnippetFormFieldGroup(
                      label: 'Description (optional)',
                      child: TextField(
                        controller: _descriptionController,
                        maxLines: 3,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFCCCCCC),
                        ),
                        decoration: snippetInputDecoration(
                          hintText: 'What does this do?',
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _saveSnippet,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFA78BFA),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        child: Text(
                          _isEditing ? 'Update Snippet' : 'Save Snippet',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
