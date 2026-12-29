import 'package:flutter/material.dart';

import '../models/stotra_track.dart';
import '../theme/sanatan_theme.dart';

/// Large, rounded, mom-friendly Stotra card with one-tap marigold play button.
class StotraTile extends StatelessWidget {
  const StotraTile({
    super.key,
    required this.track,
    required this.isActive,
    required this.isPlaying,
    required this.isRecommended,
    required this.isKannada,
    required this.onTap,
  });

  final StotraTrack track;
  final bool isActive;
  final bool isPlaying;
  final bool isRecommended;
  final bool isKannada;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = track.localizedTitle(isKannada);
    final subtitle = track.localizedSubtitle(isKannada);
    final pickLabel = isKannada ? 'ಇಂದಿನ ವಿಶೇಷ' : "Today's Pick";

    return Material(
      color: isActive ? AppColors.softYellow : AppColors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive
                  ? AppColors.activeCrimsonBorder
                  : AppColors.skyBorder,
              width: isActive ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                        isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                  if (isRecommended) ...<Widget>[
                    const SizedBox(width: 6),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.softYellow,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.softYellowBorder),
                        ),
                        child: Text(
                          pickLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: isKannada
                              ? SanatanTypography.kannadaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.warmRust,
                                  height: 1.25,
                                )
                              : SanatanTypography.bodySans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.warmRust,
                                  height: 1.2,
                                ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: isKannada
                        ? SanatanTypography.kannadaSerif(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                            height: 1.35,
                          )
                        : SanatanTypography.displaySerif(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                            height: 1.15,
                          ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: isKannada
                              ? SanatanTypography.kannadaSans(
                                  fontSize: 11,
                                  color: AppColors.mutedInk,
                                  height: 1.35,
                                )
                              : SanatanTypography.bodySans(
                                  fontSize: 12,
                                  color: AppColors.mutedInk,
                                  height: 1.25,
                                ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        track.formattedDuration,
                        style: SanatanTypography.tabularTime(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.deepRoyalBlue,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
