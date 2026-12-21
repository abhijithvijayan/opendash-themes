// Runs inside an OpenDash checkout, not in this package: `reference` in
// bin/gallery.dart calls
//
//   flutter test <this file> --dart-define=OUT=<facts.json>
//
// from OPENDASH_DIR. It writes what OpenDash's theme-pack code accepts, as
// JSON, for lib/src/reference.dart to turn into docs/reference.md.
//
// The keys each object takes are not copied from the source: every word the
// code spells is offered to OpenDash's own parser, and a key is listed only
// if the parser does not refuse it as unknown. What a key accepts is what
// the parser says when given a word it cannot take.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opendash/theme_pack/core_data.dart';
import 'package:opendash/theme_pack/pack_bindings.dart';
import 'package:opendash/theme_pack/pack_format.dart';
import 'package:opendash/theme_pack/pack_scenes.dart';
import 'package:opendash/theme_pack/palette_check.dart';

const _out = String.fromEnvironment('OUT');
const _probe = 'zzzProbe';

/// A dark pack the parser takes, as plain JSON (lists and maps of anything).
Map<String, Object?> _base() => jsonDecode(jsonEncode({
      'format': 1,
      'id': 'probe',
      'version': 1,
      'name': 'Probe',
      'credits': {'author': 'Probe', 'license': 'CC0-1.0'},
      'appearance': 'dark',
      'palettes': [
        {
          'id': 'night',
          'light': false,
          'colors': {
            'ink': '#05070A', 'inkLift': '#0B0E13', 'bone': '#ECEEF1', 'ash': '#8A919C', 'slate': '#232932', //
            'eco': '#35D39E', 'normal': '#78AEFF', 'sport': '#FF7A1A', 'hyper': '#D65CFF', 'charging': '#4CE0D2',
            'parked': '#6E7886', 'critical': '#FF3B4E', 'warning': '#FFC53D',
          },
        },
      ],
      'assets': {
        'pic': {'type': 'image/png', 'data': base64.encode([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0])},
      },
      'background': {'color': 'ink'},
      'dash': {'elements': <Object?>[]},
    })) as Map<String, Object?>;

/// An object in a pack to offer keys to: where it is, as the reference
/// names it, and the pack with that object set to [value].
class _Site {
  _Site(this.name, this.build, {this.seed = const {}, this.drop = const {}});
  final String name;
  final Map<String, Object?> Function(Map<String, Object?> value) build;

  /// What the object holds besides the key offered, so the parser reaches it.
  final Map<String, Object?> seed;

  /// Seed keys to leave out while a key is tried: those it may not stand beside.
  final Map<String, String> drop;
}

/// A refusal's place without the element's description, which names its
/// binding or text and so changes with the value tried.
String _plain(String where) => where.replaceAll(RegExp(r' \([^)]*\)'), '').replaceAll(RegExp(r'\[[^\]]*\]'), '[]');

List<PackRefusal> _parse(Map<String, Object?> pack) => parsePack(utf8.encode(jsonEncode(pack))).refusals;

String _num(num n) {
  if (n >= 1e6) return 'no limit';
  return n == n.roundToDouble() ? n.toInt().toString() : n.toString();
}

/// What a key accepts, from what the parser says to a word it cannot take.
String _accepts(String? said, String? saidOdd, String? saidLong) {
  if (said == null) {
    final form = saidOdd == null ? null : RegExp(r'is not of the form (.*)\.$').firstMatch(saidOdd);
    if (form != null) return 'text of the form `${form[1]}`';
    if (saidLong != null) {
      final m = RegExp(r'^At most (\d+) characters\.$').firstMatch(saidLong);
      if (m != null) return 'text, at most ${m[1]} characters';
    }
    return 'text';
  }
  RegExpMatch? m;
  if (said.contains('mode:<MODE>')) return 'a condition, or a list of up to three that must all hold';
  if (said.endsWith('is not one of the pack\'s pictures.')) return 'a picture, by its name in assets';
  if (said.endsWith('is not one of the pack\'s palettes.')) return 'a palette, by id';
  if (said.contains('control holds no')) return 'a list of elements, in the controls that hold one';
  if ((m = RegExp('^"$_probe" is not one of (.*)\\.\$').firstMatch(said)) != null) return 'one of: ${m![1]}';
  if (said.endsWith('is not a colour of this pack.')) return 'a colour, by name';
  if ((m = RegExp(r'^Expected a number from (\S+) to (\S+)\.$').firstMatch(said)) != null) {
    final lo = double.parse(m![1]!), hi = double.parse(m[2]!);
    return hi >= 1e6 ? 'a number, ${_num(lo)} or more' : 'a number, ${_num(lo)} to ${_num(hi)}';
  }
  if ((m = RegExp(r'^Expected a whole number from (\S+) to (\S+)\.$').firstMatch(said)) != null) {
    final lo = num.parse(m![1]!), hi = num.parse(m[2]!);
    return hi >= 1e6 ? 'a whole number, ${_num(lo)} or more' : 'a whole number, ${_num(lo)} to ${_num(hi)}';
  }
  if (said == 'Expected true or false.') return 'true or false';
  if (said == 'Expected 1.') return '1';
  if ((m = RegExp('^"$_probe" is not of the form (.*)\\.\$').firstMatch(said)) != null) return 'text of the form `${m![1]}`';
  if (said.startsWith('Expected a list')) return 'a list';
  if (said == 'Expected a colour as #RRGGBB.') return 'a colour as #RRGGBB';
  if (said.startsWith('Expected an object')) return 'an object';
  if (said.startsWith('Expected a ground')) return 'a ground: {color}, {gradient}, {image} or {dark, light}';
  if (said.startsWith('A rect is four numbers')) return '[x, y, width, height]';
  if (said.startsWith('A point is')) return 'a point [x, y]';
  if (said.startsWith('At least')) return 'a list of points [x, y]';
  if (said.contains('is not a readout this OpenDash knows')) return 'a binding';
  if (said.contains('this OpenDash knows')) return 'one of the names listed for this kind';
  return said;
}

Map<String, Object?> _site(_Site s, Set<String> candidates) {
  // Where its keys are reported: found from one no OpenDash knows.
  final marker = _parse(s.build({...s.seed, _probe: null}))
      .where((r) => r.rule == PackRule.unknownKey && r.where.endsWith(_probe))
      .map((r) => _plain(r.where).substring(0, _plain(r.where).length - _probe.length))
      .toSet();
  if (marker.length != 1) throw StateError('${s.name}: the parser did not report an unknown key once (${marker.length})');
  final at = marker.single;
  // In small batches, each ending in the marker: the parser reports at most
  // 50 refusals, and the marker's shows none of the batch was cut off.
  final unknown = <String>{};
  final all = candidates.toList();
  for (var i = 0; i < all.length; i += 30) {
    final batch = all.skip(i).take(30).where((k) => !s.seed.containsKey(k));
    final found = {
      for (final r in _parse(s.build({...s.seed, for (final k in batch) k: null, _probe: null})))
        if (r.rule == PackRule.unknownKey && _plain(r.where).startsWith(at)) _plain(r.where).substring(at.length),
    };
    if (!found.contains(_probe)) throw StateError('${s.name}: the parser stopped before the end of a batch');
    unknown.addAll(found);
  }
  final known = [
    for (final k in candidates)
      if (!unknown.contains(k)) k,
  ]..sort();
  final emptied = _parse(s.build({...s.seed}..removeWhere((k, _) => k != 'kind')));
  final required = {
    for (final r in emptied)
      if (_plain(r.where).startsWith(at)) _plain(r.where).substring(at.length),
  };
  String? said(Object value, String k) => _parse(s.build({...s.seed, k: value}..remove(s.drop[k])))
      .where((r) => _plain(r.where) == '$at$k')
      .map((r) => r.message)
      .firstOrNull;
  return {
    'site': s.name,
    'at': at,
    'keys': [
      for (final k in known)
        if (k != 'kind' || !s.seed.containsKey('kind'))
          {
            'key': k,
            'required': required.contains(k),
            'accepts': () {
              final first = said(_probe, k);
              return _accepts(first, first == null ? said('!', k) : null, first == null ? said('x' * 300, k) : null);
            }(),
          },
    ],
  };
}

/// What each kind needs for the parser to read the rest of it.
const _kindSeeds = <String, Map<String, Object?>>{
  'readout': {'bind': 'hero.unit', 'color': 'bone', 'size': 24},
  'label': {'text': 'HI', 'color': 'bone', 'size': 24},
  'arc': {'bind': 'battery.level', 'fill': 'bone'},
  'bar': {'bind': 'battery.level', 'fill': 'bone'},
  'segments': {'bind': 'battery.level', 'fill': 'bone'},
  'path': {'bind': 'battery.level', 'fill': 'bone', 'points': [[0, 0], [300, 300]]},
  'band': {'bind': 'battery.level', 'fill': 'bone', 'points': [[0, 0], [300, 300]], 'inner': [[0, 20], [280, 300]]},
  'shape': {'shape': 'rect', 'fill': 'bone'},
  'image': {'asset': 'pic'},
  'control': {'name': 'appsKey'},
  'pages': {'id': 'side', 'children': [<Object?>[]], 'dot': {'active': 'bone', 'idle': 'ash'}},
  'glyph': {'name': 'lock', 'color': 'bone'},
  'block': {'name': 'todayModes'},
  'art': {'name': 'pulse', 'colors': ['bone']},
  'group': {'children': <Object?>[]},
};

List<int> _ltwh(Rect r) => [r.left, r.top, r.width, r.height].map((v) => v.round()).toList();

void main() {
  test('pack facts', () {
    if (_out.isEmpty) {
      markTestSkipped('give --dart-define=OUT=<facts.json>');
      return;
    }
    // By name: a folder is listed in whatever order the file system keeps,
    // and the page must come out the same on every machine.
    final sources = Directory('lib/theme_pack').listSync().whereType<File>().where((f) => f.path.endsWith('.dart')).toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    final words = <String>{
      for (final f in sources)
        for (final m in RegExp(r'''['"]([a-z][A-Za-z0-9]{0,31})['"]''').allMatches(f.readAsStringSync())) m[1]!,
    }..remove('licensed');

    Map<String, Object?> at(List<Object> path, Map<String, Object?> value, {Map<String, Object?> Function(Map<String, Object?>)? pack}) {
      final p = (pack ?? (b) => b)(_base());
      Object? o = p;
      for (final seg in path.take(path.length - 1)) {
        o = seg is int ? (o as List)[seg] : (o as Map)[seg];
      }
      final last = path.last;
      if (last is int) {
        (o as List)[last] = value;
      } else {
        (o as Map)[last] = value;
      }
      return p;
    }

    Map<String, Object?> withHost(Map<String, Object?> b) => b..['host'] = <String, Object?>{'strip': {}, 'lock': {}, 'settings': {}, 'chrome': {}, 'shade': {}};
    Map<String, Object?> withSet(Map<String, Object?> b) => b
      ..remove('background')
      ..['backgrounds'] = [<String, Object?>{'id': 'a', 'name': 'A', 'color': 'ink'}];
    Map<String, Object?> withLock(Map<String, Object?> b) => b..['lock'] = <String, Object?>{'elements': <Object?>[]};
    Map<String, Object?> element(Map<String, Object?> e) => at(['dash'], {'elements': [e]});

    final sites = <_Site>[
      _Site('the pack', (v) => v, seed: _base(), drop: {'backgrounds': 'background'}),
      _Site('credits', (v) => at(['credits'], v), seed: {'author': 'Probe', 'license': 'CC0-1.0'}),
      _Site('credits.thirdParty[]', (v) => at(['credits'], {'author': 'P', 'license': 'CC0-1.0', 'thirdParty': [v]}),
          seed: {'what': 'w', 'author': 'a', 'license': 'CC0-1.0'}),
      _Site('family', (v) => at(['family'], v), seed: {'id': 'fam', 'name': 'Fam'}),
      _Site('palettes[]', (v) => at(['palettes', 0], v), seed: (_base()['palettes'] as List).first as Map<String, Object?>),
      _Site('palettes[].colors', (v) => at(['palettes', 0, 'colors'], v),
          seed: ((_base()['palettes'] as List).first as Map)['colors'] as Map<String, Object?>),
      _Site('assets.<name>', (v) => at(['assets'], {'pic': v})),
      _Site('background', (v) => at(['background'], v), seed: {'color': 'ink'}),
      _Site('background.gradient', (v) => at(['background'], {'gradient': v}), seed: {'colors': ['ink', 'inkLift']}),
      _Site('backgrounds[]', (v) => at(['backgrounds', 0], v, pack: withSet), seed: {'id': 'a', 'name': 'A', 'color': 'ink'}),
      _Site('host', (v) => at(['host'], v)),
      _Site('host.shade', (v) => at(['host', 'shade'], v, pack: withHost)),
      _Site('host.strip', (v) => at(['host', 'strip'], v, pack: withHost)),
      _Site('host.lock', (v) => at(['host', 'lock'], v, pack: withHost)),
      _Site('host.lock.palette', (v) => at(['host', 'lock'], {'palette': v}, pack: withHost), seed: {'dark': 'night', 'light': 'night'}),
      _Site('host.settings', (v) => at(['host', 'settings'], v, pack: withHost)),
      _Site('host.chrome', (v) => at(['host', 'chrome'], v, pack: withHost)),
      _Site('host.volume', (v) => at(['host'], {'volume': v}), seed: {'at': [600, 300]}),
      _Site('host.badge', (v) => at(['host'], {'badge': v}), seed: {'top': 200}),
      _Site('dash', (v) => at(['dash'], v), seed: {'elements': <Object?>[]}),
      _Site('lock', (v) => at(['lock'], v, pack: withLock), seed: {'elements': <Object?>[]}),
    ];

    final kinds = [
      for (final k in words.toList()..sort())
        if (_parse(element({'kind': k, 'rect': [0, 0, 100, 100]})).every((r) => r.rule != PackRule.unknownKind || !r.where.startsWith('dash.elements[0]') || r.where.contains('.name')))
          k,
    ];
    final kindSites = [
      for (final k in kinds)
        _Site('kind $k', (v) => element(v), seed: {'kind': k, 'rect': [0, 0, 300, 300], ...?_kindSeeds[k]}),
    ];
    final styleSite = _Site('control style', (v) => element({'kind': 'control', 'name': 'appsKey', 'rect': [0, 0, 100, 100], 'style': v}));
    final primarySite = _Site('control style.primary',
        (v) => element({'kind': 'control', 'name': 'mediaTransport', 'rect': [0, 0, 300, 100], 'style': {'primary': v}}));

    String? holds(String control, String key) => _parse(element({
          'kind': 'control',
          'name': control,
          'rect': [0, 0, 400, 400],
          key: <Object?>[],
        })).where((r) => r.where.endsWith('.$key') && r.message.contains('holds no')).map((r) => r.message).firstOrNull;

    final standingConfigs = <String, ({bool bottom, String telltales, String nav, bool trunk})>{
      'the default host': (bottom: false, telltales: 'belowStatus', nav: 'bar', trunk: true),
      'host.statusStrip "bottom"': (bottom: true, telltales: 'belowStatus', nav: 'bar', trunk: true),
      'host.telltales "inStatus" or "statusLeft"': (bottom: false, telltales: 'inStatus', nav: 'bar', trunk: true),
      'host.nav "cluster", where the pack draws navigation': (bottom: false, telltales: 'belowStatus', nav: 'cluster', trunk: true),
      'a Trunk key of the pack\'s own, always shown': (bottom: false, telltales: 'belowStatus', nav: 'bar', trunk: false),
    };
    List<Map<String, Object?>> standing(({bool bottom, String telltales, String nav, bool trunk}) c) {
      final out = <String, Map<String, Object?>>{};
      for (final s in PackScene.values) {
        for (final l in PackCore.standing(
          stripAtBottom: c.bottom,
          telltales: c.telltales,
          quickControls: PackHost.pullFor(c.bottom ? 'bottom' : 'top'),
          nav: c.nav,
          appsEntry: const {'swipeUp'},
          scene: s,
          reserveTrunkKey: c.trunk,
        )) {
          final key = '${l.name} ${_ltwh(l.rect)}';
          ((out[key] ??= {'name': l.name, 'rect': _ltwh(l.rect), 'scenes': <String>[]})['scenes'] as List).add(s.name);
        }
      }
      return out.values.toList();
    }

    final facts = <String, Object?>{
      'limits': {
        'canvas': [PackCore.canvas.width.round(), PackCore.canvas.height.round()],
        'maxBytes': PackCore.maxBytes,
        'maxElements': PackCore.maxElements,
        'maxPages': PackCore.maxPages,
        'maxAssets': PackCore.maxAssets,
        'maxPalettes': PackCore.maxPalettes,
        'maxExtras': PackCore.maxExtras,
        'maxBackgrounds': PackCore.maxBackgrounds,
        'maxLabelChars': PackCore.maxLabelChars,
        'maxLabels': PackCore.maxLabels,
        'maxPolyPoints': PackCore.maxPolyPoints,
        'maxThirdParty': PackCore.maxThirdParty,
        'maxSlotElements': PackCore.maxSlotElements,
        'maxPacks': PackCore.maxPacks,
        'maxInstalledBytes': PackCore.maxInstalledBytes,
        'textFloor': PackCore.textFloor,
        'ridingLabel': PackCore.ridingLabel,
        'ridingValue': PackCore.ridingValue,
        'touchMin': PackCore.touchMin,
        'touchControl': PackCore.touchControl,
        'textContrast': PackCore.textContrast,
        'gaugeContrast': PackCore.gaugeContrast,
      },
      'families': PackCore.families,
      'paletteRoles': PackColors.roles,
      'hostRoles': PackHost.roles.toList(),
      'rules': [for (final r in PackRule.values) r.name],
      'builtInIds': (PackCore.builtInIds.toList()..sort()),
      'sites': [for (final s in sites) _site(s, words)],
      'kinds': [for (final s in kindSites) _site(s, words)],
      'style': [_site(styleSite, words), _site(primarySite, words)],
      'controls': [
        for (final MapEntry(:key, :value) in PackCore.controlFloors.entries)
          {
            'name': key,
            'touch': [value.width.round(), value.height.round()],
            'slot': PackCore.slotControls.contains(key),
            'holds': [
              for (final k in const ['child', 'childOpen', 'figure', 'reset'])
                if (holds(key, k) == null) k,
            ],
          },
      ],
      'art': (PackArt.names.toList()..sort()),
      'glyphs': (PackGlyph.names.toList()..sort()),
      'blocks': [
        for (final n in PackBlock.names)
          {
            'name': n,
            'least': [PackBlock.floors[n]!.width.round(), PackBlock.floors[n]!.height.round()],
            'dash': PackBlock.dashNames.contains(n),
          },
      ],
      'when': {
        'kinds': PackWhen.kinds.toList(),
        'modes': PackWhen.modes.toList(),
        'exclusive': [for (final s in PackWhen.exclusive) s.toList()],
      },
      'bindings': [
        for (final MapEntry(:key, :value) in packBindings.entries)
          {
            'name': key,
            'kind': value.kind.name,
            'faces': [for (final f in PackFace.values) if (value.faces.contains(f)) f.name],
            'widest': value.widest,
            'figure': value.figure,
            'stateColoured': value.stateColoured,
            'roles': value.roles,
            'onlyInside': value.onlyInside,
          },
      ],
      'scenes': [
        for (final s in PackScene.values)
          {'name': s.name, 'face': s.face.name, 'moving': s.moving, 'alert': s.alert, 'call': s.call, 'nav': s.nav, 'media': s.media},
      ],
      'standing': [
        for (final MapEntry(:key, :value) in standingConfigs.entries) {'config': key, 'layers': standing(value)},
      ],
      'alertReach': _ltwh(PackCore.alertReach(stripAtBottom: false)),
      'stripSlots': {for (final e in PackCore.stripSlots.entries) e.key: _ltwh(e.value)},
      'stripBand': _ltwh(PackCore.stripBand),
      'trunkKey': _ltwh(PackCore.trunkKeyRect),
      'volumeMeter': [PackCore.volumeMeter.width.round(), PackCore.volumeMeter.height.round()],
      'lockFace': {'side': _ltwh(PackCore.lockFaceFor('side')), 'centre': _ltwh(PackCore.lockFaceFor('centre'))},
      'lockRegions': {
        for (final layout in PackHost.lockLayouts)
          layout: [
            for (final r in PackCore.lockRegionsFor(layout)) {'id': r.id, 'rect': _ltwh(r.rect), 'kind': r.kind},
          ],
      },
    };
    File(_out).writeAsStringSync(const JsonEncoder.withIndent(' ').convert(facts));
  });
}
