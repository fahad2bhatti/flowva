# Flowva Redesign — "Atoms" Style Guide (adapted for Flowva)

Reference: Atoms iOS (Atomic Habits app) screens shared by Fahad on 2026-12-05 via Mobbin video.
Goal: Flowva ki apni identity (groups, tasks, chat, AI) — lekin visual language Atoms jaisi:
soft, warm, premium, calm. Copy nahi, adaptation.

## Design language (Atoms se liya gaya)

- **Warm cream canvas** — pages halki cream par, cards safed. Koi thanda blue/grey nahi.
- **Serif display type** — bari headlines serif mein (jaise Atoms ka "Take a deep breath"),
  chhoti labels uppercase sans, body saaf sans.
- **Pebble shapes** — cards boht zyada rounded (28–40px), organic feel. Buttons full pill.
- **Orange gradient accent** — peela-narangi → narangi gradient (progress rings, streak bolt,
  hero blobs, primary highlights). Primary action button = charcoal-black pill, white text.
- **Dark charcoal sections** — kuch khaas cards dark (#211D19) cream par contrast ke liye
  (jaise Atoms ka habit-completed aur accountability card).
- **Floating pill bottom nav** — safed floating pill, selected item black pill mein icon+label.
- **Motion** — soft fade + halka slide-up entrance, press par halki scale, progress ring /
  gradient fill animations, lambi smooth transitions (300–450ms, easeOut).

## Flowva tokens (lib/core/constants/app_colors.dart)

| Token | Value | Use |
|---|---|---|
| background | #FBF6EE | page canvas (cream) |
| surface | #FFFFFF | cards / sheets |
| card | #FFFFFF | card bg |
| cardAlt | #FFF3E0 | soft peach tint sections |
| border | #EFE4D3 | warm hairlines |
| accent | #FF7A1A | primary orange |
| accentLight | #FFB03A | gradient start (amber) |
| accentSoft | #FFE7C7 | tinted chips / icon tiles |
| ink | #211D19 | dark sections, primary buttons |
| textPrimary | #211D19 | headings/body |
| textSecondary | #7C7267 | warm grey |
| textMuted | #BCAE9D | hints |
| success | #3E9B4F | done / toggles |
| warning | #E8A13A | medium priority |
| error | #E4573D | errors / high priority |

Gradient: `AppColors.accentGradient` = LinearGradient(topLeft→bottomRight, [accentLight, accent]).

## Typography (lib/core/theme/app_text_styles.dart)

- `AppTextStyles.display` — serif, 32–40, w600, ink. Hero statements ke liye.
- `AppTextStyles.headline` — serif, 24–28.
- `AppTextStyles.title` — sans 16–18 w600.
- `AppTextStyles.label` — sans 11, uppercase, letterSpacing 1.2, textSecondary.
- Body styles sans (Inter) 14–15.

Serif family: `'serif'` (Android par Noto Serif) — koi font file bundle nahi, taake patch halka rahe.

## Screen mapping (Atoms element → Flowva screen)

- Splash: cream par serif "Flowva." logo + tagline, orange pebble blob animation.
- Auth: serif welcome headline, white rounded (18) inputs, black pill button, soft shadows.
- Home: serif greeting hero ("Good Morning, Fahad" serif mein), week strip jaisi stats row,
  group cards = white pebble cards (radius 28) with soft shadows, AI banner = orange gradient pebble,
  floating pill nav, gradient circular FAB.
- Tasks: task cards white pebble (28), status/priority soft tinted chips, progress ring on header.
- Dashboard: bade serif numbers, orange charts, heatmap-style activity grid (Atoms repetitions jaisa).
- Feed: post cards white pebble (28), reaction pills soft.
- Chat/DM: meri bubbles = ink charcoal (ya orange gradient halka), dusre ki = white; rounded 22.
- Profile: serif naam, stats pebble cards, milestones jaisi badges.
- AI Assistant: suggestion cards pebble, standup card dark ink section.

## Rules

- Saari screens AppColors tokens use karein — hardcoded dark hex (0xFF0A0A0F, 0xFF12121E waghera) khatam.
- Radius: cards 24–28, pebble/hero 36+, buttons full pill, inputs 16–18.
- Shadows: boht soft warm shadow (ink 6–8% alpha, blur 20, offset y 8) — hard borders kam.
- Entrance animations: flutter_animate (pubspec mein mojood) — fadeIn + slideY(begin: 0.08) 350–450ms, lists mein halka stagger.
- Functionality bilkul same — sirf visual layer badlegi. Koi Firestore field, route ya controller logic change nahi.
