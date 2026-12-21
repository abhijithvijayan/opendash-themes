# Theme pack reference

<!-- Written by `dart run bin/gallery.dart reference` (tool/) from OpenDash's lib/theme_pack. Do not edit by hand. -->

Everything a format 1 pack can say, as the OpenDash that the gallery's check runs accepts it. This page is generated from OpenDash's code, and the gallery's CI fails when the two differ, so it cannot drift. To learn how to make a theme, read [make-a-theme.md](make-a-theme.md) first; [format-1.md](format-1.md) explains the format in words.

All sizes are design pixels on the 1280x768 canvas, with x from the left and y from the top. Rects are `[x, y, width, height]`.

- [Limits](#limits)
- [Colours and type](#colours-and-type)
- [The pack](#the-pack)
- [Elements](#elements)
- [Controls](#controls)
- [Bindings](#bindings)
- [When an element shows](#when-an-element-shows)
- [Core's layers](#cores-layers)
- [The lock screen](#the-lock-screen)
- [Refusal rules](#refusal-rules)

## Limits

| What | Limit |
|---|---|
| The pack file | at most 4 MB, pictures included |
| Pictures (`assets`) | at most 8, each at most 1280x768 |
| Palettes | at most 8 |
| A palette's own colours (`extras`) | at most 8 |
| Backgrounds (a picture set) | at most 8 |
| Elements on a face | at most 80 |
| Labels on a face | at most 16, each at most 12 characters and no digits |
| Elements in a strip slot | at most 8 |
| Pages in a `pages` element | at most 4 |
| Points in a shape, path or band | at most 32 |
| Credited third-party works | at most 16 |
| Text, anywhere | at least 20 px |
| A word shown on the move | at least 20 px |
| A figure shown on the move (the speed, the battery, ...) | at least 26 px |
| A key's touch room | at least 80x80 (the trip and navigation's close: 80x64); see [Controls](#controls) |
| Text contrast against what is under it | at least 4.5:1 |
| Gauge contrast against what is under it | at least 3:1 |
| Theme packs a scooter keeps | at most 12, 40 MB in all |

Theme ids OpenDash keeps for its own themes: `apex`, `blades`, `classic`, `cockpit`, `ember`, `pulse`, `ribbon`, `terrain`.

## Colours and type

Every palette gives these roles as `#RRGGBB`: `ink`, `inkLift`, `bone`, `ash`, `slate`, `eco`, `normal`, `sport`, `hyper`, `charging`, `parked`, `critical`, `warning`. `brand` and `diy` are optional; up to 8 `extras` add colours of the pack's own.

Where an element takes "a colour, by name", it is a role, an extra, or a live colour core picks as the scooter changes: `accent` (the dash's accent now: the mode's, charging's or parked's), `mode` (the mode's colour) or `charge` (on the charging face: `charging`, and `eco` once full). `warning` and `critical` are never a pack's to use: they are core's fault and warning colours.

Where a host choice takes a colour, it is one of: `ink`, `inkLift`, `bone`, `ash`, `slate`, `eco`, `normal`, `sport`, `hyper`, `charging`, `parked`, `brand`.

Typefaces (`family`, `fontFamily`): `Archivo`, `Barlow Condensed`, `Chakra Petch`.

## The pack

The keys of each object in a pack. A key not listed here is refused, and the whole pack with it ("needs a newer OpenDash").

### Top level

| Key | Required | Takes |
|---|---|---|
| `appearance` | yes | one of: dark, light, both |
| `assets` |  | an object |
| `background` |  | a ground: {color}, {gradient}, {image} or {dark, light} |
| `backgrounds` |  | a list |
| `baseable` |  | true or false |
| `blurb` |  | text, at most 80 characters |
| `charging` |  | a list |
| `credits` | yes | an object |
| `dash` | yes | an object |
| `family` |  | an object |
| `format` | yes | 1 |
| `host` |  | an object |
| `id` | yes | text of the form `^[a-z][a-z0-9-]{2,23}$` |
| `lock` |  | an object |
| `minOpenDash` |  | a whole number, 0 or more |
| `name` | yes | text, at most 24 characters |
| `ownPicture` |  | true or false |
| `palettes` | yes | a list |
| `preview` |  | a picture, by its name in assets |
| `version` | yes | a whole number, 1 or more |

### `credits`

| Key | Required | Takes |
|---|---|---|
| `author` | yes | text, at most 120 characters |
| `license` | yes | text, at most 120 characters |
| `note` |  | text, at most 120 characters |
| `thirdParty` |  | a list |

### `credits.thirdParty[]`

| Key | Required | Takes |
|---|---|---|
| `author` | yes | text, at most 120 characters |
| `license` | yes | text, at most 120 characters |
| `url` |  | text, at most 120 characters |
| `what` | yes | text, at most 120 characters |

### `family`

| Key | Required | Takes |
|---|---|---|
| `blurb` |  | text, at most 80 characters |
| `id` | yes | text of the form `^[a-z][a-z0-9-]{2,23}$` |
| `name` | yes | text, at most 24 characters |

### `palettes[]`

| Key | Required | Takes |
|---|---|---|
| `colors` | yes | an object |
| `extras` |  | an object |
| `id` | yes | text of the form `^[a-z][a-zA-Z0-9-]{0,23}$` |
| `light` | yes | true or false |
| `name` |  | text, at most 24 characters |

### `palettes[].colors`

| Key | Required | Takes |
|---|---|---|
| `ash` | yes | a colour as #RRGGBB |
| `bone` | yes | a colour as #RRGGBB |
| `brand` |  | a colour as #RRGGBB |
| `charging` | yes | a colour as #RRGGBB |
| `critical` | yes | a colour as #RRGGBB |
| `diy` |  | a colour as #RRGGBB |
| `eco` | yes | a colour as #RRGGBB |
| `hyper` | yes | a colour as #RRGGBB |
| `ink` | yes | a colour as #RRGGBB |
| `inkLift` | yes | a colour as #RRGGBB |
| `normal` | yes | a colour as #RRGGBB |
| `parked` | yes | a colour as #RRGGBB |
| `slate` | yes | a colour as #RRGGBB |
| `sport` | yes | a colour as #RRGGBB |
| `warning` | yes | a colour as #RRGGBB |

### `assets.<name>`

| Key | Required | Takes |
|---|---|---|
| `data` | yes | text |
| `type` | yes | one of: image/jpeg, image/png, image/webp |

### `background`

| Key | Required | Takes |
|---|---|---|
| `dark` |  | an object |
| `gradient` |  | text |
| `image` |  | text |
| `light` |  | an object |

### `background.gradient`

| Key | Required | Takes |
|---|---|---|
| `begin` |  | one of: topLeft, topCenter, topRight, centerLeft, center, centerRight, bottomLeft, bottomCenter, bottomRight |
| `colors` | yes | a list |
| `end` |  | one of: topLeft, topCenter, topRight, centerLeft, center, centerRight, bottomLeft, bottomCenter, bottomRight |
| `stops` |  | a list |

### `backgrounds[]`

| Key | Required | Takes |
|---|---|---|
| `dark` |  | an object |
| `gradient` |  | text |
| `id` | yes | text of the form `^[a-z][a-zA-Z0-9-]{0,23}$` |
| `image` |  | text |
| `light` |  | an object |
| `name` | yes | text, at most 24 characters |
| `palette` |  | a palette, by id |

### `host`

| Key | Required | Takes |
|---|---|---|
| `appsEntry` |  | a list |
| `badge` |  | an object |
| `chrome` |  | an object |
| `lock` |  | an object |
| `nav` |  | one of: bar, cluster |
| `noticeAt` |  | a point [x, y] |
| `quickControls` |  | one of: rightEdge, topPull, topRightPull |
| `settings` |  | an object |
| `settingsKey` |  | true or false |
| `shade` |  | an object |
| `statusStrip` |  | one of: top, bottom |
| `strip` |  | an object |
| `telltales` |  | one of: belowStatus, inStatus, statusLeft |
| `tourMode` |  | text, at most 40 characters |
| `volume` |  | an object |

### `host.shade`

| Key | Required | Takes |
|---|---|---|
| `accent` |  | a colour, by name |
| `fontFamily` |  | one of: Archivo, Barlow Condensed, Chakra Petch |
| `radius` |  | a number, 0 to 64 |

### `host.strip`

| Key | Required | Takes |
|---|---|---|
| `clear` |  | true or false |
| `onCharging` |  | true or false |
| `slots` |  | an object |

### `host.lock`

| Key | Required | Takes |
|---|---|---|
| `accent` |  | one of: ink, inkLift, bone, ash, slate, eco, normal, sport, hyper, charging, parked, brand |
| `buttonRadius` |  | a number, 0 to 64 |
| `emergencyHeight` |  | a number, 56 to 112 |
| `faceLeft` |  | a number, 24 to 96 |
| `filledButtons` |  | true or false |
| `fontFamily` |  | one of: Archivo, Barlow Condensed, Chakra Petch |
| `keyShape` |  | one of: round, square |
| `layout` |  | one of: side, centre |
| `palette` |  | a palette, by id |
| `slantedSlots` |  | true or false |
| `upperCase` |  | true or false |

### `host.lock.palette`

| Key | Required | Takes |
|---|---|---|
| `dark` | yes | text, at most 24 characters |
| `light` | yes | text, at most 24 characters |

### `host.settings`

| Key | Required | Takes |
|---|---|---|
| `accent` |  | one of: ink, inkLift, bone, ash, slate, eco, normal, sport, hyper, charging, parked, brand |
| `filled` |  | true or false |
| `fontFamily` |  | one of: Archivo, Barlow Condensed, Chakra Petch |
| `header` |  | one of: ink, inkLift, bone, ash, slate, eco, normal, sport, hyper, charging, parked, brand |
| `radius` |  | a number, 0 to 64 |
| `slanted` |  | true or false |
| `upperCase` |  | true or false |

### `host.chrome`

| Key | Required | Takes |
|---|---|---|
| `fontFamily` |  | one of: Archivo, Barlow Condensed, Chakra Petch |
| `upperCase` |  | true or false |

### `host.volume`

| Key | Required | Takes |
|---|---|---|
| `accent` |  | one of: ink, inkLift, bone, ash, slate, eco, normal, sport, hyper, charging, parked, brand |
| `at` | yes | a point [x, y] |
| `fontFamily` |  | one of: Archivo, Barlow Condensed, Chakra Petch |
| `onCharging` |  | true or false |

### `host.badge`

| Key | Required | Takes |
|---|---|---|
| `onCharging` |  | true or false |
| `top` | yes | a number, 72 to 728 |

### `dash`

| Key | Required | Takes |
|---|---|---|
| `base` |  | text |
| `elements` |  | a list |

### `lock`

| Key | Required | Takes |
|---|---|---|
| `background` |  | a ground: {color}, {gradient}, {image} or {dark, light} |
| `elements` |  | a list |

## Elements

An element is an object in `dash.elements`, `charging`, `lock.elements`, a strip slot, a page or a control. Every kind takes `kind`, `rect`, `when`, `entrance` and `id`.

### arc

| Key | Required | Takes |
|---|---|---|
| `bind` | yes | a binding |
| `entrance` |  | one of: none, fade, sweep |
| `fill` | yes | a colour, by name |
| `fillByLevel` |  | true or false |
| `id` |  | text of the form `^[a-z][a-z0-9-]{1,31}$` |
| `rect` | yes | [x, y, width, height] |
| `regenFill` |  | a colour, by name |
| `start` |  | a number, -360 to 360 |
| `sweep` |  | a number, 1 to 360 |
| `thickness` |  | a number, 1 to 200 |
| `ticks` |  | an object |
| `track` |  | a colour, by name |
| `when` |  | a condition, or a list of up to three that must all hold |
| `zones` |  | a list |

### art

Names: `blades`, `ember`, `pulse`, `ribbon`, `terrain`.

| Key | Required | Takes |
|---|---|---|
| `colors` |  | a list |
| `entrance` |  | one of: none, fade, sweep |
| `fields` |  | one of: readouts, art |
| `id` |  | text of the form `^[a-z][a-z0-9-]{1,31}$` |
| `name` | yes | one of the names listed for this kind |
| `rect` | yes | [x, y, width, height] |
| `when` |  | a condition, or a list of up to three that must all hold |

### band

| Key | Required | Takes |
|---|---|---|
| `bind` | yes | a binding |
| `entrance` |  | one of: none, fade, sweep |
| `fade` |  | a list |
| `fill` | yes | a colour, by name |
| `fillByLevel` |  | true or false |
| `flow` |  | true or false |
| `glow` |  | a number, 0 to 32 |
| `head` |  | a colour, by name |
| `id` |  | text of the form `^[a-z][a-z0-9-]{1,31}$` |
| `inner` | yes | a list |
| `points` | yes | a list |
| `rail` |  | a colour, by name |
| `rect` | yes | [x, y, width, height] |
| `regenFill` |  | a colour, by name |
| `ticks` |  | an object |
| `track` |  | a colour, by name |
| `when` |  | a condition, or a list of up to three that must all hold |
| `zones` |  | a list |

### bar

| Key | Required | Takes |
|---|---|---|
| `axis` |  | one of: horizontal, vertical |
| `bind` | yes | a binding |
| `entrance` |  | one of: none, fade, sweep |
| `fill` | yes | a colour, by name |
| `fillByLevel` |  | true or false |
| `id` |  | text of the form `^[a-z][a-z0-9-]{1,31}$` |
| `rect` | yes | [x, y, width, height] |
| `regenFill` |  | a colour, by name |
| `thickness` |  | a number, 1 to 200 |
| `track` |  | a colour, by name |
| `when` |  | a condition, or a list of up to three that must all hold |
| `zones` |  | a list |

### block

Names: `todayModes (at least 240x64)`, `chargeRanges (at least 320x200, charging face)`, `chargeHistory (at least 376x200, charging face)`.

| Key | Required | Takes |
|---|---|---|
| `accent` |  | a colour, by name |
| `entrance` |  | one of: none, fade, sweep |
| `family` |  | one of: Archivo, Barlow Condensed, Chakra Petch |
| `id` |  | text of the form `^[a-z][a-z0-9-]{1,31}$` |
| `name` | yes | one of the names listed for this kind |
| `rect` | yes | [x, y, width, height] |
| `slanted` |  | true or false |
| `when` |  | a condition, or a list of up to three that must all hold |

### control

Names: `modeBadge`, `modePicker`, `trip`, `temps`, `appsKey`, `settingsKey`, `trunkKey`, `shortcutKey`, `mediaTransport`, `navClose`, `turnArrow`, `volumeKey`, `chargeLimitKey`.

| Key | Required | Takes |
|---|---|---|
| `child` |  | a list of elements, in the controls that hold one |
| `childOpen` |  | a list of elements, in the controls that hold one |
| `entrance` |  | one of: none, fade, sweep |
| `figure` |  | a list of elements, in the controls that hold one |
| `id` |  | text of the form `^[a-z][a-z0-9-]{1,31}$` |
| `name` | yes | one of the names listed for this kind |
| `rect` | yes | [x, y, width, height] |
| `reset` |  | a list of elements, in the controls that hold one |
| `style` |  | an object |
| `when` |  | a condition, or a list of up to three that must all hold |

### glyph

Names: `bolt`, `lock`, `reset`.

| Key | Required | Takes |
|---|---|---|
| `color` |  | a colour, by name |
| `entrance` |  | one of: none, fade, sweep |
| `follows` |  | a binding |
| `glow` |  | a number, 0 to 32 |
| `id` |  | text of the form `^[a-z][a-z0-9-]{1,31}$` |
| `name` | yes | one of the names listed for this kind |
| `rect` | yes | [x, y, width, height] |
| `when` |  | a condition, or a list of up to three that must all hold |

### group

| Key | Required | Takes |
|---|---|---|
| `children` | yes | A group holds its elements. |
| `entrance` |  | one of: none, fade, sweep |
| `id` |  | text of the form `^[a-z][a-z0-9-]{1,31}$` |
| `rect` | yes | [x, y, width, height] |
| `when` |  | a condition, or a list of up to three that must all hold |

### image

| Key | Required | Takes |
|---|---|---|
| `asset` | yes | a picture, by its name in assets |
| `entrance` |  | one of: none, fade, sweep |
| `fit` |  | one of: cover, contain, fill |
| `id` |  | text of the form `^[a-z][a-z0-9-]{1,31}$` |
| `opacity` |  | a number, 0 to 1 |
| `rect` | yes | [x, y, width, height] |
| `when` |  | a condition, or a list of up to three that must all hold |

### label

| Key | Required | Takes |
|---|---|---|
| `align` |  | one of: left, center, right |
| `color` |  | a colour, by name |
| `entrance` |  | one of: none, fade, sweep |
| `family` |  | one of: Archivo, Barlow Condensed, Chakra Petch |
| `id` |  | text of the form `^[a-z][a-z0-9-]{1,31}$` |
| `lineHeight` |  | a number, 0.8 to 2 |
| `rect` | yes | [x, y, width, height] |
| `size` |  | a number, 1 to 400 |
| `spacing` |  | a number, -10 to 20 |
| `suffix` |  | an object |
| `text` | yes | text |
| `valign` |  | one of: top, center, bottom |
| `weight` |  | a whole number, 100 to 900 |
| `when` |  | a condition, or a list of up to three that must all hold |

### pages

| Key | Required | Takes |
|---|---|---|
| `children` | yes | a list |
| `dot` |  | an object |
| `entrance` |  | one of: none, fade, sweep |
| `id` | yes | text of the form `^[a-z][a-z0-9-]{1,31}$` |
| `names` |  | a list |
| `rect` | yes | [x, y, width, height] |
| `trip` |  | a whole number, 0 to 3 |
| `when` |  | a condition, or a list of up to three that must all hold |

### path

| Key | Required | Takes |
|---|---|---|
| `bind` | yes | a binding |
| `entrance` |  | one of: none, fade, sweep |
| `fill` | yes | a colour, by name |
| `fillByLevel` |  | true or false |
| `id` |  | text of the form `^[a-z][a-z0-9-]{1,31}$` |
| `points` | yes | a list |
| `rect` | yes | [x, y, width, height] |
| `thickness` |  | a number, 1 to 200 |
| `track` |  | a colour, by name |
| `when` |  | a condition, or a list of up to three that must all hold |
| `zones` |  | a list |

### readout

| Key | Required | Takes |
|---|---|---|
| `align` |  | one of: left, center, right |
| `bind` | yes | a binding |
| `color` | yes | a colour, by name |
| `colorParked` |  | a colour, by name |
| `entrance` |  | one of: none, fade, sweep |
| `family` |  | one of: Archivo, Barlow Condensed, Chakra Petch |
| `glow` |  | a number, 0 to 32 |
| `id` |  | text of the form `^[a-z][a-z0-9-]{1,31}$` |
| `lineHeight` |  | a number, 0.8 to 2 |
| `lines` |  | a whole number, 1 to 2 |
| `rect` | yes | [x, y, width, height] |
| `shrink` |  | true or false |
| `size` | yes | a number, 1 to 400 |
| `spacing` |  | a number, -10 to 20 |
| `suffix` |  | an object |
| `tabular` |  | true or false |
| `upperCase` |  | true or false |
| `valign` |  | one of: top, center, bottom |
| `weight` |  | a whole number, 100 to 900 |
| `when` |  | a condition, or a list of up to three that must all hold |

### segments

| Key | Required | Takes |
|---|---|---|
| `axis` |  | one of: horizontal, vertical |
| `bind` | yes | a binding |
| `count` |  | a whole number, 2 to 40 |
| `entrance` |  | one of: none, fade, sweep |
| `fill` | yes | a colour, by name |
| `fillByLevel` |  | true or false |
| `gap` |  | a number, 0 to 40 |
| `id` |  | text of the form `^[a-z][a-z0-9-]{1,31}$` |
| `lean` |  | a number, 0 to 0.5 |
| `radius` |  | a number, 0 to 40 |
| `rect` | yes | [x, y, width, height] |
| `regenFill` |  | a colour, by name |
| `roundUp` |  | true or false |
| `thickness` |  | a number, 1 to 200 |
| `track` |  | a colour, by name |
| `when` |  | a condition, or a list of up to three that must all hold |
| `zones` |  | a list |

### shape

| Key | Required | Takes |
|---|---|---|
| `appearance` |  | one of: dark, light |
| `blur` |  | a number, 0 to 24 |
| `edge` |  | a colour, by name |
| `entrance` |  | one of: none, fade, sweep |
| `fade` |  | an object |
| `fill` |  | a colour, by name |
| `id` |  | text of the form `^[a-z][a-z0-9-]{1,31}$` |
| `opacity` |  | a number, 0.05 to 1 |
| `points` |  | Only a poly has points. |
| `radius` |  | a number, 0 to 400 |
| `rect` | yes | [x, y, width, height] |
| `shape` | yes | one of: rect, rrect, circle, line, poly |
| `stroke` |  | a colour, by name |
| `strokeWidth` |  | a number, 0 to 64 |
| `when` |  | a condition, or a list of up to three that must all hold |

### `style` of a control

| Key | Required | Takes |
|---|---|---|
| `border` |  | a colour, by name |
| `fill` |  | a colour, by name |
| `flow` |  | Only the trip lays its figure and its reset mark in a row. |
| `fontFamily` |  | one of: Archivo, Barlow Condensed, Chakra Petch |
| `foreground` |  | a colour, by name |
| `labelSize` |  | a number, 1 to 400 |
| `onGround` |  | true or false |
| `primary` |  | Only the media keys have a primary key. |
| `radius` |  | a number, 0 to 400 |
| `rowShape` |  | Only the mode picker has rows. |
| `upperCase` |  | true or false |

### `style.primary` of a control

| Key | Required | Takes |
|---|---|---|
| `border` |  | a colour, by name |
| `fill` |  | a colour, by name |
| `foreground` |  | a colour, by name |
| `radius` |  | a number, 0 to 400 |

## Controls

Core's keys, which a pack places with `{"kind": "control", "name": ...}`. Core draws and runs them; the pack gives the place and the look. The rect must give each at least the touch room here.

| Name | Least room | In a strip slot | Holds |
|---|---|---|---|
| `modeBadge` | 80x80 |  | `child`, `childOpen` |
| `modePicker` | 80x432 |  |  |
| `trip` | 80x64 |  | `figure`, `reset` |
| `temps` | 80x80 |  | `child` |
| `appsKey` | 80x80 | yes |  |
| `settingsKey` | 80x80 | yes |  |
| `trunkKey` | 80x80 | yes |  |
| `shortcutKey` | 80x80 | yes | `child` |
| `mediaTransport` | 256x80 |  |  |
| `navClose` | 80x64 |  |  |
| `turnArrow` | drawn, never tapped |  |  |
| `volumeKey` | 80x80 |  | `child` |
| `chargeLimitKey` | 80x80 |  | `child` |

Strip slots (with `host.statusStrip` "bottom"): `leading` `[24, 696, 216, 72]`, `centre` `[480, 696, 320, 72]`; rects inside a slot are relative to it.

## Bindings

What a `readout` (text) or a gauge (`arc`, `bar`, `segments`, `path`, `band`: a 0 to 1 fraction) shows. Core formats the value; the check measures every text binding at its widest reading, so the rect has to fit it at the size given.

- **On the move**: a figure read while riding is at least 26 px there; other text at least 20 px.
- **Core colours it**: core may draw it in warning, critical or ash whatever colour the pack gives, so each is held to the same contrast.
- **Only inside**: drawn only inside that control.

| Binding | Shows | Faces | Widest | On the move | Core colours it | Only inside |
|---|---|---|---|---|---|---|
| `hero.text` | text | dash, charging | `199` | figure, 26 px | yes |  |
| `hero.speed` | text | dash, charging | `199` | figure, 26 px | yes |  |
| `hero.unit` | text | dash, charging | `KM/H` |  |  |  |
| `hero.word` | text | dash, charging | `PARK ASSIST` |  | yes |  |
| `hero.caption` | text | dash, charging | `PARK ASSIST` |  | yes, `eco`, `normal`, `accent` |  |
| `hero.stacked` | text | dash, charging | `REVERSE / ASSIST` |  | yes, `eco`, `normal`, `accent` |  |
| `hero.gear` | text | dash, charging | `D` |  |  |  |
| `hero.dial` | gauge | dash, charging |  |  |  |  |
| `power.kw` | text | dash, charging | `-99.9` | figure, 26 px |  |  |
| `power.magnitude` | text | dash, charging | `99.9` | figure, 26 px |  |  |
| `power.word` | text | dash, charging | `POWER` |  | yes, `charging` |  |
| `power.shortWord` | text | dash, charging | `REGEN` |  | yes, `charging` |  |
| `power.fraction` | gauge | dash, charging |  |  |  |  |
| `power.limitedWord` | text | dash, charging | `LIMITED` |  | yes |  |
| `mode.label` | text | dash, charging | `SMART PARK` |  |  |  |
| `battery.soc` | text | dash, charging | `99.9%` | figure, 26 px | yes |  |
| `battery.value` | text | dash, charging | `99.9` | figure, 26 px | yes, `charging` |  |
| `battery.level` | gauge | dash, charging |  |  |  |  |
| `range.value` | text | dash, charging | `1608` | figure, 26 px | yes |  |
| `range.unit` | text | dash, charging | `KM` |  |  |  |
| `range.word` | text | dash, charging | `BY SCOOTER` |  | yes |  |
| `range.unitWord` | text | dash, charging | `KM BY SCOOTER` |  | yes |  |
| `clock` | text | dash, charging | `88:88 PM` | figure, 26 px |  |  |
| `ride.odo` | text | dash, charging | `999 999` | figure, 26 px | yes |  |
| `ride.unit` | text | dash, charging | `KM` |  |  |  |
| `trip.value` | text | dash, charging | `99999.9` | figure, 26 px | yes | `trip` |
| `trip.word` | text | dash, charging | `THIS RIDE` |  |  | `trip` |
| `trip.unit` | text | dash, charging | `KM` |  |  | `trip` |
| `nav.instruction` | text | dash, charging | free text, one line |  |  |  |
| `nav.distance` | text | dash, charging | free text, one line |  |  |  |
| `nav.time` | text | dash, charging | free text, one line |  |  |  |
| `nav.total` | text | dash, charging | free text, one line |  |  |  |
| `nav.totals` | text | dash, charging | free text, one line |  |  |  |
| `media.title` | text | dash, charging | free text, one line |  | yes |  |
| `media.subtitle` | text | dash, charging | free text, one line |  |  |  |
| `media.progress` | gauge | dash, charging |  |  |  |  |
| `media.connected` | text | dash, charging | `NO PHONE` |  | yes |  |
| `temps.text` | text | dash, charging | `999` | figure, 26 px | yes | `temps` |
| `temps.unit` | text | dash, charging | `°C` |  |  | `temps` |
| `temps.label` | text | dash, charging | `MOTOR` |  | yes | `temps` |
| `temps.motorLabel` | text | dash, charging | `MOTOR` |  | yes | `temps` |
| `temps.controllerLabel` | text | dash, charging | `MCU` |  | yes | `temps` |
| `temps.bmsLabel` | text | dash, charging | `BMS` |  | yes | `temps` |
| `temps.packLabel` | text | dash, charging | `PACK` |  | yes | `temps` |
| `temps.motor` | text | dash, charging | `999` |  | yes | `temps` |
| `temps.controller` | text | dash, charging | `999` |  | yes | `temps` |
| `temps.bms` | text | dash, charging | `999` |  | yes | `temps` |
| `temps.pack` | text | dash, charging | `999` |  | yes | `temps` |
| `motor.torque` | text | dash, charging | `999` | figure, 26 px |  |  |
| `motor.torqueFraction` | gauge | dash, charging |  |  |  |  |
| `motor.rpm` | text | dash, charging | `99999` | figure, 26 px |  |  |
| `motor.motorTemp` | text | dash, charging | `999` |  | yes |  |
| `motor.controllerTemp` | text | dash, charging | `999` |  | yes |  |
| `motor.bmsTemp` | text | dash, charging | `999` |  | yes |  |
| `motor.packTemp` | text | dash, charging | `999` |  | yes |  |
| `motor.tempUnit` | text | dash, charging | `°C` |  |  |  |
| `motor.motorLabel` | text | dash, charging | `MOTOR` |  | yes |  |
| `motor.controllerLabel` | text | dash, charging | `MCU` |  | yes |  |
| `motor.bmsLabel` | text | dash, charging | `BMS` |  | yes |  |
| `motor.packLabel` | text | dash, charging | `PACK` |  | yes |  |
| `today.rideDistance` | text | dash, charging | `99999.9` |  |  |  |
| `today.distance` | text | dash, charging | `99999.9` |  |  |  |
| `today.top` | text | dash, charging | `199` |  |  |  |
| `today.average` | text | dash, charging | `199` |  |  |  |
| `today.used` | text | dash, charging | `99.99` |  |  |  |
| `today.regen` | text | dash, charging | `99.99` |  |  |  |
| `today.efficiency` | text | dash, charging | `999.9` |  |  |  |
| `today.distanceUnit` | text | dash, charging | `KM` |  |  |  |
| `today.speedUnit` | text | dash, charging | `KM/H` |  |  |  |
| `today.efficiencyUnit` | text | dash, charging | `WH/KM` |  |  |  |
| `charging.soc` | text | charging | `100` | figure, 26 px | yes |  |
| `charging.tenth` | text | charging | `.9` |  |  |  |
| `charging.tenthSign` | text | charging | `.9%` |  |  |  |
| `charging.level` | gauge | charging |  |  |  |  |
| `charging.status` | text | charging | free text, one line |  | yes |  |
| `charging.line` | text | charging | free text, one line |  | yes |  |
| `charging.fullWord` | text | charging | `FULL` |  | `eco` |  |
| `charging.charger` | text | charging | `STANDARD` |  |  |  |
| `charging.limitWord` | text | charging | `100%` |  |  |  |
| `charging.stale` | text | charging | `NO DATA` |  | yes |  |
| `charging.to80At` | text | charging | `88:88 PM` |  |  |  |
| `charging.fullAt` | text | charging | `88:88 PM` |  |  |  |
| `charging.rateKw` | text | charging | `99.9` |  |  |  |
| `charging.addedKwh` | text | charging | `99.99` |  |  |  |
| `charging.started` | text | charging | `88:88 PM` |  |  |  |
| `charging.packTemp` | text | charging | `999` |  | yes |  |
| `charging.limit` | text | charging | `100%` |  |  |  |
| `charging.tempUnit` | text | charging | `°C` |  |  |  |
| `charging.distanceUnit` | text | charging | `KM` |  |  |  |
| `lock.time` | text | lock | `88:88 PM` |  |  |  |
| `lock.date` | text | lock | free text, one line |  |  |  |
| `lock.soc` | text | lock | `99.9%` |  | yes |  |
| `lock.value` | text | lock | `99.9` |  | yes |  |
| `lock.level` | gauge | lock |  |  |  |  |
| `lock.range` | text | lock | `1608` |  | yes |  |
| `lock.unit` | text | lock | `KM` |  |  |  |
| `lock.unitWord` | text | lock | `KM RANGE` |  | yes |  |
| `lock.charge` | text | lock | free text, one line |  | yes |  |

## When an element shows

`when` is one condition or a list of up to three that must all hold: `parked`, `riding`, `navActive`, `navIdle`, `mediaHasTrack`, `mediaNone`, `charging`, `batteryAside`, `batteryAsideOff`, `tempsAll`, `tempsOne`, `tempsHeat`, `tempsCalm`, `chargeBelow80`, `chargeTimed`, `chargeFull`, `chargeIdle`, `lockCharging`, `shortcutSet`, `shortcutNone`, `heroSpeed`, `heroLetter`, `todayRated`, `todayUnrated`, or `mode:<MODE>` with MODE one of `ECO`, `NORMAL`, `SPORT`, `HYPER`, `DIY`.

Only one of each of these sets holds at a time, so two elements waiting for different ones of a set never show together and may share their place:

- `navActive`, `navIdle`
- `mediaHasTrack`, `mediaNone`
- `batteryAside`, `batteryAsideOff`
- `tempsAll`, `tempsOne`
- `tempsHeat`, `tempsCalm`
- `chargeBelow80`, `chargeTimed`, `chargeFull`, `chargeIdle`
- `shortcutSet`, `shortcutNone`
- `heroSpeed`, `heroLetter`
- `todayRated`, `todayUnrated`

The check draws every face in these scenes:

| Scene | Face | Moving | Banner | Call bar | Navigating | Playing |
|---|---|---|---|---|---|---|
| `parked` | dash |  |  |  |  |  |
| `riding` | dash | yes |  |  |  |  |
| `ridingAlert` | dash | yes | yes |  |  |  |
| `callBar` | dash | yes |  | yes |  |  |
| `navActive` | dash | yes |  |  | yes |  |
| `mediaPlaying` | dash | yes |  |  |  | yes |
| `parkedNav` | dash |  |  |  | yes |  |
| `parkedMedia` | dash |  |  |  |  | yes |
| `parkedNavMedia` | dash |  |  |  | yes | yes |
| `ridingNavMedia` | dash | yes |  |  | yes | yes |
| `charging` | charging |  |  |  |  |  |
| `lock` | lock |  |  |  |  |  |

## Core's layers

Rects core draws over every theme and keeps. A pack's text, gauge or control may not lie under one in a scene where both show ("underCore"). They depend on the host choices:

### With the default host

| Layer | Rect | Scenes |
|---|---|---|
| status strip | `[0, 0, 1280, 72]` | parked, riding, ridingAlert, callBar, navActive, mediaPlaying, parkedNav, parkedMedia, parkedNavMedia, ridingNavMedia, charging, lock |
| tell-tales | `[64, 72, 648, 36]` | parked, riding, navActive, mediaPlaying, parkedNav, parkedMedia, parkedNavMedia, ridingNavMedia |
| core trunk key | `[16, 488, 96, 80]` | parked, riding, ridingAlert, callBar, navActive, mediaPlaying, parkedNav, parkedMedia, parkedNavMedia, ridingNavMedia |
| apps handle | `[572, 748, 136, 20]` | parked, parkedNav, parkedMedia, parkedNavMedia |
| tell-tales | `[64, 160, 648, 36]` | ridingAlert |
| tell-tales | `[64, 128, 648, 36]` | callBar |
| nav bar | `[0, 632, 1280, 64]` | navActive, parkedNav, parkedNavMedia, ridingNavMedia |

### With host.statusStrip "bottom"

| Layer | Rect | Scenes |
|---|---|---|
| turn signals and tell-tales | `[0, 0, 1280, 72]` | parked, riding, ridingAlert, callBar, navActive, mediaPlaying, parkedNav, parkedMedia, parkedNavMedia, ridingNavMedia |
| status strip | `[0, 696, 1280, 72]` | parked, riding, ridingAlert, callBar, navActive, mediaPlaying, parkedNav, parkedMedia, parkedNavMedia, ridingNavMedia |
| quick controls handle | `[1236, 220, 44, 352]` | parked, riding, ridingAlert, callBar, navActive, mediaPlaying, parkedNav, parkedMedia, parkedNavMedia, ridingNavMedia |
| core trunk key | `[16, 488, 96, 80]` | parked, riding, ridingAlert, callBar, navActive, mediaPlaying, parkedNav, parkedMedia, parkedNavMedia, ridingNavMedia |
| nav bar | `[0, 632, 1280, 64]` | navActive, parkedNav, parkedNavMedia, ridingNavMedia |
| status strip | `[0, 0, 1280, 72]` | charging, lock |

### With host.telltales "inStatus" or "statusLeft"

| Layer | Rect | Scenes |
|---|---|---|
| status strip | `[0, 0, 1280, 72]` | parked, riding, ridingAlert, callBar, navActive, mediaPlaying, parkedNav, parkedMedia, parkedNavMedia, ridingNavMedia, charging, lock |
| core trunk key | `[16, 488, 96, 80]` | parked, riding, ridingAlert, callBar, navActive, mediaPlaying, parkedNav, parkedMedia, parkedNavMedia, ridingNavMedia |
| apps handle | `[572, 748, 136, 20]` | parked, parkedNav, parkedMedia, parkedNavMedia |
| nav bar | `[0, 632, 1280, 64]` | navActive, parkedNav, parkedNavMedia, ridingNavMedia |

### With host.nav "cluster", where the pack draws navigation

| Layer | Rect | Scenes |
|---|---|---|
| status strip | `[0, 0, 1280, 72]` | parked, riding, ridingAlert, callBar, navActive, mediaPlaying, parkedNav, parkedMedia, parkedNavMedia, ridingNavMedia, charging, lock |
| tell-tales | `[64, 72, 648, 36]` | parked, riding, navActive, mediaPlaying, parkedNav, parkedMedia, parkedNavMedia, ridingNavMedia |
| core trunk key | `[16, 488, 96, 80]` | parked, riding, ridingAlert, callBar, navActive, mediaPlaying, parkedNav, parkedMedia, parkedNavMedia, ridingNavMedia |
| apps handle | `[572, 748, 136, 20]` | parked, parkedNav, parkedMedia, parkedNavMedia |
| tell-tales | `[64, 160, 648, 36]` | ridingAlert |
| tell-tales | `[64, 128, 648, 36]` | callBar |

### With a Trunk key of the pack's own, always shown

| Layer | Rect | Scenes |
|---|---|---|
| status strip | `[0, 0, 1280, 72]` | parked, riding, ridingAlert, callBar, navActive, mediaPlaying, parkedNav, parkedMedia, parkedNavMedia, ridingNavMedia, charging, lock |
| tell-tales | `[64, 72, 648, 36]` | parked, riding, navActive, mediaPlaying, parkedNav, parkedMedia, parkedNavMedia, ridingNavMedia |
| apps handle | `[572, 748, 136, 20]` | parked, parkedNav, parkedMedia, parkedNavMedia |
| tell-tales | `[64, 160, 648, 36]` | ridingAlert |
| tell-tales | `[64, 128, 648, 36]` | callBar |
| nav bar | `[0, 632, 1280, 64]` | navActive, parkedNav, parkedNavMedia, ridingNavMedia |

Core's banner and call bar reach down over `[0, 72, 1280, 144]`: an element there is faded while one is up, so the speed, its unit, the mode and the battery may not lie there.

With the strip at the bottom, `[0, 696, 1280, 72]` is the strip's band. Core's own Trunk key, drawn where a pack has none always shown, stands at `[16, 488, 96, 80]`. The volume meter is 120x196.

## The lock screen

A pack's lock face (`lock.elements`) stands at `[96, 88, 580, 504]` with `host.lock.layout` "side" (the default; `host.lock.faceLeft` moves its left edge), and at `[96, 672, 1048, 80]` with "centre". Rects in `lock.elements` are relative to the face and stay inside it.

Core draws the keypad, Emergency, the way out and, with no lock face of the pack's, its own face over the lock's ground. A picture under the lock is measured in these regions, at the contrast of their kind (`text` 4.5:1, `gauge` 3:1):

### Layout "side"

| Region | Rect | Kind |
|---|---|---|
| keypad-0-0 | `[772, 160, 112, 112]` | text |
| keypad-0-1 | `[904, 160, 112, 112]` | text |
| keypad-0-2 | `[1036, 160, 112, 112]` | text |
| keypad-1-0 | `[772, 288, 112, 112]` | text |
| keypad-1-1 | `[904, 288, 112, 112]` | text |
| keypad-1-2 | `[1036, 288, 112, 112]` | text |
| keypad-2-0 | `[772, 416, 112, 112]` | text |
| keypad-2-1 | `[904, 416, 112, 112]` | text |
| keypad-2-2 | `[1036, 416, 112, 112]` | text |
| keypad-3-1 | `[904, 544, 112, 112]` | text |
| keypad-3-2 | `[1036, 544, 112, 112]` | text |
| emergency | `[96, 592, 151, 112]` | text |
| way-out | `[247, 592, 429, 112]` | text |
| heading | `[772, 40, 376, 56]` | text |
| message | `[710, 16, 500, 58]` | text |
| pin-dots | `[790, 96, 340, 30]` | gauge |
| pin-hint | `[760, 128, 400, 30]` | text |
| brightness | `[1168, 662, 80, 80]` | gauge |
| version | `[16, 724, 244, 36]` | text |
| face-time | `[96, 120, 568, 138]` | text |
| face-date | `[96, 258, 400, 38]` | text |
| face-figures | `[96, 356, 580, 96]` | text |
| face-charge | `[96, 466, 580, 36]` | text |

### Layout "centre"

| Region | Rect | Kind |
|---|---|---|
| keypad-0-0 | `[452, 160, 112, 112]` | text |
| keypad-0-1 | `[584, 160, 112, 112]` | text |
| keypad-0-2 | `[716, 160, 112, 112]` | text |
| keypad-1-0 | `[452, 288, 112, 112]` | text |
| keypad-1-1 | `[584, 288, 112, 112]` | text |
| keypad-1-2 | `[716, 288, 112, 112]` | text |
| keypad-2-0 | `[452, 416, 112, 112]` | text |
| keypad-2-1 | `[584, 416, 112, 112]` | text |
| keypad-2-2 | `[716, 416, 112, 112]` | text |
| keypad-3-1 | `[584, 544, 112, 112]` | text |
| keypad-3-2 | `[716, 544, 112, 112]` | text |
| emergency | `[96, 544, 151, 112]` | text |
| way-out | `[852, 160, 332, 496]` | text |
| heading | `[452, 40, 376, 56]` | text |
| message | `[390, 16, 500, 58]` | text |
| pin-dots | `[470, 96, 340, 30]` | gauge |
| pin-hint | `[440, 128, 400, 30]` | text |
| brightness | `[1168, 662, 80, 80]` | gauge |
| version | `[16, 8, 244, 36]` | text |
| face-time | `[96, 672, 244, 80]` | text |
| face-status | `[300, 672, 420, 80]` | text |
| face-figures | `[720, 672, 424, 80]` | text |

## Refusal rules

Each refusal names its rule: `tooBig`, `unreadable`, `format`, `unknownKey`, `unknownKind`, `unknownBinding`, `licensed`, `badValue`, `cap`, `offCanvas`, `underCore`, `overlap`, `textFit`, `textFloor`, `touchFloor`, `palette`, `contrast`, `mustHave`, `label`, `appearance`, `picture`. [make-a-theme.md](make-a-theme.md#reading-a-refusal) explains the common ones and how to fix them.
