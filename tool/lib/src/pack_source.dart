// A hosted pack lives in packs/<id>/ as pack.json (the .odtheme with each
// picture's base64 `data` replaced by `file`, a file beside it) plus those
// files. Packing puts the bytes back. The output is OpenDash's own encoding
// (one-space indent, a newline at the end), so a pack unpacked and packed
// again is the same file byte for byte.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as c;

/// OpenDash's `PackCore.maxBytes`: a pack the scooter takes is one the gallery takes.
const maxPackBytes = 4 * 1024 * 1024;

const _types = {'.jpg': 'image/jpeg', '.jpeg': 'image/jpeg', '.png': 'image/png', '.webp': 'image/webp'};
const _exts = {'image/jpeg': '.jpg', 'image/png': '.png', 'image/webp': '.webp'};

final _fileName = RegExp(r'^[a-z0-9][a-z0-9._-]{0,63}$');

String sha256Hex(List<int> bytes) => c.sha256.convert(bytes).toString();

/// OpenDash's encoding of a pack (its test/theme_pack/bundled/ports.dart).
Uint8List encodePack(Map<String, Object?> pack) => utf8.encode('${const JsonEncoder.withIndent(' ').convert(pack)}\n');

class PackSourceError implements Exception {
  PackSourceError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// The .odtheme bytes of the hosted pack in [dir].
Uint8List packSource(Directory dir) {
  final file = File('${dir.path}/pack.json');
  if (!file.existsSync()) throw PackSourceError('${dir.path}: no pack.json');
  final Object? json;
  try {
    json = jsonDecode(file.readAsStringSync());
  } on FormatException catch (e) {
    throw PackSourceError('${file.path}: not JSON (${e.message})');
  }
  if (json is! Map<String, Object?>) throw PackSourceError('${file.path}: not a JSON object');
  final assets = json['assets'];
  if (assets != null) {
    if (assets is! Map<String, Object?>) throw PackSourceError('${file.path}: assets is not an object');
    final packed = <String, Object?>{};
    for (final MapEntry(:key, :value) in assets.entries) {
      if (value is! Map<String, Object?>) throw PackSourceError('assets.$key is not an object');
      if (value.containsKey('data')) throw PackSourceError('assets.$key: give "file", not "data", in a source folder');
      final name = value['file'];
      if (name is! String || !_fileName.hasMatch(name)) throw PackSourceError('assets.$key: "file" must name a file in the folder');
      final picture = File('${dir.path}/$name');
      if (!picture.existsSync()) throw PackSourceError('assets.$key: ${picture.path} is missing');
      final ext = name.contains('.') ? name.substring(name.lastIndexOf('.')).toLowerCase() : '';
      final type = value['type'] ?? _types[ext];
      if (type != _types[ext]) throw PackSourceError('assets.$key: "$name" is not ${value['type']}');
      // `type` first, then `data`, as OpenDash writes them; anything else kept after.
      packed[key] = {
        'type': type,
        'data': base64.encode(picture.readAsBytesSync()),
        for (final e in value.entries)
          if (e.key != 'type' && e.key != 'file') e.key: e.value,
      };
    }
    json['assets'] = packed;
  }
  final bytes = encodePack(json);
  if (bytes.length > maxPackBytes) throw PackSourceError('${dir.path}: the packed file is ${bytes.length} bytes, over $maxPackBytes');
  return bytes;
}

/// Writes [bytes] (an .odtheme) into [dir] as a source folder: the way an
/// author's file, or OpenDash's own, becomes packs/<id>/.
void unpackTo(List<int> bytes, Directory dir) {
  final json = jsonDecode(utf8.decode(bytes));
  if (json is! Map<String, Object?>) throw PackSourceError('not a pack: not a JSON object');
  dir.createSync(recursive: true);
  final assets = json['assets'];
  if (assets is Map<String, Object?>) {
    final out = <String, Object?>{};
    for (final MapEntry(:key, :value) in assets.entries) {
      if (value is! Map<String, Object?> || value['data'] is! String) throw PackSourceError('assets.$key has no data');
      final type = value['type'];
      final ext = _exts[type];
      if (ext == null) throw PackSourceError('assets.$key: unknown type $type');
      if (!_fileName.hasMatch('$key$ext')) throw PackSourceError('assets.$key: a name that cannot be a file');
      File('${dir.path}/$key$ext').writeAsBytesSync(base64.decode(value['data']! as String));
      out[key] = {
        'type': type,
        'file': '$key$ext',
        for (final e in value.entries)
          if (e.key != 'type' && e.key != 'data') e.key: e.value,
      };
    }
    json['assets'] = out;
  }
  File('${dir.path}/pack.json').writeAsBytesSync(encodePack(json));
}
