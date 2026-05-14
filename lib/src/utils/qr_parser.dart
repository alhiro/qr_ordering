String? tableIdFromQr(String rawValue) {
  final trimmed = rawValue.trim();
  final match = RegExp(r'^ipot://table/([A-Za-z0-9_-]+)$').firstMatch(trimmed);
  return match?.group(1);
}
