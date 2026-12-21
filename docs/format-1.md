# Theme pack format 1

Frozen 2026-12-08. A copy, for authors, of the reference kept with OpenDash's code.

OpenDash's code is the authority (`lib/theme_pack/pack_format.dart`, `pack_bindings.dart`, `pack_scenes.dart`, `core_data.dart` in the OpenDash repository); every name it accepts is pinned by its tests, so a change to any of them is a deliberate format change, and format 1 packs keep reading the same. Where this page and the code disagree, the code wins: [reference.md](reference.md) is generated from that code and lists every key, binding, control and limit, and the gallery's check (CONTRIBUTING.md) knows for sure. To make a theme step by step, read [make-a-theme.md](make-a-theme.md).

## File

One UTF-8 JSON object, at most 4 MB, nesting at most 13 deep. Unknown key, kind, binding or control: the whole pack is refused ("needs a newer OpenDash"). `format` above 1: refused the same way.

Top level: `format` (1), `id` (`[a-z][a-z0-9-]{2,23}`; a built-in theme's id only for a pack bundled in the APK), `version` (int ≥ 1), `name` (≤ 24), `blurb` (≤ 80), `credits {author, license, note?, thirdParty?[≤16 {what, author, license, url?}]}`, `minOpenDash?`, `appearance` (`dark` | `light` | `both`, must match the palettes), `family? {id, name, blurb?}`, `baseable?`, `ownPicture?`, `palettes` (1–8), `assets?` (≤ 8: JPEG/PNG/WebP, ≤ 1280x768), `background` or `backgrounds` (≤ 8 `{id, name, color|gradient|image, palette?}` or `{dark, light}`; see Picture sets), `host?`, `dash` (`{base}` or `{elements}`), `charging?` (elements), `lock? {background?, elements}`, `preview?`.

Palette: `{id, light, colors{ink, inkLift, bone, ash, slate, eco, normal, sport, hyper, charging, parked, critical, warning, brand?, diy?}, extras?{≤8 name: #RRGGBB}}`.

## Host

`statusStrip` (top|bottom), `quickControls` (rightEdge|topPull|topRightPull), `appsEntry` [swipeUp, clusterKey], `telltales` (belowStatus|inStatus|statusLeft), `nav` (bar|cluster), `shade {radius, fontFamily, accent}`, `settingsKey`, `strip {slots {leading, centre}, clear, onCharging}`, `lock {layout (side|centre), palette (an id, or {dark, light}: one for each appearance of the dash, in OpenDash after 0.6.0-beta.21), keyShape (round|square), slantedSlots, fontFamily, accent, buttonRadius, filledButtons, upperCase, emergencyHeight 56–112}`, `settings {fontFamily, upperCase, accent, header, radius, slanted, filled}`, `chrome {fontFamily, upperCase}`, `volume {at [x,y], fontFamily, accent, onCharging}` (the meter), `badge {top 72–728, onCharging}`, `noticeAt [x,y]`. Roles in host choices are palette roles, never warning/critical. Where the lock's keys stand (`keypadCentreX`, `faceLeft`) is not in format 1.

## Elements

Every element: `kind`, `rect [x,y,w,h]`, `when?`, `entrance?` (none|fade|sweep). `when`: parked, riding, navActive, navIdle, mediaHasTrack, charging, mode:ECO|NORMAL|SPORT|HYPER|DIY.

| kind | keys |
|---|---|
| readout | bind, size, family, weight, color, align, tabular, spacing (−10..20), lineHeight (0.8..2), upperCase |
| label | text (≤12, no digits), size, family, weight, color, align, spacing, lineHeight |
| arc | bind, track, fill, fillByLevel, thickness, start, sweep, zones |
| bar | bind, track, fill, fillByLevel, thickness, axis, zones |
| segments | bind, track, fill, fillByLevel, thickness, axis, count, zones, gap (0..40), lean (0..0.45) |
| path | bind, track, fill, fillByLevel, thickness, points (2..32, inside the rect), zones |
| shape | shape (rect|rrect|circle|line|poly), fill, stroke, strokeWidth, radius, points |
| image | asset, fit (cover|contain|fill), opacity |
| control | name, style, child, childOpen (modeBadge), figure, reset (trip) |
| pages | id, children (≤4 element lists), dot {active, idle} |
| art | name (pulse|ember|blades|ribbon|terrain), colors |

`zones`: ≤ 4 `{from 0..1, fill}`, rising; the fill of the gauge's place, never of its value; not with `fillByLevel`. Control `style`: fill, foreground, border, radius, fontFamily, labelSize, upperCase, onGround, `primary {fill, foreground, border, radius}` (mediaTransport only), `rowShape` (rounded|slanted; modePicker only). Controls: modeBadge, modePicker, trip, temps, appsKey, settingsKey, trunkKey, shortcutKey, mediaTransport, navClose, turnArrow, volumeKey, chargeLimitKey. Families: Archivo, Barlow Condensed, Chakra Petch. Bindings: the names in `pack_bindings.dart` (pinned), listed with their faces and widest readings in [reference.md](reference.md#bindings).

## Rules the check settles

- The mode picker is held apart from nothing it opens over (it shows only while the rider opened it from the badge); it keeps its touch floor and stays clear of core's layers.
- A path gauge is held apart by its line (half its thickness either side), not its rect, as an arc is by its ring.
- Letter spacing and line height are measured with the text.

## Picture sets

A pack may offer up to 8 `backgrounds`, each a picture with its own palettes: `palette` is `{dark, light}` (a light palette for `light`, a dark one for `dark`) or one id. One id is all a one-sided pack can say; in a pack with both sides it is a picture that is the same day and night (a night sky stays dark by day): auto theme does not switch it, and Light or Dark is refused where the picture has no such side. Name a palette on every background or on none. The rider picks a picture in Settings and its palettes come with it; the theme starts on the first background's. A picture is drawn, and judged, only under the palettes it is paired with. Up to 8 pictures and 4 MB in all.

With no `lock.background`, the lock screen shows the picture the rider picked: under the palette on screen, the chosen picture if it is paired with it, else the first that is, else the ink. The lock's palette is the picture's own for the appearance, or `host.lock.palette` when the pack sets one (a layout pack only); every picture is then judged on the lock layout under exactly the palettes it can appear under there, as strictly as on the dash. A pack with its own `lock.background` keeps it whatever the rider picks. A rider's own lock picture, where `ownPicture` allows it, still wins.

One id in a pack with both sides is in OpenDash after 0.6.0-beta.38 (build 59989). `backgrounds[].palette` is in OpenDash after 0.6.0-beta.21, and the lock following the picture comes with it: an older OpenDash refuses the pack as needing a newer one. Set `minOpenDash` to the build of the first release that has them so the gallery does not offer the pack to older ones.

## Caps

80 elements and 16 labels per face, 8 per strip slot, 4 pages, 32 points, 8 pictures, 8 palettes, 8 extras, 8 backgrounds.
