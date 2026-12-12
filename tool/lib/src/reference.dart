// docs/reference.md, from what OpenDash's own theme-pack code accepts.
//
// opendash/pack_facts_test.dart runs inside an OpenDash checkout and writes
// the facts as JSON; this file turns them into the page. Nothing here knows
// a key, a binding or a limit of its own: a change in OpenDash changes the
// facts, and `reference --check` fails until the page is written again.

import 'dart:convert';
import 'dart:io';

import 'catalog.dart';

/// Runs the facts dumper in [opendashDir], writing JSON to [out]. Replaceable in tests.
typedef FactsRunner = Future<({int exitCode, String output})> Function(String opendashDir, String dumper, String out);

Future<({int exitCode, String output})> flutterFacts(String opendashDir, String dumper, String out) async {
  final r = await Process.run(
    'flutter',
    ['test', dumper, '--dart-define=OUT=$out'],
    workingDirectory: opendashDir,
    runInShell: true,
  );
  return (exitCode: r.exitCode, output: '${r.stdout}\n${r.stderr}');
}

/// The facts of the OpenDash in [opendashDir], by running [dumper] there.
Future<Map<String, Object?>> readFacts(String opendashDir, String dumper, {FactsRunner run = flutterFacts}) async {
  if (!File('$opendashDir/lib/theme_pack/pack_format.dart').existsSync()) {
    throw CatalogError('$opendashDir is not an OpenDash checkout (no lib/theme_pack/pack_format.dart)');
  }
  final tmp = Directory.systemTemp.createTempSync('pack-facts');
  try {
    final out = '${tmp.path}/facts.json';
    final r = await run(opendashDir, dumper, out);
    if (r.exitCode != 0 || !File(out).existsSync()) {
      throw CatalogError('could not read OpenDash\'s theme-pack facts:\n${r.output}');
    }
    return jsonDecode(File(out).readAsStringSync()) as Map<String, Object?>;
  } finally {
    tmp.deleteSync(recursive: true);
  }
}

/// Whether [page] (docs/reference.md as it is) is what [facts] make.
bool referenceIsCurrent(String page, Map<String, Object?> facts) => page == referencePage(facts);

String referencePage(Map<String, Object?> f) {
  final b = StringBuffer();
  void p([String s = '']) => b.writeln(s);
  List<Map<String, Object?>> maps(Object? o) => (o as List).cast<Map<String, Object?>>();
  List<String> strs(Object? o) => (o as List).cast<String>();
  String code(Object? s) => '`$s`';
  String rect(Object? r) => '`[${(r as List).join(', ')}]`';
  String size(Object? s) => '${(s as List)[0]}x${s[1]}';
  String cell(String s) => s.replaceAll('|', '\\|');
  final limits = f['limits'] as Map<String, Object?>;
  String n(String key) {
    final v = limits[key] as num;
    return v == v.roundToDouble() ? v.toInt().toString() : '$v';
  }

  void keys(Map<String, Object?> site, {String? title}) {
    if (title != null) p(title);
    p();
    p('| Key | Required | Takes |');
    p('|---|---|---|');
    for (final k in maps(site['keys'])) {
      p('| ${code(k['key'])} | ${k['required'] == true ? 'yes' : ''} | ${cell(k['accepts'] as String)} |');
    }
    p();
  }

  p('# Theme pack reference');
  p();
  p('<!-- Written by `dart run bin/gallery.dart reference` (tool/) from OpenDash\'s lib/theme_pack. Do not edit by hand. -->');
  p();
  p('Everything a format 1 pack can say, as the OpenDash that the gallery\'s check runs accepts it. This page is generated from OpenDash\'s code, and the gallery\'s CI fails when the two differ, so it cannot drift. To learn how to make a theme, read [make-a-theme.md](make-a-theme.md) first; [format-1.md](format-1.md) explains the format in words.');
  p();
  p('All sizes are design pixels on the ${size(limits['canvas'])} canvas, with x from the left and y from the top. Rects are `[x, y, width, height]`.');
  p();
  p('- [Limits](#limits)');
  p('- [Colours and type](#colours-and-type)');
  p('- [The pack](#the-pack)');
  p('- [Elements](#elements)');
  p('- [Controls](#controls)');
  p('- [Bindings](#bindings)');
  p('- [When an element shows](#when-an-element-shows)');
  p('- [Core\'s layers](#cores-layers)');
  p('- [The lock screen](#the-lock-screen)');
  p('- [Refusal rules](#refusal-rules)');
  p();

  p('## Limits');
  p();
  p('| What | Limit |');
  p('|---|---|');
  p('| The pack file | at most ${(limits['maxBytes'] as int) >> 20} MB, pictures included |');
  p('| Pictures (`assets`) | at most ${n('maxAssets')}, each at most ${size(limits['canvas'])} |');
  p('| Palettes | at most ${n('maxPalettes')} |');
  p('| A palette\'s own colours (`extras`) | at most ${n('maxExtras')} |');
  p('| Backgrounds (a picture set) | at most ${n('maxBackgrounds')} |');
  p('| Elements on a face | at most ${n('maxElements')} |');
  p('| Labels on a face | at most ${n('maxLabels')}, each at most ${n('maxLabelChars')} characters and no digits |');
  p('| Elements in a strip slot | at most ${n('maxSlotElements')} |');
  p('| Pages in a `pages` element | at most ${n('maxPages')} |');
  p('| Points in a shape, path or band | at most ${n('maxPolyPoints')} |');
  p('| Credited third-party works | at most ${n('maxThirdParty')} |');
  p('| Text, anywhere | at least ${n('textFloor')} px |');
  p('| A word shown on the move | at least ${n('ridingLabel')} px |');
  p('| A figure shown on the move (the speed, the battery, ...) | at least ${n('ridingValue')} px |');
  p('| A key\'s touch room | at least ${n('touchMin')}x${n('touchMin')} (the trip and navigation\'s close: ${n('touchMin')}x${n('touchControl')}); see [Controls](#controls) |');
  p('| Text contrast against what is under it | at least ${n('textContrast')}:1 |');
  p('| Gauge contrast against what is under it | at least ${n('gaugeContrast')}:1 |');
  p('| Theme packs a scooter keeps | at most ${n('maxPacks')}, ${(limits['maxInstalledBytes'] as int) >> 20} MB in all |');
  p();
  p('Theme ids OpenDash keeps for its own themes: ${strs(f['builtInIds']).map(code).join(', ')}.');
  p();

  p('## Colours and type');
  p();
  p('Every palette gives these roles as `#RRGGBB`: ${strs(f['paletteRoles']).map(code).join(', ')}. `brand` and `diy` are optional; up to ${n('maxExtras')} `extras` add colours of the pack\'s own.');
  p();
  p('Where an element takes "a colour, by name", it is a role, an extra, or a live colour core picks as the scooter changes: `accent` (the dash\'s accent now: the mode\'s, charging\'s or parked\'s), `mode` (the mode\'s colour) or `charge` (on the charging face: `charging`, and `eco` once full). `warning` and `critical` are never a pack\'s to use: they are core\'s fault and warning colours.');
  p();
  p('Where a host choice takes a colour, it is one of: ${strs(f['hostRoles']).map(code).join(', ')}.');
  p();
  p('Typefaces (`family`, `fontFamily`): ${strs(f['families']).map(code).join(', ')}.');
  p();

  p('## The pack');
  p();
  p('The keys of each object in a pack. A key not listed here is refused, and the whole pack with it ("needs a newer OpenDash").');
  p();
  for (final s in maps(f['sites'])) {
    keys(s, title: '### ${s['site'] == 'the pack' ? 'Top level' : code(s['site'])}');
  }

  p('## Elements');
  p();
  p('An element is an object in `dash.elements`, `charging`, `lock.elements`, a strip slot, a page or a control. Every kind takes `kind`, `rect`, `when`, `entrance` and `id`.');
  p();
  final names = {
    'art': strs(f['art']),
    'glyph': strs(f['glyphs']),
    'block': [for (final x in maps(f['blocks'])) '${x['name']} (at least ${size(x['least'])}${x['dash'] == true ? '' : ', charging face'})'],
    'control': [for (final x in maps(f['controls'])) '${x['name']}'],
  };
  for (final s in maps(f['kinds'])) {
    final kind = (s['site'] as String).substring('kind '.length);
    p('### $kind');
    if (names[kind] case final l?) {
      p();
      p('Names: ${l.map(code).join(', ')}.');
    }
    keys(s);
  }
  for (final s in maps(f['style'])) {
    keys(s, title: '### ${code(s['site'] == 'control style' ? 'style' : 'style.primary')} of a control');
  }

  p('## Controls');
  p();
  p('Core\'s keys, which a pack places with `{"kind": "control", "name": ...}`. Core draws and runs them; the pack gives the place and the look. The rect must give each at least the touch room here.');
  p();
  p('| Name | Least room | In a strip slot | Holds |');
  p('|---|---|---|---|');
  for (final c in maps(f['controls'])) {
    final touch = c['touch'] as List;
    p('| ${code(c['name'])} | ${touch[0] == 0 ? 'drawn, never tapped' : size(touch)} | ${c['slot'] == true ? 'yes' : ''} | ${strs(c['holds']).map(code).join(', ')} |');
  }
  p();
  final slots = f['stripSlots'] as Map<String, Object?>;
  p('Strip slots (with `host.statusStrip` "bottom"): ${[for (final e in slots.entries) '${code(e.key)} ${rect(e.value)}'].join(', ')}; rects inside a slot are relative to it.');
  p();

  p('## Bindings');
  p();
  p('What a `readout` (text) or a gauge (`arc`, `bar`, `segments`, `path`, `band`: a 0 to 1 fraction) shows. Core formats the value; the check measures every text binding at its widest reading, so the rect has to fit it at the size given.');
  p();
  p('- **On the move**: a figure read while riding is at least ${n('ridingValue')} px there; other text at least ${n('ridingLabel')} px.');
  p('- **Core colours it**: core may draw it in warning, critical or ash whatever colour the pack gives, so each is held to the same contrast.');
  p('- **Only inside**: drawn only inside that control.');
  p();
  p('| Binding | Shows | Faces | Widest | On the move | Core colours it | Only inside |');
  p('|---|---|---|---|---|---|---|');
  for (final x in maps(f['bindings'])) {
    final text = x['kind'] == 'text';
    final widest = x['widest'] as String?;
    final roles = strs(x['roles']);
    p([
      '',
      code(x['name']),
      text ? 'text' : 'gauge',
      strs(x['faces']).join(', '),
      !text ? '' : widest == null ? 'free text, one line' : code(widest.replaceAll('\n', ' / ')),
      !text ? '' : x['figure'] == true ? 'figure, ${n('ridingValue')} px' : '',
      [if (x['stateColoured'] == true) 'yes', ...roles.map(code)].join(', '),
      x['onlyInside'] == null ? '' : code(x['onlyInside']),
      '',
    ].join(' | ').trim());
  }
  p();

  p('## When an element shows');
  p();
  final when = f['when'] as Map<String, Object?>;
  p('`when` is one condition or a list of up to three that must all hold: ${strs(when['kinds']).map(code).join(', ')}, or `mode:<MODE>` with MODE one of ${strs(when['modes']).map(code).join(', ')}.');
  p();
  p('Only one of each of these sets holds at a time, so two elements waiting for different ones of a set never show together and may share their place:');
  p();
  for (final s in (when['exclusive'] as List)) {
    p('- ${strs(s).map(code).join(', ')}');
  }
  p();
  p('The check draws every face in these scenes:');
  p();
  p('| Scene | Face | Moving | Banner | Call bar | Navigating | Playing |');
  p('|---|---|---|---|---|---|---|');
  String yes(Object? v) => v == true ? 'yes' : '';
  for (final s in maps(f['scenes'])) {
    p('| ${code(s['name'])} | ${s['face']} | ${yes(s['moving'])} | ${yes(s['alert'])} | ${yes(s['call'])} | ${yes(s['nav'])} | ${yes(s['media'])} |');
  }
  p();

  p('## Core\'s layers');
  p();
  p('Rects core draws over every theme and keeps. A pack\'s text, gauge or control may not lie under one in a scene where both show ("underCore"). They depend on the host choices:');
  p();
  for (final c in maps(f['standing'])) {
    p('### With ${c['config']}');
    p();
    p('| Layer | Rect | Scenes |');
    p('|---|---|---|');
    for (final l in maps(c['layers'])) {
      p('| ${l['name']} | ${rect(l['rect'])} | ${strs(l['scenes']).join(', ')} |');
    }
    p();
  }
  p('Core\'s banner and call bar reach down over ${rect(f['alertReach'])}: an element there is faded while one is up, so the speed, its unit, the mode and the battery may not lie there.');
  p();
  p('With the strip at the bottom, ${rect(f['stripBand'])} is the strip\'s band. Core\'s own Trunk key, drawn where a pack has none always shown, stands at ${rect(f['trunkKey'])}. The volume meter is ${size(f['volumeMeter'])}.');
  p();

  p('## The lock screen');
  p();
  final face = f['lockFace'] as Map<String, Object?>;
  p('A pack\'s lock face (`lock.elements`) stands at ${rect(face['side'])} with `host.lock.layout` "side" (the default; `host.lock.faceLeft` moves its left edge), and at ${rect(face['centre'])} with "centre". Rects in `lock.elements` are relative to the face and stay inside it.');
  p();
  p('Core draws the keypad, Emergency, the way out and, with no lock face of the pack\'s, its own face over the lock\'s ground. A picture under the lock is measured in these regions, at the contrast of their kind (`text` ${n('textContrast')}:1, `gauge` ${n('gaugeContrast')}:1):');
  p();
  final regions = f['lockRegions'] as Map<String, Object?>;
  for (final MapEntry(:key, :value) in regions.entries) {
    p('### Layout "$key"');
    p();
    p('| Region | Rect | Kind |');
    p('|---|---|---|');
    for (final r in maps(value)) {
      p('| ${r['id']} | ${rect(r['rect'])} | ${r['kind']} |');
    }
    p();
  }

  p('## Refusal rules');
  p();
  p('Each refusal names its rule: ${strs(f['rules']).map(code).join(', ')}. [make-a-theme.md](make-a-theme.md#reading-a-refusal) explains the common ones and how to fix them.');
  return b.toString();
}
