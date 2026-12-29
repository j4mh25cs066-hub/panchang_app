import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/panchang_day.dart';
import '../models/panchang_l10n.dart';
import '../services/panchang_service.dart';
import '../theme/sanatan_theme.dart';
import '../widgets/language_toggle_pill.dart';

/// Page 2: Monthly Mysuru Sanatan Panchang wall-sheet calendar grid.
class DinaVarshikaScreen extends StatefulWidget {
  const DinaVarshikaScreen({
    super.key,
    required this.panchangService,
    required this.isKannada,
    required this.onToggleLanguage,
    required this.onSelectDay,
  });

  final PanchangService panchangService;
  final bool isKannada;
  final ValueChanged<bool> onToggleLanguage;
  final ValueChanged<PanchangDay> onSelectDay;

  @override
  State<DinaVarshikaScreen> createState() => _DinaVarshikaScreenState();
}

class _DinaVarshikaScreenState extends State<DinaVarshikaScreen> {
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    _selectedMonth = _initialMonth();
  }

  DateTime _initialMonth() {
    final months = widget.panchangService.availableMonths;
    final todayDate = widget.panchangService.today?.parsedDate;
    if (todayDate != null) {
      final candidate = DateTime(todayDate.year, todayDate.month, 1);
      if (months.any(
        (m) => m.year == candidate.year && m.month == candidate.month,
      )) {
        return candidate;
      }
    }
    return months.isNotEmpty
        ? months.first
        : DateTime(DateTime.now().year, DateTime.now().month, 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.parchment,
      appBar: AppBar(
        backgroundColor: AppColors.cobaltBlue,
        foregroundColor: Colors.white,
        titleSpacing: 16,
        title: Text(
          widget.isKannada ? 'ದಿನವಾರ್ಷಿಕ' : 'Dina Varshika',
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
          if (months.isEmpty) {
            return Center(
              child: Text(
                widget.isKannada
                    ? 'ಕ್ಯಾಲೆಂಡರ್ ಮಾಹಿತಿ ಲಭ್ಯವಿಲ್ಲ.'
                    : 'Calendar data is unavailable.',
                style: SanatanTypography.bodySans(),
              ),
            );
          }

          if (!months.any(
            (m) =>
                m.year == _selectedMonth.year &&
                m.month == _selectedMonth.month,
          )) {
            _selectedMonth = months.first;
          }

          final days = widget.panchangService.daysInMonth(
            _selectedMonth.year,
            _selectedMonth.month,
          );
          final todayIso = widget.panchangService.today?.date;
          final city = widget.panchangService.selectedLocation.localizedName(
            widget.isKannada,
          );
          final maasaHeader = _monthMaasaSpan(days);

          return Column(
            children: <Widget>[
              _buildMonthSwitcher(months),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
                  child: Column(
                    children: <Widget>[
                      _buildWallSheetBanner(
                        city: city,
                        maasaHeader: maasaHeader,
                      ),
                      const SizedBox(height: 8),
                      _buildWallSheetGrid(days, todayIso),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _monthMaasaSpan(List<PanchangDay> days) {
    if (days.isEmpty) return '';
    final seen = <String>[];
    for (final day in days) {
      final label = PanchangL10n.maasaNameOnly(day.maasa, widget.isKannada);
      if (!seen.contains(label)) {
        seen.add(label);
      }
    }
    return seen.join(' – ');
  }

  /// Printed Sanatan Panchang 3-part banner: Month/Year | Title | Maasa & City.
  Widget _buildWallSheetBanner({
    required String city,
    required String maasaHeader,
  }) {
    final monthName = PanchangL10n.monthName(
      _selectedMonth.month,
      widget.isKannada,
    );
    final yearStr = '${_selectedMonth.year}';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.sandalwood,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.skyBorder, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                color: AppColors.sandalwood,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      monthName,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: widget.isKannada
                          ? SanatanTypography.kannadaSerif(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.crimsonNumeral,
                              height: 1.2,
                            )
                          : SanatanTypography.displaySerif(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.crimsonNumeral,
                              height: 1.1,
                            ),
                    ),
                    Text(
                      yearStr,
                      style: SanatanTypography.tabularTime(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                color: AppColors.cobaltBlue,
                alignment: Alignment.center,
                child: Text(
                  widget.isKannada ? 'ಸನಾತನ ಪಂಚಾಂಗ' : 'Sanatan Panchang',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: widget.isKannada
                      ? SanatanTypography.kannadaSerif(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.2,
                        )
                      : SanatanTypography.displaySerif(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.15,
                        ),
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                color: AppColors.sandalwood,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (maasaHeader.isNotEmpty)
                      Text(
                        maasaHeader,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: widget.isKannada
                            ? SanatanTypography.kannadaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.warmRust,
                                height: 1.2,
                              )
                            : SanatanTypography.bodySans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.warmRust,
                                height: 1.2,
                              ),
                      ),
                    Text(
                      city,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: widget.isKannada
                          ? SanatanTypography.kannadaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.deepRoyalBlue,
                              height: 1.2,
                            )
                          : SanatanTypography.bodySans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.deepRoyalBlue,
                              height: 1.2,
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

  Widget _buildMonthSwitcher(List<DateTime> months) {
    return Container(
      height: 52,
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(
          bottom: BorderSide(color: AppColors.skyBorder, width: 1),
        ),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: months.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final monthDate = months[index];
          final selected = monthDate.year == _selectedMonth.year &&
              monthDate.month == _selectedMonth.month;
          final label = PanchangL10n.monthYearLabel(monthDate, widget.isKannada);

          return InkWell(
            onTap: () => setState(() => _selectedMonth = monthDate),
            borderRadius: BorderRadius.circular(999),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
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
        },
      ),
    );
  }

  /// Authentic wall-sheet grid: Sun..Sat vertical rail on the left, weeks left-to-right.
  Widget _buildWallSheetGrid(List<PanchangDay> days, String? todayIso) {
    if (days.isEmpty) return const SizedBox.shrink();

    final firstDate =
        DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    final daysInMonthCount =
        DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0).day;
    final leadingBlanks = firstDate.weekday % 7; // Sun=0 .. Sat=6
    final weekCount = ((leadingBlanks + daysInMonthCount) / 7).ceil();

    final byDayNum = <int, PanchangDay>{};
    final sampleByWeekday = <int, PanchangDay>{};
    for (final day in days) {
      final dt = day.parsedDate;
      if (dt != null) {
        byDayNum[dt.day] = day;
        sampleByWeekday.putIfAbsent(dt.weekday % 7, () => day);
      }
    }

    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final railWidth = (92.0 * textScale).clamp(90.0, 124.0);
    final rowHeight = (104.0 * textScale).clamp(98.0, 140.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableForWeeks = constraints.maxWidth - railWidth - 2;
        final minWeekWidth = (108.0 * textScale).clamp(104.0, 142.0);
        final weekColWidth = math.max(
          minWeekWidth,
          availableForWeeks / weekCount,
        );

        return Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.skyBorder, width: 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Left pinned vertical weekday rail
              SizedBox(
                width: railWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: List<Widget>.generate(7, (weekdayIdx) {
                    return _buildWeekdayRailCell(
                      weekdayIdx: weekdayIdx,
                      sampleDay: sampleByWeekday[weekdayIdx],
                      width: railWidth,
                      height: rowHeight,
                      isLast: weekdayIdx == 6,
                    );
                  }),
                ),
              ),
              // Scrollable week columns
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: weekColWidth * weekCount,
                    child: Column(
                      children: List<Widget>.generate(7, (weekdayIdx) {
                        return SizedBox(
                          height: rowHeight,
                          child: Row(
                            children: List<Widget>.generate(weekCount, (weekIdx) {
                              final dayNumber =
                                  weekIdx * 7 + weekdayIdx - leadingBlanks + 1;
                              final inMonth = dayNumber >= 1 &&
                                  dayNumber <= daysInMonthCount;
                              final dayObj =
                                  inMonth ? byDayNum[dayNumber] : null;

                              return SizedBox(
                                width: weekColWidth,
                                height: rowHeight,
                                child: _buildDateCell(
                                  dayObj: dayObj,
                                  isSunday: weekdayIdx == 0,
                                  isToday: dayObj != null &&
                                      dayObj.date == todayIso,
                                  isLastRow: weekdayIdx == 6,
                                  isLastCol: weekIdx == weekCount - 1,
                                ),
                              );
                            }),
                          ),
                        );
                      }),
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

  Widget _buildWeekdayRailCell({
    required int weekdayIdx,
    required PanchangDay? sampleDay,
    required double width,
    required double height,
    required bool isLast,
  }) {
    final isSunday = weekdayIdx == 0;
    final name = widget.isKannada
        ? PanchangL10n.weekdayRailKn[weekdayIdx]
        : PanchangL10n.weekdayRailEn[weekdayIdx];
    final rahuText = sampleDay != null
        ? 'R ${_compactRange(sampleDay.rahukala)}'
        : '';

    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: isSunday ? AppColors.vermilion : AppColors.cobaltBlue,
        border: Border(
          bottom: isLast
              ? BorderSide.none
              : const BorderSide(color: Colors.white24, width: 1),
          right: const BorderSide(color: AppColors.skyBorder, width: 1),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: widget.isKannada
                ? SanatanTypography.kannadaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.2,
                  )
                : SanatanTypography.bodySans(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: Colors.white,
                    height: 1.2,
                  ),
          ),
          if (rahuText.isNotEmpty) ...<Widget>[
            const SizedBox(height: 3),
            Text(
              rahuText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SanatanTypography.tabularTime(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.92),
              ).copyWith(height: 1.15),
            ),
          ],
        ],
      ),
    );
  }

  static String _compactRange(MuhurtaWindow window) {
    String hm(DateTime dt) {
      final local = dt.toLocal();
      final h12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
      final m = local.minute.toString().padLeft(2, '0');
      return '$h12:$m';
    }

    return '${hm(window.start)}-${hm(window.end)}';
  }

  Widget _buildDateCell({
    required PanchangDay? dayObj,
    required bool isSunday,
    required bool isToday,
    required bool isLastRow,
    required bool isLastCol,
  }) {
    if (dayObj == null) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.parchment.withValues(alpha: 0.65),
          border: Border(
            bottom: isLastRow
                ? BorderSide.none
                : const BorderSide(color: AppColors.skyBorder, width: 1),
            right: isLastCol
                ? BorderSide.none
                : const BorderSide(color: AppColors.skyBorder, width: 1),
          ),
        ),
      );
    }

    final dt = dayObj.parsedDate;
    final dayNum = dt != null ? '${dt.day}' : '';
    final hasSpecial = dayObj.significance.isNotEmpty;
    final isHunnime = dayObj.dinnadaTithi.number == 15 ||
        dayObj.significance.contains('Hunnime');
    final isAmavase = dayObj.dinnadaTithi.number == 30 ||
        dayObj.significance.contains('Amavase');

    final specialStyle = hasSpecial
        ? AppColors.badgeStyleForTag(dayObj.significance.first)
        : null;
    final Color cellFill = specialStyle != null
        ? specialStyle.fill
        : (isToday ? AppColors.softYellow : AppColors.card);

    final numeralColor = (isSunday || hasSpecial)
        ? AppColors.crimsonNumeral
        : AppColors.deepRoyalBlue;

    final maasaShort = PanchangL10n.maasaNameOnly(dayObj.maasa, widget.isKannada);
    final pakshaShort = PanchangL10n.pakshaShort(dayObj.paksha, widget.isKannada);
    final tithiName = widget.isKannada
        ? dayObj.dinnadaTithi.nameKn
        : dayObj.dinnadaTithi.name;
    final nakName = widget.isKannada
        ? dayObj.dinnadaNakshatra.nameKn
        : dayObj.dinnadaNakshatra.name;

    return Material(
      color: cellFill,
      child: InkWell(
        onTap: () => widget.onSelectDay(dayObj),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
          decoration: BoxDecoration(
            border: isToday
                ? Border.all(
                    color: AppColors.activeCrimsonBorder,
                    width: 2.5,
                  )
                : Border(
                    bottom: isLastRow
                        ? BorderSide.none
                        : const BorderSide(
                            color: AppColors.skyBorder,
                            width: 1,
                          ),
                    right: isLastCol
                        ? BorderSide.none
                        : const BorderSide(
                            color: AppColors.skyBorder,
                            width: 1,
                          ),
                  ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Top: Maasa • Paksha • Tithi (left) + Hunnime/Amavase moon dot (top-right corner)
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      '$maasaShort $pakshaShort. $tithiName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: widget.isKannada
                          ? SanatanTypography.kannadaSans(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.warmRust,
                              height: 1.2,
                            )
                          : SanatanTypography.bodySans(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.warmRust,
                              height: 1.2,
                            ),
                    ),
                  ),
                  if (isHunnime || isAmavase) ...<Widget>[
                    const SizedBox(width: 4),
                    _buildMoonCornerIndicator(isHunnime: isHunnime),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Container(height: 1, color: AppColors.sandRule),
              const SizedBox(height: 3),
              // Bottom: Nakshatra & Vrata/Habba label (left) + Date numeral (right)
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            nakName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: widget.isKannada
                                ? SanatanTypography.kannadaSans(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.deepRoyalBlue,
                                    height: 1.2,
                                  )
                                : SanatanTypography.bodySans(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.deepRoyalBlue,
                                    height: 1.2,
                                  ),
                          ),
                          if (hasSpecial)
                            Text(
                              PanchangL10n.significanceLine(
                                dayObj.significance,
                                widget.isKannada,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: widget.isKannada
                                  ? SanatanTypography.kannadaSans(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: specialStyle!.text,
                                      height: 1.15,
                                    )
                                  : SanatanTypography.bodySans(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: specialStyle!.text,
                                      height: 1.15,
                                    ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      dayNum,
                      style: SanatanTypography.tabularTime(
                        fontSize: 22,
                        fontWeight: isToday ? FontWeight.w800 : FontWeight.w700,
                        color: numeralColor,
                      ).copyWith(height: 1.0),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMoonCornerIndicator({required bool isHunnime}) {
    return Semantics(
      label: isHunnime ? 'Hunnime (Full Moon)' : 'Amavase (New Moon)',
      child: Container(
        width: 13,
        height: 13,
        decoration: BoxDecoration(
          color: isHunnime ? Colors.white : const Color(0xFF111827),
          shape: BoxShape.circle,
          border: Border.all(
            color: isHunnime ? AppColors.ink : const Color(0xFF111827),
            width: 1.4,
          ),
        ),
      ),
    );
  }
}
