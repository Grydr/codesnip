import 'package:codesnip/controllers/snippet_controller.dart';
import 'package:codesnip/models/snippet.dart';
import 'package:codesnip/views/snippet_detail_page.dart';
import 'package:codesnip/views/snippet_form_page.dart';
import 'package:codesnip/components/snippet_ui_components.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  Language? _selectedLanguage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SnippetController>().fetchSnippet();
    });
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCreateForm() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const SnippetFormPage()));
  }

  Future<void> _openDetail(Snippet snippet) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SnippetDetailPage(initialSnippet: snippet),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SnippetController>();
    final allSnippets = List<Snippet>.from(controller.snippetList)
      ..sort((a, b) => b.editedAt.compareTo(a.editedAt));

    final query = _searchController.text.trim().toLowerCase();
    final filteredSnippets = allSnippets.where((snippet) {
      final matchesLanguage =
          _selectedLanguage == null || snippet.language == _selectedLanguage;
      final inTitle = snippet.title.toLowerCase().contains(query);
      final inCode = snippet.code.toLowerCase().contains(query);
      final inTags = (snippet.tags ?? []).any(
        (tag) => tag.toLowerCase().contains(query),
      );
      final inDescription = (snippet.description ?? '').toLowerCase().contains(
        query,
      );

      final matchesQuery =
          query.isEmpty || inTitle || inCode || inTags || inDescription;
      return matchesLanguage && matchesQuery;
    }).toList();

    final usedLanguages = {
      for (final snippet in allSnippets) snippet.language,
    }.toList()..sort((a, b) => a.name.compareTo(b.name));

    return Scaffold(
      backgroundColor: const Color(0xFF111114),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'CodeSnip',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFF0F0F0),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1B1B22),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFF2A2A34),
                    width: 0.6,
                  ),
                ),
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFFCCCCCC),
                  ),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(
                      Icons.search,
                      color: Color(0xFF555555),
                      size: 18,
                    ),
                    hintText: 'Search snippets...',
                    hintStyle: TextStyle(
                      color: Color(0xFF555555),
                      fontSize: 12,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 36,
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                scrollDirection: Axis.horizontal,
                children: [
                  _FilterChipPill(
                    label: 'All',
                    active: _selectedLanguage == null,
                    onTap: () => setState(() => _selectedLanguage = null),
                  ),
                  ...usedLanguages.map(
                    (language) => _FilterChipPill(
                      label: snippetLanguageLabel(language),
                      active: _selectedLanguage == language,
                      onTap: () => setState(() => _selectedLanguage = language),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  filteredSnippets.isEmpty
                      ? Center(
                          child: Text(
                            query.isEmpty
                                ? 'No snippets yet. Tap + to add one.'
                                : 'No snippets match your search.',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF666666),
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(10, 4, 10, 84),
                          itemCount: filteredSnippets.length,
                          itemBuilder: (context, index) {
                            final snippet = filteredSnippets[index];
                            return _SnippetCard(
                              snippet: snippet,
                              onTap: () => _openDetail(snippet),
                            );
                          },
                        ),
                  Positioned(
                    right: 14,
                    bottom: 18,
                    child: GestureDetector(
                      onTap: _openCreateForm,
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: const Color(0xFFA78BFA),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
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

class _SnippetCard extends StatelessWidget {
  const _SnippetCard({required this.snippet, required this.onTap});

  final Snippet snippet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: const Color(0xFF18181F),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF252530), width: 0.7),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        snippet.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFE8E8E8),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SnippetLanguageBadge(language: snippet.language),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  snippet.code.replaceAll('\n', ' '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.jetBrainsMono(
                    color: const Color(0xFF555555),
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 4,
                        children: (snippet.tags ?? const <String>[])
                            .take(3)
                            .map(
                              (tag) => Container(
                                margin: const EdgeInsets.only(bottom: 3),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF22222E),
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: const Color(0xFF2E2E3E),
                                    width: 0.6,
                                  ),
                                ),
                                child: Text(
                                  tag,
                                  style: const TextStyle(
                                    color: Color(0xFF777777),
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      snippetTimeAgo(snippet.editedAt),
                      style: const TextStyle(
                        color: Color(0xFF444444),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          decoration: BoxDecoration(
            color: active ? const Color(0x22A78BFA) : const Color(0xFF1B1B22),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: active ? const Color(0x55A78BFA) : const Color(0xFF2A2A34),
              width: 0.6,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: active ? const Color(0xFFA78BFA) : const Color(0xFF666666),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
