# Make your first theme

This guide walks you from an empty folder to a theme riders can install. You do not need to know Flutter or Dart: a theme is one JSON file plus your pictures, and OpenDash draws it.

You will need:

- a text editor (any editor that shows JSON errors helps);
- an image editor that exports WebP (most do; [Squoosh](https://squoosh.app) works in a browser);
- a GitHub account, to send the theme by pull request.

To see your theme before you send it, you also need [Flutter](https://docs.flutter.dev/get-started/install) and a copy of OpenDash (step 7). That part is optional: the same check runs on your pull request and posts the pictures there.

The Dusk example on this page (its colours, layout, pictures, picture set and lock face) passes OpenDash's own check, and the refusals quoted are OpenDash's own words.

## Contents

1. [How a theme works](#how-a-theme-works)
2. [Copy the starter](#1-copy-the-starter)
3. [Choose your colours](#2-choose-your-colours)
4. [Night and day](#3-night-and-day)
5. [Lay out the dashboard](#4-lay-out-the-dashboard)
6. [Add pictures](#5-add-pictures)
7. [Offer several pictures: a picture set](#6-offer-several-pictures-a-picture-set)
8. [The charging and lock screens](#7-the-charging-and-lock-screens)
9. [Check it on your computer](#8-check-it-on-your-computer)
10. [Reading a refusal](#reading-a-refusal)
11. [Common refusals and how to fix them](#common-refusals-and-how-to-fix-them)
12. [Send it](#9-send-it)

## How a theme works

- **A theme is a pack**: one `.odtheme` file, which is JSON. It holds your colours, where things go, and your pictures. It is data, never code.
- **The canvas is 1280 x 768.** Every position and size is in *design pixels* on that canvas, x from the left, y from the top. Scooters come with two screens, 1280x768 and 800x480, but both are 7 inch screens of the same shape, so OpenDash scales your design to fit and a design pixel is the same size on the glass (about 0.12 mm) on both.
- **A place is a rect**: `[x, y, width, height]`. `[440, 240, 400, 210]` is a box 400 wide and 210 tall whose top-left corner is 440 from the left and 240 from the top.
- **Three faces**: the dashboard (`dash`), the charging screen (`charging`) and the lock screen (`lock`). Only the dashboard is required; OpenDash draws its own charging and lock faces in your colours when you give none.
- **OpenDash keeps some things for itself**, on every theme: the status strip along the top, the turn signals and warning lamps (tell-tales), warnings and calls, the keypad on the lock screen, and the safety screens. Your theme places readouts and keys around them, never over them.
- **OpenDash checks every theme**, on the scooter, before a rider can try it: that every number fits its box, text is big enough and readable, keys are big enough to tap with a glove, colours can be told apart (also by riders with colour blindness), and nothing hides OpenDash's own layers. A theme that fails is never shown. The check is strict on purpose: it is what makes a theme safe to ride with.

## 1. Copy the starter

[starter/pack.json](../starter/pack.json) is the smallest theme OpenDash takes: the built-in Classic layout in one palette of its own. Copy the folder and give it your theme's id:

```bash
cp -r starter packs/dusk
```

Open `packs/dusk/pack.json` and change the top:

```json
"id": "dusk",
"version": 1,
"name": "Dusk",
"blurb": "A big speed on an evening sky",
"credits": {"author": "Your Name", "license": "CC-BY-4.0"},
```

- `id`: 3 to 24 characters, lowercase letters, digits and `-`, starting with a letter. It never changes once published. The built-in themes' ids are taken.
- `version`: a whole number. Start at 1 and raise it for every update you publish.
- `name`: up to 24 characters; `blurb`: up to 80, shown under the name.
- `credits.license`: the licence riders and the gallery get your theme under. [CONTRIBUTING.md](../CONTRIBUTING.md#sign-off-and-licence-both-required-checked-by-ci) lists the accepted ones, including one for authors who keep their rights.
- If your theme uses artwork you did not make, credit it in `credits.thirdParty`: `[{"what": "Sky photo", "author": "...", "license": "CC0-1.0", "url": "..."}]`.

## 2. Choose your colours

A palette is a set of colours by *role*. OpenDash picks the role, you pick the colour, so the dashboard stays consistent in every state. Each palette gives all of these as `#RRGGBB`:

| Role | What it colours |
|---|---|
| `ink` | the ground: the screen behind everything |
| `inkLift` | cards and panels raised off the ground |
| `bone` | main text and figures |
| `ash` | captions, units and quieter text |
| `slate` | tracks, dividers and empty parts of gauges |
| `eco`, `normal`, `sport`, `hyper` | each ride mode's colour |
| `charging` | while charging |
| `parked` | while parked |
| `critical` | faults (a red); OpenDash uses it, your layout cannot |
| `warning` | warnings (an amber); OpenDash uses it, your layout cannot |
| `brand` (optional) | an accent of your own |
| `diy` (optional) | the DIY mode's colour; OpenDash picks one if you leave it out |

Up to 8 `extras` add colours of your own, by name: `"extras": {"glow": "#FFB86B"}`, then use `"glow"` like any role.

The check holds every palette to these floors (contrast is the WCAG ratio, from 1:1 to 21:1):

- `bone` on `ink` and on `inkLift`: at least 7:1.
- `ash`, `critical` and `warning` on `ink` and on `inkLift`: at least 4.5:1.
- each mode colour, `charging` and `parked` on `ink`: at least 3:1.
- the ride modes must look different from each other and from `critical`, also as riders with the common red-green colour blindness see them, and no mode, `charging` or `parked` may have the fault red's hue.
- your `extras` must not look like `critical` or `warning`.

Any contrast checker shows the ratio between two colours. The fastest way to a palette that passes is to start from the starter's and move a little at a time, checking as you go (step 8).

Where a layout names a colour, it can also use a *live* colour that OpenDash changes as the scooter does: `accent` (the current mode's colour, or charging's or parked's), `mode` and `charge`. Never `warning` or `critical`: those are OpenDash's.

## 3. Night and day

Riders choose Light, Dark or Auto, and Auto, the default, changes at sunrise and sunset. A theme with only a dark palette stays dark. To offer both:

1. add a second palette with `"light": true` (a light `ink`, dark `bone`);
2. set `"appearance": "both"`.

```json
"appearance": "both",
"palettes": [
 {"id": "night", "light": false, "colors": {"ink": "#05070A", "...": "..."}},
 {"id": "day", "light": true, "colors": {"ink": "#EAF1F8", "inkLift": "#FFFFFF", "bone": "#0B1220", "ash": "#4B5C74",
   "slate": "#CBD7E6", "eco": "#059669", "normal": "#0066FF", "sport": "#EA580C", "hyper": "#9333EA",
   "charging": "#0891B2", "parked": "#798BA2", "critical": "#C81E1E", "warning": "#AF5109"}}
]
```

`appearance` must match the palettes: `dark` with only dark ones, `light` with only light ones, `both` with at least one of each. You may offer up to 8 palettes; riders pick among them in Settings.

## 4. Lay out the dashboard

You can keep Classic's layout (`"dash": {"base": "classic"}`, as the starter does) and only recolour it. To place things yourself, give a list of *elements* instead:

```json
"dash": {"elements": [
 {"kind": "readout", "bind": "hero.text", "rect": [440, 240, 400, 210], "size": 160, "weight": 700, "color": "bone", "align": "center"},
 {"kind": "readout", "bind": "hero.unit", "rect": [540, 450, 200, 40], "size": 28, "color": "ash", "align": "center"},
 {"kind": "control", "name": "modeBadge", "rect": [540, 520, 200, 88]},
 {"kind": "label", "text": "BATTERY", "rect": [900, 230, 300, 30], "size": 20, "color": "ash", "align": "right"},
 {"kind": "readout", "bind": "battery.soc", "rect": [900, 262, 300, 72], "size": 56, "color": "bone", "align": "right"},
 {"kind": "bar", "bind": "battery.level", "rect": [900, 344, 300, 12], "fill": "accent", "track": "slate"},
 {"kind": "label", "text": "RANGE", "rect": [900, 380, 300, 30], "size": 20, "color": "ash", "align": "right"},
 {"kind": "readout", "bind": "range.value", "rect": [900, 412, 200, 60], "size": 44, "color": "bone", "align": "right"},
 {"kind": "readout", "bind": "range.unit", "rect": [1110, 428, 90, 36], "size": 24, "color": "ash", "align": "left"},
 {"kind": "readout", "bind": "clock", "rect": [120, 262, 300, 60], "size": 40, "color": "bone", "align": "left"}
]}
```

The kinds you will use most:

- **readout**: a live value, by its *binding* (`bind`): the speed `hero.text`, its unit `hero.unit`, the battery `battery.soc`, the range `range.value`, the clock `clock`, and about a hundred more. OpenDash fills in the value and formats it; you choose the place, `size` (in px), `family`, `weight` (100 to 900), `color` and `align`.
- **label**: a fixed word of yours, like `RANGE`. At most 12 characters and no digits (a digit could be read as a figure), and at most 16 labels on a face.
- **gauges**: `arc`, `bar`, `segments`, `path` and `band` draw a value from 0 to 1, such as `battery.level` or `power.fraction`. `fill` colours the value, `track` the rest; `"fillByLevel": true` lets OpenDash colour a level by itself (amber, then red, as it runs low).
- **shape**: a rect, rounded rect, circle, line or polygon, for decoration.
- **image**: one of your pictures, placed in the rect.
- **control**: one of OpenDash's keys (the mode badge, the trip, the media keys, Apps, Settings, Trunk, ...). OpenDash draws and runs it; you give its place and style.

[reference.md](reference.md) lists every kind with every key it takes, every binding with its faces and widest reading, and every control with the room it needs.

Things every dashboard must follow:

- **The must-haves**: the speed (`hero.text`, at 26 px or more), its unit (`hero.unit`), the mode (`mode.label` or a `modeBadge`) and the battery (`battery.soc`) must be on the dashboard in every mode, outside `pages`, and below y = 216, where OpenDash's warnings and call bar can come down over the top of the screen.
- **Text sizes**: at least 20 px anywhere; a figure the rider reads on the move (the speed, battery, range, ...) at least 26 px.
- **Every value must fit at its widest.** The speed is measured as `199`, the battery as `99.9%`, the range as `1608`. If the widest value does not fit the rect at your size, the pack is refused, even if today's value would fit.
- **Keys are at least 80 x 80** (the trip and navigation's close: 80 x 64). A smaller rect is refused.
- **Order is drawing order.** Elements later in the list are drawn on top. List a decoration (a shape, an image) before what sits on it; text and gauges may not overlap each other when they can show together.
- **Keep clear of OpenDash's layers** on the dashboard, with the default host choices:

  | Layer | Rect | When |
  |---|---|---|
  | status strip | `[0, 0, 1280, 72]` | always |
  | warning lamps (tell-tales) | `[64, 72, 648, 36]`, lower while a warning or a call is up | always |
  | Trunk key | `[0, 488, 112, 80]` | unless your layout has its own `trunkKey`, always shown |
  | Apps handle | `[572, 748, 136, 20]` | parked |
  | navigation bar | `[0, 632, 1280, 64]` | while navigating |

  The full list, for every host choice, is in [reference.md](reference.md#cores-layers).

`when` shows an element only sometimes: `"when": "riding"`, `"when": "parked"`, `"when": "mode:SPORT"`, or up to three that must all hold, `"when": ["riding", "navIdle"]`. Two elements that never show at the same time (for example `navActive` and `navIdle`) may share a place. The conditions are listed in [reference.md](reference.md#when-an-element-shows).

`host` holds choices about OpenDash's own parts: the status strip at the top or bottom (`statusStrip`), where the warning lamps sit (`telltales`), whether navigation is drawn in your layout or in OpenDash's bar (`nav`), and the look of the lock screen, Settings and the quick controls shade. They are listed in [reference.md](reference.md#host).

## 5. Add pictures

Pictures make a theme yours, and they are where most refusals come from, so read this part before you paint.

**Size and format.** A picture is at most 1280 x 768. A background fills the whole screen, so make it exactly 1280 x 768. Use WebP (JPEG and PNG also work): a full-screen WebP at quality 75 to 85 is usually 100 to 300 KB. A pack holds at most **8 pictures** and is at most **4 MB** in all. Pictures are stored as text inside the pack, which adds about a third, so keep your picture files under about 3 MB together.

**In the source folder**, put the files beside `pack.json` and name them in `assets`:

```json
"assets": {
 "sky": {"file": "night.webp"},
 "skyDay": {"file": "day.webp"}
},
"background": {"dark": {"image": "sky"}, "light": {"image": "skyDay"}}
```

- A picture's name (`sky`) starts with a lowercase letter; letters, digits and `-` follow, up to 24 characters. File names are lowercase.
- `background` is what is drawn behind your dashboard: `{"color": "ink"}`, a `{"gradient": {"colors": ["ink", "inkLift"]}}`, `{"image": "sky"}`, or `{"dark": ..., "light": ...}` with one of those for each appearance.
- `image` elements place a picture anywhere: `{"kind": "image", "asset": "sky", "rect": [0, 72, 1280, 696], "fit": "cover"}`.

**Text over a picture.** OpenDash puts frosted glass behind any text or gauge that lies on a picture, just strong enough for it to read at its contrast floor (4.5:1 for text, 3:1 for gauges). You do not draw that glass; the check works out how strong it must be. If even the strongest glass cannot make it readable, the pack is refused (see [Over a picture](#over-a-picture)). So:

- keep the places where readouts sit calm: soft gradients, out-of-focus areas, no fine high-contrast detail;
- make a dark palette's pictures dark and a light palette's pictures light where text goes;
- remember that a mode colour sits on your picture too, and so does `ash`.

**What is never accepted**, whatever the check says: artwork you do not have the rights to, anything from the stock dashboard or another brand, and pictures that look like a warning lamp or a fault.

## 6. Offer several pictures: a picture set

A theme can offer up to 8 backgrounds and let the rider pick one in Settings. Each background can come with its own palettes, so a bright beach and a dark forest can each have colours that read on them:

```json
"backgrounds": [
 {"id": "sky", "name": "Sky",
  "dark": {"image": "sky"}, "light": {"image": "skyDay"},
  "palette": {"dark": "night", "light": "day"}},
 {"id": "hills", "name": "Hills",
  "dark": {"image": "hills"}, "light": {"image": "hillsDay"},
  "palette": {"dark": "night", "light": "day"}}
]
```

- Use `backgrounds` instead of `background`, never both.
- `id` names the background (letters, digits, `-`); `name` (up to 24 characters) is what the rider sees.
- `palette` pairs it with its palettes: one id in a theme with only dark or only light palettes (`"palette": "night"`), and `{"dark": ..., "light": ...}` in a theme with both. Name a palette on every background or on none.
- In a theme with both, one id makes a picture that is the same day and night: a night sky paired with a dark palette alone stays dark by day (`"palette": "night"`). This needs OpenDash after 0.6.0-beta.38.
- The theme starts on the first background, in its palettes.
- A picture is judged only under the palettes it is paired with: a light picture paired with a light palette is never checked against your dark one.

Picture sets need OpenDash after 0.6.0-beta.21; an older one refuses the pack as needing a newer OpenDash. Set `minOpenDash` to the build number of the first release that has them, so the gallery does not offer your theme to older ones; the maintainer can tell you the number in your pull request.

## 7. The charging and lock screens

**Charging.** `"charging": [ ...elements... ]` is a face of its own, shown while the scooter charges. It takes the same kinds as the dashboard, plus the charging bindings (`charging.soc`, `charging.fullAt`, `charging.rateKw`, ...). Leave it out and OpenDash draws its own charging screen in your colours.

**Lock.** The lock screen shows OpenDash's keypad on the right; your theme gives the ground and, if you like, a face on the left:

```json
"lock": {
 "background": {"image": "sky"},
 "elements": [
  {"kind": "readout", "bind": "lock.time", "rect": [0, 40, 560, 120], "size": 96, "color": "bone"}
 ]
}
```

- The face stands at `[96, 88, 580, 504]`, and rects in `lock.elements` are **relative to the face**: `[0, 40, ...]` is 40 px below the face's top-left corner. With `"host": {"lock": {"layout": "centre"}}` the keys move to the middle and the face is a band under them.
- The lock bindings are `lock.time`, `lock.date`, `lock.soc`, `lock.range`, `lock.charge` and a few more ([reference.md](reference.md#bindings)).
- OpenDash draws the keypad, Emergency and the way out over your ground, and a picture under them is held to the same contrast as on the dashboard (the regions are in [reference.md](reference.md#the-lock-screen)). Keep the keypad side of a lock picture calm.

**The lock follows the picture.** In a picture set, if you give no `lock.background`, the lock screen shows the picture the rider picked, and every picture is then checked on the lock screen too. Its colours are the picture's palette for the current appearance, or the lock palette you choose in `host.lock.palette`:

```json
"host": {"lock": {"palette": {"dark": "night", "light": "day"}}}
```

`host.lock.palette` is one palette id, or `{"dark": ..., "light": ...}` with one for each appearance of the dashboard (a dark palette for `dark`, a light one for `light`). A theme with its own `lock.background` keeps that ground whatever the rider picks. A rider's own lock picture, where your theme allows it (`"ownPicture": true`), still wins.

## 8. Check it on your computer

You need [Flutter](https://docs.flutter.dev/get-started/install) and OpenDash once:

```bash
git clone https://github.com/abhijithvijayan/opendash.git ~/opendash
cd ~/opendash && flutter pub get
```

### Quick: just your theme

OpenDash's renderer loads the gallery's own themes and its built-in Classic before it draws yours, so prepare it once (and again after you pull either repository), from `tool/`:

```bash
cd tool && dart pub get
dart run bin/gallery.dart assemble
~/opendash/scripts/prepare-theme-migrations.sh "$(cd .. && pwd)"
(cd ~/opendash && flutter pub get)
```

Then pack your folder into an `.odtheme` and draw it with OpenDash's own renderer:

```bash
dart run bin/gallery.dart pack ../packs/dusk ~/dusk.odtheme
export OPENDASH_THEME_PACKS="$(cd .. && pwd)/build/packs"
cd ~/opendash
flutter test test/tools/render_pack_test.dart \
  --dart-define=PACK=$HOME/dusk.odtheme --dart-define=OUT=$HOME/dusk-frames
```

Without those steps the renderer stops before drawing, with `No file or variants found for asset: assets/system/classic.odtheme` or `Theme fixtures are missing`.

It takes a minute or two. Then look in `~/dusk-frames/`:

- `refusals.txt`: empty if your theme passed; otherwise one refusal per line (below).
- one PNG for every scene, named `<screen>-<palette>-<scene>.png`: `1280x768-night-parked.png`, `800x480-day-riding.png`, `1280x768-night-lock-locked-full-and-charging.png`, ... Both screen sizes, every palette, parked, riding, under a warning, in a call, navigating, playing music, charging, locked, and the *extremes*: every value at its longest, empty and full battery, every warning at once. A theme that passes can still look wrong; look at all of them.

A refused theme is not drawn, so fix `refusals.txt` first.

### Before you send it: the gallery's check

This is exactly what runs on your pull request. Add your catalogue entry ([step 9](#9-send-it)) first, then from `tool/`:

```bash
dart run bin/gallery.dart assemble
OPENDASH_DIR=~/opendash dart run bin/gallery.dart check
```

`assemble` packs every theme in the gallery and checks the catalogue and licences; `check` prepares the OpenDash checkout if it has not been (the steps above), then runs OpenDash's check on each and stops at the first theme refused, printing its refusals. It checks every theme in the gallery, so it takes a while. The frames land in `build/render/<id>/` (named as above, with `refusals.txt`), and the gallery's small preview of each theme in `build/previews/<id>-<version>.png`: the 1280x768 parked scene in your first dark palette.

The check on your pull request runs the OpenDash commit pinned in [.github/workflows/check.yml](../.github/workflows/check.yml) (`OPENDASH_REF`). If your result differs from the pull request's, check out that commit in `~/opendash`.

## Reading a refusal

Each refusal is one line:

```
textFit at dash.elements[0] (readout hero.text): "199" at 96 px takes 166x104; the rect is 120x80.
```

- **`textFit`**: the rule broken ([all rules](reference.md#refusal-rules)).
- **`dash.elements[0] (readout hero.text)`**: where. `dash.elements[0]` is the first element of the dashboard (counting from 0), and the brackets say what it is, so you can find it.
- **`(parked)`** after the place, if there: the scene where it happens.
- **`[night]`**, if there: the palette it happens in.
- After the colon: what is wrong, with the numbers.

Fix the first few and check again: one mistake (a palette, a rect) often causes several lines, and the check lists at most 50.

## Common refusals and how to fix them

The wording below is OpenDash's own.

### Text too wide

```
textFit at dash.elements[0] (readout hero.text): "199" at 96 px takes 166x104; the rect is 120x80.
```

The widest value (`"199"`) at that size needs 166 x 104 and the rect is 120 x 80. Make the rect at least as big as it says, or the `size` smaller. The widest reading of every binding is in [reference.md](reference.md#bindings): plan your rects for those, not for today's value.

### Text too small

```
textFloor at dash.elements[1] (readout hero.unit): Text of 18 px; text is at least 20 anywhere.
textFloor at dash.elements[1] (readout hero.unit) (riding): Shown on the move at 22 px; a figure there is at least 26.
```

Raise `size` to the floor it names: 20 anywhere, 26 for a figure shown while riding.

### A key too small

```
touchFloor at dash.elements[3] (control modeBadge): The control is 60x60; a modeBadge takes a touch in at least 80x80.
```

Make the control's rect at least the size it names. The room each control needs is in [reference.md](reference.md#controls).

### Under one of OpenDash's layers

```
underCore at dash.elements[2] (label "SPORT") (parked): Lies under core's tell-tales (Rect.fromLTRB(64.0, 72.0, 712.0, 108.0)).
underCore at dash.elements[4] (readout battery.soc) (parked): Lies under core's status strip (Rect.fromLTRB(0.0, 0.0, 1280.0, 72.0)).
```

`Rect.fromLTRB(left, top, right, bottom)` is the layer's box. Move the element out of it. The scene in brackets says when: a layer such as the navigation bar is there only while navigating, so `"when": "navIdle"` on the element can also fix it. The layers are in [reference.md](reference.md#cores-layers).

### Overlapping

```
overlap at dash.elements[5] (bar battery.level) (riding): Lies over dash.elements[4] (readout battery.soc).
overlap at dash.elements[0] (shape rect): Is drawn over dash.elements[1] (readout hero.text): list what decorates before what it lies under.
```

Two things that show together may not overlap: move one, or give them `when` conditions that never hold together. A shape or image listed after the text it covers is drawn on top of it: move it earlier in the list.

### Off the screen

```
offCanvas at dash.elements[2] (readout clock): Reaches past the face: Rect.fromLTRB(1200.0, 300.0, 1400.0, 360.0) is not inside Rect.fromLTRB(0.0, 0.0, 1280.0, 768.0).
```

The rect goes past the canvas (or, inside a control, a page or a group, past what holds it). Bring it inside.

### A must-have missing

```
mustHave at dash (parked): Not shown here in every mode, outside pages: the speed (hero.text, at 26 px or more), the battery (battery.soc).
mustHave at dash.elements[0] (readout hero.text): Lies where core's banner and call bar reach (Rect.fromLTRB(0.0, 72.0, 1280.0, 216.0)), which fades it: a must-have stays in view.
```

The speed, its unit, the mode and the battery must show in every mode, outside `pages`, and below y = 216. An element with `"when": "mode:SPORT"` does not count for the other modes.

### A label with figures, or too long

```
label at dash.elements[2] (label "Mode 2 Sport!!").text: A label is at most 12 characters; "Mode 2 Sport!!" has 14.
label at dash.elements[2] (label "MODE2").text: The label "MODE2" has a digit; a label may not, so it never reads as a figure.
```

A label is a word of yours: at most 12 characters, no digits. Every number on the dashboard comes from a binding, so a rider can trust it.

### Colour contrast

```
contrast at dash.elements[0] (readout hero.text) [night]: ash on the ground (ink): 1.91:1, needs 4.5:1.
palette at palettes[night] [night]: captions on the ground: 1.91:1, needs 4.5:1
```

The first colour is too close to what is under it. Note that it may not be the colour you gave: OpenDash draws some values in `ash`, `warning` or `critical` when it needs to (a stale value, a low battery), so those are checked too. Make `ash` lighter on a dark palette (darker on a light one), or the ground darker. The `palette` lines are about the palette alone (see [step 2](#2-choose-your-colours)).

### Colours a rider could mistake

```
palette at palettes[day] [day]: Two colours a rider could take for each other (deuteranopia ECO and DIY): deuteranopia ECO~DIY.
palette at palettes[day] [day]: Two colours a rider could take for each other (deuteranopia SPORT and critical): deuteranopia SPORT~critical.
```

To a rider with that kind of colour blindness (deuteranopia and protanopia are red-green, tritanopia blue-yellow), the two look alike. Move one in hue or lightness: blues and oranges stay apart for red-green colour blindness; reds and greens of the same lightness do not. `DIY` is the DIY mode colour; give your own with `diy` if OpenDash's does not suit your palette.

### Over a picture

```
picture at dash.elements[3] (label "BATTERY") [day]: ash over the picture "hillsDay" does not reach 4.5:1 even over the theme surface.
picture at lock.keypad-1-1 [day]: On the lock screen over "Hills": ash over the picture does not reach 4.5:1 even over the theme surface.
```

Even OpenDash's strongest frosted glass cannot make that colour readable on that part of the picture: it is too busy, or too close to the text's lightness. Calm or darken (lighten, on a light palette) the picture where the element sits, move the element to a calmer area, or use a colour with more contrast. The `lock.` lines are OpenDash's lock keys and face over a picture the lock screen shows: keep that side of the picture calm.

### Picture sets

```
badValue at backgrounds: Name a palette on every background or on none: the rider picks one or the other.
badValue at backgrounds[1].palette.dark: "day" is a light palette.
```

See [step 6](#6-offer-several-pictures-a-picture-set).

### Too big, too many

```
tooBig at file: A pack may be at most 4 MB.
cap at assets: At most 8 pictures; this has 9.
picture at assets.sky: A picture is at most 1280x768; this is 1920x1080.
```

Resize to 1280 x 768 and save as WebP at a lower quality, or use fewer pictures.

### "needs a newer OpenDash"

```
unknownKey at dash.elements[0] (readout hero.text).colour: "colour" is not something this OpenDash knows: the pack needs a newer OpenDash.
```

Usually a misspelt key (here `colour` for `color`): every key is in [reference.md](reference.md). If it is a key that is new in OpenDash, check against a newer OpenDash and set `minOpenDash`.

### Appearance

```
appearance at appearance: Says "both", but the palettes are 0 light of 1.
```

`appearance` must match your palettes ([step 3](#3-night-and-day)).

## 9. Send it

1. Put your theme in `packs/<id>/` (`pack.json` and its pictures). If you made an `.odtheme` some other way, `dart run bin/gallery.dart unpack ~/dusk.odtheme ../packs/dusk` turns it into that folder.
2. Add `catalog/<id>.json`:

   ```json
   {"kind": "hosted", "id": "dusk", "version": 1}
   ```

3. Commit with a sign-off (`git commit -s`) and open a pull request. The check runs and posts how your theme looks, on both screens and in every palette; the maintainer reviews those pictures.

[CONTRIBUTING.md](../CONTRIBUTING.md) has the rest: keeping the file in your own releases (`linked`), updates, licences and removal. To publish themes yourself without the gallery, see [source-template/](../source-template/).

## Where next

- [reference.md](reference.md): every key, binding, control, condition, layer and limit, generated from OpenDash's code.
- [format-1.md](format-1.md): the format in words.
- The gallery's own themes in [packs/](../packs/) are full examples to read.
