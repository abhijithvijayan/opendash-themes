// dart run bin/gallery.dart <command>   (from tool/, the repo one level up)
//
//   validate [--published <index.json>]   catalogue, packing, linked fetches, licences
//   assemble [--published <index.json>]   the same, written to build/
//   check --opendash <dir>                OpenDash's check and renderer on build/ (OPENDASH_DIR also works)
//         [--only <id> [--part <n>/<of>]]  that pack alone, or one part of its palettes
//   jobs                                  the check as CI runs it, side by side: a job a pack, or a part
//                                         of a pack with many palettes, as JSON for a workflow's matrix
//   site [--published <index.json>]       site/themes/v1/ and site/system/ from build/ and system/
//   sign                                  index.json.sig (GALLERY_SIGNING_KEY: PEM; GALLERY_PUBLIC_KEY: base64)
//   key-info                              the public key and space of GALLERY_SIGNING_KEY
//   unpack <file.odtheme> <dir>           an .odtheme as a source folder (packs/<id>/)
//   pack <dir> <file.odtheme>             a source folder as an .odtheme
//   reference [--check] --opendash <dir>  docs/reference.md from OpenDash's lib/theme_pack (OPENDASH_DIR also works);
//                                         --check fails if the page is not what that OpenDash makes
//
// --published is the live index.json, fetched by the workflow; leave it out
// for the first publish.

import 'dart:convert';
import 'dart:io';

import 'package:opendash_gallery_tool/gallery_tool.dart';

Future<void> main(List<String> args) async {
  if (args.isEmpty) return _usage();
  final root = Directory.current.parent;
  final build = Directory('${root.path}/build');
  String? opt(String name) {
    final i = args.indexOf(name);
    return i >= 0 && i + 1 < args.length ? args[i + 1] : null;
  }

  ({int issued, Published packs}) published() {
    final path = opt('--published');
    return path == null ? (issued: 0, packs: <String, ({int version, String sha256})>{}) : readPublished(File(path).readAsStringSync());
  }

  String opendash() {
    final dir = opt('--opendash') ?? Platform.environment['OPENDASH_DIR'];
    if (dir == null || dir.isEmpty) throw CatalogError('give --opendash <OpenDash checkout> or OPENDASH_DIR');
    return dir;
  }

  try {
    switch (args.first) {
      case 'validate' || 'assemble':
        final r = await assemble(root, published: published().packs);
        for (final s in r.skipped) {
          stdout.writeln('skipped catalog/$s: a kind this tool does not know');
        }
        for (final b in r.built) {
          stdout.writeln('${b.entry.kind} ${b.entry.id} ${b.entry.version}  ${b.bytes.length} bytes  ${b.sha256}');
        }
        if (args.first == 'assemble') writeBuild(r.built, build);
      case 'check':
        await prepareOpenDash(opendash(), root);
        final only = opt('--only'), part = opt('--part');
        await checkBuild(build, opendash(), only: only, part: part == null ? null : parsePart(part));
        stdout.writeln('${only ?? 'every pack'}${part == null ? '' : ' (part $part)'} passed OpenDash\'s check; frames in build/render/, previews in build/previews/');
      case 'jobs':
        stdout.writeln(jsonEncode(checkJobs(readBuild(build))));
      case 'site':
        final p = published();
        writeSite(readBuild(build), Directory('${build.path}/previews'), Directory('${root.path}/site'),
            publishedIssued: p.issued, system: Directory('${root.path}/system'));
        stdout.writeln('site/themes/v1/ and site/system/ written, issued ${p.issued + 1}');
      case 'sign':
        final pem = Platform.environment['GALLERY_SIGNING_KEY'] ?? '';
        final pub = Platform.environment['GALLERY_PUBLIC_KEY'] ?? '';
        if (pem.isEmpty || pub.isEmpty) throw KeyError('set GALLERY_SIGNING_KEY (PEM) and GALLERY_PUBLIC_KEY (base64)');
        final space = await signSite(Directory('${root.path}/site'), pem: pem, publicKeyB64: pub);
        stdout.writeln('signed; the gallery\'s space is $space');
      case 'key-info':
        final pem = Platform.environment['GALLERY_SIGNING_KEY'] ?? '';
        final pub = await publicKeyOf(pem);
        stdout.writeln('GALLERY_PUBLIC_KEY / OpenDash GALLERY_KEY: $pub');
        stdout.writeln('space: ${spaceOf(pub)}');
      case 'reference':
        await prepareOpenDash(opendash(), root);
        final facts = await readFacts(opendash(), File('opendash/pack_facts_test.dart').absolute.path);
        final page = File('${root.path}/docs/reference.md');
        if (args.contains('--check')) {
          if (!page.existsSync() || !referenceIsCurrent(page.readAsStringSync(), facts)) {
            throw CatalogError('docs/reference.md is not what this OpenDash accepts: run `dart run bin/gallery.dart reference` from tool/ and commit the page');
          }
          stdout.writeln('docs/reference.md is current');
        } else {
          page.writeAsStringSync(referencePage(facts));
          stdout.writeln('docs/reference.md written');
        }
      case 'unpack' when args.length == 3:
        unpackTo(File(args[1]).readAsBytesSync(), Directory(args[2]));
      case 'pack' when args.length == 3:
        File(args[2]).writeAsBytesSync(packSource(Directory(args[1])));
      default:
        _usage();
    }
  } on CatalogError catch (e) {
    _fail(e.message);
  } on PackSourceError catch (e) {
    _fail(e.message);
  } on KeyError catch (e) {
    _fail(e.message);
  }
}

void _fail(String message) {
  stderr.writeln(message);
  exitCode = 1;
}

void _usage() {
  stderr.writeln('commands: validate, assemble, check, jobs, site, sign, key-info, unpack, pack, reference (see bin/gallery.dart)');
  exitCode = 64;
}
