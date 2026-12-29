import 'package:flutter/material.dart';

import '../models/panchang_day.dart';
import '../models/panchang_l10n.dart';
import '../theme/sanatan_theme.dart';
import 'moon_phase_icon.dart';
import 'rahukala_bar.dart';

/// Shared hero card displaying strictly verified Panchangam fields for [day].
class DayHeroCard extends StatelessWidget {
  const DayHeroCard({
    super.key,
    required this.day,
    required this.isKannada,
    this.showRahukalaBar = true,
    this.onTap,
  });

  final PanchangDay day;
  final bool isKannada;
  final bool showRahukalaBar;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final parsed = day.parsedDate;
    final dayNum = parsed != null ? '${parsed.day}' : day.date;
    final monthLabel = parsed != null
        ? PanchangL10n.monthName(parsed.month, isKannada)
        : '';
    final varaLabel = PanchangL10n.vara(day.vara, isKannada);
    final maasaLabel = PanchangL10n.maasa(day.maasa, isKannada);
    final pakshaLabel = PanchangL10n.paksha(day.paksha, isKannada);
    final tithiName =
        isKannada ? day.dinnadaTithi.nameKn : day.dinnadaTithi.name;
    final tithiEnd =
        PanchangL10n.endsIst(day.dinnadaTithi.endsIst, day.date, isKannada);
    final nakName =
        isKannada ? day.dinnadaNakshatra.nameKn : day.dinnadaNakshatra.name;
    final nakEnd = PanchangL10n.endsIst(
      day.dinnadaNakshatra.endsIst,
      day.date,
      isKannada,
    );

    final hasSignificance = day.significance.isNotEmpty;

    final cardContent = Container(
      decoration: SanatanTheme.cardDecoration(
        color: AppColors.card,
        borderColor: AppColors.skyBorder,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 78,
                          maxWidth: 96,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              varaLabel,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: isKannada
                                  ? SanatanTypography.kannadaSans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.deepRoyalBlue,
                                      height: 1.25,
                                    )
                                  : SanatanTypography.bodySans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.deepRoyalBlue,
                                    ),
                            ),
                            Text(
                              dayNum,
                              style: SanatanTypography.tabularTime(
                                fontSize: 40,
                                fontWeight: FontWeight.w800,
                                color: AppColors.crimsonNumeral,
                              ).copyWith(height: 1.05),
                            ),
                            Text(
                              monthLabel,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: isKannada
                                  ? SanatanTypography.kannadaSans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.deepRoyalBlue,
                                      height: 1.25,
                                    )
                                  : SanatanTypography.bodySans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.deepRoyalBlue,
                                    ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        color: AppColors.sandRule,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            if (hasSignificance) ...<Widget>[
                              Wrap(
                                spacing: 5,
                                runSpacing: 4,
                                children: day.significance.map((tag) {
                                  final style = AppColors.badgeStyleForTag(tag);
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: style.fill,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(color: style.border),
                                    ),
                                    child: Text(
                                      PanchangL10n.significanceItem(
                                        tag,
                                        isKannada,
                                      ),
                                      style: isKannada
                                          ? SanatanTypography.kannadaSans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: style.text,
                                              height: 1.25,
                                            )
                                          : SanatanTypography.bodySans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: style.text,
                                              height: 1.2,
                                            ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 5),
                            ],
                            if (hasSignificance) ...<Widget>[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.softRose,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: AppColors.softRoseBorder,
                                  ),
                                ),
                                child: Text(
                                  PanchangL10n.significanceLine(
                                    day.significance,
                                    isKannada,
                                  ),
                                  style: isKannada
                                      ? SanatanTypography.kannadaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.crimsonNumeral,
                                          height: 1.25,
                                        )
                                      : SanatanTypography.bodySans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.crimsonNumeral,
                                          height: 1.2,
                                        ),
                                ),
                              ),
                              const SizedBox(height: 5),
                            ],
                            Text(
                              maasaLabel,
                              style: isKannada
                                  ? SanatanTypography.kannadaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.warmRust,
                                      height: 1.3,
                                    )
                                  : SanatanTypography.bodySans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.warmRust,
                                    ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$pakshaLabel • $tithiName',
                              style: isKannada
                                  ? SanatanTypography.kannadaSerif(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink,
                                      height: 1.3,
                                    )
                                  : SanatanTypography.displaySerif(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink,
                                    ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              tithiEnd,
                              style: SanatanTypography.tabularTime(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.mutedInk,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$nakName ($nakEnd)',
                              style: isKannada
                                  ? SanatanTypography.kannadaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.deepRoyalBlue,
                                      height: 1.3,
                                    )
                                  : SanatanTypography.bodySans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.deepRoyalBlue,
                                      tabularNums: true,
                                    ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      MoonPhaseIcon(
                        illumination: day.effectiveMoonIllumination,
                        isWaxing: day.isWaxing,
                        size: 46,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(color: AppColors.sandRule),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 18,
                  runSpacing: 8,
                  children: <Widget>[
                    _sunStat(
                      icon: Icons.wb_sunny_outlined,
                      label: isKannada ? 'ಸೂರ್ಯೋದಯ' : 'Sunrise',
                      value: RahukalaBar.formatShortTime(day.sunrise),
                    ),
                    _sunStat(
                      icon: Icons.wb_twilight_rounded,
                      label: isKannada ? 'ಸೂರ್ಯಾಸ್ತ' : 'Sunset',
                      value: RahukalaBar.formatShortTime(day.sunset),
                    ),
                  ],
                ),
                if (showRahukalaBar) ...<Widget>[
                  const SizedBox(height: 12),
                  const Divider(color: AppColors.sandRule),
                  const SizedBox(height: 12),
                  RahukalaBar(
                    rahukala: day.rahukala,
                    sunrise: day.sunrise,
                    sunset: day.sunset,
                    isKannada: isKannada,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return cardContent;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: cardContent,
      ),
    );
  }

  Widget _sunStat({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 17, color: AppColors.warmRust),
        const SizedBox(width: 5),
        Flexible(
          child: Text.rich(
            TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: '$label: ',
                  style: isKannada
                      ? SanatanTypography.kannadaSans(
                          fontSize: 12,
                          color: AppColors.mutedInk,
                          height: 1.3,
                        )
                      : SanatanTypography.bodySans(
                          fontSize: 12,
                          color: AppColors.mutedInk,
                        ),
                ),
                TextSpan(
                  text: value,
                  style: SanatanTypography.tabularTime(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepRoyalBlue,
                  ),
                ),
              ],
            ),
            softWrap: true,
          ),
        ),
      ],
    );
  }
}
