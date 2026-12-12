# Starter pack

`pack.json` is the smallest pack OpenDash takes: Classic's layout
(`"dash": {"base": "classic"}`) in one dark palette of its own. Copy the folder
to `packs/<your-id>/` and follow **[Make your first theme](../docs/make-a-theme.md)**,
which goes from here to a theme in the gallery: your colours, night and day,
your own layout, pictures, picture sets, the charging and lock screens,
checking it on your computer and fixing what the check refuses.

In short:

1. Change `id`, `name`, `blurb` and `credits`.
2. Change the colours, a little at a time, and check.
3. For a light side, add a palette with `"light": true` and set
   `"appearance": "both"`.
4. For your own layout, replace `dash` with `{"elements": [...]}`.
5. Pictures go in the folder and are named in `assets` with `"file"`.

Every key, binding and limit is in [docs/reference.md](../docs/reference.md).
Then add `catalog/<your-id>.json` and open a pull request
([CONTRIBUTING.md](../CONTRIBUTING.md)).

The starter is CC0: take it, no credit needed.
