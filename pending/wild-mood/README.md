# Wild Mood (pending: not published)

**Not in the gallery.** Nothing under `pending/` is packed, checked, indexed or
published: the tooling reads only `catalog/` and `packs/`.

Wild Mood was built as a theme pack from OpenDash pull request #16 (its
contributor's design and pictures). It moves into `packs/wild-mood/`, with a
`catalog/wild-mood.json` entry, only when **all** of these hold:

1. **The contributor consents** to the gallery publishing it, in writing on
   the gallery pull request that adds it (ideally they open that pull request
   themselves, signed off under the DCO, as CONTRIBUTING.md asks).
2. **The licence is confirmed.** `credits.license` says `GPL-3.0` only because
   the original pull request was offered under OpenDash's licence. The
   contributor chooses: an SPDX licence from CONTRIBUTING.md, or
   `LicenseRef-OpenDash-Gallery-1.0`.
3. **The author line is theirs.** `credits.author` is a placeholder
   ("the Wild Mood contributor (PR 16)") until they say how to be credited.
4. **Third-party artwork is confirmed.** `credits.thirdParty` lists the icons as
   the pull request's NOTICE states them (MIT, the SVG Repo licence, CC BY
   3.0); the contributor confirms those sources and that the photographs and
   wreaths are theirs to license.

- `pack/` is the source folder (`pack.json` and its four pictures), unpacked
  byte-exact from the staged `wild-mood.odtheme`: `dart run bin/gallery.dart
  pack ../pending/wild-mood/pack wild-mood.odtheme` (from `tool/`) gives the
  same file back.
- `make_pack.py` and `make_pictures.sh` are how it was made, kept for the
  record; they write into a `pictures/` folder and an `.odtheme` beside them,
  not into `pack/`.
- `STAGING-NOTES.md` is the note it carried before.
