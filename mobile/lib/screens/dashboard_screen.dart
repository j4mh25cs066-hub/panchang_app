import 'package:flutter/material.dart';

import '../models/panchang_day.dart';
import '../models/panchang_l10n.dart';
import '../models/stotra_track.dart';
import '../services/audio_service.dart';
import '../services/panchang_service.dart';
import '../theme/sanatan_theme.dart';
import '../widgets/day_hero_card.dart';
import '../widgets/language_toggle_pill.dart';
import '../widgets/location_picker_sheet.dart';
import '../widgets/rahukala_bar.dart';
import '../widgets/stotra_tile.dart';

/// Page 1: Daily Panchangam Dashboard with location selector, quick Vrata chips & Stotras.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.panchangService,
    required this.audioService,
    required this.isKannada,
    required this.onToggleLanguage,
    required this.onOpenSpecialCategory,
    required this.onOpenSongsPage,
    required this.onOpenDayDetail,
  });

  final PanchangService panchangService;
  final AudioService audioService;
  final bool isKannada;
  final ValueChanged<bool> onToggleLanguage;
  final ValueChanged<SpecialDayCategory> onOpenSpecialCategory;
  final VoidCallback onOpenSongsPage;
  final ValueChanged<PanchangDay> onOpenDayDetail;

  List<StotraTrack> _quickPlayTracks() {
    final now = DateTime.now();
    final recommended = <StotraTrack>[];
    final others = <StotraTrack>[];
    for (final track in stotraCatalog) {
      if (track.isRecommendedFor(now)) {
        recommended.add(track);
      } else {
        others.add(track);
      }
    }
    return <StotraTrack>[...recommended, ...others].take(3).toList();
  }

  void _showNotificationsSheet(BuildContext context, PanchangDay today) {
    final todayDate = today.parsedDate ?? DateTime.now();
    final upcoming = panchangService.upcomingHighlights(
      fromDate: todayDate,
      limit: 4,
    );

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.parchment,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        isKannada
                            ? 'ಇಂದಿನ ಮಾಹಿತಿ ಮತ್ತು ಮುಂದಿನ ವ್ರತಗಳು'
                            : 'Alerts & Upcoming Vratas',
                        style: isKannada
                            ? SanatanTypography.kannadaSerif(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              )
                            : SanatanTypography.displaySerif(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: SanatanTheme.cardDecoration(
                    color: AppColors.card,
                    borderColor: AppColors.skyBorder,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${isKannada ? 'ರಾಹುಕಾಲ' : 'Rahukala'}: '
                        '${RahukalaBar.formatShortTime(today.rahukala.start)} – '
                        '${RahukalaBar.formatShortTime(today.rahukala.end)}',
                        style: SanatanTypography.tabularTime(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.crimson,
                        ),
                      ),
                      if (today.significance.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 4),
                        Text(
                          PanchangL10n.significanceLine(
                            today.significance,
                            isKannada,
                          ),
                          style: isKannada
                              ? SanatanTypography.kannadaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                )
                              : SanatanTypography.bodySans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (upcoming.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 12),
                  Text(
                    isKannada
                        ? 'ಮುಂದಿನ ವಿಶೇಷ ದಿನಗಳು'
                        : 'Upcoming Special Days',
                    style: isKannada
                        ? SanatanTypography.kannadaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.warmRust,
                          )
                        : SanatanTypography.bodySans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.warmRust,
                          ),
                  ),
                  const SizedBox(height: 6),
                  for (final item in upcoming)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        PanchangL10n.significanceLine(
                          item.significance,
                          isKannada,
                        ),
                        style: isKannada
                            ? SanatanTypography.kannadaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              )
                            : SanatanTypography.bodySans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                      ),
                      subtitle: Text(
                        '${item.date} • ${PanchangL10n.vara(item.vara, isKannada)}',
                        style: SanatanTypography.tabularTime(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.mutedInk,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.deepRoyalBlue,
                      ),
                      onTap: () {
                        Navigator.of(context).pop();
                        onOpenDayDetail(item);
                      },
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: panchangService,
      builder: (context, _) {
        final location = panchangService.selectedLocation;
        final cityName = location.localizedName(isKannada);
        final today = panchangService.today;
        final syncNotice =
            panchangService.noticeMessage(isKannada: isKannada);

        return Scaffold(
          backgroundColor: AppColors.parchment,
          appBar: AppBar(
            backgroundColor: AppColors.cobaltBlue,
            foregroundColor: Colors.white,
            titleSpacing: 16,
            title: Text(
              isKannada ? '$cityName ಪಂಚಾಂಗ' : '$cityName Panchangam',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: isKannada
                  ? SanatanTypography.kannadaSerif(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.25,
                    )
                  : SanatanTypography.displaySerif(
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
            ),
            actions: <Widget>[
              LanguageTogglePill(
                isKannada: isKannada,
                onChanged: onToggleLanguage,
              ),
              IconButton(
                onPressed: today != null
                    ? () => _showNotificationsSheet(context, today)
                    : null,
                icon: const Icon(Icons.notifications_none_rounded),
                tooltip: isKannada ? 'ಸೂಚನೆಗಳು' : 'Alerts',
              ),
            ],
          ),
          body: panchangService.isLoading && today == null
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.cobaltBlue),
                )
              : today == null
                  ? _buildUnavailableState()
                  : RefreshIndicator(
                      color: AppColors.cobaltBlue,
                      onRefresh: () => panchangService.refreshFromRemote(
                        userInitiated: true,
                      ),
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                        children: <Widget>[
                          _buildLocationRow(context, location.localizedFull(isKannada)),
                          if (syncNotice != null) ...<Widget>[
                            const SizedBox(height: 10),
                            _buildInlineNotice(
                              message: syncNotice,
                              icon: Icons.cloud_off_rounded,
                              onDismiss: panchangService.dismissNotice,
                              actionLabel: isKannada ? 'ಮರುಪ್ರಯತ್ನ' : 'Retry',
                              onAction: () => panchangService.refreshFromRemote(
                                userInitiated: true,
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          DayHeroCard(
                            day: today,
                            isKannada: isKannada,
                            showRahukalaBar: true,
                            onTap: () => onOpenDayDetail(today),
                          ),
                          const SizedBox(height: 14),
                          _buildQuickFilterChipsRow(),
                          const SizedBox(height: 20),
                          _buildQuickPlayHeader(),
                          ListenableBuilder(
                            listenable: audioService,
                            builder: (context, _) {
                              final audioError = audioService.errorMessage(
                                isKannada: isKannada,
                              );
                              if (audioError == null) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: _buildInlineNotice(
                                  message: audioError,
                                  icon: Icons.music_off_rounded,
                                  onDismiss: audioService.clearError,
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 10),
                          _buildQuickPlayStrip(),
                        ],
                      ),
                    ),
        );
      },
    );
  }

  Widget _buildLocationRow(BuildContext context, String locationLabel) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: () => showLocationPickerSheet(
            context: context,
            panchangService: panchangService,
            isKannada: isKannada,
          ),
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.skyBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: AppColors.warmRust,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    locationLabel,
                    overflow: TextOverflow.ellipsis,
                    style: isKannada
                        ? SanatanTypography.kannadaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepRoyalBlue,
                            height: 1.2,
                          )
                        : SanatanTypography.bodySans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepRoyalBlue,
                            height: 1.2,
                          ),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: AppColors.deepRoyalBlue,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickFilterChipsRow() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        _quickChip(
          icon: Icons.flag_rounded,
          iconColor: AppColors.vermilion,
          label: isKannada ? 'ಏಕಾದಶಿ' : 'Ekadashi',
          onTap: () => onOpenSpecialCategory(SpecialDayCategory.ekadashi),
        ),
        _quickChip(
          icon: Icons.brightness_1_rounded,
          iconColor: AppColors.marigold,
          label: isKannada ? 'ಹುಣ್ಣಿಮೆ' : 'Hunnime',
          onTap: () => onOpenSpecialCategory(SpecialDayCategory.hunnime),
        ),
        _quickChip(
          icon: Icons.dark_mode_rounded,
          iconColor: AppColors.deepRoyalBlue,
          label: isKannada ? 'ಅಮಾವಾಸ್ಯೆ' : 'Amavasya',
          onTap: () => onOpenSpecialCategory(SpecialDayCategory.amavasya),
        ),
      ],
    );
  }

  Widget _quickChip({
    required IconData icon,
    required Color iconColor,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          constraints: const BoxConstraints(minHeight: 42),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.deepRoyalBlue, width: 1.3),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 6),
              Text(
                label,
                style: isKannada
                    ? SanatanTypography.kannadaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepRoyalBlue,
                        height: 1.2,
                      )
                    : SanatanTypography.bodySans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepRoyalBlue,
                        height: 1.2,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickPlayHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Expanded(
          child: Text(
            isKannada ? 'ನಿತ್ಯ ಪಾರಾಯಣ' : 'Nitya Parayana',
            style: isKannada
                ? SanatanTypography.kannadaSerif(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  )
                : SanatanTypography.displaySerif(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
          ),
        ),
        TextButton(
          onPressed: onOpenSongsPage,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.deepRoyalBlue,
            minimumSize: const Size(48, 40),
          ),
          child: Text(
            isKannada ? 'ಎಲ್ಲವನ್ನೂ ನೋಡಿ' : 'View all',
            style: isKannada
                ? SanatanTypography.kannadaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepRoyalBlue,
                  )
                : SanatanTypography.bodySans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepRoyalBlue,
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickPlayStrip() {
    final tracks = _quickPlayTracks();
    final now = DateTime.now();

    return ListenableBuilder(
      listenable: audioService,
      builder: (context, _) {
        final activeId = audioService.currentTrack?.id;
        final isPlaying = audioService.isPlaying;

        return SizedBox(
          height: MediaQuery.textScalerOf(context).scale(164),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: tracks.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final track = tracks[index];
              final isActive = track.id == activeId;
              return SizedBox(
                width: 210,
                child: StotraTile(
                  track: track,
                  isActive: isActive,
                  isPlaying: isActive && isPlaying,
                  isRecommended: track.isRecommendedFor(now),
                  isKannada: isKannada,
                  onTap: () => audioService.toggleOrPlay(track),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildUnavailableState() {
    final msg = panchangService.noticeMessage(isKannada: isKannada) ??
        'Panchangam data could not be loaded.';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: SanatanTheme.cardDecoration(
            color: AppColors.softYellow,
            borderColor: AppColors.softYellowBorder,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.menu_book_rounded,
                size: 36,
                color: AppColors.warmRust,
              ),
              const SizedBox(height: 12),
              Text(
                msg,
                textAlign: TextAlign.center,
                style: isKannada
                    ? SanatanTypography.kannadaSans(
                        fontSize: 15,
                        color: AppColors.ink,
                      )
                    : SanatanTypography.bodySans(
                        fontSize: 15,
                        color: AppColors.ink,
                      ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.cobaltBlue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(140, 48),
                ),
                onPressed: () => panchangService.initialize(),
                child: Text(isKannada ? 'ಮರುಪ್ರಯತ್ನಿಸಿ' : 'Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInlineNotice({
    required String message,
    required IconData icon,
    required VoidCallback onDismiss,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.softYellow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.softYellowBorder),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 18, color: AppColors.warmRust),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: isKannada
                  ? SanatanTypography.kannadaSans(
                      fontSize: 12,
                      color: AppColors.ink,
                    )
                  : SanatanTypography.bodySans(
                      fontSize: 12,
                      color: AppColors.ink,
                    ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.warmRust,
                minimumSize: const Size(48, 36),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: Text(
                actionLabel,
                style: SanatanTypography.bodySans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.warmRust,
                ),
              ),
            ),
          IconButton(
            onPressed: onDismiss,
            icon: const Icon(Icons.close_rounded, size: 18),
            color: AppColors.mutedInk,
            tooltip: 'Dismiss',
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}
