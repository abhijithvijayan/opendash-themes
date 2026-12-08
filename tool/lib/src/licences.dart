// What `credits.license` may say. Merging is a grant to distribute: either an
// SPDX licence that allows passing the unmodified file on, or the gallery's
// own LicenseRef-OpenDash-Gallery-1.0 for authors who keep their rights.

const galleryLicence = 'LicenseRef-OpenDash-Gallery-1.0';

const allowedLicences = {
  galleryLicence,
  'CC0-1.0',
  'CC-BY-4.0',
  'CC-BY-SA-4.0',
  'CC-BY-NC-4.0',
  'CC-BY-NC-SA-4.0',
  'CC-BY-ND-4.0',
  'CC-BY-NC-ND-4.0',
  'MIT',
  'Apache-2.0',
  'BSD-2-Clause',
  'BSD-3-Clause',
  'ISC',
  'Unlicense',
  'GPL-3.0',
  'GPL-3.0-only',
  'GPL-3.0-or-later',
  'AGPL-3.0-only',
  'AGPL-3.0-or-later',
  'MPL-2.0',
  'OFL-1.1',
};

/// Null when [pack]'s licence is one the gallery takes, else why not.
String? licenceProblem(Map<String, Object?> pack) {
  final credits = pack['credits'];
  final licence = credits is Map ? credits['license'] : null;
  if (licence is! String || licence.trim().isEmpty) return 'credits.license is missing';
  if (!allowedLicences.contains(licence)) {
    return 'credits.license "$licence" is not one the gallery takes: an SPDX id from CONTRIBUTING.md, or $galleryLicence';
  }
  return null;
}
