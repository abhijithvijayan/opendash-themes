import 'dart:convert';
import 'dart:io';

import 'package:opendash_gallery_tool/gallery_tool.dart';
import 'package:test/test.dart';

/// Facts as opendash/pack_facts_test.dart writes them, cut down.
Map<String, Object?> facts({String widest = '199'}) => {
      'limits': {
        'canvas': [1280, 768], 'maxBytes': 4 * 1024 * 1024, 'maxElements': 80, 'maxPages': 4, 'maxAssets': 8, //
        'maxPalettes': 8, 'maxExtras': 8, 'maxBackgrounds': 8, 'maxLabelChars': 12, 'maxLabels': 16,
        'maxPolyPoints': 32, 'maxThirdParty': 16, 'maxSlotElements': 8, 'maxPacks': 12,
        'maxInstalledBytes': 40 * 1024 * 1024, 'textFloor': 20.0, 'ridingLabel': 20.0, 'ridingValue': 26.0,
        'touchMin': 80.0, 'touchControl': 64.0, 'textContrast': 4.5, 'gaugeContrast': 3.0,
      },
      'families': ['Archivo'],
      'paletteRoles': ['ink', 'bone'],
      'hostRoles': ['ink', 'bone'],
      'rules': ['textFit', 'contrast'],
      'builtInIds': ['classic'],
      'sites': [
        {
          'site': 'the pack',
          'at': '',
          'keys': [
            {'key': 'id', 'required': true, 'accepts': 'text of the form `^[a-z]+\$`'},
            {'key': 'blurb', 'required': false, 'accepts': 'text, at most 80 characters'},
          ],
        },
      ],
      'kinds': [
        {
          'site': 'kind readout',
          'at': 'dash.elements[].',
          'keys': [
            {'key': 'bind', 'required': true, 'accepts': 'a binding'},
          ],
        },
        {
          'site': 'kind control',
          'at': 'dash.elements[].',
          'keys': [
            {'key': 'name', 'required': true, 'accepts': 'one of the names listed for this kind'},
          ],
        },
      ],
      'style': [
        {'site': 'control style', 'at': 'dash.elements[].style.', 'keys': <Object?>[]},
      ],
      'controls': [
        {'name': 'trip', 'touch': [80, 64], 'slot': false, 'holds': ['figure', 'reset']},
        {'name': 'turnArrow', 'touch': [0, 0], 'slot': false, 'holds': <Object?>[]},
      ],
      'art': ['pulse'],
      'glyphs': ['lock'],
      'blocks': [
        {'name': 'todayModes', 'least': [240, 64], 'dash': true},
      ],
      'when': {
        'kinds': ['parked', 'riding'],
        'modes': ['ECO'],
        'exclusive': [
          ['navActive', 'navIdle'],
        ],
      },
      'bindings': [
        {
          'name': 'hero.text', 'kind': 'text', 'faces': ['dash', 'charging'], 'widest': widest, 'figure': true, //
          'stateColoured': true, 'roles': <Object?>[], 'onlyInside': null,
        },
        {
          'name': 'hero.stacked', 'kind': 'text', 'faces': ['dash'], 'widest': 'REVERSE\nASSIST', 'figure': false, //
          'stateColoured': false, 'roles': ['eco'], 'onlyInside': null,
        },
        {
          'name': 'battery.level', 'kind': 'fraction', 'faces': ['dash'], 'widest': null, 'figure': false, //
          'stateColoured': false, 'roles': <Object?>[], 'onlyInside': null,
        },
      ],
      'scenes': [
        {'name': 'riding', 'face': 'dash', 'moving': true, 'alert': false, 'call': false, 'nav': false, 'media': false},
      ],
      'standing': [
        {
          'config': 'the default host',
          'layers': [
            {'name': 'status strip', 'rect': [0, 0, 1280, 72], 'scenes': ['riding']},
          ],
        },
      ],
      'alertReach': [0, 72, 1280, 144],
      'stripSlots': {'leading': [24, 696, 216, 72]},
      'stripBand': [0, 696, 1280, 72],
      'trunkKey': [0, 488, 112, 80],
      'volumeMeter': [120, 196],
      'lockFace': {'side': [96, 88, 580, 504], 'centre': [96, 672, 1048, 80]},
      'lockRegions': {
        'side': [
          {'id': 'heading', 'rect': [772, 40, 376, 56], 'kind': 'text'},
        ],
      },
    };

void main() {
  group('the reference page', () {
    test('is made from the facts alone', () {
      final page = referencePage(facts());
      expect(page, contains('| `id` | yes | text of the form `^[a-z]+\$` |'));
      expect(page, contains('| `hero.text` | text | dash, charging | `199` | figure, 26 px | yes |  |'));
      expect(page, contains('| `hero.stacked` | text | dash | `REVERSE / ASSIST` |  | `eco` |  |'));
      expect(page, contains('| `battery.level` | gauge | dash |  |  |  |  |'));
      expect(page, contains('| `trip` | 80x64 |  | `figure`, `reset` |'));
      expect(page, contains('| `turnArrow` | drawn, never tapped |  |  |'));
      expect(page, contains('Names: `trip`, `turnArrow`.'));
      expect(page, contains('| The pack file | at most 4 MB, pictures included |'));
      expect(page, contains('| heading | `[772, 40, 376, 56]` | text |'));
    });

    test('is the same page for the same facts', () {
      expect(referencePage(facts()), referencePage(jsonDecode(jsonEncode(facts())) as Map<String, Object?>));
    });

    test('is stale when OpenDash changes what it accepts', () {
      final page = referencePage(facts());
      expect(referenceIsCurrent(page, facts()), isTrue);
      expect(referenceIsCurrent(page, facts(widest: '299')), isFalse);
      expect(referenceIsCurrent('$page\n', facts()), isFalse);
    });

    test('a pipe in what a key takes does not break the table', () {
      final f = facts();
      (((f['sites'] as List).first as Map)['keys'] as List).add({'key': 'x', 'required': false, 'accepts': 'a|b'});
      expect(referencePage(f), contains('| `x` |  | a\\|b |'));
    });
  });

  group('reading the facts', () {
    late Directory opendash;
    setUp(() {
      opendash = Directory.systemTemp.createTempSync('fake-opendash');
      addTearDown(() => opendash.deleteSync(recursive: true));
      File('${opendash.path}/lib/theme_pack/pack_format.dart').createSync(recursive: true);
    });

    test('runs the dumper in the OpenDash checkout and reads what it wrote', () async {
      String? ranIn, ran;
      final got = await readFacts(opendash.path, '/x/pack_facts_test.dart', run: (dir, dumper, out) async {
        ranIn = dir;
        ran = dumper;
        File(out).writeAsStringSync(jsonEncode(facts()));
        return (exitCode: 0, output: '');
      });
      expect(ranIn, opendash.path);
      expect(ran, '/x/pack_facts_test.dart');
      expect(referencePage(got), referencePage(facts()));
    });

    test('a dumper that fails is an error, with what it said', () {
      expect(
        readFacts(opendash.path, 'd', run: (_, _, _) async => (exitCode: 1, output: 'Compilation failed')),
        throwsA(isA<CatalogError>().having((e) => e.message, 'message', contains('Compilation failed'))),
      );
    });

    test('a folder that is not OpenDash is refused before anything runs', () {
      var ran = false;
      expect(
        readFacts(Directory.systemTemp.path, 'd', run: (_, _, _) async {
          ran = true;
          return (exitCode: 0, output: '');
        }),
        throwsA(isA<CatalogError>()),
      );
      expect(ran, isFalse);
    });
  });
}
