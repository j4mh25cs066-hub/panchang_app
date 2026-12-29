"""Astronomical Hindu Panchangam engine for Mysuru using pyswisseph."""

from __future__ import annotations

import argparse
import datetime
import hashlib
import json
from pathlib import Path
import sys
from typing import Any, Callable

import pytz
import swisseph as swe

try:
    from engine.rules import RULES_VERSION, evaluate_significance, load_habba_map
except ImportError:
    from rules import RULES_VERSION, evaluate_significance, load_habba_map

# Global sidereal configuration: Lahiri (Chitrapaksha) Ayanamsha
swe.set_sid_mode(swe.SIDM_LAHIRI)

EPHE_FLAGS = swe.FLG_SIDEREAL | swe.FLG_SWIEPH

# Supported Indian Panchangam locations (id -> metadata + geopos)
LOCATIONS: dict[str, dict[str, Any]] = {
    "mysuru": {"name": "Mysuru", "lat": 12.2958, "lon": 76.6394, "alt": 770.0},
    "bengaluru": {"name": "Bengaluru", "lat": 12.9716, "lon": 77.5946, "alt": 920.0},
    "mangaluru": {"name": "Mangaluru", "lat": 12.9141, "lon": 74.8560, "alt": 22.0},
    "udupi": {"name": "Udupi", "lat": 13.3409, "lon": 74.7421, "alt": 27.0},
    "hubballi": {"name": "Hubballi", "lat": 15.3647, "lon": 75.1240, "alt": 671.0},
    "shivamogga": {"name": "Shivamogga", "lat": 13.9299, "lon": 75.5681, "alt": 569.0},
    "mumbai": {"name": "Mumbai", "lat": 19.0760, "lon": 72.8777, "alt": 14.0},
    "delhi": {"name": "New Delhi", "lat": 28.6139, "lon": 77.2090, "alt": 216.0},
}

# Default Mysuru coordinates and timezone
MYSURU_LAT = LOCATIONS["mysuru"]["lat"]
MYSURU_LON = LOCATIONS["mysuru"]["lon"]
MYSURU_ALT = LOCATIONS["mysuru"]["alt"]
MYSURU_GEOPOS = (MYSURU_LON, MYSURU_LAT, MYSURU_ALT)
IST = pytz.timezone("Asia/Kolkata")

# Python datetime.weekday() (Mon=0 .. Sun=6) -> Vara name
VARA_NAMES = (
    "Somavara",     # 0 Monday
    "Mangalavara",  # 1 Tuesday
    "Budhavara",    # 2 Wednesday
    "Guruvara",     # 3 Thursday
    "Shukravara",   # 4 Friday
    "Shanivara",    # 5 Saturday
    "Ravivara",     # 6 Sunday
)

# 0-indexed Muhurta slot maps (keyed by Python weekday: Mon=0 .. Sun=6)
RAHUKALA_SLOTS = {6: 7, 0: 1, 1: 6, 2: 4, 3: 5, 4: 3, 5: 2}
YAMAGANDA_SLOTS = {6: 4, 0: 3, 1: 2, 2: 1, 3: 0, 4: 6, 5: 5}
GULIKA_SLOTS = {6: 6, 0: 5, 1: 4, 2: 3, 3: 2, 4: 1, 5: 0}

MAASA_NAMES = (
    "Chaitra",
    "Vaishakha",
    "Jyeshtha",
    "Ashadha",
    "Shravana",
    "Bhadrapada",
    "Ashwayuja",
    "Kartika",
    "Margashira",
    "Pushya",
    "Magha",
    "Phalguna",
)

TITHI_BASE_NAMES = (
    ("Pratipada", "ಪಾಡ್ಯ"),
    ("Dwitiya", "ಬಿದಿಗೆ"),
    ("Tritiya", "ತದಿಗೆ"),
    ("Chaturthi", "ಚೌತಿ"),
    ("Panchami", "ಪಂಚಮಿ"),
    ("Shashthi", "ಷಷ್ಠಿ"),
    ("Saptami", "ಸಪ್ತಮಿ"),
    ("Ashtami", "ಅಷ್ಟಮಿ"),
    ("Navami", "ನವಮಿ"),
    ("Dashami", "ದಶಮಿ"),
    ("Ekadashi", "ಏಕಾದಶಿ"),
    ("Dwadashi", "ದ್ವಾದಶಿ"),
    ("Trayodashi", "ತ್ರಯೋದಶಿ"),
    ("Chaturdashi", "ಚತುರ್ದಶಿ"),
)

NAKSHATRA_NAMES = (
    ("Ashwini", "ಅಶ್ವಿನಿ"),
    ("Bharani", "ಭರಣಿ"),
    ("Krittika", "ಕೃತ್ತಿಕಾ"),
    ("Rohini", "ರೋಹಿಣಿ"),
    ("Mrigashira", "ಮೃಗಶಿರ"),
    ("Ardra", "ಆರ್ದ್ರಾ"),
    ("Punarvasu", "ಪುನರ್ವಸು"),
    ("Pushya", "ಪುಷ್ಯ"),
    ("Ashlesha", "ಆಶ್ಲೇಷ"),
    ("Magha", "ಮಘಾ"),
    ("Purva Phalguni", "ಪೂರ್ವ ಫಲ್ಗುಣಿ"),
    ("Uttara Phalguni", "ಉತ್ತರ ಫಲ್ಗುಣಿ"),
    ("Hasta", "ಹಸ್ತ"),
    ("Chitra", "ಚಿತ್ತಾ"),
    ("Swati", "ಸ್ವಾತಿ"),
    ("Vishakha", "ವಿಶಾಖ"),
    ("Anuradha", "ಅನುರಾಧ"),
    ("Jyeshtha", "ಜ್ಯೇಷ್ಠಾ"),
    ("Mula", "ಮೂಲ"),
    ("Purva Ashadha", "ಪೂರ್ವಾಷಾಢ"),
    ("Uttara Ashadha", "ಉತ್ತರಾಷಾಢ"),
    ("Shravana", "ಶ್ರವಣ"),
    ("Dhanishta", "ಧನಿಷ್ಠ"),
    ("Shatabhisha", "ಶತಭಿಷ"),
    ("Purva Bhadrapada", "ಪೂರ್ವಾಭಾದ್ರ"),
    ("Uttara Bhadrapada", "ಉತ್ತರಾಭಾದ್ರ"),
    ("Revati", "ರೇವತಿ"),
)


def _ist_midnight_jd(target_date: datetime.date) -> float:
    """Return Julian Day (UT) for 00:00:00 IST on target_date."""
    return swe.julday(target_date.year, target_date.month, target_date.day, -5.5)


def _jd_to_ist(jd: float) -> datetime.datetime:
    """Convert Julian Day (UT) to timezone-aware IST datetime."""
    year, month, day, hour_float = swe.revjul(jd)
    utc_dt = datetime.datetime(year, month, day, tzinfo=pytz.utc) + datetime.timedelta(
        hours=hour_float
    )
    return utc_dt.astimezone(IST).replace(microsecond=0)


def _format_ist(jd: float) -> str:
    """Format Julian Day (UT) as an ISO-8601 IST string."""
    return _jd_to_ist(jd).isoformat()


def _sidereal_longitude(jd: float, body: int) -> float:
    """Compute sidereal ecliptic longitude (Lahiri) in [0, 360)."""
    swe.set_sid_mode(swe.SIDM_LAHIRI)
    pos, _ = swe.calc_ut(jd, body, EPHE_FLAGS)
    return pos[0] % 360.0


def _tithi_at_jd(jd: float) -> int:
    """Return Tithi number (1..30) at Julian Day jd."""
    sun_lon = _sidereal_longitude(jd, swe.SUN)
    moon_lon = _sidereal_longitude(jd, swe.MOON)
    elongation = (moon_lon - sun_lon) % 360.0
    return min(30, int(elongation // 12.0) + 1)


def _nakshatra_at_jd(jd: float) -> int:
    """Return Nakshatra number (1..27) at Julian Day jd."""
    moon_lon = _sidereal_longitude(jd, swe.MOON)
    span = 360.0 / 27.0
    return min(27, int(moon_lon // span) + 1)


def _signed_elongation(jd: float) -> float:
    """Return (Moon - Sun) sidereal elongation mapped to [-180, 180)."""
    sun_lon = _sidereal_longitude(jd, swe.SUN)
    moon_lon = _sidereal_longitude(jd, swe.MOON)
    diff = (moon_lon - sun_lon) % 360.0
    return diff - 360.0 if diff >= 180.0 else diff


def _refine_amavasya(jd_approx: float) -> float:
    """Refine exact Amavasya (Moon - Sun = 0 deg) around jd_approx."""
    lo = jd_approx - 2.0
    hi = jd_approx + 2.0
    for _ in range(32):
        mid = 0.5 * (lo + hi)
        if _signed_elongation(mid) < 0.0:
            lo = mid
        else:
            hi = mid
    return 0.5 * (lo + hi)


def _bracketing_amavasyas(jd: float) -> tuple[float, float]:
    """Return (prev_amavase_jd, next_amavase_jd) bracketing jd."""
    sun_lon = _sidereal_longitude(jd, swe.SUN)
    moon_lon = _sidereal_longitude(jd, swe.MOON)
    elongation = (moon_lon - sun_lon) % 360.0

    # Mean synodic rate ~12.190749 deg/day
    mean_rate = 360.0 / 29.530588853
    est_prev = jd - (elongation / mean_rate)
    prev_nm = _refine_amavasya(est_prev)
    if prev_nm > jd:
        prev_nm = _refine_amavasya(prev_nm - 29.530588853)

    next_nm = _refine_amavasya(prev_nm + 29.530588853)
    if next_nm <= jd:
        prev_nm = next_nm
        next_nm = _refine_amavasya(prev_nm + 29.530588853)

    return prev_nm, next_nm


def _amanta_maasa_at_jd(jd: float) -> str:
    """Determine Amanta Maasa via Sun's Rashi transitions between consecutive Amavases."""
    prev_nm, next_nm = _bracketing_amavasyas(jd)
    rashi_start = int(_sidereal_longitude(prev_nm, swe.SUN) // 30.0) % 12
    rashi_end = int(_sidereal_longitude(next_nm, swe.SUN) // 30.0) % 12

    if rashi_start == rashi_end:
        # No Sankranti occurred between consecutive Amavases: Adhika Maasa
        return f"Adhika {MAASA_NAMES[(rashi_start + 1) % 12]}"

    return MAASA_NAMES[rashi_end]


def _binary_search_end_jd(
    start_jd: float,
    value_fn: Callable[[float], int],
    initial_value: int,
    iterations: int = 15,
) -> float:
    """Find exact transition JD using forward bracketing and 15-iteration binary search."""
    step = 2.0 / 24.0  # 2-hour bracket step (smaller than minimum Tithi/Nakshatra)
    lo = start_jd
    hi = start_jd + step

    while value_fn(hi) == initial_value and (hi - start_jd) < 2.0:
        lo = hi
        hi += step

    for _ in range(iterations):
        mid = 0.5 * (lo + hi)
        if value_fn(mid) == initial_value:
            lo = mid
        else:
            hi = mid

    return hi


def _rise_set_sun(
    target_date: datetime.date,
    geopos: tuple[float, float, float] = MYSURU_GEOPOS,
) -> tuple[float, float]:
    """Compute topocentric sunrise and sunset JDs for target_date in IST."""
    jd_midnight = _ist_midnight_jd(target_date)
    _, (sunrise_jd, *_) = swe.rise_trans(jd_midnight, swe.SUN, swe.CALC_RISE, geopos)
    _, (sunset_jd, *_) = swe.rise_trans(sunrise_jd, swe.SUN, swe.CALC_SET, geopos)
    return sunrise_jd, sunset_jd


def _moonrise_on_date(
    target_date: datetime.date,
    geopos: tuple[float, float, float] = MYSURU_GEOPOS,
) -> float | None:
    """Compute topocentric moonrise JD if it occurs on target_date (IST), else None."""
    jd_midnight = _ist_midnight_jd(target_date)
    res, (moonrise_jd, *_) = swe.rise_trans(jd_midnight, swe.MOON, swe.CALC_RISE, geopos)
    if res != 0:
        return None
    if _jd_to_ist(moonrise_jd).date() != target_date:
        return None
    return moonrise_jd


def _tithi_metadata(tithi_num: int) -> tuple[str, str]:
    """Return (English name, Kannada name) for Tithi 1..30."""
    if tithi_num == 15:
        return "Hunnime", "ಹುಣ್ಣಿಮೆ"
    if tithi_num == 30:
        return "Amavase", "ಅಮಾವಾಸ್ಯೆ"
    idx = (tithi_num - 1) % 15
    return TITHI_BASE_NAMES[idx]


def _muhurta_window(sunrise_jd: float, sunset_jd: float, slot_index: int) -> dict[str, Any]:
    """Compute start/end IST timestamps for a 0-indexed daytime 1/8th Muhurta slot."""
    slot_duration = (sunset_jd - sunrise_jd) / 8.0
    start_jd = sunrise_jd + slot_index * slot_duration
    end_jd = sunrise_jd + (slot_index + 1) * slot_duration
    return {
        "start": _format_ist(start_jd),
        "end": _format_ist(end_jd),
        "slot_index": slot_index,
    }


def get_vara(dt_ist: datetime.datetime, sunrise_ist: datetime.datetime) -> str:
    """Return Hindu Vara (changes at local sunrise, not midnight)."""
    if dt_ist < sunrise_ist:
        effective_date = dt_ist.date() - datetime.timedelta(days=1)
    else:
        effective_date = dt_ist.date()
    return VARA_NAMES[effective_date.weekday()]


def compute_panchangam(
    target_date: datetime.date,
    geopos: tuple[float, float, float] = MYSURU_GEOPOS,
    habba_table: dict[tuple[str, str, int, str], list[dict[str, object]]] | None = None,
) -> dict[str, Any]:
    """Compute full Mysuru Panchangam JSON dictionary for target_date."""
    sunrise_jd, sunset_jd = _rise_set_sun(target_date, geopos)
    prev_sunrise_jd, _ = _rise_set_sun(target_date - datetime.timedelta(days=1), geopos)
    next_sunrise_jd, _ = _rise_set_sun(target_date + datetime.timedelta(days=1), geopos)
    moonrise_jd = _moonrise_on_date(target_date, geopos)

    sunrise_ist = _jd_to_ist(sunrise_jd)
    vara = get_vara(sunrise_ist, sunrise_ist)
    weekday = sunrise_ist.weekday()

    # Tithi, Paksha, Nakshatra, and Amanta Maasa anchored at local sunrise
    prev_udaya_tithi = _tithi_at_jd(prev_sunrise_jd)
    udaya_tithi = _tithi_at_jd(sunrise_jd)
    tithi_end_jd = _binary_search_end_jd(sunrise_jd, _tithi_at_jd, udaya_tithi, iterations=15)
    tithi_name, tithi_name_kn = _tithi_metadata(udaya_tithi)
    paksha = "Shukla" if udaya_tithi <= 15 else "Krishna"

    tithi_delta = (udaya_tithi - prev_udaya_tithi) % 30
    kshaya_tithi = tithi_delta > 1
    kshaya_tithi_note: str | None = None
    if kshaya_tithi:
        skipped_num = (prev_udaya_tithi % 30) + 1
        skipped_name, _ = _tithi_metadata(skipped_num)
        skipped_paksha = "Shukla" if skipped_num <= 15 else "Krishna"
        skipped_start_jd = _binary_search_end_jd(
            prev_sunrise_jd, _tithi_at_jd, prev_udaya_tithi, iterations=15
        )
        skipped_end_jd = _binary_search_end_jd(
            skipped_start_jd + (1.0 / 1440.0), _tithi_at_jd, skipped_num, iterations=15
        )
        kshaya_tithi_note = (
            f"Skipped {skipped_paksha} {skipped_name} ({skipped_num}): "
            f"{_format_ist(skipped_start_jd)} to {_format_ist(skipped_end_jd)}"
        )

    dinnada_nakshatra = _nakshatra_at_jd(sunrise_jd)
    nak_end_jd = _binary_search_end_jd(
        sunrise_jd, _nakshatra_at_jd, dinnada_nakshatra, iterations=15
    )
    nak_name, nak_name_kn = NAKSHATRA_NAMES[dinnada_nakshatra - 1]

    maasa = _amanta_maasa_at_jd(sunrise_jd)

    # 8-fold daytime Muhurta divisions
    rahukala = _muhurta_window(sunrise_jd, sunset_jd, RAHUKALA_SLOTS[weekday])
    yamaganda = _muhurta_window(sunrise_jd, sunset_jd, YAMAGANDA_SLOTS[weekday])
    gulika = _muhurta_window(sunrise_jd, sunset_jd, GULIKA_SLOTS[weekday])

    _, moon_illum, *_ = swe.pheno_ut(sunrise_jd, swe.MOON, swe.FLG_SWIEPH)
    moon_illumination = round(float(moon_illum), 3)

    if habba_table is None:
        habba_table = load_habba_map()
    significance = evaluate_significance(
        sunrise_jd=sunrise_jd,
        sunset_jd=sunset_jd,
        prev_sunrise_jd=prev_sunrise_jd,
        next_sunrise_jd=next_sunrise_jd,
        moonrise_jd=moonrise_jd,
        vara=vara,
        tithi_at_jd=_tithi_at_jd,
        maasa_at_jd=_amanta_maasa_at_jd,
        habba_table=habba_table,
    )

    payload: dict[str, Any] = {
        "date": target_date.isoformat(),
        "vara": vara,
        "maasa": maasa,
        "paksha": paksha,
        "dinnada_tithi": {
            "name": tithi_name,
            "name_kn": tithi_name_kn,
            "number": udaya_tithi,
            "ends_ist": _format_ist(tithi_end_jd),
        },
        "dinnada_nakshatra": {
            "name": nak_name,
            "name_kn": nak_name_kn,
            "number": dinnada_nakshatra,
            "ends_ist": _format_ist(nak_end_jd),
        },
        "rahukala": rahukala,
        "yamaganda": yamaganda,
        "gulika": gulika,
        "sunrise": _format_ist(sunrise_jd),
        "sunset": _format_ist(sunset_jd),
        "moonrise": _format_ist(moonrise_jd) if moonrise_jd is not None else None,
        "moon_illumination": moon_illumination,
        "kshaya_tithi": kshaya_tithi,
        "kshaya_tithi_note": kshaya_tithi_note,
        "significance": significance,
        "rules_version": RULES_VERSION,
    }

    canonical = json.dumps(payload, sort_keys=True, ensure_ascii=False, separators=(",", ":"))
    payload["content_hash"] = hashlib.sha256(canonical.encode("utf-8")).hexdigest()
    return payload


def compute_calendar_range(
    start_date: datetime.date,
    end_date: datetime.date,
    location_id: str = "mysuru",
) -> dict[str, Any]:
    """Compute Panchangam days for [location_id] inclusively from start_date to end_date."""
    loc = LOCATIONS[location_id]
    geopos = (float(loc["lon"]), float(loc["lat"]), float(loc["alt"]))
    habba_table = load_habba_map()
    days: list[dict[str, Any]] = []
    cur = start_date
    while cur <= end_date:
        days.append(compute_panchangam(cur, geopos=geopos, habba_table=habba_table))
        cur += datetime.timedelta(days=1)
    return {
        "location": loc["name"],
        "location_id": location_id,
        "coordinates": {"lat": loc["lat"], "lon": loc["lon"], "alt_m": loc["alt"]},
        "rules_version": RULES_VERSION,
        "start_date": start_date.isoformat(),
        "end_date": end_date.isoformat(),
        "days": days,
    }


def main() -> None:
    """Print Panchangam JSON or export calendar bundles for supported locations."""
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")

    parser = argparse.ArgumentParser(description="Hindu Panchangam engine")
    parser.add_argument(
        "--location",
        default="mysuru",
        choices=sorted(LOCATIONS.keys()),
        help="Location key (default: mysuru)",
    )
    parser.add_argument("--start", help="Start date YYYY-MM-DD for range export")
    parser.add_argument("--end", help="End date YYYY-MM-DD for range export")
    parser.add_argument("--out", help="Output JSON path (defaults to stdout)")
    parser.add_argument(
        "--all-locations-dir",
        help="Export calendar_<id>.json for all supported locations into directory",
    )
    args = parser.parse_args()

    if args.all_locations_dir and args.start and args.end:
        out_dir = Path(args.all_locations_dir)
        out_dir.mkdir(parents=True, exist_ok=True)
        start_d = datetime.date.fromisoformat(args.start)
        end_d = datetime.date.fromisoformat(args.end)
        for loc_id in LOCATIONS:
            payload = compute_calendar_range(start_d, end_d, location_id=loc_id)
            out_path = out_dir / f"calendar_{loc_id}.json"
            out_path.write_text(
                json.dumps(payload, ensure_ascii=False, separators=(",", ":")) + "\n",
                encoding="utf-8",
            )
            print(f"Wrote {len(payload['days'])} days to {out_path}")
        return

    if args.start and args.end:
        payload = compute_calendar_range(
            datetime.date.fromisoformat(args.start),
            datetime.date.fromisoformat(args.end),
            location_id=args.location,
        )
        serialized = json.dumps(payload, ensure_ascii=False, separators=(",", ":"))
        if args.out:
            out_path = Path(args.out)
            out_path.parent.mkdir(parents=True, exist_ok=True)
            out_path.write_text(serialized + "\n", encoding="utf-8")
            print(f"Wrote {len(payload['days'])} days to {out_path}")
        else:
            print(json.dumps(payload, indent=2, ensure_ascii=False))
        return

    loc = LOCATIONS[args.location]
    geopos = (float(loc["lon"]), float(loc["lat"]), float(loc["alt"]))
    today_ist = datetime.datetime.now(IST).date()
    tomorrow_ist = today_ist + datetime.timedelta(days=1)

    output = {
        "location": loc["name"],
        "coordinates": {"lat": loc["lat"], "lon": loc["lon"], "alt_m": loc["alt"]},
        "today": compute_panchangam(today_ist, geopos=geopos),
        "tomorrow": compute_panchangam(tomorrow_ist, geopos=geopos),
    }
    print(json.dumps(output, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    main()
