// The index is signed as OpenDash's catalogue is: raw Ed25519 over the file's
// bytes, the signature base64 in index.json.sig. The private key is the PEM
// that `openssl genpkey -algorithm ed25519` writes (PKCS#8); the public key is
// base64 of its 32 raw bytes, the form OpenDash's GALLERY_KEY takes.

import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as c;
import 'package:cryptography/cryptography.dart';

class KeyError implements Exception {
  KeyError(this.message);
  final String message;
  @override
  String toString() => message;
}

// PKCS#8 for Ed25519: SEQUENCE { INTEGER 0, SEQUENCE { OID 1.3.101.112 }, OCTET STRING { OCTET STRING seed } }.
const _pkcs8Prefix = [0x30, 0x2e, 0x02, 0x01, 0x00, 0x30, 0x05, 0x06, 0x03, 0x2b, 0x65, 0x70, 0x04, 0x22, 0x04, 0x20];

/// The 32-byte seed in an Ed25519 private key PEM.
Uint8List seedFromPem(String pem) {
  final m = RegExp(r'-----BEGIN PRIVATE KEY-----([\s\S]*?)-----END PRIVATE KEY-----').firstMatch(pem);
  if (m == null) throw KeyError('not a PEM private key (-----BEGIN PRIVATE KEY-----)');
  final Uint8List der;
  try {
    der = base64.decode(m.group(1)!.replaceAll(RegExp(r'\s'), ''));
  } on FormatException {
    throw KeyError('the PEM body is not base64');
  }
  if (der.length != 48) throw KeyError('not an Ed25519 key (expected 48 bytes of PKCS#8, got ${der.length})');
  for (var i = 0; i < _pkcs8Prefix.length; i++) {
    if (der[i] != _pkcs8Prefix[i]) throw KeyError('not an Ed25519 key');
  }
  return Uint8List.fromList(der.sublist(16));
}

/// [seed] as the PEM openssl writes; for tests and for `keygen`.
String pemFromSeed(List<int> seed) {
  if (seed.length != 32) throw KeyError('an Ed25519 seed is 32 bytes');
  final b64 = base64.encode([..._pkcs8Prefix, ...seed]);
  return '-----BEGIN PRIVATE KEY-----\n$b64\n-----END PRIVATE KEY-----\n';
}

Future<SimpleKeyPair> _pair(String pem) => Ed25519().newKeyPairFromSeed(seedFromPem(pem));

/// The public key of [pem], as base64 of its 32 raw bytes.
Future<String> publicKeyOf(String pem) async => base64.encode((await (await _pair(pem)).extractPublicKey()).bytes);

/// The base64 signature of [bytes].
Future<String> signBytes(List<int> bytes, String pem) async {
  final sig = await Ed25519().sign(bytes, keyPair: await _pair(pem));
  return base64.encode(sig.bytes);
}

/// Whether [signatureB64] is [publicKeyB64]'s over [bytes] (OpenDash's verifyCatalog).
Future<bool> verifyBytes(List<int> bytes, String signatureB64, String publicKeyB64) async {
  try {
    final key = SimplePublicKey(base64.decode(publicKeyB64.trim()), type: KeyPairType.ed25519);
    return await Ed25519().verify(bytes, signature: Signature(base64.decode(signatureB64.trim()), publicKey: key));
  } catch (_) {
    return false;
  }
}

/// The gallery's space in OpenDash's stored ids: the first 16 hex of the
/// SHA-256 of the key's raw bytes.
String spaceOf(String publicKeyB64) => c.sha256.convert(base64.decode(publicKeyB64.trim())).toString().substring(0, 16);
