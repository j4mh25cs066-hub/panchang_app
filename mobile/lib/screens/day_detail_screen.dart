import 'package:flutter/material.dart';

import '../models/panchang_day.dart';
import '../models/panchang_l10n.dart';
import '../services/panchang_service.dart';
import '../theme/sanatan_theme.dart';
import '../widgets/day_hero_card.dart';
import '../widgets/language_toggle_pill.dart';
import '../widgets/location_picker_sheet.dart';
import '../widgets/rahukala_bar.dart';

/// Pushed detail page showing verified Panchangam details for a selected [day].
class DayDetailScreen extends StatelessWidget {
  const DayDetailScreen({
    super.key,
    required this.day,
    required this.panchangService,
    required this.isKannada,
    required this.onToggleLanguage,
    this.onJumpToCalendar,
  });

  final PanchangDay day;
  final PanchangService panchangService;
  final bool isKannada;
  final ValueChanged<bool> onToggleLanguage;
  final VoidCallback? onJumpToCalendar;

  static String _formatWindow(MuhurtaWindow w) {
    return '${RahukalaBar.formatShortTime(w.start)} – ${RahukalaBar.formatShortTime(w.end)}';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: panchangService,
      builder: (context, _) {
        final activeDay = (day.parsedDate != null
                ? panchangService.dayForDate(day.parsedDate!)
                : null) ??
            day;
        final location = panchangService.selectedLocation;

        final tithiName = isKannada
            ? activeDay.dinnadaTithi.nameKn
            : activeDay.dinnadaTithi.name;
        final tithiEnd = PanchangL10n.endsIst(
          activeDay.dinnadaTithi.endsIst,
          activeDay.date,
          isKannada,
        );
        final nakName = isKannada
            ? activeDay.dinnadaNakshatra.nameKn
            : activeDay.dinnadaNakshatra.name;
        final nakEnd = PanchangL10n.endsIst(
          activeDay.dinnadaNakshatra.endsIst,
          activeDay.date,
          isKannada,
        );

        final rows = <_DetailEntry>[
          _DetailEntry(
            label: isKannada ? 'ಸೂರ್ಯೋದಯ' : 'Sunrise',
            value: RahukalaBar.formatShortTime(activeDay.sunrise),
          ),
          _DetailEntry(
            label: isKannada ? 'ಸೂರ್ಯಾಸ್ತ' : 'Sunset',
            value: RahukalaBar.formatShortTime(activeDay.sunset),
          ),
          _DetailEntry(
            label: isKannada ? 'ಮಾಸ' : 'Masa',
            value: PanchangL10n.maasaNameOnly(activeDay.maasa, isKannada),
          ),
          _DetailEntry(
            label: isKannada ? 'ಪಕ್ಷ' : 'Paksha',
            value: PanchangL10n.paksha(activeDay.paksha, isKannada),
          ),
          _DetailEntry(
            label: isKannada ? 'ತಿಥಿ' : 'Tithi',
            value: '$tithiName ($tithiEnd)',
          ),
          _DetailEntry(
            label: isKannada ? 'ದಿನ (ವಾರ)' : 'Vara',
            value: PanchangL10n.vara(activeDay.vara, isKannada),
          ),
          _DetailEntry(
            label: isKannada ? 'ನಕ್ಷತ್ರ' : 'Nakshatra',
            value: '$nakName ($nakEnd)',
          ),
          _DetailEntry(
            label: isKannada ? 'ರಾಹುಕಾಲ' : 'Rahukala',
            value: _formatWindow(activeDay.rahukala),
            highlightColor: AppColors.crimson,
          ),
          if (activeDay.significance.isNotEmpty)
            _DetailEntry(
              label: isKannada ? 'ವಿಶೇಷ / ವ್ರತ' : 'Special / Vrata',
              value: PanchangL10n.significanceLine(
                activeDay.significance,
                isKannada,
              ),
              highlightColor: AppColors.crimsonNumeral,
            ),
        ];

        return Scaffold(
          backgroundColor: AppColors.parchment,
          appBar: AppBar(
            backgroundColor: AppColors.cobaltBlue,
            foregroundColor: Colors.white,
            title: Text(
              isKannada ? 'ಪಂಚಾಂಗ' : 'Panchang',
              style: isKannada
                  ? SanatanTypography.kannadaSerif(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.25,
                    )
                  : SanatanTypography.displaySerif(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
            ),
            actions: <Widget>[
              LanguageTogglePill(
                isKannada: isKannada,
                onChanged: onToggleLanguage,
              ),
              if (onJumpToCalendar != null)
                IconButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onJumpToCalendar!();
                  },
                  icon: const Icon(Icons.calendar_month_rounded),
                  tooltip: isKannada ? 'ದಿನವಾರ್ಷಿಕ' : 'Calendar',
                ),
              const SizedBox(width: 4),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
            children: <Widget>[
              DayHeroCard(
                day: activeDay,
                isKannada: isKannada,
                showRahukalaBar: false,
              ),
              const SizedBox(height: 14),
              Container(
                decoration: SanatanTheme.cardDecoration(
                  color: AppColors.card,
                  borderColor: AppColors.skyBorder,
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    for (int i = 0; i < rows.length; i++) ...<Widget>[
                      _buildKeyValueRow(rows[i]),
                      if (i < rows.length - 1) ...<Widget>[
                        const SizedBox(height: 10),
                        const Divider(color: AppColors.sandRule),
                        const SizedBox(height: 10),
                      ],
                    ],
                    const SizedBox(height: 12),
                    const Divider(color: AppColors.sandRule),
                    const SizedBox(height: 12),
                    RahukalaBar(
                      rahukala: activeDay.rahukala,
                      sunrise: activeDay.sunrise,
                      sunset: activeDay.sunset,
                      isKannada: isKannada,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Material(
                color: AppColors.softYellow,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => showLocationPickerSheet(
                    context: context,
                    panchangService: panchangService,
                    isKannada: isKannada,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.softYellowBorder),
                    ),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.location_on_outlined,
                          color: AppColors.warmRust,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                isKannada ? 'ಸ್ಥಳ' : 'Location',
                                style: isKannada
                                    ? SanatanTypography.kannadaSans(
                                        fontSize: 11,
                                        color: AppColors.mutedInk,
                                      )
                                    : SanatanTypography.bodySans(
                                        fontSize: 11,
                                        color: AppColors.mutedInk,
                                      ),
                              ),
                              Text(
                                location.localizedFull(isKannada),
                                style: isKannada
                                    ? SanatanTypography.kannadaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.ink,
                                      )
                                    : SanatanTypography.bodySans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.ink,
                                      ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          isKannada ? 'ಬದಲಿಸಿ' : 'Change',
                          style: SanatanTypography.bodySans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepRoyalBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildKeyValueRow(_DetailEntry entry) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 118,
          child: Text(
            entry.label,
            style: isKannada
                ? SanatanTypography.kannadaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepRoyalBlue,
                    height: 1.35,
                  )
                : SanatanTypography.bodySans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepRoyalBlue,
                  ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            entry.value,
            style: isKannada
                ? SanatanTypography.kannadaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: entry.highlightColor ?? AppColors.ink,
                    height: 1.35,
                  )
                : SanatanTypography.bodySans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: entry.highlightColor ?? AppColors.ink,
                    tabularNums: true,
                  ),
          ),
        ),
      ],
    );
  }
}

class _DetailEntry {
  const _DetailEntry({
    required this.label,
    required this.value,
    this.highlightColor,
  });

  final String label;
  final String value;
  final Color? highlightColor;
}
