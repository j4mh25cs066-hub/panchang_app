"""Daily Mysuru Panchangam sync job and WhatsApp broadcaster."""

from __future__ import annotations

import datetime
import json
import logging
import os
from pathlib import Path
import sys
import tempfile
from typing import Any

# Allow running directly as `python jobs/daily_sync.py` from any working directory
REPO_ROOT = Path(__file__).resolve().parent.parent
if str(REPO_ROOT) not in sys.path:
    sys.path.insert(0, str(REPO_ROOT))

from engine.compute import (  # noqa: E402
    IST,
    MYSURU_ALT,
    MYSURU_LAT,
    MYSURU_LON,
    compute_panchangam,
)
from engine.rules import RULES_VERSION  # noqa: E402
from jobs.whatsapp_client import get_notification_client  # noqa: E402

DATA_PATH = REPO_ROOT / "data" / "mysuru_latest.json"
logger = logging.getLogger(__name__)


def _format_time_ist(iso_str: str, reference_date: datetime.date) -> str:
    """Format ISO-8601 IST timestamp into compact 12-hour time with date if next day."""
    dt = datetime.datetime.fromisoformat(iso_str).astimezone(IST)
    time_part = dt.strftime("%I:%M %p").lstrip("0")
    if dt.date() != reference_date:
        return f"{time_part} ({dt.strftime('%d %b')})"
    return time_part


def format_whatsapp_message(today_data: dict[str, Any]) -> str:
    """Format a clean, readable daily Mysuru Panchangam message for WhatsApp."""
    ref_date = datetime.date.fromisoformat(today_data["date"])
    date_label = ref_date.strftime("%a, %d %b %Y")

    tithi = today_data["dinnada_tithi"]
    nakshatra = today_data["dinnada_nakshatra"]
    rahukala = today_data["rahukala"]

    tithi_end = _format_time_ist(tithi["ends_ist"], ref_date)
    nak_end = _format_time_ist(nakshatra["ends_ist"], ref_date)
    rahu_start = _format_time_ist(rahukala["start"], ref_date)
    rahu_end = _format_time_ist(rahukala["end"], ref_date)
    sunrise = _format_time_ist(today_data["sunrise"], ref_date)
    sunset = _format_time_ist(today_data["sunset"], ref_date)

    lines = [
        "*Mysuru Panchangam*",
        f"Date: {date_label} ({today_data['vara']})",
        f"Maasa / Paksha: {today_data['maasa']} • {today_data['paksha']} Paksha",
        f"Tithi: {tithi['name']} ({tithi['name_kn']}) — ends {tithi_end}",
        f"Nakshatra: {nakshatra['name']} ({nakshatra['name_kn']}) — ends {nak_end}",
        f"Rahukala: {rahu_start} – {rahu_end}",
        f"Sunrise / Sunset: {sunrise} / {sunset}",
    ]

    significance = today_data.get("significance") or []
    if significance:
        lines.append(f"Highlights: {', '.join(significance)}")

    return "\n".join(lines)


def _load_existing_snapshot(path: Path) -> dict[str, Any]:
    """Load existing mysuru_latest.json if present and valid JSON."""
    if not path.exists():
        return {}
    raw = path.read_text(encoding="utf-8").strip()
    if not raw:
        return {}
    try:
        data = json.loads(raw)
        return data if isinstance(data, dict) else {}
    except json.JSONDecodeError:
        return {}


def _build_snapshot(
    today_hash: str,
    last_sent_hash: str | None,
    today_data: dict[str, Any],
    tomorrow_data: dict[str, Any],
) -> dict[str, Any]:
    """Build the canonical mysuru_latest.json snapshot payload."""
    return {
        "location": "Mysuru",
        "coordinates": {
            "lat": MYSURU_LAT,
            "lon": MYSURU_LON,
            "alt_m": MYSURU_ALT,
        },
        "generated_at_ist": datetime.datetime.now(IST).replace(microsecond=0).isoformat(),
        "rules_version": RULES_VERSION,
        "content_hash": today_hash,
        "last_sent_hash": last_sent_hash,
        "today": today_data,
        "tomorrow": tomorrow_data,
    }


def _write_snapshot(path: Path, payload: dict[str, Any]) -> None:
    """Persist Panchangam snapshot atomically to disk with flush/fsync."""
    path.parent.mkdir(parents=True, exist_ok=True)
    serialized = json.dumps(payload, indent=2, ensure_ascii=False) + "\n"
    fd, tmp_name = tempfile.mkstemp(
        dir=str(path.parent),
        prefix=f".{path.stem}_",
        suffix=".tmp",
    )
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as fh:
            fh.write(serialized)
            fh.flush()
            os.fsync(fh.fileno())
        os.replace(tmp_name, path)
    except BaseException:
        if os.path.exists(tmp_name):
            os.unlink(tmp_name)
        raise


def run_daily_sync(
    data_path: Path = DATA_PATH,
    target_date: datetime.date | None = None,
) -> dict[str, Any]:
    """Compute today & tomorrow Panchangam, update JSON, and send WhatsApp once per hash."""
    today_date = target_date or datetime.datetime.now(IST).date()
    tomorrow_date = today_date + datetime.timedelta(days=1)

    today_data = compute_panchangam(today_date)
    tomorrow_data = compute_panchangam(tomorrow_date)
    today_hash = today_data["content_hash"]

    today_tithi = today_data["dinnada_tithi"]["number"]
    tomorrow_tithi = tomorrow_data["dinnada_tithi"]["number"]
    if (tomorrow_tithi - today_tithi) > 1 or ((tomorrow_tithi - today_tithi) % 30) > 1:
        logger.warning(
            "Kshaya Tithi detected: %s Tithi %d -> %s Tithi %d%s",
            today_data["date"],
            today_tithi,
            tomorrow_data["date"],
            tomorrow_tithi,
            f" ({tomorrow_data['kshaya_tithi_note']})"
            if tomorrow_data.get("kshaya_tithi_note")
            else "",
        )

    existing = _load_existing_snapshot(data_path)
    existing_today_hash = existing.get("content_hash") or existing.get("today", {}).get(
        "content_hash"
    )
    existing_tomorrow_hash = existing.get("tomorrow", {}).get("content_hash")
    last_sent_hash = existing.get("last_sent_hash")

    data_changed = (
        existing_today_hash != today_hash
        or existing_tomorrow_hash != tomorrow_data["content_hash"]
    )

    message = format_whatsapp_message(today_data)
    sent_now = False
    send_status = "skipped_duplicate"

    if last_sent_hash == today_hash:
        print(f"Idempotency guard: content_hash {today_hash[:12]} already sent. Skipping notification.")
    else:
        dry_run = os.getenv("WHATSAPP_DRY_RUN", "").strip().lower() in ("1", "true", "yes")
        client, recipients, channel = get_notification_client()

        if dry_run:
            send_status = "dry_run"
            print(f"WHATSAPP_DRY_RUN enabled ({channel}). Message preview:\n" + message)
        elif client is None or not recipients:
            send_status = "skipped_unconfigured"
            req_vars = (
                "TWILIO_ACCOUNT_SID/TWILIO_AUTH_TOKEN/TWILIO_SMS_FROM and SMS_RECIPIENTS"
                if channel == "sms"
                else "WhatsApp provider and WHATSAPP_RECIPIENTS"
            )
            print(
                f"{req_vars} not configured; "
                "skipping notification without updating last_sent_hash."
            )
        else:
            try:
                results = client.send_broadcast(recipients=recipients, body=message)
            except Exception:
                # Never mark last_sent_hash on failed/non-2xx delivery; still persist data_changed.
                if data_changed or not data_path.exists():
                    _write_snapshot(
                        data_path,
                        _build_snapshot(today_hash, last_sent_hash, today_data, tomorrow_data),
                    )
                raise

            if not results or not all(200 <= r.get("status_code", 0) < 300 for r in results):
                raise RuntimeError("Notification delivery did not return 2xx for all recipients.")
            last_sent_hash = today_hash
            sent_now = True
            send_status = "sent"
            print(
                f"Sent {channel} Panchangam via {client.provider_name} "
                f"to {len(results)} recipient(s) (hash={today_hash[:12]})."
            )

    if data_changed or sent_now or not data_path.exists():
        snapshot = _build_snapshot(today_hash, last_sent_hash, today_data, tomorrow_data)
        _write_snapshot(data_path, snapshot)
        print(f"Updated {data_path} (content_hash={today_hash[:12]}).")
    else:
        print(f"No changes to {data_path} (content_hash={today_hash[:12]}).")

    return {
        "date": today_date.isoformat(),
        "content_hash": today_hash,
        "last_sent_hash": last_sent_hash,
        "data_changed": data_changed,
        "send_status": send_status,
        "message": message,
    }


def main() -> None:
    logging.basicConfig(level=logging.INFO, format="%(levelname)s: %(message)s")
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    run_daily_sync()


if __name__ == "__main__":
    main()
