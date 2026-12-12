<p align="center">
  <img src="assets/icon.svg" width="96" height="96" alt="OpenDash icon" />
</p>
<h1 align="center">OpenDash Themes</h1>
<p align="center">The theme gallery for OpenDash, the open-source dashboard for Ola S1 scooters</p>
<div align="center">
  <a href="https://github.com/abhijithvijayan/opendash-themes/blob/main/license">
    <img src="https://img.shields.io/github/license/abhijithvijayan/opendash-themes.svg" alt="LICENSE" />
  </a>
  <a href="https://github.com/abhijithvijayan/opendash-themes/actions/workflows/check.yml">
    <img src="https://github.com/abhijithvijayan/opendash-themes/actions/workflows/check.yml/badge.svg" alt="CHECK" />
  </a>
  <a href="https://twitter.com/intent/tweet?text=Check%20out%20OpenDash%20Themes%21%20by%20%40_abhijithv%0A%0AThemes%20for%20the%20open-source%20Ola%20S1%20dashboard%0Ahttps%3A%2F%2Fgithub.com%2Fabhijithvijayan%2Fopendash-themes%0A%0A%23OlaS1Pro%20%23EV">
     <img src="https://img.shields.io/twitter/url/http/shields.io.svg?style=social" alt="TWEET" />
  </a>
</div>
<h3 align="center">Made by <a href="https://twitter.com/_abhijithv">@abhijithvijayan</a></h3>
<p align="center">
  Donate:
  <a href="https://www.paypal.me/iamabhijithvijayan" target='_blank'><i><b>PayPal</b></i></a>,
  <a href="https://www.patreon.com/abhijithvijayan" target='_blank'><i><b>Patreon</b></i></a>
</p>
<p align="center">
  <a href='https://www.buymeacoffee.com/abhijithvijayan' target='_blank'>
    <img height='36' style='border:0px;height:36px;' src='https://bmc-cdn.nyc3.digitaloceanspaces.com/BMC-button-images/custom_images/orange_img.png' border='0' alt='Buy Me a Coffee' />
  </a>
</p>
<hr />

> **OpenDash is an independent community project. It is not made, endorsed or supported by Ola Electric.** Read the [disclaimer](#disclaimer).

## Table of Contents

- [What This Is](#what-this-is)
- [Getting a Theme](#getting-a-theme)
- [Themes](#themes)
- [Adding a Theme](#adding-a-theme)
- [Running Your Own Source](#running-your-own-source)
- [How It Works](#how-it-works)
- [Related Projects](#related-projects)
- [Issues](#issues)
- [Disclaimer](#disclaimer)
- [Trademarks](#trademarks)
- [License](#license)

## What This Is

[OpenDash](https://github.com/abhijithvijayan/opendash) is an open-source dashboard for Ola S1 scooters. This repository is its theme gallery: the list of themes every OpenDash dashboard can browse and install.

A theme is one `.odtheme` file. It is data that OpenDash draws, never code. OpenDash checks every theme itself, on the scooter, before a rider can try it: text and touch sizes, contrast on every palette and picture, colour vision, and nothing drawn over its safety layers. A theme the check refuses is never shown.

## Getting a Theme

- **On the scooter:** Settings → Display → More themes. Tap a theme to get it; it opens for a 30-second try, and you keep it with **Keep**.
- **From your phone:** the [OpenDash Companion](https://github.com/abhijithvijayan/opendash-companion) app lists the same themes and sends one to the scooter.

Updates are offered, never applied by themselves: a new version opens for a try beside the one you have, and replaces it only when you keep it.

## Themes

Each picture is the theme as OpenDash draws it on the 1280x768 screen, riding, from the gallery's own check.

### Apex

Bold, segmented and orange: a large speed readout, a segmented power bar across the top, the drive mode and battery in a block on the right, and media and shortcuts along the bottom. By [hrishiuttekar](https://github.com/hrishiuttekar), from the [Apex layout](https://github.com/hrishiuttekar/opendash/tree/feat/apex-layout).

| | |
|:---:|:---:|
| <img src="screenshots/apex-apex.png" width="420" alt="Apex theme, Apex" /><br />Apex | <img src="screenshots/apex-apex-light.png" width="420" alt="Apex theme, Apex Light" /><br />Apex Light |

### Cockpit

Twin chevrons around a big speed: speed fills the left chevron, power and regen the right, scaled to what your scooter has done. Trip and odometer at the sides, battery and range along the bottom. By [Yatin Manjunath](https://github.com/Yatinmanjunath8), from [#9](https://github.com/abhijithvijayan/opendash/pull/9).

| | |
|:---:|:---:|
| <img src="screenshots/cockpit-cockpit.png" width="420" alt="Cockpit theme, Cockpit" /><br />Cockpit | <img src="screenshots/cockpit-cockpit-light.png" width="420" alt="Cockpit theme, Cockpit Light" /><br />Cockpit Light |

### Pulse

Rings of dots around the speed that light with it, calm on the move and livelier at a stop. Battery and range either side, trip, odometer, power and motor below. By [Nivas](https://github.com/Nivas001), from [#8](https://github.com/abhijithvijayan/opendash/pull/8).

| | |
|:---:|:---:|
| <img src="screenshots/pulse-pulse.png" width="420" alt="Pulse theme, Pulse" /><br />Pulse | <img src="screenshots/pulse-pulse-light.png" width="420" alt="Pulse theme, Pulse Light" /><br />Pulse Light |

### Ember

A capsule of light over a sunset road around the speed, its ticks lighting with it. The same layout as Pulse. By [Nivas](https://github.com/Nivas001), from [#8](https://github.com/abhijithvijayan/opendash/pull/8).

| | |
|:---:|:---:|
| <img src="screenshots/ember-ember-dusk.png" width="420" alt="Ember theme, Ember Dusk" /><br />Ember Dusk | <img src="screenshots/ember-ember-day.png" width="420" alt="Ember theme, Ember Day" /><br />Ember Day |

### Blades

Mirrored banks of glass blades lean in toward the speed and light from the dial out as it rises; on a mode change they flip over one by one. The same layout as Pulse. By [Nivas](https://github.com/Nivas001), from [#8](https://github.com/abhijithvijayan/opendash/pull/8).

| | |
|:---:|:---:|
| <img src="screenshots/blades-blades.png" width="420" alt="Blades theme, Blades" /><br />Blades | <img src="screenshots/blades-blades-light.png" width="420" alt="Blades theme, Blades Light" /><br />Blades Light |

### Ribbon

Strands of light arch over the dash and fill from the left with the speed, swaying with the power. The same layout as Pulse. By [Nivas](https://github.com/Nivas001), from [#8](https://github.com/abhijithvijayan/opendash/pull/8).

| | |
|:---:|:---:|
| <img src="screenshots/ribbon-ribbon.png" width="420" alt="Ribbon theme, Ribbon" /><br />Ribbon | <img src="screenshots/ribbon-ribbon-light.png" width="420" alt="Ribbon theme, Ribbon Light" /><br />Ribbon Light |

### Terrain

Ridgelines under the speed that roll toward you as you ride and rise with the power, the nearer ones in the mode's colour. The same layout as Pulse. By [Nivas](https://github.com/Nivas001), from [#8](https://github.com/abhijithvijayan/opendash/pull/8).

| | |
|:---:|:---:|
| <img src="screenshots/terrain-terrain.png" width="420" alt="Terrain theme, Terrain" /><br />Terrain | <img src="screenshots/terrain-terrain-light.png" width="420" alt="Terrain theme, Terrain Light" /><br />Terrain Light |

### Wild Mood

A wildlife wreath round the speed, on foliage. By [himanshuksr0007](https://github.com/himanshuksr0007).

| | |
|:---:|:---:|
| <img src="screenshots/wild-mood-wild-mood.png" width="420" alt="Wild Mood theme, Wild Mood" /><br />Wild Mood | <img src="screenshots/wild-mood-wild-mood-day.png" width="420" alt="Wild Mood theme, Wild Mood Day" /><br />Wild Mood Day |

### Paper

A printed instrument: ink on paper, the speed set large between two rules, battery, mode and range in a ruled grid below. No colour but the mode. Built for the sun. By [abhijithvijayan](https://github.com/abhijithvijayan).

| | |
|:---:|:---:|
| <img src="screenshots/paper-graphite.png" width="420" alt="Paper theme, Graphite" /><br />Graphite | <img src="screenshots/paper-paper.png" width="420" alt="Paper theme, Paper" /><br />Paper |

### Chrono

A centre dial with a real scale, counted from your scooter's own top speed, and two small dials beside it for battery and power. Black by night, cream by day. By [abhijithvijayan](https://github.com/abhijithvijayan).

| | |
|:---:|:---:|
| <img src="screenshots/chrono-onyx.png" width="420" alt="Chrono theme, Onyx" /><br />Onyx | <img src="screenshots/chrono-cream.png" width="420" alt="Chrono theme, Cream" /><br />Cream |

### Segment

An 80s hi-fi display: a glowing figure over two tape-deck meters, power and battery, lit cells over their unlit ghosts. A mint glow at night, a grey-green LCD by day. By [abhijithvijayan](https://github.com/abhijithvijayan).

| | |
|:---:|:---:|
| <img src="screenshots/segment-glow.png" width="420" alt="Segment theme, Glow" /><br />Glow | <img src="screenshots/segment-lcd.png" width="420" alt="Segment theme, LCD" /><br />LCD |

### Nocturne

A night instrument: thin amber lines on true black, the speed in an outlined box between a battery tape and a power tape. Black on amber by day. By [abhijithvijayan](https://github.com/abhijithvijayan).

| | |
|:---:|:---:|
| <img src="screenshots/nocturne-amber-night.png" width="420" alt="Nocturne theme, Amber Night" /><br />Amber Night | <img src="screenshots/nocturne-amber-day.png" width="420" alt="Nocturne theme, Amber Day" /><br />Amber Day |

Every theme OpenDash ships, except Classic, is published here; OpenDash also carries them, so they work with no network.


## Adding a Theme

Themes are added by pull request. [CONTRIBUTING.md](CONTRIBUTING.md) has the steps and the terms; in short:

- **Start from** [starter/](starter/) and the guide, **[Make your first theme](docs/make-a-theme.md)**: colours, layout, pictures, the lock and charging screens, checking it yourself and fixing what the check refuses. Every key, binding and limit is in [docs/reference.md](docs/reference.md), generated from OpenDash's code.
- **The check runs on your pull request** with OpenDash's own code and posts how your theme looks on both screen sizes, in every palette. The maintainer reviews those pictures, not code.
- **Your rights:** a theme may be under an open licence, or you may keep your rights and give the gallery permission to share it (see [License](#license)). Every commit is signed off (`git commit -s`).
- **What is never accepted:** artwork you do not have the rights to, anything from the stock dashboard or another brand, and pictures that look like a warning or a tell-tale.

## Running Your Own Source

A theme does not have to be listed here. [source-template/](source-template/) is a repository to copy that publishes your own signed list of themes; riders add it in the companion app.

## How It Works

### What is published

`https://abhijithvijayan.github.io/opendash-themes/themes/v1/`, and the same
tree on the OpenDash release mirror (`/themes/v1/`). The GitHub Pages site also
mirrors first-party system pack definitions at `/system/<id>/pack.json`. They
are not signed gallery entries or rider-selectable themes; OpenDash bundles
Classic itself.

```
index.json            the list, signed
index.json.sig        Ed25519 over index.json's bytes, base64
packs/<id>-<v>.odtheme
previews/<id>-<v>.png 400x240, the pack as OpenDash draws it parked
```

`index.json`:

```json
{"format": 1, "name": "OpenDash gallery", "issued": 7, "packs": [
  {"id": "cockpit", "version": 1, "name": "Cockpit", "blurb": "…", "author": "…",
   "appearance": "both", "sha256": "<hex>", "bytes": 15335,
   "url": "packs/cockpit-1.odtheme", "preview": "previews/cockpit-1.png",
   "previewSha256": "<hex>", "minOpenDash": 0, "kind": "hosted"}
]}
```

- `url` and `preview` are relative to the index. They always name the
  gallery's own copy, for `linked` entries too.
- `issued` rises with every publish; a reader refuses one lower than it holds.
- A reader skips an entry of a `kind` it does not know (`paid` is reserved).
- OpenDash takes a pack only if its bytes hash to `sha256`, and decodes a
  preview only if it hashes to `previewSha256`, so all it reads is covered by
  the signature.

### Layout of this repository

```
catalog/<id>.json     one entry per theme: hosted or linked
packs/<id>/           hosted packs' sources (pack.json + pictures)
pending/              not published (waiting on consent or a licence)
starter/              a pack to copy
source-template/      run a signed source of your own
tool/                 packs, fetches, checks, indexes and signs (Dart)
docs/                 the guide, the format and the generated reference
LICENSES/             the gallery licence (draft)
```

### Publishing (maintainer)

A merge to `main` runs `.github/workflows/publish.yml`: assemble, OpenDash's
check, the site tree, a signature with the key in the protected `gallery`
environment, checked against the public key OpenDash carries, then GitHub
Pages.

## Related Projects

- [**OpenDash**](https://github.com/abhijithvijayan/opendash): the dashboard these themes are for
- [**OpenDash Companion**](https://github.com/abhijithvijayan/opendash-companion): the Android phone app that installs OpenDash and sends themes to it

## Issues

### 🐛 Bugs

A theme that looks wrong on your scooter: file an issue [here](https://github.com/abhijithvijayan/opendash-themes/issues/new) with the theme's name and version, your scooter and its software version (shown in Settings), and a photo if you can.

A problem with OpenDash itself goes to [OpenDash's issues](https://github.com/abhijithvijayan/opendash/issues).

## Disclaimer

The themes here are provided **as is**, without warranty of any kind, and you use them **entirely at your own risk**.

- OpenDash and this gallery are an independent, free and open-source community project. They are not made, endorsed, sponsored or supported by Ola Electric Mobility Ltd. or any of its affiliates.
- OpenDash checks every theme for readability before it can be shown, but no check can see everything a rider sees. Keep your eyes on the road, and go back to a theme you trust if one is hard to read where you ride.
- Each theme belongs to its author. The maintainer reviews what is listed here; themes from other sources are not reviewed.
- The authors and contributors are not liable for any damage, injury, loss, fine, or any other consequence of using a theme.

## Trademarks

Ola, Ola Electric, S1 and S1 Pro are trademarks of their respective owners. They are used here only to say which scooters OpenDash works with. That use does not imply any affiliation with or endorsement by them.

## License

Copyright © Abhijith Vijayan

The tools, workflows, templates and documents in this repository are free software: you can redistribute them and/or modify them under the terms of the GNU General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version. See the [GNU General Public License](license).

**The themes are not under that licence.** Each theme is under the licence its author chose, named in the theme's `credits.license`:

- an open licence such as [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) or [CC0](https://creativecommons.org/publicdomain/zero/1.0/); or
- the [OpenDash Gallery Licence](LICENSES/LicenseRef-OpenDash-Gallery-1.0.txt), for an author who keeps their rights: it lets this gallery, its mirror and the OpenDash apps pass the theme on unchanged, and riders use it. **It is a draft, not yet in force.**

Artwork inside a theme that its author did not make is credited, with its own licence, in the theme's `credits.thirdParty` and in OpenDash under Settings → Licences.
