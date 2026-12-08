# Starter pack

`pack.json` is the smallest pack OpenDash takes: Classic's layout
(`"dash": {"base": "classic"}`) in one palette of your own, dark only. Copy the
folder to `packs/<your-id>/`, then:

1. Change `id` (`[a-z][a-z0-9-]{2,23}`), `name`, `blurb` and `credits`.
2. Change the colours. Every palette has the fourteen roles in
   [docs/format-1.md](../docs/format-1.md); the check holds them to contrast
   and colour-vision floors, so change a little at a time and run the check.
3. For a light side, add a palette with `"light": true` and set
   `"appearance": "both"`.
4. For your own layout, replace `dash` with `{"elements": [...]}`: readouts,
   gauges, shapes, pictures and OpenDash's controls at fixed places on the
   1280x768 canvas (the format lists them all). Every face needs the speed,
   its unit, the mode and the battery.
5. Pictures go in the folder and are named in `assets` with `"file"`.

Then add `catalog/<your-id>.json` and open a pull request (CONTRIBUTING.md).

The starter is CC0: take it, no credit needed.
