# Nitya Panchang (Mysuru Panchangam)

Daily astronomical Hindu Panchangam (Amanta, Lahiri Ayanamsha) for Mysuru with scheduled WhatsApp/SMS alerts and an offline-first Flutter app for Nitya Parayana audio.

## 1. Run and Verify `engine/compute.py`

Install the Python dependencies and run the engine CLI from the repository root:

```bash
pip install -r engine/requirements.txt
python engine/compute.py
```

This prints today's and tomorrow's Mysuru Panchangam JSON (`lat=12.2958, lon=76.6394, alt=770m`, IST) including `dinnada_tithi`, `dinnada_nakshatra`, `rahukala`, `yamaganda`, `gulika`, `sunrise`, `sunset`, `moonrise`, `kshaya_tithi`, `significance`, `rules_version`, and SHA-256 `content_hash`.

Preview the daily sync and formatted message without sending:

```bash
WHATSAPP_DRY_RUN=true python jobs/daily_sync.py
```

## 2. GitHub Secrets for `daily_panchang.yml`

[`.github/workflows/daily_panchang.yml`](.github/workflows/daily_panchang.yml) runs daily at `0 23 * * *` UTC (`04:30 AM IST`) and supports manual `workflow_dispatch`. Add these repository secrets under **Settings → Secrets and variables → Actions**:

- **`NOTIFICATION_CHANNEL`**: `whatsapp` (default) or `sms`
- **`WHATSAPP_PROVIDER`**: `twilio`, `callmebot`, or `meta`
- **`WHATSAPP_RECIPIENTS`**: Comma-separated WhatsApp numbers (e.g., `+9198xxxxxxxx,+9199xxxxxxxx`)

Provider secrets:

- **Twilio WhatsApp Sandbox (`twilio`)**: `TWILIO_ACCOUNT_SID`, `TWILIO_AUTH_TOKEN`, `TWILIO_WHATSAPP_FROM` (optional; defaults to `whatsapp:+14155238886`)
- **Twilio SMS fallback (`NOTIFICATION_CHANNEL=sms`)**: `TWILIO_ACCOUNT_SID`, `TWILIO_AUTH_TOKEN`, `TWILIO_SMS_FROM` (E.164 sender), `SMS_RECIPIENTS` (comma-separated E.164 numbers)
- **CallMeBot (`callmebot`)**: `CALLMEBOT_API_KEY` (or `phone:apikey` entries in `WHATSAPP_RECIPIENTS`)
- **Meta WhatsApp Cloud API (`meta`)**: `WHATSAPP_CLOUD_ACCESS_TOKEN`, `WHATSAPP_PHONE_NUMBER_ID`

## 3. Add Compressed MP3s to `mobile/assets/audio/`

Place mono or stereo MP3 files (recommended **64–96 kbps**, 44.1 kHz) into `mobile/assets/audio/` with these filenames:

- `mobile/assets/audio/suprabhatam.mp3`
- `mobile/assets/audio/hanuman_chalisa.mp3`
- `mobile/assets/audio/vishnu_sahasranama.mp3`
- `mobile/assets/audio/lingashtakam.mp3`

Example `ffmpeg` compression (64 kbps mono):

```bash
ffmpeg -i input.wav -ac 1 -ar 44100 -b:a 64k mobile/assets/audio/suprabhatam.mp3
```

## 4. Edit `engine/habba_map.json`

Karnataka Habbas live in [`engine/habba_map.json`](engine/habba_map.json) under `"habbas"`. Each entry is keyed by `(maasa, paksha, tithi, window)`:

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

- **`maasa`**: Amanta month (`Chaitra` .. `Phalguna`)
- **`paksha`**: `"Shukla"` or `"Krishna"`
- **`tithi`**: `1`–`15` within the Paksha (`15` = Hunnime / Amavase)
- **`window`**: `"sunrise"`, `"arunodaya"`, `"madhyahna"`, `"aparanha"`, `"pradosha"`, `"nishita"`, or `"moonrise"`

## 5. Build the Sideloadable Android APK

Point `defaultRemoteUrl` in [`mobile/lib/services/panchang_service.dart`](mobile/lib/services/panchang_service.dart) to your repository's raw `data/mysuru_latest.json` URL, then build the release APK:

```bash
cd mobile && flutter build apk --release
```

The APK is written to `mobile/build/app/outputs/flutter-apk/app-release.apk`.
