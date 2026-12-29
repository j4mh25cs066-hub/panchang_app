import 'package:flutter/material.dart';

import '../theme/sanatan_theme.dart';

/// Shared EN / ಕನ್ನಡ toggle pill used across all top app bars.
class LanguageTogglePill extends StatelessWidget {
  const LanguageTogglePill({
    super.key,
    required this.isKannada,
    required this.onChanged,
  });

  final bool isKannada;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.skyBorder),
      ),
      padding: const EdgeInsets.all(2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _option(
            label: 'EN',
            selected: !isKannada,
            onTap: () {
              if (isKannada) onChanged(false);
            },
          ),
          _option(
            label: 'ಕನ್ನಡ',
            selected: isKannada,
            onTap: () {
              if (!isKannada) onChanged(true);
            },
          ),
        ],
      ),
    );
  }

  Widget _option({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 32, minWidth: 42),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.vermilion : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: SanatanTypography.bodySans(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.deepRoyalBlue,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}
