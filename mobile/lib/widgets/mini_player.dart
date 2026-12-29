import 'package:flutter/material.dart';

import '../services/audio_service.dart';
import '../theme/sanatan_theme.dart';

/// Sticky bottom player visible only when a stotra track is loaded.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({
    super.key,
    required this.audioService,
    this.isKannada = false,
  });

  final AudioService audioService;
  final bool isKannada;

  static String _formatDuration(Duration d) {
    final minutes = d.inMinutes;
    final seconds = d.inSeconds.remainder(60);
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: audioService,
      builder: (context, _) {
        final track = audioService.currentTrack;
        if (track == null) {
          return const SizedBox.shrink();
        }

        final duration = audioService.duration;
        final position = audioService.position;
        final progress = duration.inMilliseconds > 0
            ? (position.inMilliseconds / duration.inMilliseconds)
                .clamp(0.0, 1.0)
            : 0.0;
        final isPlaying = audioService.isPlaying;
        final title = track.localizedTitle(isKannada);

        return Container(
          decoration: const BoxDecoration(
            color: AppColors.card,
            border: Border(
              top: BorderSide(color: AppColors.skyBorder, width: 1),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              LinearProgressIndicator(
                value: progress,
                minHeight: 3,
                backgroundColor: AppColors.sandRule,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.cobaltBlue,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.softYellow,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.softYellowBorder),
                      ),
                      child: const Icon(
                        Icons.graphic_eq_rounded,
                        color: AppColors.warmRust,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: isKannada
                                ? SanatanTypography.kannadaSerif(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ink,
                                  )
                                : SanatanTypography.bodySans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ink,
                                  ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_formatDuration(position)} / ${_formatDuration(duration)}',
                            style: SanatanTypography.tabularTime(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.deepRoyalBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Semantics(
                      button: true,
                      label: isPlaying ? 'Pause $title' : 'Play $title',
                      child: Material(
                        color: AppColors.marigold,
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: audioService.togglePlayPause,
                          customBorder: const CircleBorder(),
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: Icon(
                              isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                        ),
                      ),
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
