import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodel/locale_viewmodel.dart';

/// Reusable Language Switcher button (English 🇬🇧 <-> Nepali 🇳🇵)
class LanguageSwitcherButton extends StatelessWidget {
  final bool compact;

  const LanguageSwitcherButton({
    super.key,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final localeVM = context.watch<LocaleViewModel>();

    if (compact) {
      return TextButton.icon(
        onPressed: () => localeVM.toggleLanguage(),
        style: TextButton.styleFrom(
          foregroundColor: const Color(0xFFFF9A8B),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        ),
        icon: const Icon(Icons.language, size: 18),
        label: Text(
          localeVM.isNepali ? 'EN' : 'नेपाली',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: .2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LanguageChip(
            label: 'English 🇬🇧',
            isSelected: localeVM.isEnglish,
            onTap: () => localeVM.switchToEnglish(),
          ),
          const SizedBox(width: 4),
          _LanguageChip(
            label: 'नेपाली 🇳🇵',
            isSelected: localeVM.isNepali,
            onTap: () => localeVM.switchToNepali(),
          ),
        ],
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFF6B5E) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFF06130B) : const Color(0xFFF6F0E1),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
