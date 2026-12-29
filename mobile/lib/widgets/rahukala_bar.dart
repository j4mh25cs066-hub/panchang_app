import 'package:flutter/material.dart';

import '../models/panchang_day.dart';
import '../theme/sanatan_theme.dart';

/// Minimalist 8-segment daytime Muhurta bar highlighting Rahukala in crimson.
class RahukalaBar extends StatelessWidget {
  const RahukalaBar({
    super.key,
    required this.rahukala,
    required this.sunrise,
    required this.sunset,
    this.isKannada = false,
  });

  final MuhurtaWindow rahukala;
  final DateTime sunrise;
  final DateTime sunset;
  final bool isKannada;

  static String formatShortTime(DateTime dt) {
    final local = dt.toLocal();
    final hour24 = local.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour12:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final title = isKannada ? 'ರಾಹುಕಾಲ' : 'RAHUKALA';
    final windowText =
        '${formatShortTime(rahukala.start)} – ${formatShortTime(rahukala.end)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: <Widget>[
            Text(
              title,
              style: isKannada
                  ? SanatanTypography.kannadaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.warmRust,
                    )
                  : SanatanTypography.bodySans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.9,
                      color: AppColors.warmRust,
                    ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.crimson,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                windowText,
                style: SanatanTypography.tabularTime(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: List<Widget>.generate(8, (index) {
            final isRahukala = index == rahukala.slotIndex;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index < 7 ? 4 : 0),
                child: Semantics(
                  label: isRahukala
                      ? 'Rahukala slot ${index + 1} of 8: $windowText'
                      : 'Daytime slot ${index + 1} of 8',
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: isRahukala ? AppColors.crimson : AppColors.card,
                      borderRadius: BorderRadius.circular(4),
                      border: isRahukala
                          ? null
                          : Border.all(color: AppColors.skyBorder, width: 1),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Flexible(
              child: Text(
                '${isKannada ? 'ಸೂರ್ಯೋದಯ' : 'Sunrise'} ${formatShortTime(sunrise)}',
                overflow: TextOverflow.ellipsis,
                style: SanatanTypography.tabularTime(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.deepRoyalBlue,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                '${isKannada ? 'ಸೂರ್ಯಾಸ್ತ' : 'Sunset'} ${formatShortTime(sunset)}',
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: SanatanTypography.tabularTime(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.deepRoyalBlue,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
