---
name: "Tadapatra Panchangam"
description: "Warm, morning-sunlight editorial design system inspired by palm-leaf manuscripts and sandalwood for daily Panchangam and devotional audio."
---

## Overview

Tadapatra Panchangam is a bright, daylight-first design system for Kannada- and English-speaking families in Karnataka. Modeled after palm-leaf manuscripts (*Tadapatra*) and sandalwood, it uses large type, high-contrast espresso ink on ivory parchment, and white cards with 1px sandalwood borders.

Surfaces stay flat with hairline dividers, saffron highlights, kumkum alert accents, and marigold audio controls. Dark mode, neon hues, glassmorphism, and heavy drop shadows are excluded.

## Colors

The palette pairs warm ivory parchment (`#FCF8F0`) and crisp white cards (`#FFFFFF`) with deep espresso ink (`#2E1F14`) for maximum legibility. Warm saffron (`#C05621`) anchors primary accents and active states, deep kumkum (`#9B2C2C`) marks Vrata and Rahukala windows, and marigold gold (`#D97706`) highlights one-tap devotional audio controls.

- **Background & Surface:** Warm ivory cream (`#FCF8F0`) grounds the canvas; crisp white (`#FFFFFF`) cards with 1px sandalwood borders (`#E8DCC8`) create gentle separation without shadows.
- **Ink:** Deep espresso (`#2E1F14`) for primary headings, Tithi, and track titles; muted warm brown (`#6B584A`) for secondary labels, timestamps, and Kannada subtitles.
- **Accents:** Warm saffron (`#C05621`) with soft saffron tint (`#FFEDE7`), deep kumkum (`#9B2C2C`) with soft kumkum tint (`#FFEDEB`), and marigold gold (`#D97706`) paired with deep espresso (`#2E1F14`) for high-contrast play icons.

```yaml
colors:
  background: "#FCF8F0"
  on-background: "#2E1F14"
  surface: "#FFFFFF"
  on-surface: "#2E1F14"
  on-surface-muted: "#6B584A"
  surface-warm: "#F7EFE1"
  sandalwood: "#E8DCC8"
  saffron: "#C05621"
  on-saffron: "#FFFFFF"
  saffron-tint: "#FFEDE7"
  on-saffron-tint: "#581E00"
  kumkum: "#9B2C2C"
  on-kumkum: "#FFFFFF"
  kumkum-tint: "#FFEDEB"
  on-kumkum-tint: "#67020C"
  marigold: "#D97706"
  on-marigold: "#2E1F14"
  marigold-tint: "#FFEDE3"
```

## Typography

**Libre Baskerville** brings classical manuscript authority to Tithi names and sacred titles. **PT Sans** provides open, mom-friendly legibility for daily schedules, Kannada-paired labels, and audio controls. **PT Mono** handles tabular sunrise/sunset and Rahukala time figures cleanly.

```yaml
typography:
  display-lg:
    fontFamily: "Libre Baskerville"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 44px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Libre Baskerville"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Libre Baskerville"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 32px
    letterSpacing: -0.2px
  headline-md:
    fontFamily: "Libre Baskerville"
    fontSize: 20px
    fontWeight: 700
    lineHeight: 28px
    letterSpacing: 0px
  title-lg:
    fontFamily: "PT Sans"
    fontSize: 18px
    fontWeight: 700
    lineHeight: 24px
    letterSpacing: 0px
  title-md:
    fontFamily: "PT Sans"
    fontSize: 16px
    fontWeight: 700
    lineHeight: 22px
    letterSpacing: 0px
  body-lg:
    fontFamily: "PT Sans"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "PT Sans"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  label-lg:
    fontFamily: "PT Sans"
    fontSize: 14px
    fontWeight: 700
    lineHeight: 18px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "PT Sans"
    fontSize: 12px
    fontWeight: 700
    lineHeight: 16px
    letterSpacing: 0.2px
  label-sm:
    fontFamily: "PT Sans"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 14px
    letterSpacing: 0.2px
  mono-md:
    fontFamily: "PT Mono"
    fontSize: 13px
    fontWeight: 400
    lineHeight: 18px
    letterSpacing: 0px
```

## Layout & Spacing

Mobile-first single-column layout (`390px` target viewport) with `16px` outer page margins and `16px` vertical section spacing. Built on a `4px` base grid so card padding (`16px`–`20px`), grid gaps (`12px`), and divider spacing (`12px`) line up cleanly. Touch targets for audio play buttons, language toggles, and city chips are at least `44px × 44px`.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 20px
  section: 24px
  page-margin: 16px
```

## Elevation & Depth

Flat paper hierarchy with no drop shadows or dark-mode surfaces. Contrast comes from `#FFFFFF` cards over `#FCF8F0` ivory parchment with `1px` sandalwood borders (`#E8DCC8`). Internal card sections use `1px` dividers instead of nested boxes, and the sticky bottom mini-player uses a `1px` top border.

## Shapes

Soft, approachable `16px` rounded corners on primary Panchangam cards and Nitya Parayana audio tiles. Pills, language toggles, significance badges, and circular play/pause buttons use `9999px` (`full`) rounding. Inner timeline segments (such as the 8-segment Rahukala bar) use subtle `4px` (`sm`) rounding.

```yaml
rounded:
  sm: 4px
  DEFAULT: 8px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Motion stays subtle and fast. Button presses and play/pause transitions run in `150ms` with `ease-out` curves. Language toggles and track highlights transition color and opacity without bounce or layout shift.

```yaml
motion:
  state-change:
    duration: 150ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 240ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
```

## Voice & Content Strategy

- **Tone of voice:** Clear and direct, like a morning almanac on the kitchen table. Avoids technical jargon and hype.
- **Bilingual clarity:** Devotional titles pair English transliteration with Kannada script (e.g., *Venkatesha Suprabhatam* / *ವೆಂಕಟೇಶ ಸುಪ್ರಭಾತಂ*) for easy reading across generations.
- **Time & Panchangam formatting:** Use clear 12-hour clock format with `AM`/`PM` (e.g., `ends 6:42 PM`, `06:41 AM`) and `tabular-nums` for alignment.
- **Do's and Don'ts:**
  - **Do** use warm ivory cream (`#FCF8F0`), crisp white (`#FFFFFF`), 1px sandalwood borders (`#E8DCC8`), and generous font sizes.
  - **Don't** use dark mode, neon reds/yellows, heavy drop shadows, backdrop blur, or dense clutter.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
