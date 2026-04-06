import 'package:codesnip/models/snippet.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SnippetFormFieldGroup extends StatelessWidget {
  const SnippetFormFieldGroup({
    required this.label,
    required this.child,
    super.key,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF666666),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        child,
      ],
    );
  }
}

class SnippetStyledInputField extends StatelessWidget {
  const SnippetStyledInputField({
    required this.controller,
    required this.hintText,
    super.key,
  });

  final TextEditingController controller;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Color(0xFFCCCCCC), fontSize: 12),
      decoration: snippetInputDecoration(hintText: hintText),
    );
  }
}

class SnippetSquareIconButton extends StatelessWidget {
  const SnippetSquareIconButton({
    required this.icon,
    required this.onTap,
    required this.color,
    super.key,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: const Color(0xFF23232A),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}

class SnippetActionButton extends StatelessWidget {
  const SnippetActionButton({
    required this.text,
    required this.color,
    required this.borderColor,
    required this.onTap,
    super.key,
  });

  final String text;
  final Color color;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF23232E),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor, width: 0.8),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class SnippetLanguageBadge extends StatelessWidget {
  const SnippetLanguageBadge({required this.language, super.key});

  final Language language;

  @override
  Widget build(BuildContext context) {
    final style = _snippetLanguageStyle(language);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: style.border, width: 0.7),
      ),
      child: Text(
        style.label,
        style: GoogleFonts.jetBrainsMono(
          fontSize: 10,
          color: style.foreground,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

InputDecoration snippetInputDecoration({String? hintText}) {
  return InputDecoration(
    hintText: hintText,
    hintStyle: const TextStyle(color: Color(0xFF555555), fontSize: 11),
    filled: true,
    fillColor: const Color(0xFF1B1B22),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(color: Color(0xFF2A2A34), width: 0.6),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(color: Color(0xFF2A2A34), width: 0.6),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(color: Color(0x66A78BFA), width: 0.8),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
  );
}

String snippetLanguageLabel(Language language) {
  return switch (language) {
    Language.javascript => 'JavaScript',
    Language.typescript => 'TypeScript',
    Language.python => 'Python',
    Language.c => 'C',
    Language.cpp => 'C++',
    Language.go => 'Go',
    Language.java => 'Java',
    Language.rust => 'Rust',
    Language.dart => 'Dart',
    Language.lua => 'Lua',
    Language.shell => 'Shell',
    Language.html => 'HTML',
    Language.css => 'CSS',
    Language.sql => 'SQL',
    Language.kotlin => 'Kotlin',
    Language.swift => 'Swift',
    Language.other => 'Other',
  };
}

String snippetTimeAgo(DateTime dateTime) {
  final now = DateTime.now();
  final diff = now.difference(dateTime);

  if (diff.inMinutes < 1) {
    return 'now';
  }
  if (diff.inHours < 1) {
    return '${diff.inMinutes}m ago';
  }
  if (diff.inDays < 1) {
    return '${diff.inHours}h ago';
  }
  if (diff.inDays < 7) {
    return '${diff.inDays}d ago';
  }
  return '${(diff.inDays / 7).floor()}w ago';
}

_SnippetLanguageStyle _snippetLanguageStyle(Language language) {
  return switch (language) {
    Language.javascript => const _SnippetLanguageStyle(
      label: 'JS',
      background: Color(0xFF3A2F00),
      foreground: Color(0xFFF5C842),
      border: Color(0xFF6A5400),
    ),
    Language.typescript => const _SnippetLanguageStyle(
      label: 'TS',
      background: Color(0xFF00213A),
      foreground: Color(0xFF60A5FA),
      border: Color(0xFF003D6E),
    ),
    Language.python => const _SnippetLanguageStyle(
      label: 'PY',
      background: Color(0xFF002A3A),
      foreground: Color(0xFF4ECDC4),
      border: Color(0xFF005A70),
    ),
    Language.shell => const _SnippetLanguageStyle(
      label: 'SH',
      background: Color(0xFF1A2A00),
      foreground: Color(0xFF86EFAC),
      border: Color(0xFF345200),
    ),
    _ => _SnippetLanguageStyle(
      label: snippetLanguageLabel(language).substring(0, 2).toUpperCase(),
      background: const Color(0xFF22222E),
      foreground: const Color(0xFFB7B7C5),
      border: const Color(0xFF2E2E3E),
    ),
  };
}

class _SnippetLanguageStyle {
  const _SnippetLanguageStyle({
    required this.label,
    required this.background,
    required this.foreground,
    required this.border,
  });

  final String label;
  final Color background;
  final Color foreground;
  final Color border;
}
