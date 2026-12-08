# OpenDash themes

The gallery of theme packs for [OpenDash](https://github.com/abhijithvijayan/opendash),
the dashboard for the Ola S1 Pro Gen 1 head unit. Riders browse it on the
scooter (Settings → Display → More themes) and in the OpenDash companion app.

A theme pack is one `.odtheme` file: data drawn by OpenDash, never code.
OpenDash checks every pack itself, on the scooter, before a rider can try it:
text and touch sizes, contrast on every palette and picture, colour vision,
nothing over its safety layers. A pack the check refuses is never drawn.

- **Add a theme:** [CONTRIBUTING.md](CONTRIBUTING.md).
- **The format:** [docs/format-1.md](docs/format-1.md).
- **Start from:** [starter/](starter/) (Classic, recoloured).
- **Run your own source** instead of listing here: [source-template/](source-template/).

## What is published

`https://abhijithvijayan.github.io/opendash-themes/themes/v1/`, and the same
tree on the OpenDash release mirror (`/themes/v1/`):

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

## Layout of this repository

```
catalog/<id>.json     one entry per theme: hosted or linked
packs/<id>/           hosted packs' sources (pack.json + pictures)
pending/              not published (waiting on consent or a licence)
starter/              a pack to copy
source-template/      run a signed source of your own
tool/                 packs, fetches, checks, indexes and signs (Dart)
docs/                 the format
LICENSES/             the gallery licence (draft)
```

## Publishing (maintainer)

A merge to `main` runs `.github/workflows/publish.yml`: assemble, OpenDash's
check, the site tree, a signature with the key in the protected `gallery`
environment, checked against the public key OpenDash carries, then GitHub
Pages.
