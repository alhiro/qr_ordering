import 'package:flutter_test/flutter_test.dart';
import 'package:qr_ordering_app/src/utils/qr_parser.dart';

void main() {
  group('tableIdFromQr', () {
    test('extracts table id from valid IPOT QR URL', () {
      expect(tableIdFromQr('ipot://table/T001'), 'T001');
      expect(tableIdFromQr(' ipot://table/VIP-12_A '), 'VIP-12_A');
    });

    test('rejects invalid QR values', () {
      expect(tableIdFromQr('https://example.com/T001'), isNull);
      expect(tableIdFromQr('ipot://restaurant/T001'), isNull);
      expect(tableIdFromQr('ipot://table/'), isNull);
    });
  });
}
