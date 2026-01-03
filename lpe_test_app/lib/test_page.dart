import 'package:flutter/material.dart';
import 'package:lpe/lpe.dart';

class TestPage extends StatefulWidget {
  const TestPage({super.key});

  @override
  State<TestPage> createState() => _TestPageState();
}

class _TestPageState extends State<TestPage> {
  final _amountCtrl = TextEditingController(text: '10.00');
  final _pkCtrl = TextEditingController(
    text:
        'pk_live_51SdlLTHqP5Gr0iC3ebvTgp6ixHUj53mNrkr3NmoruyCh5vOCMGK9XCBLAA3ifXWD7WQygVrXkKkoN5Fst6ZvQAEj00TRmlD0f7',
  );
  // client-secret controller removed; server-side tokens expected
  final _merchantIdCtrl = TextEditingController(text: 'merchant.com.example');
  final _merchantNameCtrl = TextEditingController(
    text: 'Example Merchant Name',
  );
  final _merchantInfoCtrl = TextEditingController(
    text: 'Example Merchant Info',
  );
  final _currencyCtrl = TextEditingController(text: 'USD');

  void _onResult(dynamic r) {
    final messenger = ScaffoldMessenger.of(context);
    bool success = false;
    String? error;
    if (r is PaymentResult) {
      success = r.success;
      error = r.error ?? r.errorMessage;
    } else if (r != null) {
      // Fallback: try to stringify unknown result
      error = r.toString();
    }
    if (success) {
      messenger.showSnackBar(const SnackBar(content: Text('Payment success')));
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text('Payment failed: ${error ?? 'unknown'}')),
      );
    }
  }

  Map<String, dynamic>? _buildMerchantArgs() {
    // Use the package helper to avoid duplicating amount parsing and summary
    // line construction logic.
    return buildMerchantArgsFromAmount(
      amount: _amountCtrl.text,
      merchantId: _merchantIdCtrl.text,
      merchantName: _merchantNameCtrl.text,
      merchantInfo: _merchantInfoCtrl.text,
      // Add a zero-tax line to preserve the previous behavior
      extraSummaryItems: [SummaryLineItem(label: 'Tax', amountCents: 0)],
    );
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _pkCtrl.dispose();
    _merchantIdCtrl.dispose();
    _merchantNameCtrl.dispose();
    _merchantInfoCtrl.dispose();
    _currencyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final merchantArgs = _buildMerchantArgs();

    return Scaffold(
      appBar: AppBar(title: const Text('LPE Test Page')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              TextFormField(
                controller: _amountCtrl,
                decoration: const InputDecoration(
                  labelText: 'Amount (e.g., 10.00)',
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _pkCtrl,
                decoration: const InputDecoration(
                  labelText: 'API Key (APIKEY)',
                ),
              ),
              const SizedBox(height: 8),
              // Client secret removed from the widget API; handle server-side if needed.
              TextFormField(
                controller: _merchantIdCtrl,
                decoration: const InputDecoration(
                  labelText: 'Merchant ID (for Apple Pay)',
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _merchantNameCtrl,
                decoration: const InputDecoration(labelText: 'Merchant Name'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _merchantInfoCtrl,
                decoration: const InputDecoration(labelText: 'Merchant Info'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _currencyCtrl,
                decoration: const InputDecoration(labelText: 'Currency (USD)'),
              ),

              const SizedBox(height: 8),

              // Use the package-provided layout so individual buttons match LearmondPayButtons sizing
              LearmondPayButtons(
                apiKey: _pkCtrl.text,
                appleMerchantId: _merchantIdCtrl.text,
                googleMerchantId: null,
                merchantArgs: merchantArgs,
                merchantName: _merchantNameCtrl.text,
                merchantInfo: _merchantInfoCtrl.text,
                amount: _amountCtrl.text,
                currency: _currencyCtrl.text,
                onResult: _onResult,
              ),

              const SizedBox(height: 20),

              // Duplicate buttons removed; use the single `LearmondPayButtons` above.
              const SizedBox(height: 16),

              ElevatedButton(
                onPressed: () {
                  setState(() {
                    // rebuild to reflect any input changes (merchantArgs preview)
                  });
                },
                child: const Text('Refresh Preview'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
