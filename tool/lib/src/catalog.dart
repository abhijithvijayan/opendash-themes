// catalog/<id>.json: one file per gallery entry.
//
//   hosted  {"kind": "hosted", "id": "cockpit", "version": 1}
//           the pack's source is packs/<id>/ (pack.json and its pictures)
//   linked  {"kind": "linked", "id": "dusk", "version": 3,
//            "url": "https://github.com/<owner>/<repo>/releases/download/<tag>/<file>.odtheme",
//            "sha256": "<hex>", "bytes": 812345}
//           the author keeps the file in their own releases; the gallery
//           fetches it, checks it is those bytes, and serves its own copy
//
// Either kind may say `"channel": "beta"`: shown only to riders on OpenDash's
// beta channel. Without it, `stable`.
//
// Any other kind (`paid` is reserved) is skipped, never an error: a newer
// catalogue must not break an older tool.

import 'dart:convert';
import 'dart:io';

const knownKinds = {'hosted', 'linked'};
const knownChannels = {'stable', 'beta'};

final idPattern = RegExp(r'^[a-z][a-z0-9-]{2,23}$');
final shaPattern = RegExp(r'^[0-9a-f]{64}$');

/// Where a linked pack may come from: a file of a GitHub release.
final linkedUrlPattern = RegExp(r'^https://github\.com/[A-Za-z0-9._-]+/[A-Za-z0-9._-]+/releases/download/[^/?#\s]+/[^/?#\s]+\.odtheme$');

class CatalogError implements Exception {
  CatalogError(this.message);
  final String message;
  @override
  String toString() => message;
}

class Entry {
  const Entry({required this.kind, required this.id, required this.version, this.url, this.sha256, this.bytes, this.channel = 'stable'});
  final String kind, id;

  /// `stable` or `beta`.
  final String channel;
  final int version;

  /// Linked only.
  final String? url, sha256;
  final int? bytes;

  bool get hosted => kind == 'hosted';
}

/// One entry file. Null for a kind this tool does not know (skipped).
Entry? readEntry(String fileName, String text) {
  final Object? j;
  try {
    j = jsonDecode(text);
  } on FormatException catch (e) {
    throw CatalogError('$fileName: not JSON (${e.message})');
  }
  if (j is! Map<String, Object?>) throw CatalogError('$fileName: not a JSON object');
  final kind = j['kind'];
  if (kind is! String) throw CatalogError('$fileName: no "kind"');
  if (!knownKinds.contains(kind)) return null;
  final id = j['id'], version = j['version'];
  if (id is! String || !idPattern.hasMatch(id)) throw CatalogError('$fileName: "id" must match ${idPattern.pattern}');
  if (fileName != '$id.json') throw CatalogError('$fileName: the file must be named $id.json');
  if (version is! int || version < 1) throw CatalogError('$fileName: "version" must be a whole number from 1');
  final allowed = kind == 'hosted' ? {'kind', 'id', 'version', 'channel'} : {'kind', 'id', 'version', 'url', 'sha256', 'bytes', 'channel'};
  for (final k in j.keys) {
    if (!allowed.contains(k)) throw CatalogError('$fileName: unknown key "$k" for a $kind entry');
  }
  final channel = j['channel'] ?? 'stable';
  if (channel is! String || !knownChannels.contains(channel)) throw CatalogError('$fileName: "channel" is "stable" or "beta"');
  if (kind == 'hosted') return Entry(kind: kind, id: id, version: version, channel: channel);
  final url = j['url'], sha = j['sha256'], bytes = j['bytes'];
  if (url is! String || !linkedUrlPattern.hasMatch(url)) {
    throw CatalogError('$fileName: "url" must be an https GitHub release file ending .odtheme');
  }
  if (sha is! String || !shaPattern.hasMatch(sha)) throw CatalogError('$fileName: "sha256" must be 64 lower-case hex');
  if (bytes != null && (bytes is! int || bytes < 1)) throw CatalogError('$fileName: "bytes" must be a positive whole number');
  return Entry(kind: kind, id: id, version: version, url: url, sha256: sha, bytes: bytes as int?, channel: channel);
}

/// Every entry in [dir] (catalog/), sorted by id, and the files skipped for
/// an unknown kind.
({List<Entry> entries, List<String> skipped}) readCatalog(Directory dir) {
  final entries = <Entry>[], skipped = <String>[];
  final files = dir.existsSync() ? (dir.listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList()..sort((a, b) => a.path.compareTo(b.path))) : <File>[];
  final ids = <String>{};
  for (final f in files) {
    final name = f.uri.pathSegments.last;
    final e = readEntry(name, f.readAsStringSync());
    if (e == null) {
      skipped.add(name);
      continue;
    }
    if (!ids.add(e.id)) throw CatalogError('$name: a second entry for "${e.id}"');
    entries.add(e);
  }
  entries.sort((a, b) => a.id.compareTo(b.id));
  return (entries: entries, skipped: skipped);
}

/// What a published index says of an id: its version and file hash.
typedef Published = Map<String, ({int version, String sha256})>;

/// The published index's packs by id (any kind it lists), and its `issued`.
({int issued, Published packs}) readPublished(String text) {
  final j = jsonDecode(text);
  if (j is! Map || j['issued'] is! int || j['packs'] is! List) throw CatalogError('the published index cannot be read');
  final packs = <String, ({int version, String sha256})>{};
  for (final p in j['packs'] as List) {
    if (p is Map && p['id'] is String && p['version'] is int && p['sha256'] is String) {
      packs[p['id'] as String] = (version: p['version'] as int, sha256: p['sha256'] as String);
    }
  }
  return (issued: j['issued'] as int, packs: packs);
}

/// An entry against what is published: a version never goes down, and the
/// same version is the same file.
void checkAgainstPublished(String id, int version, String sha256, Published published) {
  final was = published[id];
  if (was == null) return;
  if (version < was.version) throw CatalogError('$id: version $version is below the published ${was.version}');
  if (version == was.version && sha256 != was.sha256) {
    throw CatalogError('$id: version $version is published with other bytes; raise the version for a change');
  }
}
