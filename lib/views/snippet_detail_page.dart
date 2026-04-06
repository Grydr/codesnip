import 'package:codesnip/controllers/snippet_controller.dart';
import 'package:codesnip/models/snippet.dart';
import 'package:codesnip/views/snippet_form_page.dart';
import 'package:codesnip/components/snippet_ui_components.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class SnippetDetailPage extends StatefulWidget {
  const SnippetDetailPage({super.key, required this.initialSnippet});

  final Snippet initialSnippet;

  @override
  State<SnippetDetailPage> createState() => _SnippetDetailPageState();
}

class _SnippetDetailPageState extends State<SnippetDetailPage> {
  late Snippet _snippet;

  @override
  void initState() {
    super.initState();
    _snippet = widget.initialSnippet;
  }

  Future<void> _copyCode() async {
    await Clipboard.setData(ClipboardData(text: _snippet.code));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Snippet copied to clipboard')),
    );
  }

  Future<void> _editSnippet() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => SnippetFormPage(initialSnippet: _snippet),
      ),
    );

    if (changed != true || !mounted) {
      return;
    }

    final controller = context.read<SnippetController>();
    await controller.fetchSnippet();
    final latest = controller.snippetList
        .where((item) => item.id == _snippet.id)
        .toList();
    if (latest.isNotEmpty) {
      setState(() {
        _snippet = latest.first;
      });
    }
  }

  Future<void> _deleteSnippet() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1B1B22),
        title: const Text('Delete snippet?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Color(0xFFF87171)),
            ),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !mounted) {
      return;
    }

    await context.read<SnippetController>().deleteSnippet(_snippet.id);

    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final tags = _snippet.tags ?? const <String>[];

    return Scaffold(
      backgroundColor: const Color(0xFF111114),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFA78BFA),
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                    ),
                    icon: const Icon(Icons.arrow_back_ios_new, size: 13),
                    label: const Text('Back'),
                  ),
                  SnippetSquareIconButton(
                    icon: Icons.more_horiz,
                    onTap: () {},
                    color: const Color(0xFF555555),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _snippet.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: const Color(0xFFF0F0F0),
                      fontWeight: FontWeight.w700,
                      fontSize: 22,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      SnippetLanguageBadge(language: _snippet.language),
                      const SizedBox(width: 8),
                      Text(
                        'Updated ${snippetTimeAgo(_snippet.editedAt)}',
                        style: const TextStyle(
                          color: Color(0xFF555555),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D0D10),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFF1E1E28),
                          width: 0.7,
                        ),
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Text(
                          _snippet.code,
                          style: GoogleFonts.jetBrainsMono(
                            color: const Color(0xFF888888),
                            fontSize: 12,
                            height: 1.65,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (tags.isNotEmpty)
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: tags
                            .map(
                              (tag) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF22222E),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: const Color(0xFF2E2E3E),
                                    width: 0.6,
                                  ),
                                ),
                                child: Text(
                                  tag,
                                  style: const TextStyle(
                                    color: Color(0xFF777777),
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    if ((_snippet.description ?? '').trim().isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        _snippet.description ?? '',
                        style: const TextStyle(
                          color: Color(0xFF666666),
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: Color(0xFF1E1E28), width: 0.7),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SnippetActionButton(
                      text: 'Copy',
                      color: const Color(0xFFA78BFA),
                      borderColor: const Color(0xFF3A3A50),
                      onTap: _copyCode,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SnippetActionButton(
                      text: 'Edit',
                      color: const Color(0xFF60A5FA),
                      borderColor: const Color(0xFF2A3A50),
                      onTap: _editSnippet,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SnippetActionButton(
                      text: 'Delete',
                      color: const Color(0xFFF87171),
                      borderColor: const Color(0xFF3A2020),
                      onTap: _deleteSnippet,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
