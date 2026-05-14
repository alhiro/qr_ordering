import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../state/app_scope.dart';
import '../utils/qr_parser.dart';
import 'menu_screen.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final TextEditingController _manualTableController = TextEditingController(
    text: 'T001',
  );
  bool _handledScan = false;

  @override
  void dispose() {
    _manualTableController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('IPOT QR Ordering')),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(
                  onDetect: (capture) {
                    String? code;
                    for (final barcode in capture.barcodes) {
                      if (barcode.rawValue != null) {
                        code = barcode.rawValue;
                        break;
                      }
                    }
                    if (code != null) {
                      _openFromQr(code);
                    }
                  },
                ),
                Center(
                  child: Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white, width: 3),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Customer QR Ordering',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Use a QR value like ipot://table/T001, or open the demo table for local testing.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _manualTableController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Table ID',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.table_restaurant),
                  ),
                  onSubmitted: _openFromTableId,
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: state.isLoadingMenu
                      ? null
                      : () => _openFromTableId(_manualTableController.text),
                  icon: state.isLoadingMenu
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.restaurant_menu),
                  label: const Text('Open table'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openFromQr(String rawValue) async {
    if (_handledScan) {
      return;
    }

    final tableId = tableIdFromQr(rawValue);
    if (tableId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invalid QR code.')));
      return;
    }

    _handledScan = true;
    await _openFromTableId(tableId);
  }

  Future<void> _openFromTableId(String value) async {
    final tableId = value.trim();
    if (tableId.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Table ID is required.')));
      return;
    }

    final state = AppScope.of(context);
    await state.loadMenu(tableId);
    if (!mounted) {
      return;
    }

    if (state.menu == null) {
      _handledScan = false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.errorMessage ?? 'Unable to load menu.')),
      );
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MenuScreen()),
    );
  }
}
