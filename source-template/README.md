# A theme source of your own

Publish your theme packs yourself, signed, on GitHub Pages, without listing
them in the gallery. Riders add your source in the OpenDash companion app (by
a link you share) and send your themes to their scooter from there. The
scooter checks every pack itself, whoever made it.

## Set it up once

1. **Make a repository** from this folder: copy `source-template/` into a new
   repository of your own (its contents at the top level).
2. **Make a key** on your own computer, and keep `source-key.pem` private:

   ```bash
   openssl genpkey -algorithm ed25519 -out source-key.pem
   openssl pkey -in source-key.pem -pubout -outform DER | tail -c 32 | base64
   ```

   The second line prints your **public key**. Riders pin it when they add
   your source: if you ever lose the private key, your source has to be added
   again as a new one.
3. **Add the key as a secret**: Settings → Environments → New environment
   `source`, then add the secret `SOURCE_SIGNING_KEY` with the whole PEM file
   as its value, and the variable `SOURCE_PUBLIC_KEY` with the public key.
   Under Deployment branches, allow only `main`.
4. **Turn on Pages**: Settings → Pages → Source: GitHub Actions.
5. Optionally set the repository variable `SOURCE_NAME` (at most 24
   characters; shown to riders). It defaults to the repository's name.

## Publish

Put your `.odtheme` files in `packs/` (one per theme, any file name) and push
to `main`. The workflow writes `index.json`, signs it, checks the signature
against your public key, and publishes:

```
https://<you>.github.io/<repo>/index.json
https://<you>.github.io/<repo>/index.json.sig
https://<you>.github.io/<repo>/packs/<id>-<version>.odtheme
```

To update a theme, raise its `version` inside the file and push: riders are
offered the update; it is never applied without them.

## Share it

Give riders this link (the companion opens it):

```
opendash-source:?url=https://<you>.github.io/<repo>/index.json&key=<public key>&name=<name>
```

or the index address with the key after a `#`:

```
https://<you>.github.io/<repo>/index.json#key=<public key>&name=<name>
```

## Before you publish

Check a pack the way the scooter will, with an OpenDash checkout and the
gallery's tooling (`CONTRIBUTING.md` in the gallery, "What CI does"). A pack
the scooter refuses is never drawn, and the companion tells the rider which
rule it broke.
