# Nitya Panchang (ಸನಾತನ ಪಂಚಾಂಗ)

An offline-first Hindu Panchangam (Amanta, Lahiri Ayanamsha) companion built with a **Python Swiss Ephemeris engine** and a **bilingual Kannada/English Flutter app** featuring 365-day offline calendars for 8 Indian cities, bundled Nitya Parayana stotra audio, automated daily GitHub Actions sync, and optional WhatsApp/SMS alerts.

---

## Features

- **Astronomical Engine (`engine/`)**: Powered by `pyswisseph` using sidereal Lahiri (Chitrapaksha) Ayanamsha and topocentric calculations for sunrise, sunset, moonrise, moon illumination, Amanta Maasa (including Adhika Maasa), Udaya Tithi, Nakshatra, Vara, daytime Muhurtas (Rahukala, Yamaganda, Gulika), and Kshaya Tithi detection.
- **Vrata & Karnataka Habba Rules (`engine/rules.py`, `engine/habba_map.json`)**: Computes Arunodaya / Dashami-Viddha Ekadashi, Sankashti & Angaraki Sankashti Chaturthi, Pradosha, Hunnime, Amavase, and Karnataka Habbas (Ugadi, Sri Rama Navami, Akshaya Tritiya, Nagara Panchami, Sri Krishna Janmashtami, Ganesha Chaturthi, Vijayadashami, Naraka Chaturdashi, Deepavali Lakshmi Puja, Balipadyami, and Maha Shivaratri).
- **Offline-First Flutter App (`mobile/`)**:
  - **Kannada & English** instant language toggle.
  - **8 Indian Cities** with pre-computed 365-day offline calendar bundles (`2026-10-01` to `2027-09-30`): Mysuru, Bengaluru, Mangaluru, Udupi, Hubballi, Shivamogga, Mumbai, and New Delhi.
  - **4 Tabs**:
    1. **Home (`DashboardScreen`)** — Today's Panchangam hero card, Rahukala/Yamaganda/Gulika timings, location picker, quick Vrata filters, and recommended Stotras.
    2. **Calendar (`DinaVarshikaScreen`)** — Monthly Panchangam wall-sheet grid with moon phase indicators and day detail drill-down.
    3. **Stotras (`SongsScreen`)** — Offline Nitya Parayana audio player with 7 bundled MP3s (`suprabhatam.mp3`, `hanuman_chalisa.mp3`, `vishnu_sahasranama.mp3`, `venkatesha_stotram.mp3`, `bhaja_govindam.mp3`, `lalita_sahasranama.mp3`, `kanakadhara_stotram.mp3`) and a persistent mini-player.
    4. **Special (`SpecialDaysScreen`)** — Filterable list of Ekadashi, Hunnime, Amavasya, Sankashti, Pradosha, and Habba dates.
  - **Background Remote Sync**: Fetches [`data/mysuru_latest.json`](data/mysuru_latest.json) with SHA-256 `content_hash` deduplication and local `SharedPreferences` caching.
- **Automated Daily Sync (`jobs/`, `.github/workflows/daily_panchang.yml`)**: Runs daily at `0 19 * * *` UTC (`12:30 AM IST`) and on manual `workflow_dispatch` to refresh `data/mysuru_latest.json`. Supports optional WhatsApp (Twilio, CallMeBot, Meta Cloud API) and Twilio SMS delivery with idempotent `last_sent_hash` tracking.

---

## Repository Structure

```text
panchang_app/
├── .github/workflows/
│   └── daily_panchang.yml      # Daily 12:30 AM IST sync workflow (dry-run notifications)
├── data/
│   └── mysuru_latest.json      # Latest Mysuru today/tomorrow Panchangam snapshot
├── engine/
│   ├── compute.py              # pyswisseph Panchangam & multi-city calendar generator
│   ├── habba_map.json          # Karnataka Habba definitions
│   ├── requirements.txt        # Python dependencies (pyswisseph, pytz, requests)
│   └── rules.py                # Ekadashi, Sankashti, Pradosha & Habba window rules
├── jobs/
│   ├── daily_sync.py           # Snapshot updater & idempotent alert broadcaster
│   └── whatsapp_client.py      # Twilio (WhatsApp/SMS), CallMeBot & Meta Cloud clients
└── mobile/
    ├── assets/audio/           # 7 bundled devotional stotra MP3s
    ├── assets/data/            # fallback_mysuru.json + 8 city calendar_*.json bundles
    ├── lib/                    # Flutter app source (models, screens, services, widgets)
    └── test/                   # Flutter widget & service tests
```

---

## Quick Start

### 1. Python Panchangam Engine

Install dependencies and run the CLI from the repository root:

```bash
pip install -r engine/requirements.txt
python engine/compute.py
```

Useful CLI options:

```bash
# Compute today & tomorrow for another supported city
python engine/compute.py --location bengaluru

# Regenerate all 8 offline city calendar bundles (12 months)
python engine/compute.py --start 2026-10-01 --end 2027-09-30 --all-locations-dir mobile/assets/data

# Preview daily sync and formatted WhatsApp message without sending
WHATSAPP_DRY_RUN=true python jobs/daily_sync.py
```

### 2. Flutter Mobile App

```bash
cd mobile
flutter pub get
flutter test
flutter run
```

Build a release Android APK:

```bash
cd mobile
flutter build apk --release
```

Output path: `mobile/build/app/outputs/flutter-apk/app-release.apk`.

---

## Customizing Habbas (`engine/habba_map.json`)

Festivals in [`engine/habba_map.json`](engine/habba_map.json) are defined under `"habbas"` and matched by `(maasa, paksha, tithi, window)`:

```json
{
  "maasa": "Bhadrapada",
  "paksha": "Shukla",
  "tithi": 4,
  "window": "madhyahna",
  "name": "Ganesha Chaturthi",
  "name_kn": "ಗಣೇಶ ಚತುರ್ಥಿ"
}
```

- **`maasa`**: Amanta month (`Chaitra` through `Phalguna`)
- **`paksha`**: `"Shukla"` or `"Krishna"`
- **`tithi`**: `1`–`15` within the Paksha (`15` = Hunnime / Amavase)
- **`window`**: `"sunrise"`, `"arunodaya"`, `"madhyahna"`, `"aparanha"`, `"pradosha"`, `"nishita"`, or `"moonrise"`

---

## Optional: Enabling Live WhatsApp / SMS Alerts

By default, [`.github/workflows/daily_panchang.yml`](.github/workflows/daily_panchang.yml) runs with `WHATSAPP_DRY_RUN: "true"` so `data/mysuru_latest.json` stays updated without requiring messaging credentials.

To enable live daily alerts, remove `WHATSAPP_DRY_RUN: "true"` from the workflow and add repository secrets under **Settings → Secrets and variables → Actions**:

- **`NOTIFICATION_CHANNEL`**: `whatsapp` (default) or `sms`
- **`WHATSAPP_PROVIDER`**: `twilio`, `callmebot`, or `meta`
- **`WHATSAPP_RECIPIENTS`**: Comma-separated WhatsApp numbers (e.g., `+9198xxxxxxxx,+9199xxxxxxxx`)

Provider-specific secrets:

- **Twilio WhatsApp (`twilio`)**: `TWILIO_ACCOUNT_SID`, `TWILIO_AUTH_TOKEN`, and optional `TWILIO_WHATSAPP_FROM` (defaults to `whatsapp:+14155238886`)
- **Twilio SMS (`NOTIFICATION_CHANNEL=sms`)**: `TWILIO_ACCOUNT_SID`, `TWILIO_AUTH_TOKEN`, `TWILIO_SMS_FROM`, `SMS_RECIPIENTS`
- **CallMeBot (`callmebot`)**: `CALLMEBOT_API_KEY` (or `phone:apikey` entries in `WHATSAPP_RECIPIENTS`)
- **Meta WhatsApp Cloud API (`meta`)**: `WHATSAPP_CLOUD_ACCESS_TOKEN`, `WHATSAPP_PHONE_NUMBER_ID`
