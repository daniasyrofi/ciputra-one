# CLAUDE.md

Flutter prototype of the Ciputra One resident app. See [README.md](README.md)
for structure and run commands.

## Non-negotiable references

- **[docs/typography.md](docs/typography.md)** — read BEFORE building or
  changing any UI, and before generating screens from a layout image. All text
  must use `AppText` tokens from `lib/theme.dart`; readability floors and the
  token-mapping checklist live in that doc.

## Commands

```bash
flutter pub get
flutter analyze lib/            # static check, run after edits
flutter run -d web-server --web-port=8460   # dev server (no hot reload from CLI harness; restart to pick up changes)
flutter build web --release --base-href=/app/ --pwa-strategy=none --dart-define=HIDE_DEV_QR=true   # demo build for ciputra-mobile-demo repo
```

## Conventions

- Design tokens: colors/spacing/radius/shadows/type all in `lib/theme.dart`;
  motion (durations, curves, haptics) in `lib/motion.dart`. No magic numbers
  in widgets.
- Facility metadata (booking detail content) derives from facility name in
  `_metaFor()` in `lib/screens/booking_flow.dart`; richer per-facility fields
  (rules, rating, reviews, busyLevels) are nullable — sections hide when null.
- Dialogs opened with `showGeneralDialog` must wrap content in
  `Material(type: MaterialType.transparency)` — RawDialogRoute provides no
  Material ancestor, and Text without one renders debug yellow underlines.
