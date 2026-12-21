import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:image/image.dart' as img;
import 'package:opendash_gallery_tool/gallery_tool.dart';
import 'package:test/test.dart';

final repo = Directory.current.parent;

/// A throwaway key made for this run only. Never a gallery key.
Future<({String pem, String pub})> testOnlyKey() async {
  final pair = await Ed25519().newKeyPair();
  final pem = pemFromSeed(await pair.extractPrivateKeyBytes());
  return (pem: pem, pub: base64.encode((await pair.extractPublicKey()).bytes));
}

Map<String, Object?> pack(String id, {int version = 1, String licence = 'CC-BY-4.0'}) => {
      'format': 1,
      'id': id,
      'version': version,
      'name': 'Test $id',
      'blurb': 'A test',
      'credits': {'author': 'Someone', 'license': licence},
      'appearance': 'dark',
      'palettes': [
        {'id': 'night', 'light': false, 'colors': {}},
      ],
      'dash': {'base': 'classic'},
    };

Uint8List png(int w, int h) => img.encodePng(img.Image(width: w, height: h));

/// A repo in a temporary folder: [entries] by file name, hosted [packs] by id.
Directory fakeRepo(Map<String, String> entries, {Map<String, Map<String, Object?>> packs = const {}}) {
  final d = Directory.systemTemp.createTempSync('gallery-test');
  addTearDown(() => d.deleteSync(recursive: true));
  Directory('${d.path}/catalog').createSync();
  for (final MapEntry(:key, :value) in entries.entries) {
    File('${d.path}/catalog/$key').writeAsStringSync(value);
  }
  for (final MapEntry(:key, :value) in packs.entries) {
    Directory('${d.path}/packs/$key').createSync(recursive: true);
    File('${d.path}/packs/$key/pack.json').writeAsBytesSync(encodePack(value));
  }
  return d;
}

String linked(String id, List<int> bytes, {int version = 1, String? sha, int? size}) => jsonEncode({
      'kind': 'linked',
      'id': id,
      'version': version,
      'url': 'https://github.com/someone/themes/releases/download/v$version/$id.odtheme',
      'sha256': sha ?? sha256Hex(bytes),
      'bytes': ?size,
    });

void main() {
  group('packing', () {
    test('OpenDash\'s Cockpit unpacks and packs back byte for byte, every time', () {
      final carried = File('${repo.path}/tool/test/fixtures/cockpit-1.odtheme').readAsBytesSync();
      final dir = Directory.systemTemp.createTempSync('cockpit');
      addTearDown(() => dir.deleteSync(recursive: true));
      unpackTo(carried, dir);
      expect(sha256Hex(packSource(dir)), sha256Hex(carried));
      expect(packSource(Directory('${repo.path}/packs/cockpit')), packSource(Directory('${repo.path}/packs/cockpit')));
    });

    test('a pack with pictures unpacks and packs back to the same bytes', () {
      final bytes = encodePack({
        ...pack('picture-test'),
        'assets': {
          'sky': {'type': 'image/png', 'data': base64.encode(png(8, 4))},
        },
      });
      final dir = Directory.systemTemp.createTempSync('unpack');
      addTearDown(() => dir.deleteSync(recursive: true));
      unpackTo(bytes, dir);
      expect(File('${dir.path}/sky.png').existsSync(), isTrue);
      expect(jsonDecode(File('${dir.path}/pack.json').readAsStringSync())['assets']['sky'], {'type': 'image/png', 'file': 'sky.png'});
      expect(packSource(dir), bytes);
    });

    test('a source folder may not carry base64 itself, or name a file outside it', () {
      for (final asset in [
        {'type': 'image/png', 'data': 'AAAA'},
        {'type': 'image/png', 'file': '../x.png'},
      ]) {
        final dir = Directory.systemTemp.createTempSync('src');
        addTearDown(() => dir.deleteSync(recursive: true));
        File('${dir.path}/pack.json').writeAsBytesSync(encodePack({...pack('bad-src'), 'assets': {'a': asset}}));
        expect(() => packSource(dir), throwsA(isA<PackSourceError>()));
      }
    });
  });

  group('the catalogue', () {
    test('an unknown kind is skipped, not an error, and never reaches the index', () async {
      final d = fakeRepo({
        'cockpit-x.json': jsonEncode({'kind': 'hosted', 'id': 'cockpit-x', 'version': 1}),
        'sold.json': jsonEncode({'kind': 'paid', 'id': 'sold', 'version': 4, 'price': 'whatever', 'shop': 'https://example.com'}),
        'later.json': jsonEncode({'kind': 'something-new'}),
      }, packs: {'cockpit-x': pack('cockpit-x')});
      final r = await assemble(d);
      expect(r.skipped, ['later.json', 'sold.json']);
      expect([for (final b in r.built) b.entry.id], ['cockpit-x']);
      final index = jsonDecode(utf8.decode(buildIndex(r.built, publishedIssued: 0, previews: {'cockpit-x': png(400, 240)})));
      expect([for (final p in index['packs']) p['id']], ['cockpit-x']);
    });

    test('an entry file must be named for its id, carry only its keys, and be one per id', () {
      expect(() => readEntry('other.json', jsonEncode({'kind': 'hosted', 'id': 'dusk', 'version': 1})), throwsA(isA<CatalogError>()));
      expect(() => readEntry('dusk.json', jsonEncode({'kind': 'hosted', 'id': 'dusk', 'version': 1, 'url': 'x'})), throwsA(isA<CatalogError>()));
      expect(() => readEntry('dusk.json', jsonEncode({'kind': 'hosted', 'id': 'dusk', 'version': 0})), throwsA(isA<CatalogError>()));
    });

    test('a linked entry points at a GitHub release file over https, nothing else', () {
      for (final url in [
        'http://github.com/a/b/releases/download/v1/dusk.odtheme',
        'https://example.com/dusk.odtheme',
        'https://github.com/a/b/raw/main/dusk.odtheme',
        'https://github.com/a/b/releases/download/v1/dusk.zip',
      ]) {
        final e = jsonEncode({'kind': 'linked', 'id': 'dusk', 'version': 1, 'url': url, 'sha256': '0' * 64});
        expect(() => readEntry('dusk.json', e), throwsA(isA<CatalogError>()), reason: url);
      }
    });

    test('a hosted folder with no entry is refused', () async {
      final d = fakeRepo({}, packs: {'stray': pack('stray')});
      await expectLater(assemble(d), throwsA(isA<CatalogError>()));
    });

    test('the pack must be the id and version its entry says', () async {
      final d = fakeRepo({'dusk.json': jsonEncode({'kind': 'hosted', 'id': 'dusk', 'version': 2})}, packs: {'dusk': pack('dusk')});
      await expectLater(assemble(d), throwsA(isA<CatalogError>()));
    });
  });

  group('linked packs', () {
    final bytes = encodePack(pack('dusk'));
    Future<Uint8List> serve(Uri url, int cap) async => bytes;

    test('fetched and taken when they are exactly the bytes named', () async {
      final d = fakeRepo({'dusk.json': linked('dusk', bytes, size: bytes.length)});
      final r = await assemble(d, download: serve);
      expect(r.built.single.bytes, bytes);
      expect(r.built.single.entry.kind, 'linked');
    });

    test('a SHA-256 mismatch is refused', () async {
      final d = fakeRepo({'dusk.json': linked('dusk', bytes, sha: 'a' * 64)});
      await expectLater(assemble(d, download: serve), throwsA(isA<CatalogError>().having((e) => e.message, 'message', contains('SHA-256'))));
    });

    test('a size mismatch is refused', () async {
      final d = fakeRepo({'dusk.json': linked('dusk', bytes, size: bytes.length + 1)});
      await expectLater(assemble(d, download: serve), throwsA(isA<CatalogError>().having((e) => e.message, 'message', contains('bytes'))));
    });

    test('a file over 3 MB is refused', () async {
      final big = Uint8List(maxPackBytes + 1);
      final d = fakeRepo({'dusk.json': linked('dusk', big)});
      await expectLater(assemble(d, download: (u, c) async => big), throwsA(isA<CatalogError>()));
    });

    test('a linked pack needs a licence the gallery takes, as a hosted one does', () async {
      final unlicensed = encodePack(pack('dusk', licence: 'All rights reserved'));
      final d = fakeRepo({'dusk.json': linked('dusk', unlicensed)});
      await expectLater(assemble(d, download: (u, c) async => unlicensed), throwsA(isA<CatalogError>()));
    });
  });

  group('licences', () {
    test('an SPDX id from the list or the gallery licence passes; anything else does not', () {
      expect(licenceProblem(pack('a-a', licence: 'CC0-1.0')), isNull);
      expect(licenceProblem(pack('a-a', licence: galleryLicence)), isNull);
      expect(licenceProblem(pack('a-a', licence: 'GPL-3.0')), isNull);
      expect(licenceProblem(pack('a-a', licence: 'Proprietary')), isNotNull);
      expect(licenceProblem(pack('a-a', licence: '')), isNotNull);
      expect(licenceProblem({...pack('a-a'), 'credits': {'author': 'x'}}), isNotNull);
    });

    test('the gallery licence is in the repo under its own name', () {
      expect(File('${repo.path}/LICENSES/$galleryLicence.txt').existsSync(), isTrue);
    });
  });

  group('issued', () {
    final built = [Built(const Entry(kind: 'hosted', id: 'dusk', version: 1), encodePack(pack('dusk')), pack('dusk'))];
    final previews = {'dusk': png(400, 240)};

    test('is one above the published index; the first publish is 1', () {
      int issued(int published) => jsonDecode(utf8.decode(buildIndex(built, publishedIssued: published, previews: previews)))['issued'] as int;
      expect(issued(0), 1);
      expect(issued(41), 42);
    });

    test('an issued equal to or below the published one is refused', () {
      expect(() => buildIndex(built, publishedIssued: 5, previews: previews, issued: 5), throwsA(isA<CatalogError>()));
      expect(() => buildIndex(built, publishedIssued: 5, previews: previews, issued: 3), throwsA(isA<CatalogError>()));
    });

    test('a version never goes down, and the same version is the same file', () {
      final published = {'dusk': (version: 2, sha256: 'b' * 64)};
      expect(() => checkAgainstPublished('dusk', 1, 'c' * 64, published), throwsA(isA<CatalogError>()));
      expect(() => checkAgainstPublished('dusk', 2, 'c' * 64, published), throwsA(isA<CatalogError>()));
      checkAgainstPublished('dusk', 2, 'b' * 64, published);
      checkAgainstPublished('dusk', 3, 'c' * 64, published);
      checkAgainstPublished('new-one', 1, 'c' * 64, published);
    });

    test('the published index is read whatever kinds it lists', () {
      final p = readPublished(jsonEncode({
        'format': 1,
        'issued': 9,
        'packs': [
          {'id': 'dusk', 'version': 2, 'sha256': 'b' * 64, 'kind': 'hosted'},
          {'id': 'sold', 'version': 1, 'sha256': 'c' * 64, 'kind': 'paid'},
        ],
      }));
      expect(p.issued, 9);
      expect(p.packs.keys, ['dusk', 'sold']);
    });
  });

  group('the index', () {
    test('lists each pack as the scooter reads it, its files beside the index', () {
      final p = {...pack('dusk', version: 3), 'minOpenDash': 70000};
      final bytes = encodePack(p);
      final preview = png(400, 240);
      final index = jsonDecode(utf8.decode(buildIndex([Built(const Entry(kind: 'hosted', id: 'dusk', version: 3), bytes, p)], publishedIssued: 0, previews: {'dusk': preview})));
      expect(index['format'], 1);
      expect(index['name'], 'OpenDash gallery');
      expect(index['packs'].single, {
        'id': 'dusk',
        'version': 3,
        'name': 'Test dusk',
        'blurb': 'A test',
        'author': 'Someone',
        'appearance': 'dark',
        'sha256': sha256Hex(bytes),
        'bytes': bytes.length,
        'url': 'packs/dusk-3.odtheme',
        'preview': 'previews/dusk-3.png',
        'previewSha256': sha256Hex(preview),
        'minOpenDash': 70000,
        'kind': 'hosted',
      });
    });

    test('a preview over 512 KB, over 800x480 or not a PNG is refused', () {
      final b = [Built(const Entry(kind: 'hosted', id: 'dusk', version: 1), encodePack(pack('dusk')), pack('dusk'))];
      expect(previewProblem(png(800, 480)), isNull);
      expect(previewProblem(png(801, 480)), isNotNull);
      expect(previewProblem(png(400, 481)), isNotNull);
      expect(previewProblem(utf8.encode('not a picture at all, just words here')), isNotNull);
      expect(previewProblem([...png(4, 4), ...Uint8List(maxPreviewBytes)]), isNotNull);
      expect(() => buildIndex(b, publishedIssued: 0, previews: {'dusk': png(1280, 768)}), throwsA(isA<CatalogError>()));
      expect(() => buildIndex(b, publishedIssued: 0, previews: const {}), throwsA(isA<CatalogError>()));
    });

    test('the preview is the renderer\'s parked frame on the big panel, at 400x240', () {
      final render = Directory.systemTemp.createTempSync('render');
      addTearDown(() => render.deleteSync(recursive: true));
      File('${render.path}/1280x768-night-parked.png').writeAsBytesSync(png(1280, 768));
      final out = img.decodePng(previewFrom(render, pack('dusk')))!;
      expect((out.width, out.height), (400, 240));
    });
  });

  group('signing', () {
    test('the signature verifies with the public key, and the space is its hash', () async {
      final key = await testOnlyKey();
      final bytes = utf8.encode('{"format":1}\n');
      final sig = await signBytes(bytes, key.pem);
      expect(await verifyBytes(bytes, sig, key.pub), isTrue);
      expect(await verifyBytes([...bytes, 32], sig, key.pub), isFalse);
      expect(await publicKeyOf(key.pem), key.pub);
      expect(spaceOf(key.pub), matches(RegExp(r'^[0-9a-f]{16}$')));
      expect(spaceOf(key.pub), sha256Hex(base64.decode(key.pub)).substring(0, 16));
    });

    test('a site signed with one key and checked against another is refused, and no signature is written', () async {
      final key = await testOnlyKey(), other = await testOnlyKey();
      final site = Directory.systemTemp.createTempSync('site');
      addTearDown(() => site.deleteSync(recursive: true));
      final index = File('${site.path}/themes/v1/index.json')..createSync(recursive: true);
      index.writeAsStringSync('{"format":1,"issued":1,"packs":[]}\n');
      await expectLater(signSite(site, pem: key.pem, publicKeyB64: other.pub), throwsA(isA<KeyError>()));
      expect(File('${index.path}.sig').existsSync(), isFalse);
      final space = await signSite(site, pem: key.pem, publicKeyB64: key.pub);
      expect(space, spaceOf(key.pub));
      expect(await verifyBytes(index.readAsBytesSync(), File('${index.path}.sig').readAsStringSync(), key.pub), isTrue);
      expect(await verifyBytes(index.readAsBytesSync(), File('${index.path}.sig').readAsStringSync(), other.pub), isFalse);
    });

    test('a PEM that is not an Ed25519 key is refused', () {
      expect(() => seedFromPem('nonsense'), throwsA(isA<KeyError>()));
      expect(() => seedFromPem('-----BEGIN PRIVATE KEY-----\nAAAA\n-----END PRIVATE KEY-----'), throwsA(isA<KeyError>()));
    });
  });

  group('preparing an OpenDash checkout', () {
    test('a checkout that has Classic already is left as it is', () async {
      final od = Directory.systemTemp.createTempSync('opendash');
      File('${od.path}/assets/system/classic.odtheme').createSync(recursive: true);
      await prepareOpenDash(od.path, Directory.systemTemp);
      expect(od.listSync(recursive: true).whereType<File>().length, 1);
    });

    test('a folder that is not OpenDash is named in the refusal', () async {
      final od = Directory.systemTemp.createTempSync('notopendash');
      await expectLater(prepareOpenDash(od.path, Directory.systemTemp),
          throwsA(isA<CatalogError>().having((e) => e.message, 'message', contains('not an OpenDash checkout'))));
    });
  });

  group('the whole run, renderer stood in for', () {
    test('assemble, check, site, sign: a tree the scooter can read', () async {
      final d = fakeRepo({
        'dusk.json': jsonEncode({'kind': 'hosted', 'id': 'dusk', 'version': 1}),
        'sold.json': jsonEncode({'kind': 'paid', 'id': 'sold', 'version': 1}),
      }, packs: {'dusk': pack('dusk')});
      final build = Directory('${d.path}/build');
      writeBuild((await assemble(d)).built, build);
      await checkBuild(build, '/nowhere', render: (dir, packFile, out, scenes) async {
        File('$out/refusals.txt').writeAsStringSync('');
        File('$out/1280x768-night-parked.png').writeAsBytesSync(png(1280, 768));
        return (exitCode: 0, output: '');
      });
      writeSite(readBuild(build), Directory('${build.path}/previews'), Directory('${d.path}/site'), publishedIssued: 3);
      final key = await testOnlyKey();
      await signSite(Directory('${d.path}/site'), pem: key.pem, publicKeyB64: key.pub);
      final v1 = '${d.path}/site/themes/v1';
      final index = jsonDecode(File('$v1/index.json').readAsStringSync());
      expect(index['issued'], 4);
      final entry = index['packs'].single;
      expect(sha256Hex(File('$v1/${entry['url']}').readAsBytesSync()), entry['sha256']);
      expect(sha256Hex(File('$v1/${entry['preview']}').readAsBytesSync()), entry['previewSha256']);
      expect(await verifyBytes(File('$v1/index.json').readAsBytesSync(), File('$v1/index.json.sig').readAsStringSync(), key.pub), isTrue);
    });

    test('checked one pack at a time: a site needs every pack drawn', () async {
      const ids = ['dusk', 'dawn', 'noon'];
      final d = fakeRepo(
        {for (final id in ids) '$id.json': jsonEncode({'kind': 'hosted', 'id': id, 'version': 1})},
        packs: {for (final id in ids) id: pack(id)},
      );
      final build = Directory('${d.path}/build');
      writeBuild((await assemble(d)).built, build);
      final drawn = <String>[];
      Future<void> run(String id) => checkBuild(build, '/nowhere', only: id, render: (dir, packFile, out, scenes) async {
            drawn.add(out.split('/').last);
            File('$out/refusals.txt').writeAsStringSync('');
            File('$out/1280x768-night-parked.png').writeAsBytesSync(png(1280, 768));
            return (exitCode: 0, output: '');
          });
      void site() => writeSite(readBuild(build), Directory('${build.path}/previews'), Directory('${d.path}/site'), publishedIssued: 0);
      await run('dusk');
      await run('dawn');
      expect(drawn, ['dusk', 'dawn']);
      // One pack is still undrawn, so nothing is published.
      expect(site, throwsA(isA<CatalogError>().having((e) => e.message, 'message', contains('noon: no preview'))));
      await run('noon');
      site();
      await expectLater(run('nope'), throwsA(isA<CatalogError>().having((e) => e.message, 'message', contains('no pack "nope"'))));
    });

    test('a pack with many palettes is drawn in parts, two palettes a job, and none is left out', () async {
      Map<String, Object?> sets(String id) => pack(id)
        ..['palettes'] = [
          for (final n in ['Set1 Day', 'set1-night', 'set2-day', 'set2-night', 'set3-day'])
            {'id': n, 'light': n.toLowerCase().endsWith('day'), 'colors': {}},
        ];
      final d = fakeRepo({
        'dusk.json': jsonEncode({'kind': 'hosted', 'id': 'dusk', 'version': 1}),
        'vistas.json': jsonEncode({'kind': 'hosted', 'id': 'vistas', 'version': 1}),
      }, packs: {'dusk': pack('dusk'), 'vistas': sets('vistas')});
      final build = Directory('${d.path}/build');
      writeBuild((await assemble(d)).built, build);
      expect(checkJobs(readBuild(build)), [
        {'pack': 'dusk', 'part': '', 'name': 'dusk'},
        {'pack': 'vistas', 'part': '1/3', 'name': 'vistas-1of3'},
        {'pack': 'vistas', 'part': '2/3', 'name': 'vistas-2of3'},
        {'pack': 'vistas', 'part': '3/3', 'name': 'vistas-3of3'},
      ]);

      // OpenDash's renderer, stood in for: every frame whose name the pattern matches.
      const frames = ['set1-day', 'set1-night', 'set2-day', 'set2-night', 'set3-day'];
      final asked = <String>[];
      Future<void> run(String part, {bool draws = true}) => checkBuild(build, '/nowhere', only: 'vistas', part: parsePart(part), render: (dir, packFile, out, scenes) async {
            asked.add(scenes);
            File('$out/refusals.txt').writeAsStringSync('');
            for (final panel in ['1280x768', '800x480']) {
              for (final f in frames) {
                for (final scene in ['parked', 'riding']) {
                  final name = '$panel-$f-$scene';
                  if (draws && RegExp(scenes).hasMatch(name)) File('$out/$name.png').writeAsBytesSync(png(1280, 768));
                }
              }
            }
            return (exitCode: 0, output: '');
          });
      List<String> drawn() => [for (final f in Directory('${build.path}/render/vistas').listSync()) if (f.path.endsWith('.png')) f.uri.pathSegments.last]..sort();
      File preview() => File('${build.path}/previews/vistas-1.png');

      // The preview is of the first dark palette, set1-night: part 1's.
      await run('2/3');
      expect(drawn(), hasLength(8));
      expect(preview().existsSync(), isFalse);
      await run('3/3');
      await run('1/3');
      expect(preview().existsSync(), isTrue);
      expect(asked, ['^[0-9]+x[0-9]+-(?:set2-day|set2-night)-', '^[0-9]+x[0-9]+-(?:set3-day)-', '^[0-9]+x[0-9]+-(?:set1-day|set1-night)-']);
      // Between them, every frame once: a part keeps what the others drew.
      expect(drawn(), hasLength(2 * 5 * 2));

      // A renderer that drew nothing for a palette is not a pass.
      await expectLater(run('2/3', draws: false).then((_) => Directory('${build.path}/render/vistas').deleteSync(recursive: true)), completes);
      await expectLater(run('2/3', draws: false), throwsA(isA<CatalogError>().having((e) => e.message, 'message', contains('drew nothing in the palette "set2-day"'))));
      // Parts are the pack's own count, and of one pack.
      await expectLater(run('1/2'), throwsA(isA<CatalogError>().having((e) => e.message, 'message', contains('3 part(s), not 2'))));
      await expectLater(checkBuild(build, '/nowhere', part: parsePart('1/3')), throwsA(isA<CatalogError>()));
      for (final bad in ['0/3', '4/3', '2', 'a/b']) {
        expect(() => parsePart(bad), throwsA(isA<CatalogError>()), reason: bad);
      }
    });

    test('a pack OpenDash refuses stops the run with its refusals', () async {
      final d = fakeRepo({'dusk.json': jsonEncode({'kind': 'hosted', 'id': 'dusk', 'version': 1})}, packs: {'dusk': pack('dusk')});
      final build = Directory('${d.path}/build');
      writeBuild((await assemble(d)).built, build);
      final run = checkBuild(build, '/nowhere', render: (dir, packFile, out, scenes) async {
        File('$out/refusals.txt').writeAsStringSync('dash.elements[0]: text below the floor');
        return (exitCode: 1, output: '');
      });
      await expectLater(run, throwsA(isA<CatalogError>().having((e) => e.message, 'message', contains('below the floor'))));
    });
  });
}
