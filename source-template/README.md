# A theme source of your own

This repository publishes your [OpenDash](https://github.com/abhijithvijayan/opendash) themes yourself, signed, on GitHub Pages, without listing them in the [OpenDash theme gallery](https://github.com/abhijithvijayan/opendash-themes). Riders add your source in the [OpenDash Companion](https://github.com/abhijithvijayan/opendash-companion) app, by a link you share, and send your themes to their scooter from there.

OpenDash checks every theme on the scooter, whoever made it: a theme it refuses is never drawn, and the companion tells the rider which rule it broke. Your signature proves a list is yours; it does not vouch for the themes in it, which are judged like any other.

## What is in here

```
packs/                           your .odtheme files, one per theme (any file name)
.github/workflows/publish.yml    on every push to main: lists packs/ in index.json,
                                 signs it, checks the signature, publishes on Pages
```

## Set it up once

1. **Make a repository** from this one: **Use this template** on GitHub, or copy these files to the top of a new repository.
2. **Make a key** on your own computer, and keep `source-key.pem` private: never commit it.

   ```bash
   openssl genpkey -algorithm ed25519 -out source-key.pem
   openssl pkey -in source-key.pem -pubout -outform DER | tail -c 32 | base64
   ```

   The second line prints your **public key**. Riders pin it when they add your source, and a list not signed with it is refused. Keep a backup of `source-key.pem`: if you lose it, riders have to add your source again as a new one.
3. **Give the repository the key**: Settings → Environments → New environment, named `source`. In it, add the secret `SOURCE_SIGNING_KEY` with the whole PEM file as its value, and the variable `SOURCE_PUBLIC_KEY` with the public key. Under Deployment branches and tags, allow only `main`.
4. **Turn on Pages**: Settings → Pages → Source: GitHub Actions.
5. Optionally, set the repository variable `SOURCE_NAME` (Settings → Secrets and variables → Actions → Variables; at most 24 characters): the name riders see. It defaults to the repository's name.

## Make a theme

A theme is one `.odtheme` file: JSON with your colours, layout and pictures, never code. The gallery's guide, **[Make your first theme](https://github.com/abhijithvijayan/opendash-themes/blob/main/docs/make-a-theme.md)**, goes from a starter to a finished theme, and **[the reference](https://github.com/abhijithvijayan/opendash-themes/blob/main/docs/reference.md)** lists every key, binding and limit OpenDash accepts.

The guide keeps a theme as a folder (`pack.json` naming its pictures by file); here you publish the packed `.odtheme`. To pack a folder, with [Dart](https://dart.dev/get-dart) or Flutter installed:

```bash
git clone https://github.com/abhijithvijayan/opendash-themes.git
cd opendash-themes/tool && dart pub get
dart run bin/gallery.dart pack ~/my-themes/dusk ~/dusk.odtheme
```

A theme without pictures needs no packing: its `pack.json` is the `.odtheme`.

## Check a theme before you publish

The workflow here does not run OpenDash's check, so run it yourself. It draws the theme the way the scooter does, with OpenDash's own code (you need [Flutter](https://docs.flutter.dev/get-started/install)):

```bash
git clone https://github.com/abhijithvijayan/opendash.git ~/opendash
# OpenDash's renderer needs the gallery's themes and its built-in Classic.
# Run these from the gallery clone's tool/ folder (see "Make a theme" above):
dart pub get && dart run bin/gallery.dart assemble
~/opendash/scripts/prepare-theme-migrations.sh "$(cd .. && pwd)"
export OPENDASH_THEME_PACKS="$(cd .. && pwd)/build/packs"
cd ~/opendash && flutter pub get
flutter test test/tools/render_pack_test.dart \
  --dart-define=PACK=$HOME/dusk.odtheme --dart-define=OUT=$HOME/dusk-frames
```

`~/dusk-frames/refusals.txt` is empty when the theme passes; otherwise each line is a rule it broke, explained in the guide's [Reading a refusal](https://github.com/abhijithvijayan/opendash-themes/blob/main/docs/make-a-theme.md#reading-a-refusal). The PNGs beside it are every scene on both screen sizes and in every palette: look at them all.

Check against the OpenDash release your riders have (`git checkout <tag>` in `~/opendash`). A theme that uses something newer than some riders have should set `minOpenDash`, so it is not offered to them.

## Publish

Put your `.odtheme` files in `packs/` and push to `main`. The workflow:

- refuses a file over 4 MB (the most OpenDash takes), an `id` or `version` not as the format says, or two files with the same `id`;
- writes `index.json`, with `issued` one above the live list's (a phone refuses a list older than one it has seen);
- signs it with `SOURCE_SIGNING_KEY`, checks the signature against `SOURCE_PUBLIC_KEY`, and stops if they do not match;
- publishes:

```
https://<you>.github.io/<repo>/index.json
https://<you>.github.io/<repo>/index.json.sig
https://<you>.github.io/<repo>/packs/<id>-<version>.odtheme
```

**To update a theme**, raise `version` inside the file and push. Riders are offered the update; it is never applied without them. Never publish different bytes under a version already published.

**To remove a theme**, delete its file and push. Riders who installed it keep it.

## Share it

Give riders this link; the companion opens it:

```
opendash-source:?url=https://<you>.github.io/<repo>/index.json&key=<public key>&name=<name>
```

or the list's address with the key after a `#`:

```
https://<you>.github.io/<repo>/index.json#key=<public key>&name=<name>
```

Write each `+` in the public key as `%2B` and each space in the name as `%20`: in a link, a bare `+` reads as a space. The key in the link is what riders pin, so share it only from places that are yours.

## When something goes wrong

- **"the source environment has no SOURCE_SIGNING_KEY"**: the secret is missing, misnamed, or not in the `source` environment.
- **"signed with …, but SOURCE_PUBLIC_KEY is …"**: the variable does not hold the public key of the secret's private key. Print it again from `source-key.pem` (step 2).
- **"… answered 403"** (or another number) for the live list: GitHub Pages is not turned on, or failed. Nothing published yet (404) is fine.
- **A rider sees a theme refused**: run the check above on that exact file; the companion shows the rule it broke.

## Licence

The workflow and this README come from the [OpenDash theme gallery](https://github.com/abhijithvijayan/opendash-themes) (GPL-3.0). Your themes are yours: give their licence in each theme's `credits.license`.
