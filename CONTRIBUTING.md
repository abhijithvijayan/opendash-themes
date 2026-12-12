# Adding a theme to the gallery

The gallery is the list of theme packs every OpenDash dashboard can browse
under Settings → Display → More themes, and the OpenDash companion app can
send. A theme pack is one `.odtheme` file: data, never code.

New to themes? Start with **[Make your first theme](docs/make-a-theme.md)**,
which goes from [starter/](starter/) to a pull request. The format is in
[docs/format-1.md](docs/format-1.md), and every key, binding and limit in
[docs/reference.md](docs/reference.md).

What makes a pack safe to ride with is OpenDash's own check, which runs on
every scooter whoever sent the pack. This repository runs the same check
first, so you hear about a problem in your pull request and not from a rider.
The maintainer reviews the **pictures** the check renders, not code.

## One pull request, one entry

Every theme is one file in `catalog/`, named `<id>.json`, of one kind:

### `hosted`: the pack lives here

```json
{"kind": "hosted", "id": "dusk", "version": 1}
```

and its source in `packs/dusk/`: `pack.json` (your `.odtheme` with each
picture's `"data"` replaced by `"file": "<name>"`) and the picture files
beside it. To turn an `.odtheme` into that folder, from `tool/`:

```bash
dart run bin/gallery.dart unpack ~/dusk.odtheme ../packs/dusk
```

### `linked`: you keep the file in your own GitHub releases

```json
{"kind": "linked", "id": "dusk", "version": 3,
 "url": "https://github.com/you/your-themes/releases/download/v3/dusk.odtheme",
 "sha256": "<sha256 of that file>", "bytes": 812345}
```

The gallery fetches that release file, checks it is exactly those bytes, runs
the same check, and from then on **serves its own copy**: no scooter or phone
ever asks your address. Because the gallery passes a copy on, a linked entry
needs the same sign-off and the same licence as a hosted one.

`shasum -a 256 dusk.odtheme` (macOS) or `sha256sum dusk.odtheme` (Linux) gives
the hash; `wc -c` the size.

### `paid`: reserved

A `paid` kind is reserved for a later listing of themes sold elsewhere. It is
not taken yet; the tooling skips any kind it does not know.

## An update

A pull request that raises `version` in the pack and in its entry (and, for a
linked one, `url`, `sha256` and `bytes`). A version only goes up; a published
version never changes its bytes. Riders are offered the update; it is never
applied without them.

## Sign-off and licence (both required, checked by CI)

- **Every commit is signed off** under the
  [Developer Certificate of Origin](https://developercertificate.org/): commit
  with `git commit -s`, which adds `Signed-off-by: Your Name <you@example.com>`
  matching the commit's author. You state the work is yours to submit.
- **`credits.license`** in the pack is either an SPDX identifier from this
  list: `CC0-1.0`, `CC-BY-4.0`, `CC-BY-SA-4.0`, `CC-BY-NC-4.0`,
  `CC-BY-NC-SA-4.0`, `CC-BY-ND-4.0`, `CC-BY-NC-ND-4.0`, `MIT`, `Apache-2.0`,
  `BSD-2-Clause`, `BSD-3-Clause`, `ISC`, `Unlicense`, `GPL-3.0`,
  `GPL-3.0-only`, `GPL-3.0-or-later`, `AGPL-3.0-only`, `AGPL-3.0-or-later`,
  `MPL-2.0`, `OFL-1.1`; or `LicenseRef-OpenDash-Gallery-1.0`
  ([LICENSES/](LICENSES/LicenseRef-OpenDash-Gallery-1.0.txt)) if you keep
  your rights and only let the project host and pass on the unmodified pack.
- Artwork you did not make goes in `credits.thirdParty` with its author and
  licence.

A pack need not be open. "Closed" is a licence, not a secret: a pack is
readable JSON on every phone and scooter that has it, and nothing stops a copy.
Your working files (layered art, design-tool projects) are never asked for.

## What CI does

On your pull request: the sign-off and licence checks, packing (or fetching
and verifying a linked file), OpenDash's own check, and pictures of every
scene (both panel sizes, every palette, the data at its extremes) posted on
the pull request. To run the check yourself, with an OpenDash checkout:

```bash
cd tool
dart pub get
dart run bin/gallery.dart assemble
OPENDASH_DIR=~/opendash dart run bin/gallery.dart check
```

The frames land in `build/render/<id>/`, with OpenDash's refusals, if any, in
`refusals.txt` there; the gallery's preview of each pack in
`build/previews/<id>-<version>.png`. To draw one pack quickly while you work,
see [Check it on your computer](docs/make-a-theme.md#8-check-it-on-your-computer).

### The reference

[docs/reference.md](docs/reference.md) is generated from the OpenDash commit
CI pins (`OPENDASH_REF` in `.github/workflows/check.yml`), and CI fails when
it differs. After raising that pin, write it again from `tool/` and commit it:

```bash
OPENDASH_DIR=~/opendash dart run bin/gallery.dart reference
```

## What the maintainer refuses by eye

What no check can see:

- stock or brand artwork (the scooter maker's, or anyone's logos and marks);
- pictures that read as a warning light, a lamp or a fault;
- offensive content;
- a missing or unclear licence, or artwork whose source is not credited.

## Removal

Open an issue or pull request asking for your theme to be removed. It leaves
what the gallery publishes; copies already installed stay with their riders.
