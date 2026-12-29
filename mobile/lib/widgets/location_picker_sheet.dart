import 'package:flutter/material.dart';

import '../models/panchang_location.dart';
import '../services/panchang_service.dart';
import '../theme/sanatan_theme.dart';

/// Opens a bottom sheet allowing the user to pick their city for Panchangam timings.
Future<void> showLocationPickerSheet({
  required BuildContext context,
  required PanchangService panchangService,
  required bool isKannada,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.parchment,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      final selectedId = panchangService.selectedLocation.id;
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
                      isKannada ? 'ಸ್ಥಳ ಆಯ್ಕೆಮಾಡಿ' : 'Select Location',
                      style: isKannada
                          ? SanatanTypography.kannadaSerif(
                              fontSize: 19,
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
              const SizedBox(height: 6),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: supportedLocations.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final loc = supportedLocations[index];
                    final isSelected = loc.id == selectedId;
                    return Material(
                      color: isSelected ? AppColors.softYellow : AppColors.card,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () async {
                          Navigator.of(context).pop();
                          await panchangService.setLocation(loc);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.cobaltBlue
                                  : AppColors.skyBorder,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: <Widget>[
                              Icon(
                                Icons.location_on_outlined,
                                color: isSelected
                                    ? AppColors.cobaltBlue
                                    : AppColors.warmRust,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      loc.localizedFull(isKannada),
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
                                    Text(
                                      loc.formattedCoords,
                                      style: SanatanTypography.tabularTime(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.mutedInk,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.cobaltBlue,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
