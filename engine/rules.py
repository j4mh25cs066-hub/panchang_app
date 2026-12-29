"""Vrata and Karnataka Habba significance rules for the Panchangam engine."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Callable

RULES_VERSION = "1.0.0"

MINUTES_TO_DAYS = 1.0 / 1440.0
ARUNODAYA_MINUTES = 96.0
PRADOSHA_HALF_WINDOW_MINUTES = 45.0
NISHITA_HALF_WINDOW_MINUTES = 24.0

_HABBA_MAP_PATH = Path(__file__).resolve().parent / "habba_map.json"


def load_habba_map(
    path: Path = _HABBA_MAP_PATH,
) -> dict[tuple[str, str, int, str], list[dict[str, object]]]:
    """Load Habba rules keyed by (maasa, paksha, tithi, window)."""
    with path.open("r", encoding="utf-8") as fh:
        data = json.load(fh)

    table: dict[tuple[str, str, int, str], list[dict[str, object]]] = {}
    for entry in data.get("habbas", []):
        key = (
            str(entry["maasa"]),
            str(entry["paksha"]),
            int(entry["tithi"]),
            str(entry["window"]),
        )
        table.setdefault(key, []).append(entry)
    return table


def _tithi_in_window(
    tithi_at_jd: Callable[[float], int],
    start_jd: float,
    end_jd: float,
    target_tithi: int,
) -> bool:
    """Return True if target_tithi (1..30) overlaps [start_jd, end_jd]."""
    mid_jd = 0.5 * (start_jd + end_jd)
    return (
        tithi_at_jd(start_jd) == target_tithi
        or tithi_at_jd(mid_jd) == target_tithi
        or tithi_at_jd(end_jd) == target_tithi
    )


def _is_ekadashi_vrata_day(
    sunrise_jd: float,
    prev_sunrise_jd: float,
    tithi_at_jd: Callable[[float], int],
) -> tuple[bool, str | None]:
    """Apply Arunodaya (96 min before sunrise) and Dashami Viddha Ekadashi rules."""
    arunodaya_jd = sunrise_jd - ARUNODAYA_MINUTES * MINUTES_TO_DAYS
    udaya_tithi = tithi_at_jd(sunrise_jd)
    arunodaya_tithi = tithi_at_jd(arunodaya_jd)

    # Shuddha / Viddha check when Ekadashi (11 or 26) is Udaya Tithi
    if udaya_tithi in (11, 26):
        dashami = udaya_tithi - 1
        if arunodaya_tithi == dashami:
            # Dashami Viddha: Ekadashi shifts to Dwadashi (tomorrow)
            return False, None
        paksha = "Shukla" if udaya_tithi == 11 else "Krishna"
        return True, f"{paksha} Ekadashi"

    # Dwadashi Udaya: check if yesterday had Dashami-Viddha Ekadashi or Kshaya Ekadashi
    if udaya_tithi in (12, 27):
        ekadashi = udaya_tithi - 1
        dashami = udaya_tithi - 2
        prev_udaya = tithi_at_jd(prev_sunrise_jd)
        prev_arunodaya = tithi_at_jd(prev_sunrise_jd - ARUNODAYA_MINUTES * MINUTES_TO_DAYS)

        shifted_from_yesterday = (prev_udaya == ekadashi and prev_arunodaya == dashami)
        kshaya_ekadashi = (prev_udaya == dashami)
        if shifted_from_yesterday or kshaya_ekadashi:
            paksha = "Shukla" if ekadashi == 11 else "Krishna"
            return True, f"{paksha} Ekadashi"

    return False, None


_DAY_WINDOW_FRACTIONS: dict[str, tuple[float, float]] = {
    "madhyahna": (0.4, 0.6),
    "aparanha": (0.6, 0.8),
}


def _matches_habba_window(
    window: str,
    target_tithi_30: int,
    target_maasa: str,
    sunrise_jd: float,
    sunset_jd: float,
    next_sunrise_jd: float,
    moonrise_jd: float | None,
    tithi_at_jd: Callable[[float], int],
    maasa_at_jd: Callable[[float], str],
) -> bool:
    """Evaluate whether (maasa, tithi) is active in the specified ritual window."""
    day_dur = sunset_jd - sunrise_jd

    if window == "sunrise":
        if tithi_at_jd(sunrise_jd) == target_tithi_30 and maasa_at_jd(sunrise_jd) == target_maasa:
            return True
        # Handle Kshaya Tithi that starts after today's sunrise and ends before tomorrow's sunrise
        if (
            tithi_at_jd(sunrise_jd) != target_tithi_30
            and tithi_at_jd(next_sunrise_jd) != target_tithi_30
        ):
            probe_jd = sunrise_jd + 0.5 * day_dur
            if _tithi_in_window(tithi_at_jd, sunrise_jd, next_sunrise_jd, target_tithi_30):
                # Find a point where target_tithi_30 is active to verify maasa
                for frac in (0.25, 0.5, 0.75, 0.9):
                    check_jd = sunrise_jd + frac * (next_sunrise_jd - sunrise_jd)
                    if tithi_at_jd(check_jd) == target_tithi_30:
                        return maasa_at_jd(check_jd) == target_maasa
                return maasa_at_jd(probe_jd) == target_maasa
        return False

    if window == "arunodaya":
        arun_start = sunrise_jd - ARUNODAYA_MINUTES * MINUTES_TO_DAYS
        return (
            _tithi_in_window(tithi_at_jd, arun_start, sunrise_jd, target_tithi_30)
            and maasa_at_jd(sunrise_jd) == target_maasa
        )

    if window in _DAY_WINDOW_FRACTIONS:
        start_frac, end_frac = _DAY_WINDOW_FRACTIONS[window]
        win_start = sunrise_jd + start_frac * day_dur
        win_end = sunrise_jd + end_frac * day_dur
        win_mid = sunrise_jd + 0.5 * (start_frac + end_frac) * day_dur
        return (
            _tithi_in_window(tithi_at_jd, win_start, win_end, target_tithi_30)
            and maasa_at_jd(win_mid) == target_maasa
        )

    if window == "pradosha":
        win_start = sunset_jd - PRADOSHA_HALF_WINDOW_MINUTES * MINUTES_TO_DAYS
        win_end = sunset_jd + PRADOSHA_HALF_WINDOW_MINUTES * MINUTES_TO_DAYS
        return (
            _tithi_in_window(tithi_at_jd, win_start, win_end, target_tithi_30)
            and maasa_at_jd(sunset_jd) == target_maasa
        )

    if window == "nishita":
        night_mid = 0.5 * (sunset_jd + next_sunrise_jd)
        win_start = night_mid - NISHITA_HALF_WINDOW_MINUTES * MINUTES_TO_DAYS
        win_end = night_mid + NISHITA_HALF_WINDOW_MINUTES * MINUTES_TO_DAYS
        return (
            _tithi_in_window(tithi_at_jd, win_start, win_end, target_tithi_30)
            and maasa_at_jd(night_mid) == target_maasa
        )

    if window == "moonrise":
        if moonrise_jd is None:
            return False
        return (
            tithi_at_jd(moonrise_jd) == target_tithi_30
            and maasa_at_jd(moonrise_jd) == target_maasa
        )

    return False


def evaluate_significance(
    *,
    sunrise_jd: float,
    sunset_jd: float,
    prev_sunrise_jd: float,
    next_sunrise_jd: float,
    moonrise_jd: float | None,
    vara: str,
    tithi_at_jd: Callable[[float], int],
    maasa_at_jd: Callable[[float], str],
    habba_table: dict[tuple[str, str, int, str], list[dict[str, object]]] | None = None,
) -> list[str]:
    """Compute Vrata and Karnataka Habba significance flags for a Panchangam day."""
    significance: list[str] = []
    udaya_tithi = tithi_at_jd(sunrise_jd)

    # 1. Ekadashi (Arunodaya & Dashami Viddha check)
    is_ekadashi, ekadashi_label = _is_ekadashi_vrata_day(
        sunrise_jd=sunrise_jd,
        prev_sunrise_jd=prev_sunrise_jd,
        tithi_at_jd=tithi_at_jd,
    )
    if is_ekadashi and ekadashi_label:
        significance.append(ekadashi_label)

    # 2. Sankashti Chaturthi (Krishna Paksha Chaturthi active at local Moonrise)
    if moonrise_jd is not None and tithi_at_jd(moonrise_jd) == 19:
        if vara == "Mangalavara":
            significance.append("Angaraki Sankashti Chaturthi")
        else:
            significance.append("Sankashti Chaturthi")

    # 3. Pradosha (Trayodashi overlapping evening twilight: sunset +/- 45 mins)
    pradosha_start = sunset_jd - PRADOSHA_HALF_WINDOW_MINUTES * MINUTES_TO_DAYS
    pradosha_end = sunset_jd + PRADOSHA_HALF_WINDOW_MINUTES * MINUTES_TO_DAYS
    if (
        _tithi_in_window(tithi_at_jd, pradosha_start, pradosha_end, 13)
        or _tithi_in_window(tithi_at_jd, pradosha_start, pradosha_end, 28)
    ):
        significance.append("Pradosha")

    # 4. Amavase / Hunnime flags
    if udaya_tithi == 15:
        significance.append("Hunnime")
    elif udaya_tithi == 30:
        significance.append("Amavase")

    # 5. Karnataka Habbas keyed by (maasa, paksha, tithi, window)
    if habba_table is None:
        habba_table = load_habba_map()

    for (maasa, paksha, tithi_val, window), entries in habba_table.items():
        if tithi_val <= 15:
            target_tithi_30 = tithi_val if paksha == "Shukla" else tithi_val + 15
        else:
            target_tithi_30 = tithi_val

        if _matches_habba_window(
            window=window,
            target_tithi_30=target_tithi_30,
            target_maasa=maasa,
            sunrise_jd=sunrise_jd,
            sunset_jd=sunset_jd,
            next_sunrise_jd=next_sunrise_jd,
            moonrise_jd=moonrise_jd,
            tithi_at_jd=tithi_at_jd,
            maasa_at_jd=maasa_at_jd,
        ):
            for entry in entries:
                name = str(entry["name"])
                if name not in significance:
                    significance.append(name)

    return significance
