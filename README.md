# Ciputra One — Prototype

Mobile prototype of a resident app for Ciputra townships (Citra Sentul Raya, CitraGrand Cibubur CBD, CitraLand Surabaya). Built with Flutter from a Figma design, focused on reference-grade motion and typography.

**Live demo:** https://daniasyrofi.github.io/ciputra-one/

Open the demo on a laptop and scan the floating QR (bottom right) to try it on your phone, where the haptics and motion are meant to be felt. Best experienced in Safari or Chrome on a phone-sized viewport.

## What's inside

- **Home** — unit access cards per township (swipeable when a household owns several units), quick actions, promos, and a category feed (Activity, Facilities, Events, Nearby, Offers) with real researched content per township
- **Facility booking flow** — shared-element (Hero morph) transition from card to detail, schedule and review steps, time-slot picking
- **Maintenance report flow** — category, details, review, and a staged status timeline
- **Bills, Inbox, Explore** — supporting tabs; Access button opens the active unit's QR

## Motion & type system

- `lib/motion.dart` — duration/curve/spring tokens, semantic haptics, `PressableScale` (universal tap feedback with spring release)
- `lib/widgets/staggered_reveal.dart` — `StaggeredReveal`, `EntranceChoreography` (delay-separated block entrances with blur materialize), `RouteEntranceReveal`
- `lib/widgets/hero_morph.dart` + `lib/widgets/morph_page_route.dart` — Hero flight with animated corner radius over a dissolve-blur page transition
- `lib/theme.dart` — HIG type ramp in SF Pro (Text/Display optical switch at 20pt), tabular figures for amounts, all-caps label token

## Run locally

```bash
flutter pub get
flutter run -d chrome            # or: flutter run -d web-server --web-port=8460
```

## Notes

This is a design prototype, not production software. Data is illustrative; brand names, logos, and photos belong to their respective owners. SF Pro is bundled (subset) for prototype purposes per Apple's platform licensing; swap the two family constants in `lib/theme.dart` back to Inter for any non-Apple production use.
