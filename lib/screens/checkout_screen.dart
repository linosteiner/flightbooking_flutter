import 'package:flutter/cupertino.dart';

import '../services/api_service.dart';
import '../utils/formatters.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key, required this.flight});

  final Map<String, dynamic> flight;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _kreditkartenCtrl = TextEditingController();

  @override
  void dispose() {
    _kreditkartenCtrl.dispose();
    super.dispose();
  }

  void _bookFlight() async {
    if (_kreditkartenCtrl.text.isEmpty) {
      showCupertinoDialog(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: const Text('Fehlende Angabe'),
          content: const Text('Bitte Kreditkartennummer eingeben.'),
          actions: [
            CupertinoDialogAction(
              child: const Text('OK'),
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      );
      return;
    }

    final success = await apiService.bookFlight(widget.flight['id'] as int);
    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop(true);
    } else {
      showCupertinoDialog(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: const Text('Buchung fehlgeschlagen'),
          content: const Text('Bitte erneut versuchen.'),
          actions: [
            CupertinoDialogAction(
              child: const Text('OK'),
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final flight = widget.flight;
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(middle: Text('Checkout')),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: CupertinoColors.systemGrey6,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${flight['departureCity']} → ${flight['destinationCity']}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${flight['airline']}  ·  ${flight['departureDate']} ${flight['departureTime']}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: CupertinoColors.systemGrey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      formatChf(flight['price']),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: CupertinoColors.systemBlue,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Zahlungsdetails',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: CupertinoColors.systemGrey,
                ),
              ),
              const SizedBox(height: 8),
              CupertinoTextField(
                controller: _kreditkartenCtrl,
                placeholder: 'Kreditkartennummer (Dummy)',
                keyboardType: TextInputType.number,
                prefix: const Padding(
                  padding: EdgeInsets.only(left: 10),
                  child: Icon(
                    CupertinoIcons.creditcard,
                    size: 18,
                    color: CupertinoColors.systemGrey,
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 14,
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: CupertinoButton.filled(
                  onPressed: _bookFlight,
                  child: const Text('Jetzt zahlungspflichtig buchen'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
