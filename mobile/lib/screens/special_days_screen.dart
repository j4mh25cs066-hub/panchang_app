import 'package:flutter/material.dart';

import '../models/panchang_day.dart';
import '../models/panchang_l10n.dart';
import '../services/panchang_service.dart';
import '../theme/sanatan_theme.dart';
import '../widgets/language_toggle_pill.dart';
import '../widgets/rahukala_bar.dart';

/// Page 4: Offline filterable list of Ekadashi, Hunnime, Amavasya, and Vratas.
class SpecialDaysScreen extends StatefulWidget {
  const SpecialDaysScreen({
    super.key,
    required this.panchangService,
    required this.isKannada,
    required this.onToggleLanguage,
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.selectedMonth,
    required this.onMonthChanged,
    required this.onSelectDay,
  });

  final PanchangService panchangService;
  final bool isKannada;
  final ValueChanged<bool> onToggleLanguage;
  final SpecialDayCategory selectedCategory;
  final ValueChanged<SpecialDayCategory> onCategoryChanged;
  final DateTime? selectedMonth;
  final ValueChanged<DateTime?> onMonthChanged;
  final ValueChanged<PanchangDay> onSelectDay;

  @override
  State<SpecialDaysScreen> createState() => _SpecialDaysScreenState();
}

class _SpecialDaysScreenState extends State<SpecialDaysScreen> {
  static const List<SpecialDayCategory> _categories = <SpecialDayCategory>[
    SpecialDayCategory.all,
    SpecialDayCategory.ekadashi,
    SpecialDayCategory.hunnime,
    SpecialDayCategory.amavasya,
    SpecialDayCategory.sankashti,
    SpecialDayCategory.pradosha,
    SpecialDayCategory.habba,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.parchment,
      appBar: AppBar(
        backgroundColor: AppColors.cobaltBlue,
        foregroundColor: Colors.white,
        titleSpacing: 16,
        title: Text(
          widget.isKannada ? 'ವಿಶೇಷ ದಿನಗಳು' : 'Special Days',
          style: widget.isKannada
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
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: LanguageTogglePill(
              isKannada: widget.isKannada,
              onChanged: widget.onToggleLanguage,
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.panchangService,
        builder: (context, _) {
          final months = widget.panchangService.availableMonths;
          final items = widget.panchangService.specialDays(
            year: widget.selectedMonth?.year,
            month: widget.selectedMonth?.month,
            category: widget.selectedCategory,
          );

          return Column(
            children: <Widget>[
              _buildMonthBar(months),
              _buildCategoryBar(),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            widget.isKannada
                                ? 'ಈ ತಿಂಗಳಲ್ಲಿ ಆಯ್ದ ವಿಶೇಷ ದಿನಗಳಿಲ್ಲ.'
                                : 'No matching special days in this month.',
                            textAlign: TextAlign.center,
                            style: widget.isKannada
                                ? SanatanTypography.kannadaSans(
                                    fontSize: 15,
                                    color: AppColors.mutedInk,
                                  )
                                : SanatanTypography.bodySans(
                                    fontSize: 15,
                                    color: AppColors.mutedInk,
                                  ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) =>
                            _buildSpecialDayCard(items[index]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMonthBar(List<DateTime> months) {
    return Container(
      height: 50,
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(
          bottom: BorderSide(color: AppColors.sandRule, width: 1),
        ),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: <Widget>[
          _monthChip(
            label: widget.isKannada ? 'ಎಲ್ಲಾ ತಿಂಗಳು' : 'All Months',
            selected: widget.selectedMonth == null,
            onTap: () => widget.onMonthChanged(null),
          ),
          const SizedBox(width: 8),
          for (final m in months) ...<Widget>[
            _monthChip(
              label: PanchangL10n.monthYearLabel(m, widget.isKannada),
              selected: widget.selectedMonth != null &&
                  widget.selectedMonth!.year == m.year &&
                  widget.selectedMonth!.month == m.month,
              onTap: () => widget.onMonthChanged(m),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  Widget _monthChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.cobaltBlue : AppColors.card,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.cobaltBlue : AppColors.skyBorder,
          ),
        ),
        child: Text(
          label,
          style: widget.isKannada
              ? SanatanTypography.kannadaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.deepRoyalBlue,
                  height: 1.2,
                )
              : SanatanTypography.bodySans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.deepRoyalBlue,
                  height: 1.2,
                ),
        ),
      ),
    );
  }

  Widget _buildCategoryBar() {
    return Container(
      height: 50,
      decoration: const BoxDecoration(
        color: AppColors.parchment,
        border: Border(
          bottom: BorderSide(color: AppColors.skyBorder, width: 1),
        ),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final selected = cat == widget.selectedCategory;
          final label = PanchangL10n.categoryLabel(cat, widget.isKannada);

          return InkWell(
            onTap: () => widget.onCategoryChanged(cat),
            borderRadius: BorderRadius.circular(999),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppColors.softRose : AppColors.card,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: selected
                      ? AppColors.crimsonNumeral
                      : AppColors.skyBorder,
                  width: selected ? 1.5 : 1,
                ),
              ),
              child: Text(
                label,
                style: widget.isKannada
                    ? SanatanTypography.kannadaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? AppColors.crimsonNumeral
                            : AppColors.deepRoyalBlue,
                        height: 1.2,
                      )
                    : SanatanTypography.bodySans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? AppColors.crimsonNumeral
                            : AppColors.deepRoyalBlue,
                        height: 1.2,
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSpecialDayCard(PanchangDay day) {
    final dt = day.parsedDate;
    final dayNum = dt != null ? '${dt.day}' : day.date;
    final monthShort = dt != null
        ? PanchangL10n.monthName(dt.month, widget.isKannada, short: true)
        : '';
    final vara = PanchangL10n.vara(day.vara, widget.isKannada);
    final maasa = PanchangL10n.maasa(day.maasa, widget.isKannada);
    final paksha = PanchangL10n.paksha(day.paksha, widget.isKannada);
    final tithiName =
        widget.isKannada ? day.dinnadaTithi.nameKn : day.dinnadaTithi.name;
    final tithiEnd = PanchangL10n.endsIst(
      day.dinnadaTithi.endsIst,
      day.date,
      widget.isKannada,
    );

    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => widget.onSelectDay(day),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.skyBorder, width: 1),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 66,
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                decoration: BoxDecoration(
                  color: AppColors.softYellow,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.softYellowBorder),
                ),
                child: Column(
                  children: <Widget>[
                    Text(
                      monthShort,
                      style: widget.isKannada
                          ? SanatanTypography.kannadaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.warmRust,
                            )
                          : SanatanTypography.bodySans(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.warmRust,
                            ),
                    ),
                    Text(
                      dayNum,
                      style: SanatanTypography.tabularTime(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.crimsonNumeral,
                      ),
                    ),
                    Text(
                      vara,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: widget.isKannada
                          ? SanatanTypography.kannadaSans(
                              fontSize: 10,
                              color: AppColors.deepRoyalBlue,
                            )
                          : SanatanTypography.bodySans(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.deepRoyalBlue,
                            ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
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
                              widget.isKannada,
                            ),
                            style: widget.isKannada
                                ? SanatanTypography.kannadaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: style.text,
                                    height: 1.25,
                                  )
                                : SanatanTypography.bodySans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: style.text,
                                    height: 1.2,
                                  ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$maasa • $paksha • $tithiName ($tithiEnd)',
                      style: widget.isKannada
                          ? SanatanTypography.kannadaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink,
                              height: 1.35,
                            )
                          : SanatanTypography.bodySans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink,
                              tabularNums: true,
                            ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.isKannada ? 'ಸೂರ್ಯೋದಯ' : 'Sunrise'} ${RahukalaBar.formatShortTime(day.sunrise)} • '
                      '${widget.isKannada ? 'ರಾಹುಕಾಲ' : 'Rahukala'} ${RahukalaBar.formatShortTime(day.rahukala.start)}–${RahukalaBar.formatShortTime(day.rahukala.end)}',
                      style: SanatanTypography.tabularTime(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.mutedInk,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.deepRoyalBlue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
