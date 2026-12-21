// The steps from catalog/ to a signed site/themes/v1/, with first-party
// system packs mirrored under site/system/:
//
//   assemble  every entry's bytes (hosted: packed; linked: fetched and checked),
//             its id, version and licence held to the entry, into build/
//   check     each pack through OpenDash's own check and renderer; a preview
//   site      index.json with the packs and previews beside it, `issued`
//             one above the published index
//   sign      index.json.sig, verified against the gallery's public key

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'catalog.dart';
import 'fetch.dart';
import 'licences.dart';
import 'pack_source.dart';
import 'signing.dart';

class Built {
  Built(this.entry, this.bytes, this.pack);
  final Entry entry;
  final Uint8List bytes;
  final Map<String, Object?> pack;

  String get file => '${entry.id}-${entry.version}.odtheme';
  String get previewFile => '${entry.id}-${entry.version}.png';
  String get sha256 => sha256Hex(bytes);
}

/// [bytes] parsed and held to [e]: the same id and version, format 1, a
/// licence the gallery takes. OpenDash's own check comes after, in `check`.
Map<String, Object?> holdToEntry(Entry e, List<int> bytes) {
  final Object? j;
  try {
    j = jsonDecode(utf8.decode(bytes));
  } on FormatException catch (x) {
    throw CatalogError('${e.id}: the pack is not UTF-8 JSON (${x.message})');
  }
  if (j is! Map<String, Object?>) throw CatalogError('${e.id}: the pack is not a JSON object');
  if (j['format'] != 1) throw CatalogError('${e.id}: format ${j['format']}; the gallery takes format 1');
  if (j['id'] != e.id) throw CatalogError('${e.id}: the pack says id "${j['id']}"');
  if (j['version'] != e.version) throw CatalogError('${e.id}: the pack says version ${j['version']}, the entry ${e.version}');
  if (j['licensed'] != null) throw CatalogError('${e.id}: a licensed (paid) pack is not hosted by the gallery');
  if (licenceProblem(j) case final p?) throw CatalogError('${e.id}: $p');
  return j;
}

/// Every entry of [root]'s catalogue as bytes, in id order; also the files
/// skipped for a kind this tool does not know.
Future<({List<Built> built, List<String> skipped})> assemble(Directory root, {Download download = httpDownload, Published published = const {}}) async {
  final cat = readCatalog(Directory('${root.path}/catalog'));
  final hosted = {for (final e in cat.entries) if (e.hosted) e.id};
  final packs = Directory('${root.path}/packs');
  if (packs.existsSync()) {
    for (final d in packs.listSync().whereType<Directory>()) {
      final name = d.uri.pathSegments.where((s) => s.isNotEmpty).last;
      if (!hosted.contains(name)) throw CatalogError('packs/$name has no hosted entry in catalog/');
    }
  }
  final built = <Built>[];
  for (final e in cat.entries) {
    final bytes = e.hosted ? packSource(Directory('${packs.path}/${e.id}')) : await fetchLinked(e, download: download);
    final pack = holdToEntry(e, bytes);
    final b = Built(e, bytes, pack);
    checkAgainstPublished(e.id, e.version, b.sha256, published);
    built.add(b);
  }
  return (built: built, skipped: cat.skipped);
}

/// Writes [built] to [dir]/packs and a manifest for `check` and `site`.
void writeBuild(List<Built> built, Directory dir) {
  final packs = Directory('${dir.path}/packs')..createSync(recursive: true);
  for (final old in packs.listSync().whereType<File>()) {
    if (old.path.endsWith('.odtheme')) old.deleteSync();
  }
  for (final b in built) {
    File('${packs.path}/${b.file}').writeAsBytesSync(b.bytes);
  }
  File('${dir.path}/manifest.json').writeAsStringSync(const JsonEncoder.withIndent(' ').convert([
    for (final b in built) {'kind': b.entry.kind, 'id': b.entry.id, 'version': b.entry.version, 'channel': b.entry.channel, 'file': b.file},
  ]));
}

/// The build in [dir] read back.
List<Built> readBuild(Directory dir) {
  final list = jsonDecode(File('${dir.path}/manifest.json').readAsStringSync()) as List;
  return [
    for (final m in list.cast<Map<String, Object?>>())
      () {
        final e = Entry(kind: m['kind']! as String, id: m['id']! as String, version: m['version']! as int, channel: m['channel'] as String? ?? 'stable');
        final bytes = File('${dir.path}/packs/${m['file']}').readAsBytesSync();
        return Built(e, bytes, holdToEntry(e, bytes));
      }(),
  ];
}

/// The most a preview may be: OpenDash decodes it only within these.
const maxPreviewBytes = 512 * 1024, maxPreviewWidth = 800, maxPreviewHeight = 480;

/// Null when [png] is a preview OpenDash takes, else why not.
String? previewProblem(List<int> png) {
  if (png.length > maxPreviewBytes) return 'the preview is ${png.length} bytes, over $maxPreviewBytes';
  const sig = [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a];
  if (png.length < 24 || [for (var i = 0; i < 8; i++) png[i]].join(',') != sig.join(',')) return 'the preview is not a PNG';
  int u32(int at) => (png[at] << 24) | (png[at + 1] << 16) | (png[at + 2] << 8) | png[at + 3];
  final w = u32(16), h = u32(20);
  if (w < 1 || h < 1 || w > maxPreviewWidth || h > maxPreviewHeight) return 'the preview is ${w}x$h, over ${maxPreviewWidth}x$maxPreviewHeight';
  return null;
}

/// The index entry of [b], whose preview PNG hashes to [previewSha256]:
/// the scooter decodes a preview only if its bytes hash to that, so what it
/// decodes is covered by the signature too.
Map<String, Object?> indexEntry(Built b, String previewSha256) {
  final credits = b.pack['credits'];
  return {
    'id': b.entry.id,
    'version': b.entry.version,
    'name': b.pack['name'],
    'blurb': b.pack['blurb'] ?? '',
    'author': credits is Map ? credits['author'] ?? '' : '',
    'appearance': b.pack['appearance'],
    'sha256': b.sha256,
    'bytes': b.bytes.length,
    'url': 'packs/${b.file}',
    'preview': 'previews/${b.previewFile}',
    'previewSha256': previewSha256,
    'minOpenDash': b.pack['minOpenDash'] ?? 0,
    'kind': b.entry.kind,
    if (b.entry.channel != 'stable') 'channel': b.entry.channel,
  };
}

/// index.json for [built]: `issued` one above [publishedIssued] (0 when
/// nothing is published yet). [previews]: each pack's preview PNG by id.
/// Unknown kinds never reach here; one that did is left out.
Uint8List buildIndex(List<Built> built, {required int publishedIssued, required Map<String, List<int>> previews, int? issued}) {
  final next = issued ?? publishedIssued + 1;
  if (next <= publishedIssued) throw CatalogError('issued $next is not above the published $publishedIssued');
  final packs = <Map<String, Object?>>[];
  for (final b in built) {
    if (!knownKinds.contains(b.entry.kind)) continue;
    final png = previews[b.entry.id];
    if (png == null) throw CatalogError('${b.entry.id}: no preview');
    if (previewProblem(png) case final p?) throw CatalogError('${b.entry.id}: $p');
    packs.add(indexEntry(b, sha256Hex(png)));
  }
  packs.sort((a, b) => (a['id']! as String).compareTo(b['id']! as String));
  return utf8.encode('${const JsonEncoder.withIndent(' ').convert({'format': 1, 'name': 'OpenDash gallery', 'issued': next, 'packs': packs})}\n');
}

/// Writes site/themes/v1/: index.json, packs/, previews/ (from [previews],
/// which must hold one per pack), and mirrors [system] under site/system/.
void writeSite(List<Built> built, Directory previews, Directory site,
    {required int publishedIssued, Directory? system}) {
  final v1 = Directory('${site.path}/themes/v1');
  if (v1.existsSync()) v1.deleteSync(recursive: true);
  final packs = Directory('${v1.path}/packs')..createSync(recursive: true);
  final pics = Directory('${v1.path}/previews')..createSync(recursive: true);
  final pngs = <String, List<int>>{};
  for (final b in built) {
    final preview = File('${previews.path}/${b.previewFile}');
    if (!preview.existsSync()) throw CatalogError('${b.entry.id}: no preview; run check first');
    pngs[b.entry.id] = preview.readAsBytesSync();
  }
  final index = buildIndex(built, publishedIssued: publishedIssued, previews: pngs);
  for (final b in built) {
    File('${packs.path}/${b.file}').writeAsBytesSync(b.bytes);
    File('${pics.path}/${b.previewFile}').writeAsBytesSync(pngs[b.entry.id]!);
  }
  File('${v1.path}/index.json').writeAsBytesSync(index);

  final systemSite = Directory('${site.path}/system');
  if (systemSite.existsSync()) systemSite.deleteSync(recursive: true);
  if (system != null && system.existsSync()) _copyTree(system, systemSite);
}

void _copyTree(Directory source, Directory destination) {
  destination.createSync(recursive: true);
  final prefix = source.path.endsWith(Platform.pathSeparator)
      ? source.path
      : '${source.path}${Platform.pathSeparator}';
  for (final entry in source.listSync(recursive: true, followLinks: false)) {
    final relative = entry.path.substring(prefix.length);
    final target = '${destination.path}${Platform.pathSeparator}$relative';
    if (entry is Directory) {
      Directory(target).createSync(recursive: true);
    } else if (entry is File) {
      final file = File(target);
      file.parent.createSync(recursive: true);
      entry.copySync(file.path);
    }
  }
}

/// Signs [site]'s index and checks the signature against [publicKeyB64]
/// before writing it: a wrong key never leaves a signature no dashboard
/// would take. Returns the gallery's space.
Future<String> signSite(Directory site, {required String pem, required String publicKeyB64}) async {
  final index = File('${site.path}/themes/v1/index.json');
  final bytes = index.readAsBytesSync();
  final signedWith = await publicKeyOf(pem);
  if (signedWith != publicKeyB64.trim()) {
    throw KeyError('the signing key\'s public half is $signedWith, but GALLERY_PUBLIC_KEY is ${publicKeyB64.trim()}');
  }
  final sig = await signBytes(bytes, pem);
  if (!await verifyBytes(bytes, sig, publicKeyB64)) throw KeyError('the signature does not verify');
  File('${index.path}.sig').writeAsStringSync(sig);
  return spaceOf(publicKeyB64);
}

/// Runs OpenDash's renderer on one pack. Replaceable in tests.
typedef Renderer = Future<({int exitCode, String output})> Function(String opendashDir, String pack, String out);

Future<({int exitCode, String output})> flutterRender(String opendashDir, String pack, String out) async {
  final r = await Process.run(
    'flutter',
    ['test', 'test/tools/render_pack_test.dart', '--dart-define=PACK=$pack', '--dart-define=OUT=$out', '--dart-define=GALLERY=true'],
    workingDirectory: opendashDir,
    // OpenDash's tests load the gallery's themes from here, wherever this
    // checkout is, rather than from a sibling opendash-themes folder.
    environment: {'OPENDASH_THEME_PACKS': File(pack).parent.absolute.path},
    runInShell: true,
  );
  return (exitCode: r.exitCode, output: '${r.stdout}\n${r.stderr}');
}

/// A fresh OpenDash checkout cannot load its renderer until the Classic
/// system pack and the migration packs, generated from this repository, are
/// in its assets. Runs OpenDash's own script for them when Classic is missing;
/// call it after `assemble`.
Future<void> prepareOpenDash(String opendashDir, Directory root) async {
  if (File('$opendashDir/assets/system/classic.odtheme').existsSync()) return;
  final script = File('$opendashDir/scripts/prepare-theme-migrations.sh');
  if (!script.existsSync()) {
    throw CatalogError('$opendashDir is not an OpenDash checkout: it has no scripts/prepare-theme-migrations.sh');
  }
  for (final (cmd, args) in [
    ('bash', [script.path, root.absolute.path]),
    ('flutter', ['pub', 'get']),
  ]) {
    final r = await Process.run(cmd, args, workingDirectory: opendashDir, runInShell: true);
    if (r.exitCode != 0) throw CatalogError('preparing OpenDash ($cmd ${args.join(' ')}) failed:\n${r.stdout}\n${r.stderr}');
  }
}

/// OpenDash's check and renderer on every pack of the build in [build], or
/// on the pack [only] alone (CI draws each pack in a job of its own, side by
/// side); the frames go to build/render/<id>/, a 400x240 preview of each to
/// build/previews/. Throws with the refusals of the first pack refused.
Future<void> checkBuild(Directory build, String opendashDir, {Renderer render = flutterRender, String? only}) async {
  final previews = Directory('${build.path}/previews')..createSync(recursive: true);
  final packs = [for (final b in readBuild(build)) if (only == null || b.entry.id == only) b];
  if (packs.isEmpty) throw CatalogError(only == null ? 'the build holds no pack' : 'the build holds no pack "$only"');
  for (final b in packs) {
    final out = Directory('${build.path}/render/${b.entry.id}');
    if (out.existsSync()) out.deleteSync(recursive: true);
    out.createSync(recursive: true);
    final r = await render(opendashDir, File('${build.path}/packs/${b.file}').absolute.path, out.absolute.path);
    final refusals = File('${out.path}/refusals.txt');
    final said = refusals.existsSync() ? refusals.readAsStringSync().trim() : '';
    if (r.exitCode != 0 || said.isNotEmpty) {
      throw CatalogError('${b.entry.id}: OpenDash refuses it or could not draw it.\n${said.isNotEmpty ? said : r.output}');
    }
    File('${previews.path}/${b.previewFile}').writeAsBytesSync(previewFrom(out, b.pack));
  }
}

/// The parked scene on the 1280x768 panel, in the pack's first dark palette
/// (else its first), at 400x240: what the scooter draws, never a picture the
/// author chose.
Uint8List previewFrom(Directory render, Map<String, Object?> pack) {
  final palettes = (pack['palettes'] as List).cast<Map<String, Object?>>();
  final palette = palettes.firstWhere((p) => p['light'] != true, orElse: () => palettes.first)['id'];
  final file = File('${render.path}/1280x768-${_fileName('$palette')}-parked.png');
  if (!file.existsSync()) throw CatalogError('${pack['id']}: the renderer wrote no ${file.path}');
  final frame = img.decodePng(file.readAsBytesSync());
  if (frame == null) throw CatalogError('${file.path} is not a PNG');
  return img.encodePng(img.copyResize(frame, width: 400, height: 240, interpolation: img.Interpolation.average));
}

/// The renderer's file-name rule (render_pack_test.dart's `_file`).
String _fileName(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '');
