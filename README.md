# Tessera

Face-verified staff attendance for companies with many work sites. Employees check in from their phone with their face and location; HR and supervisors manage everything from a web console. Every attempt produces a readable verification receipt that shows what was checked, the scores, and why it was accepted or rejected. Face photos are never stored, only numeric templates.

**Status:** foundation stage. The research, data model and verification engine are in place; the Flutter apps are next. Names of companies and people in the demo data are fictional.

## Surfaces

| Surface | Who | Built with |
|---|---|---|
| Web console | HR, supervisors, admins | Flutter web |
| Employee app | Employees (Android, iOS, and `/m` in the browser) | Flutter |
| Kiosk | Shared tablet at the entrance | Flutter |
| Landing and `/demo` | Visitors; `/demo` opens the phone app on phones and the console with a phone beside it on desktop | Static HTML + Flutter web |

## What works today

- `packages/core`: the verification engine in pure Dart. It runs GPS accuracy, mock location, geofence (circle and polygon), device integrity, active liveness, passive liveness and face match in order, explains each result in one sentence, and sends grey-zone matches to review. It also covers shift status across midnight and a threshold impact preview. 20 tests.

```
cd packages/core
dart test
```

## Planned stack

Flutter 3.50 and Dart 3.14, go_router, Riverpod, Drift (SQLite WASM in the browser, native on phones), and on-device computer vision with YuNet, SFace and MiniFASNet. Full table with versions and reasons in `AGENTS.md`.

## Documents

| File | Contents |
|---|---|
| `docs/RISET_PASAR.md` | Competitors and feature matrix |
| `docs/RISET_TEKNIS.md` | Platform, model licences and the vision pipeline |
| `docs/FONDASI.md` | Positioning, personas, surfaces, flows |
| `docs/ERD.md` | Data model and integrity rules |
| `docs/brand/ARAH.md` | Visual direction and logo draft |

Built by SCRIPTA Team.
