// A linked entry's file, fetched from the author's GitHub release and taken
// only if it is exactly the bytes the entry names. From then on the gallery
// serves its own copy: no rider's scooter or phone ever asks the author's
// address.

import 'dart:io';
import 'dart:typed_data';

import 'catalog.dart';
import 'pack_source.dart';

/// Fetches [url] (redirects followed, as GitHub's release files need), at
/// most [cap] bytes. Replaceable in tests.
typedef Download = Future<Uint8List> Function(Uri url, int cap);

Future<Uint8List> httpDownload(Uri url, int cap) async {
  final client = HttpClient()..userAgent = 'opendash-themes';
  try {
    final req = await client.getUrl(url);
    req.followRedirects = true;
    req.maxRedirects = 5;
    final res = await req.close();
    if (res.statusCode != 200) throw CatalogError('$url answered ${res.statusCode}');
    if (res.redirects.any((r) => r.location.hasScheme && r.location.scheme != 'https')) throw CatalogError('$url redirected away from https');
    final out = BytesBuilder(copy: false);
    await for (final chunk in res) {
      out.add(chunk);
      if (out.length > cap) throw CatalogError('$url is over $cap bytes');
    }
    return out.takeBytes();
  } finally {
    client.close(force: true);
  }
}

/// The bytes of linked [e], checked against its `sha256` and `bytes`.
Future<Uint8List> fetchLinked(Entry e, {Download download = httpDownload}) async {
  if (e.hosted || e.url == null || e.sha256 == null) throw CatalogError('${e.id}: not a linked entry');
  if (!linkedUrlPattern.hasMatch(e.url!)) throw CatalogError('${e.id}: the url is not a GitHub release file');
  final bytes = await download(Uri.parse(e.url!), maxPackBytes);
  if (bytes.length > maxPackBytes) throw CatalogError('${e.id}: ${bytes.length} bytes, over $maxPackBytes');
  if (e.bytes != null && bytes.length != e.bytes) throw CatalogError('${e.id}: ${bytes.length} bytes, the entry says ${e.bytes}');
  final sha = sha256Hex(bytes);
  if (sha != e.sha256) throw CatalogError('${e.id}: the file\'s SHA-256 is $sha, the entry says ${e.sha256}');
  return bytes;
}
