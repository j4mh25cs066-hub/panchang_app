import 'package:flutter/material.dart';

import '../models/stotra_track.dart';
import '../services/audio_service.dart';
import '../theme/sanatan_theme.dart';
import '../widgets/language_toggle_pill.dart';

/// Page 3: Full Nitya Parayana library for all 7 devotional stotra tracks.
class SongsScreen extends StatelessWidget {
  const SongsScreen({
    super.key,
    required this.audioService,
    required this.isKannada,
    required this.onToggleLanguage,
  });

  final AudioService audioService;
  final bool isKannada;
  final ValueChanged<bool> onToggleLanguage;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Scaffold(
      backgroundColor: AppColors.parchment,
      appBar: AppBar(
        backgroundColor: AppColors.cobaltBlue,
        foregroundColor: Colors.white,
        titleSpacing: 16,
        title: Text(
          isKannada ? 'ನಿತ್ಯ ಪಾರಾಯಣ' : 'Nitya Parayana',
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
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: LanguageTogglePill(
              isKannada: isKannada,
              onChanged: onToggleLanguage,
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: audioService,
        builder: (context, _) {
          final activeId = audioService.currentTrack?.id;
          final isPlaying = audioService.isPlaying;
          final audioError = audioService.errorMessage(isKannada: isKannada);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
            children: <Widget>[
              if (audioError != null) ...<Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.softYellow,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.softYellowBorder),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.music_off_rounded,
                        size: 18,
                        color: AppColors.warmRust,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          audioError,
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
                      IconButton(
                        onPressed: audioService.clearError,
                        icon: const Icon(Icons.close_rounded, size: 18),
                        color: AppColors.mutedInk,
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              for (int i = 0; i < stotraCatalog.length; i++) ...<Widget>[
                _buildTrackRow(
                  track: stotraCatalog[i],
                  isActive: stotraCatalog[i].id == activeId,
                  isPlaying: stotraCatalog[i].id == activeId && isPlaying,
                  isRecommended: stotraCatalog[i].isRecommendedFor(now),
                ),
                if (i < stotraCatalog.length - 1) const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildTrackRow({
    required StotraTrack track,
    required bool isActive,
    required bool isPlaying,
    required bool isRecommended,
  }) {
    final title = track.localizedTitle(isKannada);
    final artist = track.localizedSubtitle(isKannada);
    final pickLabel = isKannada ? 'ಇಂದಿನ ವಿಶೇಷ' : "Today's Pick";

    return Material(
      color: isActive ? AppColors.softYellow : AppColors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => audioService.toggleOrPlay(track),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive
                  ? AppColors.activeCrimsonBorder
                  : AppColors.skyBorder,
              width: isActive ? 2 : 1,
            ),
          ),
          child: Row(
            children: <Widget>[
              Semantics(
                button: true,
                label: isPlaying ? 'Pause $title' : 'Play $title',
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: AppColors.marigold,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: <Widget>[
                        Text(
                          title,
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
                        if (isRecommended)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.softYellow,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.softYellowBorder,
                              ),
                            ),
                            child: Text(
                              pickLabel,
                              style: isKannada
                                  ? SanatanTypography.kannadaSans(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.warmRust,
                                      height: 1.2,
                                    )
                                  : SanatanTypography.bodySans(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.warmRust,
                                      height: 1.2,
                                    ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      artist,
                      style: isKannada
                          ? SanatanTypography.kannadaSans(
                              fontSize: 12,
                              color: AppColors.mutedInk,
                              height: 1.3,
                            )
                          : SanatanTypography.bodySans(
                              fontSize: 13,
                              color: AppColors.mutedInk,
                            ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                track.formattedDuration,
                style: SanatanTypography.tabularTime(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepRoyalBlue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
