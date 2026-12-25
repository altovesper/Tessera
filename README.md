# Tessera

Face-verified staff attendance for companies with many work sites. Employees check in from their phone with their face and location; HR and supervisors manage everything from a web console. Every attempt produces a readable verification receipt that shows what was checked, the scores, and why it was accepted or rejected. Face photos are never stored, only numeric templates.

**Status:** web demo. The employee app, the HR console and `/demo` run in the browser on fixed sample data. The camera is simulated; the decisions are made by the real verification engine. Names of companies and people in the demo data are fictional.

## Surfaces

| Surface | Who | Built with |
|---|---|---|
| Web console | HR, supervisors, admins | Flutter web |
| Employee app | Employees (Android, iOS, and `/m` in the browser) | Flutter |
| `/demo` | Visitors; opens the phone app on phones, and a phone beside the console on desktop | Flutter web |
| Kiosk, landing | Planned | Flutter, static HTML |

## What works today

- `packages/core`: the verification engine in pure Dart. It runs GPS accuracy, mock location, geofence (circle and polygon), device integrity, active liveness, passive liveness and face match in order, explains each result in one sentence, and sends grey-zone matches to review. It also covers shift status across midnight and a threshold impact preview.
- `packages/data`: 64 employees, 4 sites and a month of history from a fixed seed, plus the store that both surfaces share.
- `apps/tessera`: one Flutter app.
  - Employee: check in, see the receipt with all seven checks, retry or request a correction, browse history, delete the face template.
  - Console: a live mosaic of the workforce, people, geofence editing on a map, corrections, monthly recap with CSV export, face threshold with an impact preview, audit trail, and a guide.
  - Six demo scenarios: the right person, a replayed video, someone else, outside the fence, weak GPS, and a borderline score.

Not there yet: real camera and on-device face models, storage between visits, check-out in the demo, leave requests, schedules, kiosk, landing, and server. Mock location cannot be detected reliably in a browser.

## Run it

Requires Flutter 3.50 or newer.

```
flutter pub get
cd apps/tessera
flutter build web --no-web-resources-cdn
dart run tool/serve.dart
```

Then open http://localhost:8801/demo. The map tiles come from OpenStreetMap and need a connection.

## Tests

```
(cd packages/core && dart test)
(cd packages/data && dart test)
(cd apps/tessera && flutter test)
```

The app tests render every console section at five widths from 390 to 1920 px, where an overflow fails the test, and walk through the check-in, rejection, correction and template deletion flows.

## Stack

In use: Flutter 3.50 and Dart 3.14, material_ui, go_router, flutter_map with OpenStreetMap, and Lucide icons. Planned: Drift for storage and on-device computer vision with YuNet, SFace and MiniFASNet. Versions and reasons are in `AGENTS.md`.

## Documents

| File | Contents |
|---|---|
| `docs/RISET_PASAR.md` | Competitors and feature matrix |
| `docs/RISET_TEKNIS.md` | Platform, model licences and the vision pipeline |
| `docs/FONDASI.md` | Positioning, personas, surfaces, flows |
| `docs/ERD.md` | Data model and integrity rules |
| `docs/brand/ARAH.md` | Visual direction and logo draft |

Built by SCRIPTA Team.
