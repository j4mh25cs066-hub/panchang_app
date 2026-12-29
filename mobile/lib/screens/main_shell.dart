import 'package:flutter/material.dart';

import '../models/panchang_day.dart';
import '../services/audio_service.dart';
import '../services/panchang_service.dart';
import '../theme/sanatan_theme.dart';
import '../widgets/mini_player.dart';
import 'dashboard_screen.dart';
import 'day_detail_screen.dart';
import 'dina_varshika_screen.dart';
import 'songs_screen.dart';
import 'special_days_screen.dart';

/// Root 4-tab navigation shell with persistent MiniPlayer.
class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.panchangService,
    required this.audioService,
  });

  final PanchangService panchangService;
  final AudioService audioService;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  final ValueNotifier<bool> _isKannada = ValueNotifier<bool>(true);
  SpecialDayCategory _specialCategory = SpecialDayCategory.all;
  DateTime? _specialMonth;
  bool _specialMonthInitialized = false;

  @override
  void initState() {
    super.initState();
    widget.panchangService.addListener(_syncInitialSpecialMonth);
    _syncInitialSpecialMonth();
  }

  void _syncInitialSpecialMonth() {
    if (_specialMonthInitialized) return;
    final todayDt = widget.panchangService.today?.parsedDate;
    if (todayDt != null) {
      _specialMonth = DateTime(todayDt.year, todayDt.month, 1);
      _specialMonthInitialized = true;
    }
  }

  @override
  void dispose() {
    widget.panchangService.removeListener(_syncInitialSpecialMonth);
    _isKannada.dispose();
    super.dispose();
  }

  void _setLanguage(bool kn) {
    _isKannada.value = kn;
  }

  DateTime? _currentCalendarMonth() {
    final dt = widget.panchangService.today?.parsedDate;
    if (dt == null) return null;
    final candidate = DateTime(dt.year, dt.month, 1);
    final months = widget.panchangService.availableMonths;
    if (months.any(
      (m) => m.year == candidate.year && m.month == candidate.month,
    )) {
      return candidate;
    }
    return months.isNotEmpty ? months.first : null;
  }

  void _openSpecialCategory(SpecialDayCategory category) {
    setState(() {
      _specialCategory = category;
      _specialMonth = _currentCalendarMonth();
      _specialMonthInitialized = true;
      _currentIndex = 3;
    });
  }

  void _openDayDetail(PanchangDay day) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ValueListenableBuilder<bool>(
          valueListenable: _isKannada,
          builder: (context, kn, _) {
            return DayDetailScreen(
              day: day,
              panchangService: widget.panchangService,
              isKannada: kn,
              onToggleLanguage: _setLanguage,
              onJumpToCalendar: () => setState(() => _currentIndex = 1),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _isKannada,
      builder: (context, kn, _) {
        return Scaffold(
          backgroundColor: AppColors.parchment,
          body: IndexedStack(
            index: _currentIndex,
            children: <Widget>[
              DashboardScreen(
                panchangService: widget.panchangService,
                audioService: widget.audioService,
                isKannada: kn,
                onToggleLanguage: _setLanguage,
                onOpenSpecialCategory: _openSpecialCategory,
                onOpenSongsPage: () => setState(() => _currentIndex = 2),
                onOpenDayDetail: _openDayDetail,
              ),
              DinaVarshikaScreen(
                panchangService: widget.panchangService,
                isKannada: kn,
                onToggleLanguage: _setLanguage,
                onSelectDay: _openDayDetail,
              ),
              SongsScreen(
                audioService: widget.audioService,
                isKannada: kn,
                onToggleLanguage: _setLanguage,
              ),
              SpecialDaysScreen(
                panchangService: widget.panchangService,
                isKannada: kn,
                onToggleLanguage: _setLanguage,
                selectedCategory: _specialCategory,
                onCategoryChanged: (cat) =>
                    setState(() => _specialCategory = cat),
                selectedMonth: _specialMonth,
                onMonthChanged: (m) => setState(() => _specialMonth = m),
                onSelectDay: _openDayDetail,
              ),
            ],
          ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              MiniPlayer(
                audioService: widget.audioService,
                isKannada: kn,
              ),
              Container(
                decoration: const BoxDecoration(
                  color: AppColors.card,
                  border: Border(
                    top: BorderSide(color: AppColors.skyBorder, width: 1),
                  ),
                ),
                child: NavigationBar(
                  selectedIndex: _currentIndex,
                  backgroundColor: AppColors.card,
                  indicatorColor: AppColors.cobaltBlue.withValues(alpha: 0.14),
                  elevation: 0,
                  height: 66,
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  onDestinationSelected: (idx) =>
                      setState(() => _currentIndex = idx),
                  destinations: <NavigationDestination>[
                    NavigationDestination(
                      icon: const Icon(
                        Icons.home_outlined,
                        color: AppColors.mutedInk,
                      ),
                      selectedIcon: const Icon(
                        Icons.home_rounded,
                        color: AppColors.cobaltBlue,
                      ),
                      label: kn ? 'ಮುಖಪುಟ' : 'Home',
                    ),
                    NavigationDestination(
                      icon: const Icon(
                        Icons.calendar_month_outlined,
                        color: AppColors.mutedInk,
                      ),
                      selectedIcon: const Icon(
                        Icons.calendar_month_rounded,
                        color: AppColors.cobaltBlue,
                      ),
                      label: kn ? 'ದಿನವಾರ್ಷಿಕ' : 'Calendar',
                    ),
                    NavigationDestination(
                      icon: const Icon(
                        Icons.library_music_outlined,
                        color: AppColors.mutedInk,
                      ),
                      selectedIcon: const Icon(
                        Icons.library_music_rounded,
                        color: AppColors.cobaltBlue,
                      ),
                      label: kn ? 'ಸ್ತೋತ್ರಗಳು' : 'Stotras',
                    ),
                    NavigationDestination(
                      icon: const Icon(
                        Icons.auto_awesome_outlined,
                        color: AppColors.mutedInk,
                      ),
                      selectedIcon: const Icon(
                        Icons.auto_awesome_rounded,
                        color: AppColors.cobaltBlue,
                      ),
                      label: kn ? 'ವಿಶೇಷ' : 'Special',
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
