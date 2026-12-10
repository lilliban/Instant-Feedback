final _uuid = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

/// Reads the company id from the link stored in an NFC tag or a QR code.
///
/// Accepted forms: `instantfeedback://c/{id}`, `https://<domain>/c/{id}` and the
/// path-only form `/c/{id}` or `/{id}` that Flutter may pass on.
/// A tag is untrusted input, so anything that is not a UUID is rejected.
String? companyIdFromLink(String? link) {
  if (link == null) return null;
  final uri = Uri.tryParse(link);
  if (uri == null) return null;
  var segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  if (segments.length == 2 && segments.first == 'c') {
    segments = segments.sublist(1);
  }
  if (segments.length != 1 || !_uuid.hasMatch(segments.single)) return null;
  return segments.single;
}
